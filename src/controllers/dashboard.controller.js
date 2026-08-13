const { supabase } = require('../config/supabase');
const { asyncHandler, wrapSupabaseError } = require('../utils/errors');
const { USER_ROLES } = require('../utils/constants');

const SERVER_START = Date.now();

// ── date helpers ──────────────────────────────────────────────────────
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

// ── query helpers ─────────────────────────────────────────────────────
/**
 * Count rows in `table` matching filters. `filters` is applied to a
 * head-only count query (no row data transferred).
 *   eq: { column: value }
 *   in: { column: [values] }
 *   gte/lte: { column: value }  (inclusive range, e.g. timestamps)
 *   isNull / notNull: [columns]
 */
const countRows = async (table, filters = {}) => {
  let query = supabase.from(table).select('id', { count: 'exact', head: true });
  if (filters.eq) {
    Object.entries(filters.eq).forEach(([col, val]) => { query = query.eq(col, val); });
  }
  if (filters.in) {
    Object.entries(filters.in).forEach(([col, val]) => { query = query.in(col, val); });
  }
  if (filters.gte) {
    Object.entries(filters.gte).forEach(([col, val]) => { query = query.gte(col, val); });
  }
  if (filters.lte) {
    Object.entries(filters.lte).forEach(([col, val]) => { query = query.lte(col, val); });
  }
  if (filters.isNull) {
    filters.isNull.forEach((col) => { query = query.is(col, null); });
  }
  if (filters.notNull) {
    filters.notNull.forEach((col) => { query = query.not(col, 'is', null); });
  }
  const { count, error, status, statusText } = await query;
  if (error) throw wrapSupabaseError(error, `countRows('${table}')`, { status, statusText });
  return count || 0;
};

const sumColumn = async (table, column, filters = {}) => {
  let query = supabase.from(table).select(column);
  if (filters.eq) {
    Object.entries(filters.eq).forEach(([col, val]) => { query = query.eq(col, val); });
  }
  if (filters.in) {
    Object.entries(filters.in).forEach(([col, val]) => { query = query.in(col, val); });
  }
  if (filters.gte) {
    Object.entries(filters.gte).forEach(([col, val]) => { query = query.gte(col, val); });
  }
  if (filters.lte) {
    Object.entries(filters.lte).forEach(([col, val]) => { query = query.lte(col, val); });
  }
  const { data, error, status, statusText } = await query;
  if (error) throw wrapSupabaseError(error, `sumColumn('${table}', '${column}')`, { status, statusText });
  return (data || []).reduce((sum, row) => sum + (Number(row[column]) || 0), 0);
};

/** "+12%" / "-4%" / "0%" trend string from a previous-vs-current pair. */
const trendPct = (current, previous) => {
  if (!previous) return current > 0 ? '+100%' : '0%';
  const pct = Math.round(((current - previous) / previous) * 100);
  return `${pct >= 0 ? '+' : ''}${pct}%`;
};

const money = (n) => `K ${Number(n || 0).toLocaleString('en-US', { maximumFractionDigits: 0 })}`;

const formatUptime = (ms) => {
  const totalSeconds = Math.floor(ms / 1000);
  const days = Math.floor(totalSeconds / 86400);
  const hours = Math.floor((totalSeconds % 86400) / 3600);
  const minutes = Math.floor((totalSeconds % 3600) / 60);
  if (days > 0) return `${days}d ${hours}h`;
  if (hours > 0) return `${hours}h ${minutes}m`;
  return `${minutes}m`;
};

// ── role grouping (mirrors role_constants.dart) ─────────────────────────
const ADMIN_GOVERNANCE_ROLES = [
  USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN, USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.GOVERNANCE_OFFICER, USER_ROLES.DATA_MANAGER,
];
const CLINICAL_ROLES = [
  USER_ROLES.CLINICIAN, USER_ROLES.NURSE, USER_ROLES.ICU_NURSE,
  USER_ROLES.CLINICAL_OFFICER, USER_ROLES.SPECIALIST, USER_ROLES.SURGEON,
  USER_ROLES.ANESTHETIST, USER_ROLES.SURGICAL_COORDINATOR, USER_ROLES.MEDICAL_DIRECTOR,
];

const roleGroup = (role) => {
  if (ADMIN_GOVERNANCE_ROLES.includes(role)) return 'admin';
  if (CLINICAL_ROLES.includes(role)) return 'clinical';
  if (role === USER_ROLES.PHARMACIST) return 'pharmacist';
  if (role === USER_ROLES.BILLING_OFFICER) return 'billing';
  return 'default';
};

