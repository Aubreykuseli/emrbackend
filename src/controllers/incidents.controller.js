const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Incidents Controller
 * Clinical incident reporting, tracking, and governance
 */

/**
 * POST /api/incidents
 * Report a new clinical incident
 * Roles: Any authenticated user (anyone can report)
 */
exports.reportIncident = asyncHandler(async (req, res) => {
  const {
    patientId,
    encounterId,
    incidentDate,
    incidentType,
    description,
    immediateAction,
    severity,
  } = req.validated;

  // Validate required fields
  if (!description || !incidentType) {
    throw new AppError('Description and incidentType are required', 400);
  }

  const validTypes = [
    'medication_error',
    'fall',
    'procedure_complication',
    'equipment',
    'near_miss',
    'patient_safety',
    'infection_control',
    'other',
  ];

  if (!validTypes.includes(incident_type)) {
    throw new AppError(`Invalid incident_type. Valid types: ${validTypes.join(', ')}`, 400);
  }

  const validSeverities = ['near_miss', 'no_harm', 'minor', 'moderate', 'severe', 'death'];
  if (severity && !validSeverities.includes(severity)) {
    throw new AppError(`Invalid severity. Valid types: ${validSeverities.join(', ')}`, 400);
  }

  // Create incident
  const { data: incident, error } = await supabase
    .from('incidents')
    .insert([{
      patient_id: patient_id || null,
      encounter_id: encounter_id || null,
      incident_date: incident_date || new Date().toISOString(),
      incident_type,
      description,
      immediate_action: immediate_action || null,
      severity: severity || 'no_harm',
      reported_by: req.user.id,
      reported_at: new Date().toISOString(),
      status: 'reported',
    }])
    .select(`
      id,
      patient_id,
      encounter_id,
      incident_date,
      incident_type,
      description,
      immediate_action,
      severity,
      status,
      reported_by,
      reported_at,
      profiles(full_name, email)
    `)
    .single();

  if (error) throw new AppError(error.message, 500);

  // Create alert if severity is high
  if (severity && ['severe', 'death'].includes(severity)) {
    await supabase
      .from('alerts')
      .insert([{
        patient_id: patient_id || null,
        encounter_id: encounter_id || null,
        alert_type: 'incident',
        severity: 'critical',
        title: `INCIDENT REPORT: ${incident_type.toUpperCase()}`,
        message: description,
        linked_record_id: incident.id,
        linked_record_type: 'incident',
        triggered_by: req.user.id,
        is_system_generated: false,
      }]);
  }

  // Audit log
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.id,
      action: 'CREATE_INCIDENT',
      table_name: 'incidents',
      record_id: incident.id,
      new_data: incident,
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  res.status(201).json({
    success: true,
    message: 'Incident reported successfully',
    data: incident,
  });
});

/**
 * GET /api/incidents
 * List incidents with filters
 * Roles: super_admin, system_admin, medical_director, governance_officer
 */
exports.listIncidents = asyncHandler(async (req, res) => {
  const {
    patient_id,
    incident_type,
    severity,
    status,
    from_date,
    to_date,
    page = 1,
    limit = 50,
  } = req.query;

  const offset = (page - 1) * limit;

  let query = supabase
    .from('incidents')
    .select(`
      id,
      patient_id,
      encounter_id,
      incident_date,
      incident_type,
      description,
      severity,
      status,
      reported_by,
      reported_at,
      reviewed_by,
      review_notes,
      profiles!incidents_reported_by_fkey(full_name, email)
    `, { count: 'exact' });

  // Apply filters
  if (patient_id) query = query.eq('patient_id', patient_id);
  if (incident_type) query = query.eq('incident_type', incident_type);
  if (severity) query = query.eq('severity', severity);
  if (status) query = query.eq('status', status);

  if (from_date) {
    query = query.gte('incident_date', new Date(from_date).toISOString());
  }
  if (to_date) {
    query = query.lte('incident_date', new Date(to_date).toISOString());
  }

  const { data: incidents, error, count } = await query
    .order('incident_date', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    data: incidents,
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total: count,
      pages: Math.ceil(count / limit),
    },
  });
});

/**
 * GET /api/incidents/:id
 * Get incident details
 * Roles: Authenticated users
 */
exports.getIncident = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: incident, error } = await supabase
    .from('incidents')
    .select(`
      id,
      patient_id,
      encounter_id,
      incident_date,
      incident_type,
      description,
      immediate_action,
      severity,
      status,
      reported_by,
      reported_at,
      reviewed_by,
      review_notes,
      root_cause,
      corrective_action,
      closed_at,
      profiles!incidents_reported_by_fkey(full_name, email),
      patients(id, hospital_no, first_name, last_name)
    `)
    .eq('id', id)
    .single();

  if (error) throw new AppError('Incident not found', 404);

  res.status(200).json({
    success: true,
    data: incident,
  });
});

