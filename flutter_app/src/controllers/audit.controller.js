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

// ── helpers for the system-overview report (mirrors dashboard.controller.js) ──
const dayBounds = (date) => {
  const start = new Date(date);
  start.setHours(0, 0, 0, 0);
  const end = new Date(date);
  end.setHours(23, 59, 59, 999);
  return { start: start.toISOString(), end: end.toISOString() };
};

const isoDate = (date) => {
  const d = new Date(date);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
};

const daysAgo = (n) => {
  const d = new Date();
  d.setDate(d.getDate() - n);
  return d;
};

const monthStart = () => {
  const d = new Date();
  d.setDate(1);
  d.setHours(0, 0, 0, 0);
  return d.toISOString();
};

/**
 * Count rows in `table` matching filters (head-only, no row data transferred).
 *   eq: { column: value }, in: { column: [values] }
 *   gte/lte: { column: value }, isNull/notNull: [columns]
 *
 * FIX: this used to `throw error` — the raw Postgrest error object, not
 * an AppError. formatErrorResponse() only special-cases AppError
 * instances; anything else falls into its generic branch, which logs
 * `console.error('Unexpected error:', error)` (exactly the blank-looking
 * "Unexpected error: { message: '' }" log the frontend surfaced) and
 * returns a bare 500 INTERNAL_ERROR with no useful detail, aborting the
 * *entire* report because of one field. A system-overview report should
 * degrade gracefully — one stale/renamed column shouldn't blank the
 * whole page. Every helper below now catches its own failures, logs a
 * one-line warning naming the table/column, and returns a safe default
 * so the rest of the report still renders.
 */
const countRows = async (table, filters = {}) => {
  try {
    let query = supabase.from(table).select('id', { count: 'exact', head: true });
    if (filters.eq) Object.entries(filters.eq).forEach(([col, val]) => { query = query.eq(col, val); });
    if (filters.in) Object.entries(filters.in).forEach(([col, val]) => { query = query.in(col, val); });
    if (filters.gte) Object.entries(filters.gte).forEach(([col, val]) => { query = query.gte(col, val); });
    if (filters.lte) Object.entries(filters.lte).forEach(([col, val]) => { query = query.lte(col, val); });
    if (filters.isNull) filters.isNull.forEach((col) => { query = query.is(col, null); });
    if (filters.notNull) filters.notNull.forEach((col) => { query = query.not(col, 'is', null); });
    const { count, error } = await query;
    if (error) throw error;
    return count || 0;
  } catch (e) {
    console.warn(`[system-overview] countRows(${table}) failed: ${e?.message || e}`);
    return 0;
  }
};

const sumColumn = async (table, column, filters = {}) => {
  try {
    let query = supabase.from(table).select(column);
    if (filters.eq) Object.entries(filters.eq).forEach(([col, val]) => { query = query.eq(col, val); });
    if (filters.in) Object.entries(filters.in).forEach(([col, val]) => { query = query.in(col, val); });
    if (filters.gte) Object.entries(filters.gte).forEach(([col, val]) => { query = query.gte(col, val); });
    if (filters.lte) Object.entries(filters.lte).forEach(([col, val]) => { query = query.lte(col, val); });
    const { data, error } = await query;
    if (error) throw error;
    return (data || []).reduce((sum, row) => sum + (Number(row[column]) || 0), 0);
  } catch (e) {
    console.warn(`[system-overview] sumColumn(${table}.${column}) failed: ${e?.message || e}`);
    return 0;
  }
};