// ── per-group summary cards ─────────────────────────────────────────────
const summaryCardsFor = async (group) => {
  const today = dayBounds(new Date());
  const weekAgo = dayBounds(daysAgo(7));

  if (group === 'admin') {
    const [activeUsers, activeUsersLastWeek, pendingApprovals, criticalAlerts] = await Promise.all([
      countRows('profiles', { eq: { is_active: true } }),
      countRows('profiles', { eq: { is_active: true }, lte: { created_at: weekAgo.end } }),
      countRows('prescriptions', { eq: { requires_approval: true, status: 'active' }, isNull: ['approved_by'] }),
      countRows('alerts', { eq: { severity: 'critical' }, isNull: ['resolved_at'] }),
    ]);
    return [
      { key: 'metricActiveUsers', value: `${activeUsers}`, trend: trendPct(activeUsers, activeUsersLastWeek) },
      { key: 'metricPendingApprovals', value: `${pendingApprovals}`, trend: null },
      { key: 'metricCriticalAlerts', value: `${criticalAlerts}`, trend: null },
      { key: 'metricSystemUptime', value: formatUptime(Date.now() - SERVER_START), trend: null },
    ];
  }

  if (group === 'clinical') {
    const [patientsToday, patientsYesterday, pendingVitals, apptToday, criticalFollowUp] = await Promise.all([
      countRows('encounters', { eq: { visit_date: isoDate(new Date()) } }),
      countRows('encounters', { eq: { visit_date: isoDate(daysAgo(1)) } }),
      countRows('queue_entries', { eq: { status: 'waiting' }, isNull: ['triage_category'] }),
      countRows('appointments', { gte: { scheduled_at: today.start }, lte: { scheduled_at: today.end } }),
      countRows('alerts', { in: { severity: ['critical', 'high'] }, isNull: ['resolved_at'] }),
    ]);
    return [
      { key: 'metricPatientsToday', value: `${patientsToday}`, trend: trendPct(patientsToday, patientsYesterday) },
      { key: 'metricPendingVitals', value: `${pendingVitals}`, trend: null },
      { key: 'cardAppointments', value: `${apptToday}`, trend: null },
      { key: 'metricCriticalFollowUp', value: `${criticalFollowUp}`, trend: null },
    ];
  }

  if (group === 'pharmacist') {
    const [medicationQueue, stockItems, verifiedToday, pendingReview] = await Promise.all([
      countRows('prescriptions', { eq: { status: 'active' } }),
      supabase.from('stock_items').select('quantity_in_stock, reorder_level'),
      countRows('prescriptions', { eq: { status: 'dispensed' }, gte: { prescribed_at: today.start }, lte: { prescribed_at: today.end } }),
      countRows('prescriptions', { eq: { requires_approval: true }, isNull: ['approved_by'] }),
    ]);
    const stockAlerts = (stockItems.data || []).filter(
      (s) => s.reorder_level != null && Number(s.quantity_in_stock) <= Number(s.reorder_level)
    ).length;
    return [
      { key: 'metricMedicationQueue', value: `${medicationQueue}`, trend: null },
      { key: 'metricStockAlerts', value: `${stockAlerts}`, trend: null },
      { key: 'metricVerifiedOrders', value: `${verifiedToday}`, trend: null },
      { key: 'metricPendingReview', value: `${pendingReview}`, trend: null },
    ];
  }

  if (group === 'billing') {
    const [invoicesDue, claimsPending, collectionsToday, outstandingInvoices] = await Promise.all([
      countRows('invoices', { in: { status: ['issued', 'partially_paid', 'overdue'] } }),
      countRows('invoices', { eq: { payer_type: 'insurance' }, in: { status: ['issued', 'partially_paid', 'overdue'] } }),
      sumColumn('payments', 'amount', { gte: { paid_at: today.start }, lte: { paid_at: today.end } }),
      supabase.from('invoices').select('balance_due').in('status', ['issued', 'partially_paid', 'overdue']),
    ]);
    const outstanding = (outstandingInvoices.data || []).reduce((sum, row) => sum + (Number(row.balance_due) || 0), 0);
    return [
      { key: 'metricInvoicesDue', value: `${invoicesDue}`, trend: null },
      { key: 'metricClaimsPending', value: `${claimsPending}`, trend: null },
      { key: 'metricCollectionsToday', value: money(collectionsToday), trend: null },
      { key: 'metricOutstanding', value: money(outstanding), trend: null },
    ];
  }

  // default: receptionist, ward_clerk, lab_scientist, radiologist, etc.
  const [workloadToday, openTasks, apptsToday, apptsHandled] = await Promise.all([
    countRows('queue_entries', { gte: { created_at: today.start }, lte: { created_at: today.end } }),
    countRows('queue_entries', { eq: { status: 'waiting' } }),
    countRows('appointments', { gte: { scheduled_at: today.start }, lte: { scheduled_at: today.end } }),
    countRows('appointments', { in: { status: ['completed', 'checked_in'] }, gte: { scheduled_at: today.start }, lte: { scheduled_at: today.end } }),
  ]);
  const onTimeRate = apptsToday > 0 ? Math.round((apptsHandled / apptsToday) * 100) : 0;
  return [
    { key: 'todayWorkload', value: `${workloadToday}`, trend: null },
    { key: 'metricOpenTasks', value: `${openTasks}`, trend: null },
    { key: 'metricOnTimeRate', value: `${onTimeRate}%`, trend: null },
    { key: 'metricQueueDepth', value: `${openTasks}`, trend: null },
  ];
};

