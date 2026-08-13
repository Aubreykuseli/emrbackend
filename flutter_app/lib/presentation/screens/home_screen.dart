import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/navigation/nav_config.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/data/models/appointment_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/appointment_provider.dart';
import 'package:mustteach_emr/presentation/providers/patient_provider.dart';
import 'package:mustteach_emr/presentation/providers/dashboard_provider.dart';
import 'package:mustteach_emr/data/models/dashboard_model.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/sync_status_chip.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _activeNav = 'overview';
  final ScrollController _scrollController = ScrollController();
  final Map<String, bool> _expandedGroups = {
    'ops': true,
    'clinical': true,
    'admin': true,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Apply any initial navigation requested via route arguments
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['initialNav'] is String) {
        setState(() {
          _activeNav = args['initialNav'] as String;
        });
      }
      _loadHomeStats();
    });
  }

  /// Pulls a lightweight snapshot of real patient/appointment data for the
  /// role-gated stat cards on the overview tab. Patients: limit 1 is enough
  /// since we only need PatientSearchResult.total. Appointments: now asks
  /// the backend directly for today's date range (dateFrom/dateTo on
  /// searchAppointments) instead of paging a wide window and filtering
  /// client-side, so the count is exact regardless of how many appointments
  /// exist outside today.
  void _loadHomeStats() {
    final user = ref.read(authProvider).user;
    // Role-scoped summary/insight cards, charts, recent activity, and
    // system status — computed live on the backend for every role.
    ref.read(dashboardProvider.notifier).loadSummary();
    if (!_showPatientApptCards(user)) return;
    ref.read(patientProvider.notifier).searchPatients(page: 1, limit: 1);
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    ref.read(appointmentProvider.notifier).searchAppointments(
          page: 1,
          limit: 100,
          orderBy: 'appointment_date',
          orderDir: 'asc',
          dateFrom: todayStr,
          dateTo: todayStr,
        );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // DEPRECATED: _normalizedRole is kept to avoid breaking any remaining
  // callers during migration. Role values from the server are already lowercase.
  // Remove once all callers have been updated to use user?.role directly.
  String _normalizedRole(UserModel? user) =>
      (user?.role ?? '').trim().toLowerCase();

  // FIX: removed local substring-matching _matchesRole helper.
  // All role checks now delegate to RolePermissions / UserRoles from
  // role_constants.dart for exact-match semantics that mirror backend authorize().

  bool _canAccess(String key, UserModel? user) {
    final items = _navGroupsForRole(
      user,
    ).expand((group) => group.items).toList();
    return items.any((item) => item.key == key);
  }

  String _greeting(UserModel? user) {
    final hour = DateTime.now().hour;
    final base = hour < 12
        ? AppStrings.t(ref, 'goodMorning')
        : hour < 17
        ? AppStrings.t(ref, 'goodAfternoon')
        : AppStrings.t(ref, 'goodEvening');
    final name = user?.firstName.isNotEmpty == true ? user!.firstName : 'there';
    return '$base, $name';
  }

  // FIX (RBAC audit): this used to be a ~340-line hand-rolled copy of the
  // role->nav-item filter (duplicated a second time, differently, in
  // auth_widgets.dart's AuthenticatedShell). Both are gone now in favor
  // of the single shared navGroupsForRole() in core/navigation/nav_config.dart.
  List<ModuleGroup> _navGroupsForRole(UserModel? user) {
    return navGroupsForRole(user, (key) => AppStrings.t(ref, key));
  }

  /// Icon/color per metric key — presentation only. The value, trend, and
  /// which keys appear at all now come from GET /api/dashboard/summary,
  /// computed live from the database for the caller's role.
  static const Map<String, IconData> _metricIcons = {
    'metricActiveUsers': Icons.people_alt_rounded,
    'metricPendingApprovals': Icons.fact_check_rounded,
    'metricCriticalAlerts': Icons.warning_amber_rounded,
    'metricSystemUptime': Icons.cloud_done_rounded,
    'metricPatientsToday': Icons.emergency_rounded,
    'metricPendingVitals': Icons.monitor_heart_rounded,
    'cardAppointments': Icons.calendar_month_rounded,
    'metricCriticalFollowUp': Icons.notifications_active_rounded,
    'metricMedicationQueue': Icons.medication_rounded,
    'metricStockAlerts': Icons.inventory_2_rounded,
    'metricVerifiedOrders': Icons.check_circle_rounded,
    'metricPendingReview': Icons.hourglass_top_rounded,
    'metricInvoicesDue': Icons.receipt_long_rounded,
    'metricClaimsPending': Icons.request_quote_rounded,
    'metricCollectionsToday': Icons.account_balance_wallet_rounded,
    'metricOutstanding': Icons.paid_rounded,
    'todayWorkload': Icons.assignment_rounded,
    'metricOpenTasks': Icons.task_alt_rounded,
    'metricOnTimeRate': Icons.timeline_rounded,
    'metricQueueDepth': Icons.list_alt_rounded,
  };

  static const Map<String, Color> _metricColors = {
    'metricActiveUsers': AppTheme.accent,
    'metricPendingApprovals': AppTheme.warning,
    'metricCriticalAlerts': AppTheme.error,
    'metricSystemUptime': AppTheme.primary,
    'metricPatientsToday': AppTheme.primary,
    'metricPendingVitals': AppTheme.accent,
    'cardAppointments': AppTheme.warning,
    'metricCriticalFollowUp': AppTheme.error,
    'metricMedicationQueue': AppTheme.primary,
    'metricStockAlerts': AppTheme.warning,
    'metricVerifiedOrders': AppTheme.success,
    'metricPendingReview': AppTheme.accent,
    'metricInvoicesDue': AppTheme.warning,
    'metricClaimsPending': AppTheme.accent,
    'metricCollectionsToday': AppTheme.primary,
    'metricOutstanding': AppTheme.success,
    'todayWorkload': AppTheme.primary,
    'metricOpenTasks': AppTheme.accent,
    'metricOnTimeRate': AppTheme.success,
    'metricQueueDepth': AppTheme.warning,
  };

  List<_MetricCardData> _summaryCards(List<DashboardMetric> cards) {
    return cards
        .map((m) => _MetricCardData(
              AppStrings.t(ref, m.key),
              m.value ?? '—',
              m.trend ?? '',
              _metricIcons[m.key] ?? Icons.insights_rounded,
              _metricColors[m.key] ?? AppTheme.primary,
            ))
        .toList();
  }

  List<_QuickAction> _quickActions(UserModel? user) {
    final role = user?.role;
    if (RolePermissions.isAdminRole(role) || RolePermissions.isGovernanceRole(role)) {
      return [
        _QuickAction(AppStrings.t(ref, 'metricAuditLog'), Icons.fact_check_rounded, 'audit'),
        _QuickAction(AppStrings.t(ref, 'metricUserRoster'), Icons.group_rounded, 'patients'),
        _QuickAction(AppStrings.t(ref, 'cardInteroperability'), Icons.sync_alt_rounded, 'interop'),
        _QuickAction(AppStrings.t(ref, 'cardReports'), Icons.bar_chart_rounded, 'reports'),
      ];
    }
    if (RolePermissions.isClinicalRole(role)) {
      return [
        _QuickAction(AppStrings.t(ref, 'metricPatientRounds'), Icons.emergency_rounded, 'patients'),
        _QuickAction(
          AppStrings.t(ref, 'cardAppointments'),
          Icons.calendar_month_rounded,
          'appointments',
        ),
        _QuickAction(AppStrings.t(ref, 'cardVitals'), Icons.monitor_heart_rounded, 'vitals'),
        _QuickAction(
          AppStrings.t(ref, 'cardClinicalNotes'),
          Icons.note_alt_rounded,
          'clinical-notes',
        ),
      ];
    }
    if (role == UserRoles.pharmacist) {
      return [
        _QuickAction(AppStrings.t(ref, 'metricMedicationQueue'), Icons.medication_rounded, 'pharmacy'),
        _QuickAction(AppStrings.t(ref, 'metricStockReview'), Icons.inventory_2_rounded, 'pharmacy'),
        _QuickAction(
          AppStrings.t(ref, 'cardPrescriptions'),
          Icons.assignment_rounded,
          'prescriptions',
        ),
        _QuickAction(AppStrings.t(ref, 'cardReports'), Icons.bar_chart_rounded, 'reports'),
      ];
    }
    if (role == UserRoles.billingOfficer) {
      return [
        _QuickAction(AppStrings.t(ref, 'cardBilling'), Icons.receipt_long_rounded, 'billing'),
        _QuickAction(AppStrings.t(ref, 'cardClaims'), Icons.request_quote_rounded, 'billing'),
        _QuickAction(AppStrings.t(ref, 'cardQueue'), Icons.groups_rounded, 'queue'),
        _QuickAction(AppStrings.t(ref, 'cardReports'), Icons.bar_chart_rounded, 'reports'),
      ];
    }
    return [
      _QuickAction(AppStrings.t(ref, 'cardQueue'), Icons.groups_rounded, 'queue'),
      _QuickAction(AppStrings.t(ref, 'cardPatients'), Icons.people_alt_rounded, 'patients'),
      _QuickAction(AppStrings.t(ref, 'cardReports'), Icons.bar_chart_rounded, 'reports'),
      _QuickAction(AppStrings.t(ref, 'supportShort'), Icons.support_agent_rounded, 'overview'),
    ];
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(AppStrings.t(ref, 'signOut')),
        content: Text(AppStrings.t(ref, 'confirmLeaveDashboard')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppStrings.t(ref, 'cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/', (route) => false);
              }
            },
            child: Text(AppStrings.t(ref, 'signOut')),
          ),
        ],
      ),
    );
  }

  void _onNavTap(String key) {
    if (!_canAccess(key, ref.read(authProvider).user)) {
      AppAlert.warning(context, AppStrings.t(ref, 'notAuthorizedModule'));
      return;
    }
    if (key == 'notifications') {
      Navigator.of(context).pushNamed(AppRoutes.notifications);
      return;
    }
    if (key == 'messages') {
      Navigator.of(context).pushNamed(AppRoutes.messages);
      return;
    }
    if (key == 'patients') {
      Navigator.of(context).pushNamed(AppRoutes.patients);
      return;
    }
    if (key == 'appointments') {
      Navigator.of(context).pushNamed(AppRoutes.appointments);
      return;
    }
    if (key == 'admissions') {
      Navigator.of(context).pushNamed(AppRoutes.admissions);
      return;
    }
    if (key == 'queue') {
      // Queue is now the second tab in AppointmentsScreen
      Navigator.of(context).pushNamed(AppRoutes.appointments);
      return;
    }
    if (key == 'admin') {
      Navigator.of(context).pushNamed(AppRoutes.users);
      return;
    }
    if (key == 'audit') {
      Navigator.of(context).pushNamed(AppRoutes.audit);
      return;
    }
    if (key == 'clinical-notes') {
      Navigator.of(context).pushNamed(AppRoutes.clinicalNotes);
      return;
    }
    if (key == 'billing') {
      // FIX (billing screen build-out): was falling through to the
      // in-home placeholder panel below, same class of bug as
      // 'clinical-notes' before it. Now routes to the real BillingScreen.
      Navigator.of(context).pushNamed(AppRoutes.billing);
      return;
    }
    if (key == 'pharmacy') {
      // FIX (nav wiring audit): dashboard cards never handled this key,
      // even though PharmacyScreen + AppRoutes.pharmacy exist — fell
      // through to the placeholder in-home panel below. Now routes to
      // the real screen, matching the sidebar's fix.
      Navigator.of(context).pushNamed(AppRoutes.pharmacy);
      return;
    }
    if (key == 'theatre') {
      // FIX (nav wiring audit): same class of bug as 'pharmacy' above.
      Navigator.of(context).pushNamed(AppRoutes.theatre);
      return;
    }
    if (key == 'interop') {
      // FIX (nav wiring audit): same class of bug as 'pharmacy' above.
      Navigator.of(context).pushNamed(AppRoutes.interop);
      return;
    }
    if (key == 'reports') {
      // FIX (nav wiring audit): same class of bug as 'pharmacy' above.
      Navigator.of(context).pushNamed(AppRoutes.reports);
      return;
    }
    if (key == 'icu') {
      // FIX (nav wiring audit): same class of bug as 'pharmacy' above —
      // the sidebar already routed this correctly, the dashboard cards
      // didn't.
      Navigator.of(context).pushNamed(AppRoutes.icu);
      return;
    }
    if (key == 'dialysis') {
      // FIX (nav wiring audit): same class of bug as 'icu' above.
      Navigator.of(context).pushNamed(AppRoutes.dialysis);
      return;
    }
    setState(() => _activeNav = key);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final navGroups = _navGroupsForRole(user);
    final isMobile = MediaQuery.of(context).size.width < 900;

    return AuthenticatedShell(
      activeNav: _activeNav,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          isMobile ? 12 : 16,
          10,
          isMobile ? 12 : 16,
          16,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isMobile ? double.infinity : 1160,
            ),
            child: _buildDashboardContent(
              context,
              authState.isLoading,
              user,
              navGroups,
              isMobile,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserModel? user, bool isMobile) {
    return Padding(
      padding: EdgeInsets.only(
        top: isMobile ? 12 : 12,
        left: isMobile ? 12 : 0,
        right: 12,
        bottom: 6,
      ),
      child: Container(
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(0),
          border: Border.all(color: AppTheme.border, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              children: [
                if (isMobile)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Builder(
                      builder: (context) => IconButton(
                        tooltip: AppStrings.t(ref, 'menuTooltip'),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                        icon: const Icon(Icons.menu_rounded, color: AppTheme.ink),
                      ),
                    ),
                  ),
                Image.asset('assets/images/must.png', height: 60),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SyncStatusChip(),
                const SizedBox(width: 10),
                _AccountMenu(
                  user: user,
                  onLogout: () => _handleLogout(context),
                ),
                const SizedBox(width: 10),
                Image.asset('assets/images/global.png', height: 50),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(
    BuildContext context,
    List<ModuleGroup> groups,
    UserModel? user,
  ) {
    return Container(
      width: 224,
      margin: const EdgeInsets.fromLTRB(12, 12, 6, 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(0),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            child: Row(
              children: [
                Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryMuted,
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: const Icon(
                    Icons.dashboard_rounded,
                    color: AppTheme.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.t(ref, 'workspaceLabel'),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.t(ref, 'navigationLabel'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 2),
              itemCount: groups.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, thickness: 1),
              itemBuilder: (context, groupIndex) {
                final group = groups[groupIndex];
                final expanded = _expandedGroups[group.id] ?? true;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InkWell(
                      onTap: () =>
                          setState(() => _expandedGroups[group.id] = !expanded),
                      borderRadius: BorderRadius.circular(0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
                          horizontal: 14,
                        ),
                        child: Row(
                          children: [
                            Icon(group.icon, color: AppTheme.primary, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    group.title,
                                    style: Theme.of(context).textTheme.bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    group.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              expanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: AppTheme.inkFaint,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (expanded)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 12,
                          right: 12,
                          bottom: 6,
                        ),
                        child: Column(
                          children: group.items.map((item) {
                            final active = item.key == _activeNav;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Material(
                                color: active
                                    ? AppTheme.accentMuted
                                    : AppTheme.surface,
                                borderRadius: BorderRadius.circular(0),
                                child: InkWell(
                                  onTap: () => _onNavTap(item.key),
                                  borderRadius: BorderRadius.circular(0),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          height: 28,
                                          width: 28,
                                          decoration: BoxDecoration(
                                            color: active
                                                ? AppTheme.accentMuted
                                                : AppTheme.canvas,
                                            borderRadius: BorderRadius.circular(
                                              9,
                                            ),
                                          ),
                                          child: Icon(
                                            item.icon,
                                            size: 15,
                                            color: active
                                                ? AppTheme.accent
                                                : AppTheme.inkMuted,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            item.label,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12.5,
                                                  color: active
                                                      ? AppTheme.accent
                                                      : AppTheme.ink,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1, thickness: 1),
          Padding(
            padding: const EdgeInsets.all(10),
            child: ElevatedButton.icon(
              onPressed: () => _handleLogout(context),
              icon: const Icon(Icons.logout_rounded, size: 16),
              label: Text(AppStrings.t(ref, 'signOut')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorMuted,
                foregroundColor: AppTheme.error,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(0),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    bool isLoading,
    UserModel? user,
    List<ModuleGroup> groups,
    bool isMobile,
  ) {
    final contentWidth = isMobile ? null : 1160.0;
    return SingleChildScrollView(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(
        isMobile ? 12 : 16,
        10,
        isMobile ? 12 : 16,
        16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: contentWidth ?? double.infinity,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(context, user, isMobile),
              const SizedBox(height: 12),
              _buildModuleHeader(context, groups, isMobile),
              const SizedBox(height: 12),
              if (isLoading)
                _buildSkeletonLoaders(isMobile)
              else ...[
                _buildStatsGrid(context, user, isMobile),
                const SizedBox(height: 14),
                _buildPatientApptCards(context, user, isMobile),
                if (_showPatientApptCards(user)) const SizedBox(height: 14),
                _buildChartsSection(context, isMobile),
                const SizedBox(height: 14),
                _buildRoleInsightsSection(context, isMobile),
                const SizedBox(height: 14),
                _buildBottomSection(context, user, isMobile, groups),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Roles that work directly with patient flow & scheduling. Pharmacy and
  /// billing-only staff don't get these cards (unless also admin/director).
  bool _showPatientApptCards(UserModel? user) {
    final role = user?.role;
    // FIX: using exact role checks via shared helpers
    return RolePermissions.isAdminRole(role) ||
        RolePermissions.isGovernanceRole(role) ||
        RolePermissions.isClinicalRole(role) ||
        role == UserRoles.receptionist ||
        role == UserRoles.wardClerk;
  }

  Widget _buildPatientApptCards(BuildContext context, UserModel? user, bool isMobile) {
    if (!_showPatientApptCards(user)) return const SizedBox.shrink();

    final patientState = ref.watch(patientProvider);
    final apptState = ref.watch(appointmentProvider);

    final totalPatients = patientState.searchResult?.total;
    // searchAppointments was called with dateFrom/dateTo set to today, so
    // the backend has already scoped this list to today's appointments.
    final todays = apptState.searchResult?.appointments ?? const <AppointmentModel>[];
    final checkedInToday = todays.where((a) => a.isCheckedIn).length;
    final completedToday = todays.where((a) => a.isCompleted).length;
    final loading = patientState.isLoading || apptState.isLoading;

    final cards = [
      _MetricCardData(
        AppStrings.t(ref, 'metricTotalPatients'),
        totalPatients != null ? '$totalPatients' : '—',
        AppStrings.t(ref, 'totalShort'),
        Icons.people_alt_rounded,
        AppTheme.primary,
      ),
      _MetricCardData(
        AppStrings.t(ref, 'metricTodaysAppointments'),
        '${apptState.searchResult?.total ?? todays.length}',
        AppStrings.t(ref, 'todayLabel'),
        Icons.calendar_month_rounded,
        AppTheme.accent,
      ),
      _MetricCardData(
        AppStrings.t(ref, 'metricCheckedInToday'),
        '$checkedInToday',
        AppStrings.t(ref, 'todayLabel'),
        Icons.how_to_reg_rounded,
        AppTheme.warning,
      ),
      _MetricCardData(
        AppStrings.t(ref, 'metricCompletedToday'),
        '$completedToday',
        AppStrings.t(ref, 'todayLabel'),
        Icons.check_circle_rounded,
        AppTheme.success,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.t(ref, 'cardAppointmentsDesc'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (loading) ...[
              const SizedBox(width: 8),
              const SizedBox(
                height: 12,
                width: 12,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 6 : 12),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => _onNavTap('appointments'),
              child: Text(isMobile ? AppStrings.t(ref, 'viewAllLabel') : AppStrings.t(ref, 'viewAppointments')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = _metricGridColumns(constraints.maxWidth, cards.length);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: isMobile ? 92 : 76,
              ),
              itemCount: cards.length,
              itemBuilder: (context, index) => _MetricCard(data: cards[index]),
            );
          },
        ),
      ],
    );
  }

  static final DateFormat _todayFmt = DateFormat('EEEE, d MMMM yyyy');
  static final DateFormat _memberSinceFmt = DateFormat('MMMM yyyy');

  Widget _buildWelcomeCard(BuildContext context, UserModel? user, bool isMobile) {
    final name = user?.firstName.isNotEmpty == true ? user!.firstName : 'there';
    final greeting = '${AppStrings.t(ref, 'welcomeBack')}, $name';
    final roleLabel = user?.role != null ? UserRoles.label(user!.role) : '—';
    final todayStr = _todayFmt.format(DateTime.now());
    final memberSince = user != null
        ? AppStrings.t(ref, 'memberSinceTemplate')
            .replaceFirst('{date}', _memberSinceFmt.format(user.createdAt))
        : null;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 14 : 18,
        vertical: isMobile ? 14 : 16,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(0),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: isMobile ? 22 : 26,
            backgroundColor: AppTheme.accentMuted,
            backgroundImage: (user?.imageUrl?.isNotEmpty == true)
                ? NetworkImage(user!.imageUrl!)
                : null,
            child: (user?.imageUrl?.isNotEmpty != true)
                ? Text(
                    user?.initials ?? '??',
                    style: TextStyle(
                      color: AppTheme.accent,
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (user?.role != null)
                      _WelcomeChip(icon: Icons.badge_outlined, label: roleLabel),
                    _WelcomeChip(icon: Icons.calendar_today_rounded, label: todayStr),
                    if (memberSince != null)
                      _WelcomeChip(icon: Icons.event_available_rounded, label: memberSince),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleHeader(
    BuildContext context,
    List<ModuleGroup> groups,
    bool isMobile,
  ) {
    final active = groups
        .expand((group) => group.items)
        .firstWhere(
          (item) => item.key == _activeNav,
          orElse: () => ModuleItem(
            'overview',
            AppStrings.t(ref, 'navOverview'),
            AppStrings.t(ref, 'navOverviewDesc'),
            Icons.grid_view_rounded,
          ),
        );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 14 : 16,
        vertical: isMobile ? 14 : 14,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(0),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: AppTheme.primaryMuted,
              borderRadius: BorderRadius.circular(0),
            ),
            child: Icon(active.icon, size: 22, color: AppTheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active.label,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  active.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          if (!isMobile)
            const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, UserModel? user, bool isMobile) {
    final dashboardState = ref.watch(dashboardProvider);
    final cards = _summaryCards(dashboardState.summary?.summaryCards ?? const []);
    if (dashboardState.isLoading && cards.isEmpty) {
      return _buildSkeletonLoaders(isMobile);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _metricGridColumns(constraints.maxWidth, cards.length);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: isMobile ? 92 : 76,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final card = cards[index];
            return _MetricCard(data: card);
          },
        );
      },
    );
  }

  /// Column count for the metric-card grids. Using a fixed count (clamped
  /// to the number of cards) instead of [SliverGridDelegateWithMaxCrossAxisExtent]
  /// avoids leaving empty trailing columns — e.g. 4 cards at ~220dp each on
  /// a 1160dp-wide desktop content area computes to 6 columns with the
  /// max-extent delegate, so the row of 4 cards stopped short of the full
  /// width instead of stretching to fill it.
  int _metricGridColumns(double width, int itemCount) {
    if (itemCount <= 0) return 1;
    final raw = (width / 220).floor();
    return raw.clamp(1, itemCount);
  }

  Widget _buildChartsSection(BuildContext context, bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useWide = constraints.maxWidth > 1000;
        final chartChildren = [
          Expanded(child: _buildLineChartCard(context)),
          const SizedBox(width: 12),
          Expanded(child: _buildPieChartCard(context)),
          const SizedBox(width: 12),
          Expanded(child: _buildBarChartCard(context)),
        ];
        return Column(
          children: [
            if (useWide)
              IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: chartChildren))
            else ...[
              _buildLineChartCard(context),
              const SizedBox(height: 12),
              _buildPieChartCard(context),
              const SizedBox(height: 12),
              _buildBarChartCard(context),
            ],
          ],
        );
      },
    );
  }

  Widget _buildLineChartCard(BuildContext context) {
    final trend = ref.watch(dashboardProvider).summary?.charts.dailyTrend ?? const <double>[];
    final spots = trend.isEmpty
        ? const [FlSpot(0, 0)]
        : [for (int i = 0; i < trend.length; i++) FlSpot(i.toDouble(), trend[i])];
    final maxY = (trend.isEmpty ? 10.0 : trend.reduce((a, b) => a > b ? a : b) * 1.3)
        .clamp(10.0, double.infinity);
    return _PanelCard(
      title: AppStrings.t(ref, 'dailyTrendTitle'),
      subtitle: AppStrings.t(ref, 'careActivityLast7Days'),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(show: false),
                minX: 0,
                maxX: (spots.length - 1).clamp(0, 6).toDouble(),
                minY: 0,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppTheme.accent,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppTheme.accentMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: AppTheme.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppStrings.t(ref, 'careActivityShort'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartCard(BuildContext context) {
    final mix = ref.watch(dashboardProvider).summary?.charts.workloadMix;
    final care = mix?.care ?? 0;
    final admin = mix?.admin ?? 0;
    final ops = mix?.ops ?? 0;
    final hasData = (care + admin + ops) > 0;
    return _PanelCard(
      title: AppStrings.t(ref, 'workloadMixTitle'),
      subtitle: AppStrings.t(ref, 'priorityDistributionTitle'),
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    color: AppTheme.primary,
                    value: hasData ? care.toDouble() : 1,
                    title: '',
                    radius: 50,
                  ),
                  PieChartSectionData(
                    color: AppTheme.accent,
                    value: hasData ? admin.toDouble() : 1,
                    title: '',
                    radius: 50,
                  ),
                  PieChartSectionData(
                    color: AppTheme.warning,
                    value: hasData ? ops.toDouble() : 1,
                    title: '',
                    radius: 50,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendItem(AppStrings.t(ref, 'careShort'), AppTheme.primary, care),
              const SizedBox(width: 12),
              _legendItem(AppStrings.t(ref, 'adminLabelShort'), AppTheme.accent, admin),
              const SizedBox(width: 12),
              _legendItem(AppStrings.t(ref, 'opsShort'), AppTheme.warning, ops),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color, int value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$label ($value%)',
          style: const TextStyle(fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildBarChartCard(BuildContext context) {
    final days = ref.watch(dashboardProvider).summary?.charts.admissionsVsDischarges ??
        const <DashboardDayCount>[];
    final groups = [
      for (int i = 0; i < days.length; i++)
        _barGroup(i, days[i].admissions.toDouble(), days[i].discharges.toDouble()),
    ];
    final maxVal = days.isEmpty
        ? 10.0
        : days
            .expand((d) => [d.admissions, d.discharges])
            .fold<double>(0, (m, v) => v > m ? v.toDouble() : m);
    return _PanelCard(
      title: AppStrings.t(ref, 'admissionsVsDischargesTitle'),
      subtitle: AppStrings.t(ref, 'last7DaysActivity'),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (maxVal * 1.3).clamp(10.0, double.infinity),
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: groups,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppStrings.t(ref, 'metricAdmissions'),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: AppTheme.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppStrings.t(ref, 'metricDischarges'),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  BarChartGroupData _barGroup(int index, double admissions, double discharges) {
    return BarChartGroupData(
      x: index,
      barsSpace: 6,
      barRods: [
        BarChartRodData(
          toY: admissions,
          color: AppTheme.primary,
          width: 8,
          borderRadius: BorderRadius.circular(0),
        ),
        BarChartRodData(
          toY: discharges,
          color: AppTheme.accent,
          width: 8,
          borderRadius: BorderRadius.circular(0),
        ),
      ],
    );
  }

  Widget _buildRoleInsightsSection(
    BuildContext context,
    bool isMobile,
  ) {
    final dashboardState = ref.watch(dashboardProvider);
    final cards = _insightCards(dashboardState.summary?.insightCards ?? const []);
    if (cards.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.t(ref, 'cardReportsDesc'),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = (constraints.maxWidth / 400).floor().clamp(
              1,
              cards.isEmpty ? 1 : cards.length,
            );
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                mainAxisExtent: isMobile ? 96 : 110,
              ),
              itemCount: cards.length,
              itemBuilder: (context, index) {
                final card = cards[index];
                return _InsightCard(data: card);
              },
            );
          },
        ),
      ],
    );
  }

  static const Map<String, IconData> _insightIcons = {
    'metricApprovalPipeline': Icons.fact_check_rounded,
    'metricComplianceAlerts': Icons.warning_amber_rounded,
    'metricLiveIntegrations': Icons.sync_alt_rounded,
    'metricHighRiskPatients': Icons.health_and_safety_rounded,
    'metricRoundsDue': Icons.local_hospital_rounded,
    'metricOpenOrders': Icons.note_alt_rounded,
    'metricStockLow': Icons.inventory_2_rounded,
    'metricDispensingRate': Icons.local_pharmacy_rounded,
    'metricPendingChecks': Icons.check_circle_rounded,
    'metricOverdueClaims': Icons.receipt_long_rounded,
    'metricCashToday': Icons.account_balance_wallet_rounded,
    'balanceTrendLabel': Icons.trending_up_rounded,
    'metricOpenTasks': Icons.task_alt_rounded,
    'notificationsLabel': Icons.notifications_active_rounded,
    'systemStatusLabel': Icons.cloud_done_rounded,
  };

  static const Map<String, Color> _insightColors = {
    'metricApprovalPipeline': AppTheme.warning,
    'metricComplianceAlerts': AppTheme.error,
    'metricLiveIntegrations': AppTheme.accent,
    'metricHighRiskPatients': AppTheme.error,
    'metricRoundsDue': AppTheme.primary,
    'metricOpenOrders': AppTheme.accent,
    'metricStockLow': AppTheme.warning,
    'metricDispensingRate': AppTheme.primary,
    'metricPendingChecks': AppTheme.accent,
    'metricOverdueClaims': AppTheme.error,
    'metricCashToday': AppTheme.primary,
    'balanceTrendLabel': AppTheme.accent,
    'metricOpenTasks': AppTheme.primary,
    'notificationsLabel': AppTheme.accent,
    'systemStatusLabel': AppTheme.success,
  };

  List<_InsightCardData> _insightCards(List<DashboardMetric> cards) {
    return cards.map((m) {
      final desc = m.templateKey != null
          ? AppStrings.t(ref, m.templateKey!).replaceFirst('{n}', '${m.n ?? 0}')
          : (m.key == 'systemStatusLabel'
              ? AppStrings.t(ref, 'allSystemsNominal')
              : (m.value ?? ''));
      return _InsightCardData(
        AppStrings.t(ref, m.key),
        desc,
        _insightIcons[m.key] ?? Icons.insights_rounded,
        _insightColors[m.key] ?? AppTheme.primary,
      );
    }).toList();
  }

  static const List<Color> _activityColors = [AppTheme.success, AppTheme.accent, AppTheme.warning];

  String _formatActivityAction(DashboardActivityEntry entry) {
    final verb = entry.action.split('_').map((w) {
      if (w.isEmpty) return w;
      return '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}';
    }).join(' ');
    if (entry.tableName == null || entry.tableName!.isEmpty) return verb;
    final table = entry.tableName!.replaceAll('_', ' ');
    return '$verb — $table';
  }

  String _formatActivityTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildBottomSection(
    BuildContext context,
    UserModel? user,
    bool isMobile,
    List<ModuleGroup> groups,
  ) {
    final activity = ref.watch(dashboardProvider).summary?.recentActivity ??
        const <DashboardActivityEntry>[];
    return _PanelCard(
      title: AppStrings.t(ref, 'recentActivityTitle'),
      subtitle: AppStrings.t(ref, 'latestWorkUpdates'),
      child: activity.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                AppStrings.t(ref, 'noRecentActivity'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          : Column(
              children: [
                for (int i = 0; i < activity.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _ActivityRow(
                    _formatActivityAction(activity[i]),
                    _formatActivityTime(activity[i].time),
                    _activityColors[i % _activityColors.length],
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildSkeletonLoaders(bool isMobile) {
    return Column(
      children: [
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(0),
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          itemCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemBuilder: (_, __) => Container(
            height: 110,
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(0),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final _MetricCardData data;
  const _MetricCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(0),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(data.icon, color: data.color, size: 18),
              const Spacer(),
              Text(
                data.trend,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: data.color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            data.value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 18,
              height: 1.0,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(data.label, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(0),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _WelcomeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _WelcomeChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.canvas,
        borderRadius: BorderRadius.circular(0),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppTheme.inkMuted),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final String title;
  final String time;
  final Color color;
  const _ActivityRow(this.title, this.time, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            height: 8,
            width: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(0),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Text(time, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _AccountMenu extends ConsumerWidget {
  final UserModel? user;
  final VoidCallback onLogout;
  const _AccountMenu({required this.user, required this.onLogout});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showDetails = MediaQuery.of(context).size.width >= 650;
    return PopupMenuButton<String>(
      tooltip: AppStrings.t(ref, 'accountOptionsTooltip'),
      onSelected: (value) {
        if (value == 'profile') {
          Navigator.of(context).pushNamed(AppRoutes.profile);
          return;
        }
        if (value == 'logout') onLogout();
      },
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: AppTheme.accentMuted,
            backgroundImage: (user?.imageUrl?.isNotEmpty == true)
                ? NetworkImage(user!.imageUrl!)
                : null,
            child: (user?.imageUrl?.isNotEmpty != true)
                ? Text(
                    user?.initials ?? '??',
                    style: const TextStyle(
                      color: AppTheme.accent,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
          if (showDetails) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user?.fullName ?? AppStrings.t(ref, 'userLabelShort'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.ink,
                    ),
                  ),
                  Text(
                    user?.role ?? AppStrings.t(ref, 'cardStaff'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
          ],
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: AppTheme.inkFaint,
          ),
        ],
      ),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'profile',
          height: 38,
          child: Row(
            children: [
              const Icon(Icons.person_outline_rounded, size: 18),
              const SizedBox(width: 8),
              Text(AppStrings.t(ref, 'profileLabel')),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'role',
          height: 38,
          child: Row(
            children: [
              const Icon(Icons.badge_outlined, size: 18),
              const SizedBox(width: 8),
              Text(user?.role ?? AppStrings.t(ref, 'roleLabelShort')),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'settings',
          height: 38,
          child: Row(
            children: [
              const Icon(Icons.settings_outlined, size: 18),
              const SizedBox(width: 8),
              Text(AppStrings.t(ref, 'settingsLabel')),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'notifications',
          height: 38,
          child: Row(
            children: [
              const Icon(Icons.notifications_outlined, size: 18),
              const SizedBox(width: 8),
              Text(AppStrings.t(ref, 'notificationsLabel')),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'logout',
          height: 38,
          child: Row(
            children: [
              const Icon(Icons.logout_rounded, size: 18, color: AppTheme.error),
              const SizedBox(width: 8),
              Text(AppStrings.t(ref, 'signOut')),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileNavDrawer extends StatelessWidget {
  final List<ModuleGroup> groups;
  final ValueChanged<String> onTap;
  const _MobileNavDrawer({required this.groups, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.surface,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            ...groups.expand(
              (group) => [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: Text(
                    group.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ...group.items.map(
                  (item) => ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    leading: Icon(
                      item.icon,
                      size: 18,
                      color: AppTheme.inkMuted,
                    ),
                    title: Text(
                      item.label,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    subtitle: Text(
                      item.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      onTap(item.key);
                    },
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// FIX (RBAC audit): ModuleGroup/ModuleItem now live in
// core/navigation/nav_config.dart as the single shared definition (see
// import at top of file) — this used to be a second, drifted copy.

class _MetricCardData {
  final String label;
  final String value;
  final String trend;
  final IconData icon;
  final Color color;
  const _MetricCardData(
    this.label,
    this.value,
    this.trend,
    this.icon,
    this.color,
  );
}

class _InsightCardData {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  const _InsightCardData(this.title, this.description, this.icon, this.color);
}

class _InsightCard extends StatelessWidget {
  final _InsightCardData data;
  const _InsightCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(0),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: data.color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(0),
            ),
            child: Icon(data.icon, color: data.color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  data.description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction {
  final String label;
  final IconData icon;
  final String route;
  const _QuickAction(this.label, this.icon, this.route);
}