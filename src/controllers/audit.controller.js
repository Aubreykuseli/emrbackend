const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Audit Controller
 * Query audit logs, generate reports, compliance tracking
 */

/**
 * GET /api/audit/logs
 * Query audit logs with filters
 * Roles: super_admin, system_admin, medical_director, governance_officer, data_manager
 */
exports.queryAuditLogs = asyncHandler(async (req, res) => {
  const {
    user_id,
    action,
    table_name,
    record_id,
    from_date,
    to_date,
    page = 1,
    limit = 100,
  } = req.query;

  const offset = (page - 1) * limit;

  let query = supabase
    .from('audit_logs')
    .select('id, user_id, action, table_name, record_id, old_data, new_data, ip_address, created_at, profiles(full_name, email)', { count: 'exact' });

  // Apply filters
  if (user_id) query = query.eq('user_id', user_id);
  if (action) query = query.eq('action', action);
  if (table_name) query = query.eq('table_name', table_name);
  if (record_id) query = query.eq('record_id', record_id);

  // Date range
  if (from_date) {
    query = query.gte('created_at', new Date(from_date).toISOString());
  }
  if (to_date) {
    query = query.lte('created_at', new Date(to_date).toISOString());
  }

  const { data: logs, error, count } = await query
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    data: logs,
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total: count,
      pages: Math.ceil(count / limit),
    },
  });
});

/**
 * GET /api/audit/logs/:patientId
 * Get complete audit trail for a patient
 * Roles: super_admin, system_admin, medical_director, governance_officer, data_manager
 */
exports.getPatientAuditTrail = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 100 } = req.query;
  const offset = (page - 1) * limit;

  // Get all audit logs related to this patient across multiple tables
  const patientTables = ['patients', 'encounters', 'clinical_notes', 'admissions', 'prescriptions', 'lab_orders'];

  let query = supabase
    .from('audit_logs')
    .select('id, user_id, action, table_name, record_id, old_data, new_data, ip_address, created_at, profiles(full_name, email)', { count: 'exact' });

  // Filter by patient record directly
  query = query.eq('record_id', patientId);

  // OR filter by old/new data containing patient_id (JSONB search)
  // This is a limitation - we need to do post-processing

  const { data: directLogs, error: directError, count: directCount } = await query
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (directError) throw new AppError(directError.message, 500);

  // For comprehensive trail, fetch all related records
  let allLogs = [...directLogs];

  // Get logs by patient table
  const { data: patientTableLogs, error: tableError } = await supabase
    .from('audit_logs')
    .select('id, user_id, action, table_name, record_id, old_data, new_data, ip_address, created_at, profiles(full_name, email)')
    .eq('table_name', 'patients')
    .eq('record_id', patientId)
    .order('created_at', { ascending: false });

  if (!tableError && patientTableLogs) {
    allLogs = [...allLogs, ...patientTableLogs];
  }

  // Deduplicate and sort
  const uniqueLogs = Array.from(new Map(allLogs.map(log => [log.id, log])).values())
    .sort((a, b) => new Date(b.created_at) - new Date(a.created_at))
    .slice(offset, offset + limit);

  res.status(200).json({
    success: true,
    message: `Audit trail for patient ${patientId}`,
    data: uniqueLogs,
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total: allLogs.length,
      pages: Math.ceil(allLogs.length / limit),
    },
  });
});

/**
 * GET /api/audit/login-attempts
 * Get login attempts for security review
 * Roles: super_admin, system_admin, governance_officer
 */
exports.getLoginAttempts = asyncHandler(async (req, res) => {
  const {
    email,
    success,
    from_date,
    to_date,
    page = 1,
    limit = 100,
  } = req.query;

  const offset = (page - 1) * limit;

  let query = supabase
    .from('login_attempts')
    .select('id, email, ip_address, success, failure_reason, attempted_at', { count: 'exact' });

  if (email) query = query.ilike('email', `%${email}%`);
  if (success !== undefined) query = query.eq('success', success === 'true');

  if (from_date) {
    query = query.gte('attempted_at', new Date(from_date).toISOString());
  }
  if (to_date) {
    query = query.lte('attempted_at', new Date(to_date).toISOString());
  }

  const { data: attempts, error, count } = await query
    .order('attempted_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) throw new AppError(error.message, 500);

  // Calculate statistics
  const totalAttempts = count;
  const failedAttempts = await supabase
    .from('login_attempts')
    .select('id', { count: 'exact' })
    .eq('success', false)
    .gte('attempted_at', new Date(from_date || Date.now() - 24 * 60 * 60 * 1000).toISOString());

  res.status(200).json({
    success: true,
    data: attempts,
    stats: {
      total_attempts: totalAttempts,
      failed_attempts: failedAttempts.count || 0,
      success_rate: totalAttempts > 0
        ? ((totalAttempts - (failedAttempts.count || 0)) / totalAttempts * 100).toFixed(2)
        : 0,
    },
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total: count,
      pages: Math.ceil(count / limit),
    },
  });
});