// ── per-group insight cards ─────────────────────────────────────────────
const insightCardsFor = async (group, userId) => {
  if (group === 'admin') {
    const [approvalPipeline, complianceAlerts, liveIntegrations] = await Promise.all([
      countRows('prescriptions', { eq: { requires_approval: true }, isNull: ['approved_by'] }),
      countRows('incidents', { in: { status: ['reported', 'under_review'] } }),
      countRows('facilities', {}).catch(() => 0),
    ]);
    return [
      { key: 'metricApprovalPipeline', templateKey: 'requestsPendingReviewTemplate', n: approvalPipeline },
      { key: 'metricComplianceAlerts', templateKey: 'criticalIssuesCountTemplate', n: complianceAlerts },
      { key: 'metricLiveIntegrations', templateKey: 'activeFeedsCountTemplate', n: liveIntegrations },
    ];
  }
  if (group === 'clinical') {
    const [highRisk, roundsDue, openOrders] = await Promise.all([
      countRows('alerts', { eq: { severity: 'critical' }, isNull: ['resolved_at'] }),
      countRows('admissions', { eq: { status: 'admitted' } }),
      countRows('lab_orders', { eq: { status: 'ordered' } }),
    ]);
    return [
      { key: 'metricHighRiskPatients', templateKey: 'underWatchCountTemplate', n: highRisk },
      { key: 'metricRoundsDue', templateKey: 'wardsLeftCountTemplate', n: roundsDue },
      { key: 'metricOpenOrders', templateKey: 'awaitingSignatureCountTemplate', n: openOrders },
    ];
  }
  if (group === 'pharmacist') {
    const [{ data: stockItems }, activePresc, pendingChecks] = await Promise.all([
      supabase.from('stock_items').select('quantity_in_stock, reorder_level'),
      countRows('prescriptions', { eq: { status: 'active' } }),
      countRows('prescriptions', { eq: { status: 'active' }, isNull: ['approved_by'] }),
    ]);
    const stockLow = (stockItems || []).filter(
      (s) => s.reorder_level != null && Number(s.quantity_in_stock) <= Number(s.reorder_level)
    ).length;
    const dispensedTotal = await countRows('prescriptions', { eq: { status: 'dispensed' } });
    const dispensingRate = (dispensedTotal + activePresc) > 0
      ? Math.round((dispensedTotal / (dispensedTotal + activePresc)) * 100) : 0;
    return [
      { key: 'metricStockLow', templateKey: 'itemsBelowThresholdTemplate', n: stockLow },
      { key: 'metricDispensingRate', templateKey: 'onTimePercentTemplate', n: dispensingRate },
      { key: 'metricPendingChecks', templateKey: 'prescriptionsCountTemplate', n: pendingChecks },
    ];
  }
  if (group === 'billing') {
    const today = dayBounds(new Date());
    const yesterday = dayBounds(daysAgo(1));
    const [overdueClaims, cashToday, cashYesterday] = await Promise.all([
      countRows('invoices', { eq: { status: 'overdue' } }),
      sumColumn('payments', 'amount', { gte: { paid_at: today.start }, lte: { paid_at: today.end } }),
      sumColumn('payments', 'amount', { gte: { paid_at: yesterday.start }, lte: { paid_at: yesterday.end } }),
    ]);
    const growth = cashYesterday > 0
      ? Math.round(((cashToday - cashYesterday) / cashYesterday) * 100)
      : (cashToday > 0 ? 100 : 0);
    return [
      { key: 'metricOverdueClaims', templateKey: 'casesCountTemplate', n: overdueClaims },
      { key: 'metricCashToday', value: money(cashToday) },
      { key: 'balanceTrendLabel', templateKey: 'growthPercentTemplate', n: growth },
    ];
  }
  const [openTasks, unread] = await Promise.all([
    countRows('queue_entries', { eq: { status: 'waiting' } }),
    countRows('notifications', { eq: { is_read: false, recipient_id: userId } }).catch(() => 0),
  ]);
  return [
    { key: 'metricOpenTasks', templateKey: 'itemsPendingCountTemplate', n: openTasks },
    { key: 'notificationsLabel', templateKey: 'unreadCountTemplate', n: unread },
    { key: 'systemStatusLabel', value: 'ok' },
  ];
};