/**
 * PUT /api/incidents/:id/review
 * Review and update incident status
 * Roles: super_admin, system_admin, medical_director, governance_officer
 */
exports.reviewIncident = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { status, reviewNotes, rootCause, correctiveAction } = req.validated;

  // Validate status
  const validStatuses = ['reported', 'under_review', 'resolved', 'closed'];
  if (status && !validStatuses.includes(status)) {
    throw new AppError(`Invalid status. Valid options: ${validStatuses.join(', ')}`, 400);
  }

  const { data: oldIncident } = await supabase
    .from('incidents')
    .select('*')
    .eq('id', id)
    .single();

  if (!oldIncident) {
    throw new AppError('Incident not found', 404);
  }

  const updateData = {
    reviewed_by: req.user.id,
    review_notes: reviewNotes || oldIncident.review_notes,
    root_cause: rootCause || oldIncident.root_cause,
    corrective_action: correctiveAction || oldIncident.corrective_action,
  };

  if (status) {
    updateData.status = status;
    if (status === 'closed') {
      updateData.closed_at = new Date().toISOString();
    }
  }

  const { data: updatedIncident, error } = await supabase
    .from('incidents')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.id,
      action: 'UPDATE_INCIDENT',
      table_name: 'incidents',
      record_id: id,
      old_data: oldIncident,
      new_data: updatedIncident,
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  res.status(200).json({
    success: true,
    message: 'Incident updated successfully',
    data: updatedIncident,
  });
});

/**
 * PUT /api/incidents/:id/close
 * Close incident and mark as resolved
 * Roles: super_admin, system_admin, medical_director, governance_officer
 */
exports.closeIncident = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { resolutionNotes, correctiveActions } = req.validated;

  const { data: incident, error: getError } = await supabase
    .from('incidents')
    .select('*')
    .eq('id', id)
    .single();

  if (getError) throw new AppError('Incident not found', 404);

  const { data: closedIncident, error: updateError } = await supabase
    .from('incidents')
    .update({
      status: 'closed',
      closed_at: new Date().toISOString(),
      review_notes: resolutionNotes || incident.review_notes,
      corrective_action: correctiveActions || incident.corrective_action,
      reviewed_by: req.user.id,
    })
    .eq('id', id)
    .select()
    .single();

  if (updateError) throw new AppError(updateError.message, 500);

  // Audit log
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.id,
      action: 'CLOSE_INCIDENT',
      table_name: 'incidents',
      record_id: id,
      new_data: { status: 'closed', closed_at: new Date().toISOString() },
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  res.status(200).json({
    success: true,
    message: 'Incident closed successfully',
    data: closedIncident,
  });
});

/**
 * GET /api/incidents/reports/summary
 * Generate incident summary report
 * Roles: super_admin, system_admin, governance_officer, data_manager
 */
exports.getIncidentSummary = asyncHandler(async (req, res) => {
  const { from_date, to_date } = req.query;
  const startDate = from_date ? new Date(from_date).toISOString() : new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString();
  const endDate = to_date ? new Date(to_date).toISOString() : new Date().toISOString();

  // Get incidents by type
  const { data: byType } = await supabase
    .from('incidents')
    .select('incident_type, COUNT(*) as count')
    .gte('incident_date', startDate)
    .lte('incident_date', endDate)
    .group_by('incident_type');

  // Get incidents by severity
  const { data: bySeverity } = await supabase
    .from('incidents')
    .select('severity, COUNT(*) as count')
    .gte('incident_date', startDate)
    .lte('incident_date', endDate)
    .group_by('severity');

  // Get incidents by status
  const { data: byStatus } = await supabase
    .from('incidents')
    .select('status, COUNT(*) as count')
    .gte('incident_date', startDate)
    .lte('incident_date', endDate)
    .group_by('status');

  // Total counts
  const { count: totalIncidents } = await supabase
    .from('incidents')
    .select('*', { count: 'exact' })
    .gte('incident_date', startDate)
    .lte('incident_date', endDate);

  res.status(200).json({
    success: true,
    message: 'Incident summary report',
    period: { from: startDate, to: endDate },
    summary: {
      total_incidents: totalIncidents || 0,
      by_type: byType || [],
      by_severity: bySeverity || [],
      by_status: byStatus || [],
    },
  });
});
