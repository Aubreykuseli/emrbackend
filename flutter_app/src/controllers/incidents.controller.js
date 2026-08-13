const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');
const { notifyRoles } = require('../services/notifications.service');
const { ADMIN_ROLES } = require('../utils/constants');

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

  if (!validTypes.includes(incidentType)) {
    throw new AppError(`Invalid incidentType. Valid types: ${validTypes.join(', ')}`, 400);
  }

  const validSeverities = ['near_miss', 'no_harm', 'minor', 'moderate', 'severe', 'death'];
  if (severity && !validSeverities.includes(severity)) {
    throw new AppError(`Invalid severity. Valid types: ${validSeverities.join(', ')}`, 400);
  }

  // FIX (notifications build-out): this insert previously referenced
  // incident_type/patient_id/encounter_id/incident_date/immediate_action —
  // none of those exist as variables (only the camelCase versions are
  // destructured above from req.validated) — plus req.user.id, which
  // auth.js's authenticate() never sets (it sets req.user.userId). Every
  // call to this endpoint threw a ReferenceError before reaching the
  // query, so incident reporting has never actually worked. Fixed to use
  // the real in-scope variables.
  const { data: incident, error } = await supabase
    .from('incidents')
    .insert([{
      patient_id: patientId || null,
      encounter_id: encounterId || null,
      incident_date: incidentDate || new Date().toISOString(),
      incident_type: incidentType,
      description,
      immediate_action: immediateAction || null,
      severity: severity || 'no_harm',
      reported_by: req.user.userId,
      reported_at: new Date().toISOString(),
      status: 'reported',
    }])
    // FIX: bare "profiles(...)" was ambiguous here — incidents has more
    // than one FK to profiles (reported_by AND reviewed_by), so
    // PostgREST couldn't guess which relationship to embed and threw
    // "Could not embed because more than one relationship was found for
    // 'incidents' and 'profiles'" on every POST. listIncidents and
    // getIncident already disambiguate with the explicit FK name below;
    // this was the one spot that still had the bare form.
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
      profiles!incidents_reported_by_fkey(full_name, email)
    `)
    .single();

  if (error) throw new AppError(error.message, 500);

  // Create alert if severity is high
  if (severity && ['severe', 'death'].includes(severity)) {
    await supabase
      .from('alerts')
      .insert([{
        patient_id: patientId || null,
        encounter_id: encounterId || null,
        alert_type: 'incident',
        severity: 'critical',
        title: `INCIDENT REPORT: ${incidentType.toUpperCase()}`,
        message: description,
        linked_record_id: incident.id,
        linked_record_type: 'incident',
        triggered_by: req.user.userId,
        is_system_generated: false,
      }]);

    // ADDED (notifications build-out): put a severe/death incident
    // report into the governance/admin inbox, not just the alerts log
    // that nothing reads yet.
    await notifyRoles({
      roles: ADMIN_ROLES,
      type: 'incident_severe',
      severity: 'critical',
      title: `Severe incident reported: ${incidentType.replace(/_/g, ' ')}`,
      message: description,
      link: 'incident_detail',
      relatedId: incident.id,
      relatedType: 'incident',
      triggeredBy: req.user.userId,
      excludeUserId: req.user.userId,
    });
  }

  // Audit log
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.userId,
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
 * List/search incidents with filtering and sorting
 * Roles: super_admin, system_admin, medical_director, governance_officer
 * Query params: search, page, limit, orderBy, orderDir, patient_id,
 * incident_type, severity, status, from_date, to_date
 *
 * ADDED (incidents screen build-out): `search` and `orderBy`/`orderDir`
 * didn't exist before — the incidents screen needs the same
 * search/filter/sort shape as theatre.controller.js's
 * searchTheatreBookings. Also joined `patients` into the select
 * (previously only the reporter's profile was joined) so the list table
 * can show patient name/hospital no per row without a second request per
 * incident.
 */
exports.listIncidents = asyncHandler(async (req, res) => {
  const {
    search,
    patient_id,
    incident_type,
    severity,
    status,
    from_date,
    to_date,
    orderBy = 'incident_date',
    orderDir = 'desc',
    page = 1,
    limit = 20,
  } = req.query;

  const pageNum = parseInt(page) || 1;
  const limitNum = parseInt(limit) || 20;
  const offset = (pageNum - 1) * limitNum;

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
      profiles!incidents_reported_by_fkey(full_name, email),
      patients(id, hospital_no, first_name, last_name)
    `, { count: 'exact' });

  // Search by description, or by the reporting patient's name/hospital no.
  // Supabase can't OR across a joined table in one .or(), so patient
  // matches are resolved via a separate lookup and merged in as an
  // `id.in(...)` clause, same approach as searchTheatreBookings.
  if (search) {
    const { data: matchingPatients } = await supabase
      .from('patients')
      .select('id')
      .or(`first_name.ilike.%${search}%,last_name.ilike.%${search}%,hospital_no.ilike.%${search}%`)
      .limit(100);
    const patientIds = (matchingPatients || []).map((p) => p.id);

    const orClauses = [`description.ilike.%${search}%`];
    if (patientIds.length > 0) {
      orClauses.push(`patient_id.in.(${patientIds.join(',')})`);
    }
    query = query.or(orClauses.join(','));
  }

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

  const ascending = orderDir === 'asc';
  query = query.order(orderBy, { ascending }).range(offset, offset + limitNum - 1);

  const { data: incidents, error, count } = await query;

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    data: incidents,
    pagination: {
      currentPage: pageNum,
      limit: limitNum,
      total: count,
      totalPages: Math.ceil((count || 0) / limitNum),
      // Kept alongside currentPage/totalPages (rather than replacing them)
      // since admissions.controller.js's getPatientAdmissions established
      // page/pages as the convention elsewhere in this codebase — the
      // Flutter-side IncidentSearchResult.fromJson reads either shape.
      page: pageNum,
      pages: Math.ceil((count || 0) / limitNum),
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
    // FIX (incidents screen build-out): req.user.id is undefined —
    // auth.js's authenticate() sets req.user.userId (see reportIncident's
    // insert, already fixed to use it). This meant reviewed_by was
    // silently written as NULL on every review.
    reviewed_by: req.user.userId,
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
      user_id: req.user.userId,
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
      // FIX (incidents screen build-out): same req.user.id → userId bug
      // as reviewIncident above.
      reviewed_by: req.user.userId,
    })
    .eq('id', id)
    .select()
    .single();

  if (updateError) throw new AppError(updateError.message, 500);

  // Audit log
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.userId,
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

  // FIX (500 on every call): this used to call `.group_by(...)` on the
  // Supabase query three times over — that method doesn't exist on the
  // supabase-js query builder (it talks to PostgREST, which has no
  // fluent-API support for SQL GROUP BY), so each call threw a plain
  // TypeError before ever reaching the database. The `.select('...,
  // COUNT(*) as count')` calls above them were equally invalid (PostgREST
  // doesn't accept raw SQL aggregate expressions inline). Fixed by
  // fetching the plain matching rows once and aggregating all three
  // breakdowns from that single result set in JS, instead of three
  // separate broken "grouped" queries.
  const { data: rows, error: rowsError } = await supabase
    .from('incidents')
    .select('incident_type, severity, status')
    .gte('incident_date', startDate)
    .lte('incident_date', endDate);

  if (rowsError) throw new AppError(rowsError.message, 500);

  const countBy = (key) => {
    const counts = new Map();
    for (const row of rows) {
      const value = row[key];
      counts.set(value, (counts.get(value) || 0) + 1);
    }
    return [...counts.entries()]
      .map(([value, count]) => ({ [key]: value, count }))
      .sort((a, b) => b.count - a.count);
  };

  const byType = countBy('incident_type');
  const bySeverity = countBy('severity');
  const byStatus = countBy('status');
  const totalIncidents = rows.length;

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