// ── charts (last 7 days, all groups) ─────────────────────────────────────
const chartsFor = async (group) => {
  const days = [...Array(7)].map((_, i) => daysAgo(6 - i));

  const dailyTrend = await Promise.all(days.map(async (d) => {
    const b = dayBounds(d);
    if (group === 'pharmacist') {
      return countRows('prescriptions', { gte: { prescribed_at: b.start }, lte: { prescribed_at: b.end } });
    }
    if (group === 'billing') {
      return sumColumn('payments', 'amount', { gte: { paid_at: b.start }, lte: { paid_at: b.end } });
    }
    return countRows('encounters', { eq: { visit_date: isoDate(d) } });
  }));

  const admissionsVsDischarges = await Promise.all(days.map(async (d) => {
    const b = dayBounds(d);
    const [admissions, discharges] = await Promise.all([
      countRows('admissions', { gte: { admission_date: b.start }, lte: { admission_date: b.end } }),
      countRows('admissions', { gte: { actual_discharge_date: b.start }, lte: { actual_discharge_date: b.end } }),
    ]);
    return { admissions, discharges };
  }));

  const today = dayBounds(new Date());
  const [careCount, adminCount, opsCount] = await Promise.all([
    countRows('encounters', { eq: { visit_date: isoDate(new Date()) } }),
    countRows('admissions', { gte: { admission_date: today.start }, lte: { admission_date: today.end } }),
    countRows('queue_entries', { gte: { created_at: today.start }, lte: { created_at: today.end } }),
  ]);
  const mixTotal = careCount + adminCount + opsCount;
  const workloadMix = mixTotal > 0
    ? {
        care: Math.round((careCount / mixTotal) * 100),
        admin: Math.round((adminCount / mixTotal) * 100),
        ops: Math.round((opsCount / mixTotal) * 100),
      }
    : { care: 0, admin: 0, ops: 0 };

  return { dailyTrend, admissionsVsDischarges, workloadMix };
};

// ── recent activity (from audit_logs) ────────────────────────────────────
const recentActivity = async () => {
  const { data, error } = await supabase
    .from('audit_logs')
    .select('action, table_name, created_at')
    .order('created_at', { ascending: false })
    .limit(5);
  if (error) throw wrapSupabaseError(error, "audit_logs recent activity query");
  return (data || []).map((row) => ({
    action: row.action,
    tableName: row.table_name,
    time: row.created_at,
  }));
};

/**
 * GET /api/dashboard/summary
 * Role-scoped home-screen data: summary cards, insight cards, 7-day
 * charts, recent activity, and live system status. Every value is
 * computed from the current database state at request time.
 */
exports.getSummary = asyncHandler(async (req, res) => {
  const group = roleGroup(req.user.role);

  const [summaryCards, insightCards, charts, activity] = await Promise.all([
    summaryCardsFor(group),
    insightCardsFor(group, req.user.userId),
    chartsFor(group),
    recentActivity(),
  ]);

  let dbHealthy = true;
  try {
    await supabase.from('profiles').select('id', { count: 'exact', head: true }).limit(1);
  } catch (e) {
    dbHealthy = false;
  }

  res.status(200).json({
    success: true,
    data: {
      summaryCards,
      insightCards,
      charts,
      recentActivity: activity,
      systemStatus: {
        uptime: formatUptime(Date.now() - SERVER_START),
        healthy: dbHealthy,
      },
    },
  });
});
