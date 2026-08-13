import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/report_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/reports_provider.dart';
import 'package:mustteach_emr/presentation/widgets/access_denied_view.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';

/// Full system-overview report screen. Backed entirely by
/// GET /api/audit/reports/system-overview: top-line KPIs, distribution
/// and trend charts, and one stat card per sidebar module — patients,
/// appointments, admissions, emergency, encounters, vitals, clinical
/// notes, laboratory, lab results, prescriptions, nursing, imaging,
/// pharmacy, billing, ICU, dialysis, theatre, incidents, admin/users,
/// audit, interop — grouped the same way the sidebar groups them
/// (Operations / Clinical / Support / Admin).
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  static final _intFormat = NumberFormat('#,##0');
  static final _dateTimeFormat = DateFormat('dd MMM yyyy, HH:mm');
  static final _dayLabelFormat = DateFormat('E');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(reportsProvider.notifier).loadSystemOverview();
    });
  }

  String _int(num n) => _intFormat.format(n);
  String _money(num n) => 'K ${_intFormat.format(n)}';

  String _titleCase(String raw) {
    if (raw.isEmpty) return raw;
    return raw
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  String _dayLabel(String isoDate) {
    final d = DateTime.tryParse(isoDate);
    return d == null ? isoDate : _dayLabelFormat.format(d);
  }

  @override
  Widget build(BuildContext context) {
    // FIX (reports screen access gating): every other module screen
    // (billing/pharmacy/audit/etc.) does an in-screen RolePermissions
    // check that renders AccessDeniedView inside AuthenticatedShell as a
    // defense-in-depth backstop — sidebar visibility (nav_config.dart's
    // canAccessReportsModule) only hides the nav item, it doesn't block
    // someone who navigates to the route directly. Reports had neither
    // this check nor the shell itself; adding both for parity.
    final authState = ref.watch(authProvider);
    final role = authState.user?.role;

    if (!RolePermissions.canAccessReportsModule(role)) {
      return AuthenticatedShell(
        activeNav: 'reports',
        child: AccessDeniedView(
          title: AppStrings.t(ref, 'navReports'),
        ),
      );
    }

    final state = ref.watch(reportsProvider);
    final report = state.report;
    final isMobile = MediaQuery.of(context).size.width < 760;

    // FIX (reports screen missing header/sidebar nav): this returned a bare
    // Scaffold instead of the shared AuthenticatedShell every other screen
    // (audit, pharmacy, billing, etc.) uses, so Reports rendered with no
    // header bar and no sidebar — it was an island. AuthenticatedShell
    // already provides its own Scaffold/background/header/sidebar and just
    // needs a body widget as `child`, same shape as the Scaffold call it
    // replaces.
    return AuthenticatedShell(
      activeNav: 'reports',
      child: RefreshIndicator(
        onRefresh: () => ref.read(reportsProvider.notifier).loadSystemOverview(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(isMobile ? 12 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, report),
              const SizedBox(height: 16),
              if (state.isLoading && report == null) _buildLoadingSkeleton(),
              if (state.error != null && report == null) _buildErrorState(state.error!),
              if (report != null) ...[
                _buildKpiGrid(context, report.kpis, isMobile),
                const SizedBox(height: 20),
                _buildTrendChartsSection(context, report.trends, isMobile),
                const SizedBox(height: 20),
                _buildDistributionChartsSection(context, report.distributions, isMobile),
                const SizedBox(height: 24),
                _buildModuleGroup(
                  context,
                  title: AppStrings.t(ref, 'navOperationsTitle'),
                  icon: Icons.layers_rounded,
                  color: AppTheme.primary,
                  isMobile: isMobile,
                  cards: [
                    _ModuleCardData(
                      icon: Icons.people_alt_rounded,
                      title: AppStrings.t(ref, 'navPatients'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatTotal'), _int(report.modules.patients.total)),
                        _StatLine(AppStrings.t(ref, 'reportsStatNewThisMonth'), _int(report.modules.patients.newThisMonth)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.calendar_month_rounded,
                      title: AppStrings.t(ref, 'navAppointments'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatToday'), _int(report.modules.appointments.today)),
                        _StatLine(AppStrings.t(ref, 'reportsStatThisWeek'), _int(report.modules.appointments.thisWeek)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.local_hospital_rounded,
                      title: AppStrings.t(ref, 'navAdmissions'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatActive'), _int(report.modules.admissions.active)),
                        _StatLine(AppStrings.t(ref, 'reportsStatAdmittedToday'), _int(report.modules.admissions.admittedToday)),
                        _StatLine(AppStrings.t(ref, 'reportsStatDischargedToday'), _int(report.modules.admissions.dischargedToday)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.emergency_rounded,
                      title: AppStrings.t(ref, 'navEmergency'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatActiveCases'), _int(report.modules.emergency.activeCases)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildModuleGroup(
                  context,
                  title: AppStrings.t(ref, 'navClinicalTitle'),
                  icon: Icons.healing_rounded,
                  color: AppTheme.accent,
                  isMobile: isMobile,
                  cards: [
                    _ModuleCardData(
                      icon: Icons.assignment_rounded,
                      title: AppStrings.t(ref, 'navEncounters'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatToday'), _int(report.modules.encounters.today)),
                        _StatLine(AppStrings.t(ref, 'reportsStatYesterday'), _int(report.modules.encounters.yesterday)),
                        _StatLine(AppStrings.t(ref, 'reportsStatThisWeek'), _int(report.modules.encounters.thisWeek)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.monitor_heart_rounded,
                      title: AppStrings.t(ref, 'navVitals'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatRecordedToday'), _int(report.modules.vitals.recordedToday)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.note_alt_rounded,
                      title: AppStrings.t(ref, 'navClinicalNotes'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatThisWeek'), _int(report.modules.clinicalNotes.thisWeek)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.science_rounded,
                      title: AppStrings.t(ref, 'navLaboratory'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatPendingOrders'), _int(report.modules.laboratory.pendingOrders)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.biotech_rounded,
                      title: AppStrings.t(ref, 'navLabResults'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatPendingReview'), _int(report.modules.labResults.pendingReview)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.medication_rounded,
                      title: AppStrings.t(ref, 'navPrescriptions'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatActive'), _int(report.modules.prescriptions.active)),
                        _StatLine(AppStrings.t(ref, 'reportsStatPendingApproval'), _int(report.modules.prescriptions.pendingApproval)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.health_and_safety_rounded,
                      title: AppStrings.t(ref, 'navNursing'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatAssessmentsToday'), _int(report.modules.nursing.assessmentsToday)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.radio_rounded,
                      title: AppStrings.t(ref, 'navImaging'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatPending'), _int(report.modules.imaging.pending)),
                        _StatLine(AppStrings.t(ref, 'reportsStatCompletedToday'), _int(report.modules.imaging.completedToday)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildModuleGroup(
                  context,
                  title: AppStrings.t(ref, 'navSupportTitle'),
                  icon: Icons.account_balance_wallet_rounded,
                  color: AppTheme.warning,
                  isMobile: isMobile,
                  cards: [
                    _ModuleCardData(
                      icon: Icons.local_pharmacy_rounded,
                      title: AppStrings.t(ref, 'navPharmacy'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatStockAlerts'), _int(report.modules.pharmacy.stockAlerts)),
                        _StatLine(AppStrings.t(ref, 'reportsStatDispensedToday'), _int(report.modules.pharmacy.dispensedToday)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.receipt_long_rounded,
                      title: AppStrings.t(ref, 'navBilling'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatRevenueToday'), _money(report.modules.billing.revenueToday)),
                        _StatLine(AppStrings.t(ref, 'reportsStatRevenueMonth'), _money(report.modules.billing.revenueMonth)),
                        _StatLine(AppStrings.t(ref, 'reportsStatOutstanding'), _money(report.modules.billing.outstanding)),
                        _StatLine(AppStrings.t(ref, 'reportsStatInvoicesDue'), _int(report.modules.billing.invoicesDue)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.monitor_rounded,
                      title: AppStrings.t(ref, 'navIcu'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatOccupied'), _int(report.modules.icu.occupied)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.water_drop_rounded,
                      title: AppStrings.t(ref, 'navDialysis'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatTotal'), _int(report.modules.dialysis.patients)),
                        _StatLine(AppStrings.t(ref, 'reportsStatSessionsToday'), _int(report.modules.dialysis.sessionsToday)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.local_hospital_rounded,
                      title: AppStrings.t(ref, 'navTheatre'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatScheduledToday'), _int(report.modules.theatre.scheduledToday)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildModuleGroup(
                  context,
                  title: AppStrings.t(ref, 'navAdminTitle'),
                  icon: Icons.shield_rounded,
                  color: AppTheme.error,
                  isMobile: isMobile,
                  cards: [
                    _ModuleCardData(
                      icon: Icons.warning_amber_rounded,
                      title: AppStrings.t(ref, 'navIncidents'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatOpen'), _int(report.modules.incidents.open)),
                        _StatLine(AppStrings.t(ref, 'reportsStatResolvedMonth'), _int(report.modules.incidents.resolvedThisMonth)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.admin_panel_settings_rounded,
                      title: AppStrings.t(ref, 'navAdmin'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatTotalUsers'), _int(report.modules.admin.totalUsers)),
                        _StatLine(AppStrings.t(ref, 'reportsStatActiveUsers'), _int(report.modules.admin.activeUsers)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.fact_check_rounded,
                      title: AppStrings.t(ref, 'navAudit'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatEventsToday'), _int(report.modules.audit.eventsToday)),
                      ],
                    ),
                    _ModuleCardData(
                      icon: Icons.sync_alt_rounded,
                      title: AppStrings.t(ref, 'navInterop'),
                      stats: [
                        _StatLine(AppStrings.t(ref, 'reportsStatActiveFeeds'), _int(report.modules.interop.activeFeeds)),
                      ],
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── header ────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, SystemOverviewReport? report) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.t(ref, 'navReports'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(AppStrings.t(ref, 'reportsScreenSubtitle'), style: Theme.of(context).textTheme.bodySmall),
              if (report != null) ...[
                const SizedBox(height: 4),
                Text(
                  '${AppStrings.t(ref, 'reportsGeneratedAt')}: ${_dateTimeFormat.format(report.generatedAt.toLocal())}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.inkFaint),
                ),
              ],
            ],
          ),
        ),
        IconButton(
          onPressed: () => ref.read(reportsProvider.notifier).loadSystemOverview(),
          icon: const Icon(Icons.refresh_rounded),
          tooltip: AppStrings.t(ref, 'reportsRefresh'),
        ),
      ],
    );
  }

  Widget _buildErrorState(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.errorMuted,
        border: Border.all(color: AppTheme.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.t(ref, 'reportsErrorLoading'),
            style: const TextStyle(color: AppTheme.error, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(error, style: const TextStyle(color: AppTheme.error)),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => ref.read(reportsProvider.notifier).loadSystemOverview(),
            child: Text(AppStrings.t(ref, 'reportsRetry')),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: List.generate(
        8,
        (_) => Container(
          width: 220,
          height: 90,
          decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: AppTheme.border)),
        ),
      ),
    );
  }

  // ── KPI grid ─────────────────────────────────────────────────────────
  Widget _buildKpiGrid(BuildContext context, ReportKpis kpis, bool isMobile) {
    final cards = <_KpiCardData>[
      _KpiCardData(Icons.people_alt_rounded, AppTheme.primary, AppStrings.t(ref, 'reportsKpiTotalUsers'), _int(kpis.totalUsers)),
      _KpiCardData(Icons.badge_rounded, AppTheme.primary, AppStrings.t(ref, 'reportsKpiTotalPatients'), _int(kpis.totalPatients)),
      _KpiCardData(Icons.calendar_month_rounded, AppTheme.accent, AppStrings.t(ref, 'reportsKpiAppointmentsToday'), _int(kpis.appointmentsToday)),
      _KpiCardData(Icons.local_hospital_rounded, AppTheme.accent, AppStrings.t(ref, 'reportsKpiActiveAdmissions'), _int(kpis.activeAdmissions)),
      _KpiCardData(Icons.monitor_rounded, AppTheme.warning, AppStrings.t(ref, 'reportsKpiIcuOccupied'), _int(kpis.icuOccupied)),
      _KpiCardData(Icons.water_drop_rounded, AppTheme.warning, AppStrings.t(ref, 'reportsKpiDialysisPatients'), _int(kpis.dialysisPatients)),
      _KpiCardData(Icons.warning_amber_rounded, AppTheme.error, AppStrings.t(ref, 'reportsKpiOpenIncidents'), _int(kpis.openIncidents)),
      _KpiCardData(
        Icons.payments_rounded,
        AppTheme.primary,
        AppStrings.t(ref, 'reportsKpiRevenueToday'),
        _money(kpis.revenueToday),
        trend: '${kpis.revenueTrendPct >= 0 ? '+' : ''}${kpis.revenueTrendPct}%',
      ),
      _KpiCardData(Icons.trending_up_rounded, AppTheme.primary, AppStrings.t(ref, 'reportsKpiRevenueMonth'), _money(kpis.revenueMonth)),
      _KpiCardData(Icons.account_balance_wallet_rounded, AppTheme.error, AppStrings.t(ref, 'reportsKpiOutstanding'), _money(kpis.outstandingBalance)),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: isMobile ? 200 : 260,
        mainAxisExtent: 92,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) => _KpiCard(data: cards[index]),
    );
  }

  // ── trend charts (7 days) ───────────────────────────────────────────
  Widget _buildTrendChartsSection(BuildContext context, ReportTrends trends, bool isMobile) {
    final children = [
      _buildRevenueTrendCard(context, trends.revenue),
      _buildPatientVisitsCard(context, trends.patientVisits),
      _buildAdmissionsDischargesCard(context, trends.admissionsVsDischarges),
    ];
    if (isMobile) {
      return Column(children: [for (final c in children) ...[c, const SizedBox(height: 12)]]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < children.length; i++) ...[
          Expanded(child: children[i]),
          if (i != children.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }

  Widget _buildRevenueTrendCard(BuildContext context, List<ReportTrendPoint> points) {
    final spots = [for (int i = 0; i < points.length; i++) FlSpot(i.toDouble(), points[i].value)];
    final maxY = (points.isEmpty ? 10.0 : points.map((p) => p.value).reduce((a, b) => a > b ? a : b) * 1.3)
        .clamp(10.0, double.infinity);
    return _PanelCard(
      title: AppStrings.t(ref, 'reportsChartRevenueTrend'),
      subtitle: AppStrings.t(ref, 'reportsLast7Days'),
      child: SizedBox(
        height: 180,
        child: points.isEmpty
            ? Center(child: Text(AppStrings.t(ref, 'reportsNoData')))
            : LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (spots.length - 1).clamp(0, 6).toDouble(),
                  minY: 0,
                  maxY: maxY,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= points.length) return const SizedBox.shrink();
                          return Text(_dayLabel(points[i].date), style: Theme.of(context).textTheme.labelSmall);
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppTheme.primary,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: true, color: AppTheme.primaryMuted),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildPatientVisitsCard(BuildContext context, List<ReportTrendPoint> points) {
    final maxY = (points.isEmpty ? 10.0 : points.map((p) => p.value).reduce((a, b) => a > b ? a : b) * 1.3)
        .clamp(10.0, double.infinity);
    return _PanelCard(
      title: AppStrings.t(ref, 'reportsChartPatientVisits'),
      subtitle: AppStrings.t(ref, 'reportsLast7Days'),
      child: SizedBox(
        height: 180,
        child: points.isEmpty
            ? Center(child: Text(AppStrings.t(ref, 'reportsNoData')))
            : BarChart(
                BarChartData(
                  maxY: maxY,
                  barTouchData: BarTouchData(enabled: false),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= points.length) return const SizedBox.shrink();
                          return Text(_dayLabel(points[i].date), style: Theme.of(context).textTheme.labelSmall);
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (int i = 0; i < points.length; i++)
                      BarChartGroupData(x: i, barRods: [
                        BarChartRodData(toY: points[i].value, color: AppTheme.accent, width: 14, borderRadius: BorderRadius.circular(0)),
                      ]),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildAdmissionsDischargesCard(BuildContext context, List<ReportAdmissionsDischargesPoint> points) {
    final maxVal = points.isEmpty
        ? 10.0
        : points.expand((p) => [p.admissions, p.discharges]).fold<double>(0, (m, v) => v > m ? v.toDouble() : m);
    return _PanelCard(
      title: AppStrings.t(ref, 'reportsChartAdmissionsDischarges'),
      subtitle: AppStrings.t(ref, 'reportsLast7Days'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 160,
            child: points.isEmpty
                ? Center(child: Text(AppStrings.t(ref, 'reportsNoData')))
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: (maxVal * 1.3).clamp(10.0, double.infinity),
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: FlTitlesData(show: false),
                      gridData: FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: [
                        for (int i = 0; i < points.length; i++)
                          BarChartGroupData(x: i, barsSpace: 6, barRods: [
                            BarChartRodData(toY: points[i].admissions.toDouble(), color: AppTheme.primary, width: 8, borderRadius: BorderRadius.circular(0)),
                            BarChartRodData(toY: points[i].discharges.toDouble(), color: AppTheme.accent, width: 8, borderRadius: BorderRadius.circular(0)),
                          ]),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _legendDot(AppTheme.primary, AppStrings.t(ref, 'metricAdmissions')),
              const SizedBox(width: 16),
              _legendDot(AppTheme.accent, AppStrings.t(ref, 'metricDischarges')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }

  // ── distribution charts (pies + department bar) ───────────────────
  Widget _buildDistributionChartsSection(BuildContext context, ReportDistributions dist, bool isMobile) {
    final children = [
      _buildPieChartCard(
        title: AppStrings.t(ref, 'reportsChartUsersByRole'),
        items: _toChartItems(dist.usersByRole, humanizeLabel: true),
      ),
      _buildPieChartCard(
        title: AppStrings.t(ref, 'reportsChartAppointmentsByStatus'),
        items: _toChartItems(dist.appointmentsByStatus, humanizeLabel: true),
      ),
      _buildPieChartCard(
        title: AppStrings.t(ref, 'reportsChartRevenueByPayer'),
        items: _toChartItems(dist.revenueByPayerType, humanizeLabel: true),
        valueFormatter: _money,
      ),
      _buildDepartmentBarCard(context, dist.encountersByDepartment),
    ];

    if (isMobile) {
      return Column(children: [for (final c in children) ...[c, const SizedBox(height: 12)]]);
    }
    // FIX (chart grid alignment / empty space): this was sizing each card
    // off MediaQuery.of(context).size.width — the whole device screen —
    // instead of the width actually available to this section. That was a
    // reasonable stand-in back when the screen had no sidebar, but now
    // that AuthenticatedShell reserves real width for the sidebar, a card
    // sized at "half the screen" no longer fits two-per-row in the
    // narrower content area, so each one wrapped to its own line and left
    // a large empty gap next to it. LayoutBuilder gives the true available
    // width so a proper 2-up grid fits it.
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [for (final c in children) SizedBox(width: cardWidth, child: c)],
        );
      },
    );
  }

  List<_ChartItem> _toChartItems(List<ReportDistributionItem> items, {bool humanizeLabel = false}) {
    final top = items.take(6).toList();
    return [
      for (int i = 0; i < top.length; i++)
        _ChartItem(
          humanizeLabel ? _titleCase(top[i].label) : top[i].label,
          top[i].value,
          _chartColors[i % _chartColors.length],
        ),
    ];
  }

  Widget _buildPieChartCard({
    required String title,
    required List<_ChartItem> items,
    String Function(num)? valueFormatter,
  }) {
    if (items.isEmpty) {
      return _PanelCard(title: title, child: Center(child: Text(AppStrings.t(ref, 'reportsNoData'))));
    }
    final total = items.fold<double>(0, (sum, item) => sum + item.value);
    return _PanelCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 36,
                sections: items.map((item) {
                  final percent = total > 0 ? (item.value / total * 100).toStringAsFixed(0) : '0';
                  return PieChartSectionData(
                    color: item.color,
                    value: item.value,
                    title: '$percent%',
                    radius: 44,
                    titleStyle: const TextStyle(color: AppTheme.white, fontSize: 11, fontWeight: FontWeight.w700),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildChartLegend(items, valueFormatter: valueFormatter),
        ],
      ),
    );
  }

  Widget _buildDepartmentBarCard(BuildContext context, List<ReportDistributionItem> deptItems) {
    final items = _toChartItems(deptItems);
    if (items.isEmpty) {
      return _PanelCard(
        title: AppStrings.t(ref, 'reportsChartEncountersByDept'),
        child: Center(child: Text(AppStrings.t(ref, 'reportsNoData'))),
      );
    }
    final maxY = items.map((i) => i.value).reduce((a, b) => a > b ? a : b) * 1.2;
    return _PanelCard(
      title: AppStrings.t(ref, 'reportsChartEncountersByDept'),
      subtitle: AppStrings.t(ref, 'reportsLast7Days'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                maxY: maxY.clamp(1, double.infinity),
                barTouchData: BarTouchData(enabled: false),
                gridData: FlGridData(show: true, drawVerticalLine: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= items.length) return const SizedBox.shrink();
                        return SizedBox(
                          width: 60,
                          child: Text(
                            items[i].label,
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (int i = 0; i < items.length; i++)
                    BarChartGroupData(x: i, barRods: [
                      BarChartRodData(toY: items[i].value, color: items[i].color, width: 18, borderRadius: BorderRadius.circular(0)),
                    ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartLegend(List<_ChartItem> items, {String Function(num)? valueFormatter}) {
    final total = items.fold<double>(0, (sum, item) => sum + item.value);
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: items.map((item) {
        final percent = total > 0 ? (item.value / total * 100).toStringAsFixed(0) : '0';
        final valueLabel = valueFormatter != null ? valueFormatter(item.value) : '$percent%';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: item.color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text('${item.label} ($valueLabel)', style: Theme.of(context).textTheme.bodySmall),
          ],
        );
      }).toList(),
    );
  }

  // ── module groups ────────────────────────────────────────────────────
  Widget _buildModuleGroup(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required bool isMobile,
    required List<_ModuleCardData> cards,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: isMobile ? 220 : 280,
            // FIX: was a flat 128 sized for the common 2-stat-line card.
            // Cards with 3 stat lines (e.g. Admissions, Encounters) need
            // more vertical room than that, and since every tile in a
            // GridView shares one fixed mainAxisExtent, those cards
            // overflowed by a few pixels. Size the tile to whichever
            // card in this group has the most stat lines instead.
            mainAxisExtent: 88 + 20.0 * cards.map((c) => c.stats.length).reduce((a, b) => a > b ? a : b),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) => _ModuleCard(data: cards[index], accent: color),
        ),
      ],
    );
  }
}

const List<Color> _chartColors = [
  AppTheme.primary,
  AppTheme.accent,
  AppTheme.warning,
  AppTheme.error,
  AppTheme.accentDark,
  AppTheme.primaryDark,
];

class _ChartItem {
  final String label;
  final double value;
  final Color color;
  const _ChartItem(this.label, this.value, this.color);
}

class _KpiCardData {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String? trend;
  const _KpiCardData(this.icon, this.color, this.label, this.value, {this.trend});
}

class _KpiCard extends StatelessWidget {
  final _KpiCardData data;
  const _KpiCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(data.icon, color: data.color, size: 18),
              if (data.trend != null) ...[
                const Spacer(),
                Text(
                  data.trend!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: data.color, fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            data.value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18, height: 1.0, fontWeight: FontWeight.w800),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(data.label, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _StatLine {
  final String label;
  final String value;
  const _StatLine(this.label, this.value);
}

class _ModuleCardData {
  final IconData icon;
  final String title;
  final List<_StatLine> stats;
  const _ModuleCardData({required this.icon, required this.title, required this.stats});
}

class _ModuleCard extends StatelessWidget {
  final _ModuleCardData data;
  final Color accent;
  const _ModuleCard({required this.data, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(data.icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  data.title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final s in data.stats)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            s.label,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          s.value,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  const _PanelCard({required this.title, this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