/** Group-and-count `column` in `table`, returning [{label, value}], sorted desc. */
const groupCount = async (table, column, filters = {}) => {
  try {
    let query = supabase.from(table).select(column);
    if (filters.eq) Object.entries(filters.eq).forEach(([col, val]) => { query = query.eq(col, val); });
    if (filters.gte) Object.entries(filters.gte).forEach(([col, val]) => { query = query.gte(col, val); });
    if (filters.lte) Object.entries(filters.lte).forEach(([col, val]) => { query = query.lte(col, val); });
    if (filters.notNull) filters.notNull.forEach((col) => { query = query.not(col, 'is', null); });
    const { data, error } = await query;
    if (error) throw error;
    const counts = {};
    (data || []).forEach((row) => {
      const key = row[column] == null ? 'unknown' : String(row[column]);
      counts[key] = (counts[key] || 0) + 1;
    });
    return Object.entries(counts)
      .map(([label, value]) => ({ label, value }))
      .sort((a, b) => b.value - a.value);
  } catch (e) {
    console.warn(`[system-overview] groupCount(${table}.${column}) failed: ${e?.message || e}`);
    return [];
  }
};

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
    search,
    orderBy = 'created_at',
    orderDir = 'desc',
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

  // Free-text search across action, table_name, record_id, ip_address —
  // mirrors the .or(ilike...) pattern used by admin.controller.js's
  // listUsers. Joined-table columns (profiles.full_name/email) can't be
  // combined into the same .or() filter via supabase-js, so those are
  // matched separately via the dedicated user_id filter above instead.
  if (search) {
    const pattern = `%${search}%`;
    query = query.or(
      `action.ilike.${pattern},table_name.ilike.${pattern},record_id.ilike.${pattern},ip_address.ilike.${pattern}`
    );
  }

  // Date range
  if (from_date) {
    query = query.gte('created_at', new Date(from_date).toISOString());
  }
  if (to_date) {
    query = query.lte('created_at', new Date(to_date).toISOString());
  }

  const allowedOrderBy = ['created_at', 'action', 'table_name', 'user_id', 'record_id'];
  const orderField = allowedOrderBy.includes(orderBy) ? orderBy : 'created_at';
  const ascending = orderDir === 'asc';

  const { data: logs, error, count } = await query
    .order(orderField, { ascending })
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

  let query = supabase.from('audit_logs').select('user_id, action');

  if (user_id) query = query.eq('user_id', user_id);

  if (from_date) {
    query = query.gte('created_at', new Date(from_date).toISOString());
  }
  if (to_date) {
    query = query.lte('created_at', new Date(to_date).toISOString());
  }

  // FIX (500 "unexpected error" on every call): this used to chain
  // `.group_by('user_id', 'action')` onto the Supabase query, but
  // `group_by` isn't a real method on the supabase-js query builder — it
  // talks to PostgREST, which doesn't expose arbitrary SQL GROUP BY
  // through the fluent API. That line threw a plain TypeError
  // ("query.group_by is not a function") before the request ever reached
  // the database, which isn't an AppError, so it fell through to the
  // generic 500 handler — exactly the INTERNAL_ERROR the client was
  // seeing. The `.select('... COUNT(*) as count')` above it was equally
  // invalid (PostgREST doesn't accept raw SQL aggregate expressions
  // inline like that). Fixed by fetching the matching rows plainly and
  // aggregating the counts here in JS instead.
  const { data: rows, error } = await query;

  if (error) throw new AppError(error.message, 500);

  const counts = new Map();
  for (const row of rows) {
    const key = `${row.user_id}::${row.action}`;
    const existing = counts.get(key);
    if (existing) {
      existing.count += 1;
    } else {
      counts.set(key, { user_id: row.user_id, action: row.action, count: 1 });
    }
  }
  let report = [...counts.values()].sort((a, b) => b.count - a.count);

  // FIX (report showing raw UUIDs instead of names): this report used to
  // return bare user_id values with nothing to display alongside them, so
  // the client had no choice but to render the UUID itself in the chart
  // and legend — completely unreadable. Resolving the distinct user_ids
  // against `profiles` (same table/columns the other audit endpoints
  // already join against) and attaching each person's name here, once,
  // rather than making the client guess or leaving it to show raw ids.
  const distinctUserIds = [...new Set(report.map((r) => r.user_id).filter(Boolean))];
  if (distinctUserIds.length) {
    const { data: profiles } = await supabase
      .from('profiles')
      .select('id, full_name, email')
      .in('id', distinctUserIds);
    const nameById = new Map((profiles || []).map((p) => [p.id, p.full_name || p.email]));
    report = report.map((r) => ({ ...r, user_name: nameById.get(r.user_id) || null }));
  }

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

  let query = supabase.from('audit_logs').select('table_name, action');

  if (table_name) query = query.eq('table_name', table_name);

  if (from_date) {
    query = query.gte('created_at', new Date(from_date).toISOString());
  }
  if (to_date) {
    query = query.lte('created_at', new Date(to_date).toISOString());
  }

  // FIX: same issue as getUserActivityReport above — `.group_by(...)`
  // isn't a real supabase-js method, and the inline `COUNT(*) as count`
  // select expression isn't valid PostgREST syntax either. Aggregating
  // client-side instead of relying on SQL-level grouping the query
  // builder doesn't actually support.
  const { data: rows, error } = await query;

  if (error) throw new AppError(error.message, 500);

  const counts = new Map();
  for (const row of rows) {
    const key = `${row.table_name}::${row.action}`;
    const existing = counts.get(key);
    if (existing) {
      existing.count += 1;
    } else {
      counts.set(key, { table_name: row.table_name, action: row.action, count: 1 });
    }
  }
  const report = [...counts.values()].sort((a, b) => b.count - a.count);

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