/**
 * GET /api/audit/reports/user-activity
 * Generate user activity report
 * Roles: super_admin, system_admin, data_manager
 */
exports.getUserActivityReport = asyncHandler(async (req, res) => {
  const { from_date, to_date, user_id } = req.query;

  let query = supabase
    .from('audit_logs')
    .select('user_id, action, COUNT(*) as count', { count: 'exact' });

  if (user_id) query = query.eq('user_id', user_id);

  if (from_date) {
    query = query.gte('created_at', new Date(from_date).toISOString());
  }
  if (to_date) {
    query = query.lte('created_at', new Date(to_date).toISOString());
  }

  const { data: report, error } = await query
    .group_by('user_id', 'action');

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    message: 'User activity report',
    data: report,
    filters: {
      from_date: from_date || 'All time',
      to_date: to_date || 'Now',
      user_id: user_id || 'All users',
    },
  });
});

/**
 * GET /api/audit/reports/data-modifications
 * Report on data modifications by table
 * Roles: super_admin, system_admin, governance_officer, data_manager
 */
exports.getDataModificationReport = asyncHandler(async (req, res) => {
  const { from_date, to_date, table_name } = req.query;

  let query = supabase
    .from('audit_logs')
    .select('table_name, action, COUNT(*) as count', { count: 'exact' });

  if (table_name) query = query.eq('table_name', table_name);

  if (from_date) {
    query = query.gte('created_at', new Date(from_date).toISOString());
  }
  if (to_date) {
    query = query.lte('created_at', new Date(to_date).toISOString());
  }

  const { data: report, error } = await query
    .group_by('table_name', 'action');

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    message: 'Data modification report',
    data: report,
    filters: {
      from_date: from_date || 'All time',
      to_date: to_date || 'Now',
      table_name: table_name || 'All tables',
    },
  });
});

/**
 * GET /api/audit/compliance-summary
 * Generate compliance summary (audit, access, changes)
 * Roles: super_admin, system_admin, governance_officer
 */
exports.getComplianceSummary = asyncHandler(async (req, res) => {
  const { from_date, to_date } = req.query;
  const startDate = from_date ? new Date(from_date).toISOString() : new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString();
  const endDate = to_date ? new Date(to_date).toISOString() : new Date().toISOString();

  // Get audit log summary
  const { count: auditCount } = await supabase
    .from('audit_logs')
    .select('*', { count: 'exact' })
    .gte('created_at', startDate)
    .lte('created_at', endDate);

  // Get login attempts
  const { count: loginAttempts } = await supabase
    .from('login_attempts')
    .select('*', { count: 'exact' })
    .gte('attempted_at', startDate)
    .lte('attempted_at', endDate);

  // Get failed logins
  const { count: failedLogins } = await supabase
    .from('login_attempts')
    .select('*', { count: 'exact' })
    .eq('success', false)
    .gte('attempted_at', startDate)
    .lte('attempted_at', endDate);

  // Get incidents
  const { count: incidentCount } = await supabase
    .from('incidents')
    .select('*', { count: 'exact' })
    .gte('created_at', startDate)
    .lte('created_at', endDate);

  // Get downtime logs
  const { count: downtimeEvents } = await supabase
    .from('downtime_logs')
    .select('*', { count: 'exact' })
    .gte('started_at', startDate)
    .lte('started_at', endDate);

  res.status(200).json({
    success: true,
    message: 'Compliance summary',
    period: {
      from: startDate,
      to: endDate,
    },
    summary: {
      total_audit_events: auditCount || 0,
      total_login_attempts: loginAttempts || 0,
      failed_login_attempts: failedLogins || 0,
      incidents_reported: incidentCount || 0,
      downtime_events: downtimeEvents || 0,
    },
  });
});