/**
 * GET /api/audit/reports/system-overview
 * Whole-system snapshot: how many patients, active admissions, ICU/HDU
 * occupancy, today's appointments, pending lab work, active prescriptions,
 * open incidents, and the dialysis roster — one call, not one report per
 * clinical module. This is a live snapshot (not date-filtered like the
 * other reports): it answers "how does the hospital look right now",
 * so from_date/to_date aren't accepted here.
 * Roles: super_admin, system_admin, medical_director, governance_officer, data_manager
 */
exports.getSystemOverview = asyncHandler(async (req, res) => {
  const today = dayBounds(new Date());
  const yesterday = dayBounds(daysAgo(1));
  const weekAgo = daysAgo(6); // 7-day window inclusive of today
  const monthStartIso = monthStart();

  // ── top-line KPIs ──────────────────────────────────────────────────
  const [
    totalUsers, activeUsers,
    totalPatients, newPatientsThisMonth,
    appointmentsToday, appointmentsThisWeek,
    activeAdmissions, admittedToday, dischargedToday,
    icuOccupied, dialysisPatients,
    openIncidents, incidentsResolvedMonth,
    pendingLabOrders, labResultsPending,
    activePrescriptions, prescriptionsPendingApproval,
    revenueToday, revenueYesterday, revenueMonth,
    outstandingRows,
    invoicesDue,
    stockItemsRows,
    dispensedToday,
    theatreToday,
    imagingPending, imagingCompletedToday,
    vitalsToday,
    clinicalNotesWeek,
    nursingAssessmentsToday,
    dialysisSessionsToday,
    activeFeeds,
    encountersToday, encountersYesterday, encountersWeek,
    emergencyActive,
    auditEventsToday,
  ] = await Promise.all([
    countRows('profiles', {}),
    countRows('profiles', { eq: { is_active: true } }),
    countRows('patients', {}),
    countRows('patients', { gte: { created_at: monthStartIso } }),
    countRows('appointments', { gte: { scheduled_at: today.start }, lte: { scheduled_at: today.end } }),
    countRows('appointments', { gte: { scheduled_at: dayBounds(weekAgo).start }, lte: { scheduled_at: today.end } }),
    countRows('admissions', { eq: { status: 'admitted' } }),
    countRows('admissions', { gte: { admission_date: today.start }, lte: { admission_date: today.end } }),
    countRows('admissions', { gte: { actual_discharge_date: today.start }, lte: { actual_discharge_date: today.end } }),
    countRows('icu_admissions', { isNull: ['discharged_at'] }),
    countRows('dialysis_patients', {}),
    countRows('incidents', { in: { status: ['reported', 'under_review'] } }),
    countRows('incidents', { eq: { status: 'closed' }, gte: { reported_at: monthStartIso } }),
    countRows('lab_orders', { eq: { status: 'ordered' } }),
    countRows('lab_results', { eq: { result_status: 'preliminary' } }).catch(() => 0),
    countRows('prescriptions', { eq: { status: 'active' } }),
    countRows('prescriptions', { eq: { requires_approval: true }, isNull: ['approved_by'] }),
    sumColumn('payments', 'amount', { gte: { paid_at: today.start }, lte: { paid_at: today.end } }),
    sumColumn('payments', 'amount', { gte: { paid_at: yesterday.start }, lte: { paid_at: yesterday.end } }),
    sumColumn('payments', 'amount', { gte: { paid_at: monthStartIso } }),
    (async () => {
      try {
        const { data, error } = await supabase
          .from('invoices')
          .select('balance_due')
          .in('status', ['issued', 'partially_paid', 'overdue']);
        if (error) throw error;
        return data || [];
      } catch (e) {
        console.warn(`[system-overview] outstanding balance query failed: ${e?.message || e}`);
        return [];
      }
    })(),
    countRows('invoices', { in: { status: ['issued', 'partially_paid', 'overdue'] } }),
    (async () => {
      try {
        const { data, error } = await supabase.from('stock_items').select('quantity_in_stock, reorder_level');
        if (error) throw error;
        return data || [];
      } catch (e) {
        console.warn(`[system-overview] stock alerts query failed: ${e?.message || e}`);
        return [];
      }
    })(),
    countRows('dispense_records', { gte: { created_at: today.start }, lte: { created_at: today.end } }).catch(() => 0),
    countRows('theatre_bookings', { gte: { scheduled_date: today.start }, lte: { scheduled_date: today.end } }).catch(() => 0),
    countRows('imaging_requests', { eq: { status: 'requested' } }),
    countRows('imaging_requests', { eq: { status: 'completed' }, gte: { requested_at: today.start }, lte: { requested_at: today.end } }),
    countRows('vitals', { gte: { recorded_at: today.start }, lte: { recorded_at: today.end } }),
    countRows('clinical_notes', { gte: { created_at: dayBounds(weekAgo).start } }),
    countRows('nursing_assessments', { gte: { created_at: today.start }, lte: { created_at: today.end } }),
    countRows('dialysis_sessions', { gte: { session_date: today.start }, lte: { session_date: today.end } }).catch(() => 0),
    countRows('facilities', {}).catch(() => 0),
    countRows('encounters', { eq: { visit_date: isoDate(new Date()) } }),
    countRows('encounters', { eq: { visit_date: isoDate(daysAgo(1)) } }),
    countRows('encounters', { gte: { visit_date: isoDate(weekAgo) } }),
    countRows('emergency_registrations', { isNull: ['discharged_at'] }).catch(() => 0),
    countRows('audit_logs', { gte: { created_at: today.start }, lte: { created_at: today.end } }),
  ]);

  const outstandingBalance = outstandingRows.reduce(
    (sum, row) => sum + (Number(row.balance_due) || 0), 0
  );
  const stockAlerts = stockItemsRows.filter(
    (s) => s.reorder_level != null && Number(s.quantity_in_stock) <= Number(s.reorder_level)
  ).length;

  // ── distributions (for pie/bar charts) ────────────────────────────
  const [usersByRole, appointmentsByStatus, revenueByPayerType, encountersByDept] = await Promise.all([
    groupCount('profiles', 'role'),
    groupCount('appointments', 'status', { gte: { scheduled_at: dayBounds(weekAgo).start } }),
    (async () => {
      try {
        const { data, error } = await supabase
          .from('invoices')
          .select('payer_type, total_amount')
          .gte('created_at', monthStartIso);
        if (error) throw error;
        const totals = {};
        (data || []).forEach((row) => {
          const key = row.payer_type || 'unknown';
          totals[key] = (totals[key] || 0) + (Number(row.total_amount) || 0);
        });
        return Object.entries(totals)
          .map(([label, value]) => ({ label, value }))
          .sort((a, b) => b.value - a.value);
      } catch (e) {
        console.warn(`[system-overview] revenue-by-payer query failed: ${e?.message || e}`);
        return [];
      }
    })(),
    (async () => {
      try {
        const { data, error } = await supabase
          .from('encounters')
          .select('department_id, departments!encounters_department_id_fkey(name)')
          .gte('visit_date', isoDate(weekAgo));
        if (error) throw error;
        const totals = {};
        (data || []).forEach((row) => {
          const key = row.departments?.name || 'Unassigned';
          totals[key] = (totals[key] || 0) + 1;
        });
        return Object.entries(totals)
          .map(([label, value]) => ({ label, value }))
          .sort((a, b) => b.value - a.value)
          .slice(0, 8);
      } catch (e) {
        return [];
      }
    })(),
  ]);

  // ── 7-day trends (for line/bar charts) ────────────────────────────
  const days = [...Array(7)].map((_, i) => daysAgo(6 - i));
  const [revenueTrend, patientVisitsTrend, admissionsVsDischargesTrend] = await Promise.all([
    Promise.all(days.map(async (d) => {
      const b = dayBounds(d);
      return { date: isoDate(d), value: await sumColumn('payments', 'amount', { gte: { paid_at: b.start }, lte: { paid_at: b.end } }) };
    })),
    Promise.all(days.map(async (d) => ({
      date: isoDate(d),
      value: await countRows('encounters', { eq: { visit_date: isoDate(d) } }),
    }))),
    Promise.all(days.map(async (d) => {
      const b = dayBounds(d);
      const [admissions, discharges] = await Promise.all([
        countRows('admissions', { gte: { admission_date: b.start }, lte: { admission_date: b.end } }),
        countRows('admissions', { gte: { actual_discharge_date: b.start }, lte: { actual_discharge_date: b.end } }),
      ]);
      return { date: isoDate(d), admissions, discharges };
    })),
  ]);

  res.status(200).json({
    success: true,
    message: 'System overview',
    data: {
      generated_at: new Date().toISOString(),
      kpis: {
        total_users: totalUsers,
        active_users: activeUsers,
        total_patients: totalPatients,
        new_patients_this_month: newPatientsThisMonth,
        appointments_today: appointmentsToday,
        active_admissions: activeAdmissions,
        icu_occupied: icuOccupied,
        dialysis_patients: dialysisPatients,
        open_incidents: openIncidents,
        revenue_today: revenueToday,
        revenue_month: revenueMonth,
        outstanding_balance: outstandingBalance,
        revenue_trend_pct: revenueYesterday > 0
          ? Math.round(((revenueToday - revenueYesterday) / revenueYesterday) * 100)
          : (revenueToday > 0 ? 100 : 0),
      },
      modules: {
        patients: { total: totalPatients, new_this_month: newPatientsThisMonth },
        appointments: { today: appointmentsToday, this_week: appointmentsThisWeek },
        admissions: { active: activeAdmissions, admitted_today: admittedToday, discharged_today: dischargedToday },
        emergency: { active_cases: emergencyActive },
        encounters: { today: encountersToday, yesterday: encountersYesterday, this_week: encountersWeek },
        vitals: { recorded_today: vitalsToday },
        clinical_notes: { this_week: clinicalNotesWeek },
        laboratory: { pending_orders: pendingLabOrders },
        lab_results: { pending_review: labResultsPending },
        prescriptions: { active: activePrescriptions, pending_approval: prescriptionsPendingApproval },
        nursing: { assessments_today: nursingAssessmentsToday },
        imaging: { pending: imagingPending, completed_today: imagingCompletedToday },
        pharmacy: { stock_alerts: stockAlerts, dispensed_today: dispensedToday },
        billing: { revenue_today: revenueToday, revenue_month: revenueMonth, outstanding: outstandingBalance, invoices_due: invoicesDue },
        icu: { occupied: icuOccupied },
        dialysis: { patients: dialysisPatients, sessions_today: dialysisSessionsToday },
        theatre: { scheduled_today: theatreToday },
        incidents: { open: openIncidents, resolved_this_month: incidentsResolvedMonth },
        admin: { total_users: totalUsers, active_users: activeUsers },
        audit: { events_today: auditEventsToday },
        interop: { active_feeds: activeFeeds },
      },
      distributions: {
        users_by_role: usersByRole,
        appointments_by_status: appointmentsByStatus,
        revenue_by_payer_type: revenueByPayerType,
        encounters_by_department: encountersByDept,
      },
      trends: {
        revenue: revenueTrend,
        patient_visits: patientVisitsTrend,
        admissions_vs_discharges: admissionsVsDischargesTrend,
      },
    },
  });
});
