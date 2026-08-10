import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/data/models/appointment_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/appointment_provider.dart';
import 'package:mustteach_emr/presentation/providers/patient_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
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

  List<_ModuleGroup> _navGroupsForRole(UserModel? user) {
    final role = user?.role;
    final isAdmin     = RolePermissions.isAdminRole(role);
    final isClinical  = RolePermissions.isClinicalRole(role);
    final isPharmacy  = role == UserRoles.pharmacist;
    // billingOfficer only — receptionist has limited billing (payments only)
    final isBilling   = role == UserRoles.billingOfficer;
    final isReception = role == UserRoles.receptionist;
    final isLab       = [UserRoles.labScientist, UserRoles.radiologist,
                         UserRoles.radiographer].contains(role);

    final groups = <_ModuleGroup>[
      _ModuleGroup(
        id: 'ops',
        title: AppStrings.t(ref, 'moduleOperations'),
        subtitle: AppStrings.t(ref, 'moduleOperationsDesc'),
        icon: Icons.layers_rounded,
        items: [
          _ModuleItem(
            'overview',
            AppStrings.t(ref, 'overviewLabel'),
            AppStrings.t(ref, 'systemSnapshotDaily'),
            Icons.grid_view_rounded,
            ['all'],
          ),
          _ModuleItem(
            'patients',
            AppStrings.t(ref, 'cardPatients'),
            AppStrings.t(ref, 'cardPatientsDesc'),
            Icons.people_alt_rounded,
            ['all'],
          ),
          _ModuleItem(
            'appointments',
            AppStrings.t(ref, 'cardAppointments'),
            AppStrings.t(ref, 'moduleScheduling'),
            Icons.calendar_month_rounded,
            ['all'],
          ),
          // Queue is now a tab inside AppointmentsScreen — no separate nav item
          _ModuleItem(
            'admissions',
            AppStrings.t(ref, 'cardAdmissions'),
            AppStrings.t(ref, 'cardAdmissionsDesc'),
            Icons.local_hospital_rounded,
            [
              'clinician',
              'nurse',
              'super',
              'system',
              'admin',
              'medical',
              'director',
            ],
          ),
          _ModuleItem(
            'emergency',
            AppStrings.t(ref, 'cardEmergency'),
            AppStrings.t(ref, 'cardEmergencyDesc'),
            Icons.emergency_rounded,
            [
              'reception',
              'nurse',
              'clinician',
              'medical',
              'super',
              'system',
              'admin',
            ],
          ),
        ],
      ),
      _ModuleGroup(
        id: 'clinical',
        title: AppStrings.t(ref, 'moduleClinicalCare'),
        subtitle: AppStrings.t(ref, 'moduleClinicalCareDesc'),
        icon: Icons.healing_rounded,
        items: [
          _ModuleItem(
            'encounters',
            AppStrings.t(ref, 'cardEncounters'),
            AppStrings.t(ref, 'cardEncountersDesc'),
            Icons.assignment_rounded,
            ['clinician', 'nurse', 'medical', 'super', 'system', 'admin'],
          ),
          _ModuleItem(
            'vitals',
            AppStrings.t(ref, 'cardVitals'),
            AppStrings.t(ref, 'cardVitalsDesc'),
            Icons.monitor_heart_rounded,
            ['clinician', 'nurse', 'medical', 'super', 'system', 'admin'],
          ),
          _ModuleItem(
            'clinical-notes',
            AppStrings.t(ref, 'cardClinicalNotes'),
            AppStrings.t(ref, 'cardClinicalNotesDesc'),
            Icons.note_alt_rounded,
            ['clinician', 'nurse', 'medical', 'super', 'system', 'admin'],
          ),
          _ModuleItem(
            'laboratory',
            AppStrings.t(ref, 'cardLaboratory'),
            AppStrings.t(ref, 'cardLaboratoryDesc'),
            Icons.science_rounded,
            [
              'clinician',
              'nurse',
              'medical',
              'super',
              'system',
              'admin',
              'lab',
              'radiolog',
              'scientist',
            ],
          ),
          _ModuleItem(
            'prescriptions',
            AppStrings.t(ref, 'cardPrescriptions'),
            AppStrings.t(ref, 'cardPrescriptionsDesc'),
            Icons.medication_rounded,
            ['clinician', 'pharm', 'medical', 'super', 'system', 'admin'],
          ),
          _ModuleItem(
            'nursing',
            AppStrings.t(ref, 'cardNursing'),
            AppStrings.t(ref, 'cardNursingDesc'),
            Icons.health_and_safety_rounded,
            [
              'nurse',
              'icu',
              'clinician',
              'medical',
              'super',
              'system',
              'admin',
            ],
          ),
          _ModuleItem(
            'imaging',
            AppStrings.t(ref, 'cardImaging'),
            AppStrings.t(ref, 'cardImagingDesc'),
            Icons.radio_rounded,
            ['clinician', 'radiolog', 'medical', 'super', 'system', 'admin'],
          ),
        ],
      ),
      _ModuleGroup(
        id: 'support',
        title: AppStrings.t(ref, 'modulePharmacyBilling'),
        subtitle: AppStrings.t(ref, 'modulePharmacyBillingDesc'),
        icon: Icons.account_balance_wallet_rounded,
        items: [
          _ModuleItem(
            'pharmacy',
            AppStrings.t(ref, 'cardPharmacy'),
            AppStrings.t(ref, 'cardPharmacyDesc'),
            Icons.local_pharmacy_rounded,
            ['pharm', 'super', 'system', 'admin'],
          ),
          _ModuleItem(
            'billing',
            AppStrings.t(ref, 'cardBilling'),
            AppStrings.t(ref, 'cardBillingDesc'),
            Icons.receipt_long_rounded,
            ['billing', 'reception', 'medical', 'super', 'system', 'admin'],
          ),
          _ModuleItem(
            'icu',
            AppStrings.t(ref, 'cardICU'),
            AppStrings.t(ref, 'cardICUDesc'),
            Icons.monitor_rounded,
            ['clinician', 'nurse', 'icu', 'super', 'system', 'admin'],
          ),
          _ModuleItem(
            'dialysis',
            AppStrings.t(ref, 'cardDialysis'),
            AppStrings.t(ref, 'cardDialysisDesc'),
            Icons.water_drop_rounded,
            ['clinician', 'nurse', 'icu', 'super', 'system', 'admin'],
          ),
          _ModuleItem(
            'theatre',
            AppStrings.t(ref, 'cardTheatre'),
            AppStrings.t(ref, 'cardTheatreDesc'),
            Icons.local_hospital_rounded,
            ['clinician', 'surgical', 'medical', 'super', 'system', 'admin'],
          ),
        ],
      ),
      _ModuleGroup(
        id: 'admin',
        title: AppStrings.t(ref, 'moduleGovernance'),
        subtitle: AppStrings.t(ref, 'moduleGovernanceDesc'),
        icon: Icons.shield_rounded,
        items: [
          _ModuleItem(
            'incidents',
            AppStrings.t(ref, 'cardIncidents'),
            AppStrings.t(ref, 'cardIncidentsDesc'),
            Icons.warning_amber_rounded,
            ['super', 'system', 'admin', 'governance', 'medical'],
          ),
          _ModuleItem(
            'admin',
            AppStrings.t(ref, 'adminLabelShort'),
            AppStrings.t(ref, 'cardAdminDesc'),
            Icons.admin_panel_settings_rounded,
            ['super', 'system', 'admin'],
          ),
          _ModuleItem(
            'audit',
            AppStrings.t(ref, 'cardAudit'),
            AppStrings.t(ref, 'cardAuditDesc'),
            Icons.fact_check_rounded,
            ['super', 'system', 'admin', 'governance', 'data', 'medical'],
          ),
          _ModuleItem(
            'interop',
            AppStrings.t(ref, 'cardInteroperability'),
            AppStrings.t(ref, 'cardInteroperabilityDesc'),
            Icons.sync_alt_rounded,
            ['data', 'super', 'system', 'admin'],
          ),
          _ModuleItem(
            'reports',
            AppStrings.t(ref, 'cardReports'),
            AppStrings.t(ref, 'cardReportsDesc'),
            Icons.bar_chart_rounded,
            ['all'],
          ),
        ],
      ),
    ];

    return groups
        .where((group) {
          final visibleItems = group.items.where((item) {
            if (item.key == 'overview') return true;
            if (item.key == 'reports')
              return isAdmin ||
                  isClinical ||
                  isBilling ||
                  isReception ||
                  isPharmacy ||
                  isLab;
            if (item.key == 'admin') return isAdmin;
            if (item.key == 'audit')
              return isAdmin ||
                  RolePermissions.isGovernanceRole(role);
            if (item.key == 'interop')
              return isAdmin || role == UserRoles.dataManager;
            if (item.key == 'incidents')
              return isAdmin || role == UserRoles.governanceOfficer || role == UserRoles.medicalDirector;
            if (item.key == 'patients') return RolePermissions.canAccessPatients(role);
            // FIX: backend GET / , GET /:id, GET /patient/:patientId now
            // require authorize() (receptionist, clinician, nurse,
            // medical_director, super_admin, system_admin) — this nav
            // check must match or billing/data_manager/governance/lab/
            // pharmacy roles will see the tab and hit a 403.
            if (item.key == 'appointments') return RolePermissions.canViewAppointments(role);
            if (item.key == 'queue') return RolePermissions.canViewAppointments(role);
            if (item.key == 'admissions') return isClinical || isAdmin;
            if (item.key == 'emergency')
              return isClinical || isReception || isAdmin;
            if (item.key == 'encounters') return isClinical || isAdmin;
            if (item.key == 'vitals') return isClinical || isAdmin;
            if (item.key == 'clinical-notes') return isClinical || isAdmin;
            if (item.key == 'laboratory') return isClinical || isLab || isAdmin;
            if (item.key == 'prescriptions')
              return isClinical || isPharmacy || isAdmin;
            if (item.key == 'nursing') return isClinical || isAdmin;
            if (item.key == 'imaging') return isClinical || isLab || isAdmin;
            if (item.key == 'pharmacy') return isPharmacy || isAdmin;
            if (item.key == 'billing')
              return isBilling || isReception || isAdmin;
            if (item.key == 'icu') return isClinical || isAdmin;
            if (item.key == 'dialysis') return isClinical || isAdmin;
            if (item.key == 'theatre') return isClinical || isAdmin;
            return true;
          }).toList();
          return visibleItems.isNotEmpty;
        })
        .map(
          (group) => _ModuleGroup(
            id: group.id,
            title: group.title,
            subtitle: group.subtitle,
            icon: group.icon,
            items: group.items.where((item) {
              if (item.key == 'overview') return true;
              if (item.key == 'reports')
                return isAdmin ||
                    isClinical ||
                    isBilling ||
                    isReception ||
                    isPharmacy ||
                    isLab;
              if (item.key == 'admin') return isAdmin;
              if (item.key == 'audit')
                return isAdmin ||
                    RolePermissions.isGovernanceRole(role);
              if (item.key == 'interop')
                return isAdmin || role == UserRoles.dataManager;
              if (item.key == 'incidents')
                return isAdmin || role == UserRoles.governanceOfficer || role == UserRoles.medicalDirector;
              if (item.key == 'patients') return RolePermissions.canAccessPatients(role);
              if (item.key == 'appointments') return RolePermissions.canViewAppointments(role);
              if (item.key == 'queue') return RolePermissions.canViewAppointments(role);
              if (item.key == 'admissions') return isClinical || isAdmin;
              if (item.key == 'emergency')
                return isClinical || isReception || isAdmin;
              if (item.key == 'encounters') return isClinical || isAdmin;
              if (item.key == 'vitals') return isClinical || isAdmin;
              if (item.key == 'clinical-notes') return isClinical || isAdmin;
              if (item.key == 'laboratory')
                return isClinical || isLab || isAdmin;
              if (item.key == 'prescriptions')
                return isClinical || isPharmacy || isAdmin;
              if (item.key == 'nursing') return isClinical || isAdmin;
              if (item.key == 'imaging') return isClinical || isLab || isAdmin;
              if (item.key == 'pharmacy') return isPharmacy || isAdmin;
              if (item.key == 'billing')
                return isBilling || isReception || isAdmin;
              if (item.key == 'icu') return isClinical || isAdmin;
              if (item.key == 'dialysis') return isClinical || isAdmin;
              if (item.key == 'theatre') return isClinical || isAdmin;
              return true;
            }).toList(),
          ),
        )
        .toList();
  }

  List<_MetricCardData> _summaryCards(UserModel? user) {
    final role = user?.role;
    if (RolePermissions.isAdminRole(role) || RolePermissions.isGovernanceRole(role)) {
      return [
        _MetricCardData(
          AppStrings.t(ref, 'metricActiveUsers'),
          '184',
          '+12%',
          Icons.people_alt_rounded,
          AppTheme.accent,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricPendingApprovals'),
          '27',
          '+4%',
          Icons.fact_check_rounded,
          AppTheme.warning,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricCriticalAlerts'),
          '6',
          '-2%',
          Icons.warning_amber_rounded,
          AppTheme.error,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricSystemUptime'),
          '99.98%',
          '+0.2%',
          Icons.cloud_done_rounded,
          AppTheme.primary,
        ),
      ];
    }
    if (RolePermissions.isClinicalRole(role)) {
      return [
        _MetricCardData(
          AppStrings.t(ref, 'metricPatientsToday'),
          '48',
          '+8%',
          Icons.emergency_rounded,
          AppTheme.primary,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricPendingVitals'),
          '14',
          '+3%',
          Icons.monitor_heart_rounded,
          AppTheme.accent,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'cardAppointments'),
          '19',
          '+5%',
          Icons.calendar_month_rounded,
          AppTheme.warning,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricCriticalFollowUp'),
          '3',
          '-1%',
          Icons.notifications_active_rounded,
          AppTheme.error,
        ),
      ];
    }
    if (role == UserRoles.pharmacist) {
      return [
        _MetricCardData(
          AppStrings.t(ref, 'metricMedicationQueue'),
          '22',
          '+6%',
          Icons.medication_rounded,
          AppTheme.primary,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricStockAlerts'),
          '8',
          '+2%',
          Icons.inventory_2_rounded,
          AppTheme.warning,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricVerifiedOrders'),
          '91',
          '+7%',
          Icons.check_circle_rounded,
          AppTheme.success,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricPendingReview'),
          '5',
          '-1%',
          Icons.hourglass_top_rounded,
          AppTheme.accent,
        ),
      ];
    }
    if (role == UserRoles.billingOfficer) {
      return [
        _MetricCardData(
          AppStrings.t(ref, 'metricInvoicesDue'),
          '31',
          '+9%',
          Icons.receipt_long_rounded,
          AppTheme.warning,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricClaimsPending'),
          '17',
          '+3%',
          Icons.request_quote_rounded,
          AppTheme.accent,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricCollectionsToday'),
          'K 240',
          '+12%',
          Icons.account_balance_wallet_rounded,
          AppTheme.primary,
        ),
        _MetricCardData(
          AppStrings.t(ref, 'metricOutstanding'),
          'K 1.8M',
          '-4%',
          Icons.paid_rounded,
          AppTheme.success,
        ),
      ];
    }
    return [
      _MetricCardData(
        AppStrings.t(ref, 'todayWorkload'),
        '32',
        '+5%',
        Icons.assignment_rounded,
        AppTheme.primary,
      ),
      _MetricCardData(
        AppStrings.t(ref, 'metricOpenTasks'),
        '11',
        '+2%',
        Icons.task_alt_rounded,
        AppTheme.accent,
      ),
      _MetricCardData(
        AppStrings.t(ref, 'metricOnTimeRate'),
        '94%',
        '+1%',
        Icons.timeline_rounded,
        AppTheme.success,
      ),
      _MetricCardData(
        AppStrings.t(ref, 'metricQueueDepth'),
        '7',
        '-1%',
        Icons.list_alt_rounded,
        AppTheme.warning,
      ),
    ];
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
    List<_ModuleGroup> groups,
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
    List<_ModuleGroup> groups,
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

  Widget _buildModuleHeader(
    BuildContext context,
    List<_ModuleGroup> groups,
    bool isMobile,
  ) {
    final active = groups
        .expand((group) => group.items)
        .firstWhere(
          (item) => item.key == _activeNav,
          orElse: () => _ModuleItem(
            'overview',
            AppStrings.t(ref, 'overviewLabel'),
            AppStrings.t(ref, 'systemSnapshotDaily'),
            Icons.grid_view_rounded,
            ['all'],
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
    final cards = _summaryCards(user);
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
                maxX: 6,
                minY: 0,
                maxY: 40,
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 10),
                      FlSpot(1, 14),
                      FlSpot(2, 12),
                      FlSpot(3, 18),
                      FlSpot(4, 22),
                      FlSpot(5, 17),
                      FlSpot(6, 24),
                    ],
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
                    value: 45,
                    title: '',
                    radius: 50,
                  ),
                  PieChartSectionData(
                    color: AppTheme.accent,
                    value: 30,
                    title: '',
                    radius: 50,
                  ),
                  PieChartSectionData(
                    color: AppTheme.warning,
                    value: 25,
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
              _legendItem(AppStrings.t(ref, 'careShort'), AppTheme.primary, 45),
              const SizedBox(width: 12),
              _legendItem(AppStrings.t(ref, 'adminLabelShort'), AppTheme.accent, 30),
              const SizedBox(width: 12),
              _legendItem(AppStrings.t(ref, 'opsShort'), AppTheme.warning, 25),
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
                maxY: 30,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _barGroup(0, 18, 12),
                  _barGroup(1, 22, 16),
                  _barGroup(2, 20, 14),
                  _barGroup(3, 24, 18),
                  _barGroup(4, 26, 20),
                  _barGroup(5, 23, 18),
                  _barGroup(6, 27, 22),
                ],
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
    UserModel? user,
    bool isMobile,
  ) {
    final cards = _insightCards(user);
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

  List<_InsightCardData> _insightCards(UserModel? user) {
    final role = user?.role;
    if (RolePermissions.isAdminRole(role) || RolePermissions.isGovernanceRole(role)) {
      return [
        _InsightCardData(
          AppStrings.t(ref, 'metricApprovalPipeline'),
          AppStrings.t(ref, 'requestsPendingReviewTemplate').replaceFirst('{n}', '24'),
          Icons.fact_check_rounded,
          AppTheme.warning,
        ),
        _InsightCardData(
          AppStrings.t(ref, 'metricComplianceAlerts'),
          AppStrings.t(ref, 'criticalIssuesCountTemplate').replaceFirst('{n}', '3'),
          Icons.warning_amber_rounded,
          AppTheme.error,
        ),
        _InsightCardData(
          AppStrings.t(ref, 'metricLiveIntegrations'),
          AppStrings.t(ref, 'activeFeedsCountTemplate').replaceFirst('{n}', '6'),
          Icons.sync_alt_rounded,
          AppTheme.accent,
        ),
      ];
    }
    if (RolePermissions.isClinicalRole(role)) {
      return [
        _InsightCardData(
          AppStrings.t(ref, 'metricHighRiskPatients'),
          AppStrings.t(ref, 'underWatchCountTemplate').replaceFirst('{n}', '8'),
          Icons.health_and_safety_rounded,
          AppTheme.error,
        ),
        _InsightCardData(
          AppStrings.t(ref, 'metricRoundsDue'),
          AppStrings.t(ref, 'wardsLeftCountTemplate').replaceFirst('{n}', '4'),
          Icons.local_hospital_rounded,
          AppTheme.primary,
        ),
        _InsightCardData(
          AppStrings.t(ref, 'metricOpenOrders'),
          AppStrings.t(ref, 'awaitingSignatureCountTemplate').replaceFirst('{n}', '12'),
          Icons.note_alt_rounded,
          AppTheme.accent,
        ),
      ];
    }
    if (role == UserRoles.pharmacist) {
      return [
        _InsightCardData(
          AppStrings.t(ref, 'metricStockLow'),
          AppStrings.t(ref, 'itemsBelowThresholdTemplate').replaceFirst('{n}', '5'),
          Icons.inventory_2_rounded,
          AppTheme.warning,
        ),
        _InsightCardData(
          AppStrings.t(ref, 'metricDispensingRate'),
          AppStrings.t(ref, 'onTimePercentTemplate').replaceFirst('{n}', '82'),
          Icons.local_pharmacy_rounded,
          AppTheme.primary,
        ),
        _InsightCardData(
          AppStrings.t(ref, 'metricPendingChecks'),
          AppStrings.t(ref, 'prescriptionsCountTemplate').replaceFirst('{n}', '9'),
          Icons.check_circle_rounded,
          AppTheme.accent,
        ),
      ];
    }
    if (role == UserRoles.billingOfficer) {
      return [
        _InsightCardData(
          AppStrings.t(ref, 'metricOverdueClaims'),
          AppStrings.t(ref, 'casesCountTemplate').replaceFirst('{n}', '17'),
          Icons.receipt_long_rounded,
          AppTheme.error,
        ),
        _InsightCardData(
          AppStrings.t(ref, 'metricCashToday'),
          'K 240',
          Icons.account_balance_wallet_rounded,
          AppTheme.primary,
        ),
        _InsightCardData(
          AppStrings.t(ref, 'balanceTrendLabel'),
          AppStrings.t(ref, 'growthPercentTemplate').replaceFirst('{n}', '2.4'),
          Icons.trending_up_rounded,
          AppTheme.accent,
        ),
      ];
    }
    return [
      _InsightCardData(
        AppStrings.t(ref, 'metricOpenTasks'),
        AppStrings.t(ref, 'itemsPendingCountTemplate').replaceFirst('{n}', '10'),
        Icons.task_alt_rounded,
        AppTheme.primary,
      ),
      _InsightCardData(
        AppStrings.t(ref, 'notificationsLabel'),
        AppStrings.t(ref, 'unreadCountTemplate').replaceFirst('{n}', '5'),
        Icons.notifications_active_rounded,
        AppTheme.accent,
      ),
      _InsightCardData(
        AppStrings.t(ref, 'systemStatusLabel'),
        AppStrings.t(ref, 'allSystemsNominal'),
        Icons.cloud_done_rounded,
        AppTheme.success,
      ),
    ];
  }

  Widget _buildBottomSection(
    BuildContext context,
    UserModel? user,
    bool isMobile,
    List<_ModuleGroup> groups,
  ) {
    return _PanelCard(
      title: AppStrings.t(ref, 'recentActivityTitle'),
      subtitle: AppStrings.t(ref, 'latestWorkUpdates'),
      child: Column(
        children: [
          _ActivityRow(AppStrings.t(ref, 'patientReviewCompleted'), '08:25', AppTheme.success),
          const Divider(height: 1),
          _ActivityRow(AppStrings.t(ref, 'newAppointmentBooked'), '09:40', AppTheme.accent),
          const Divider(height: 1),
          _ActivityRow(AppStrings.t(ref, 'metricLabResultsAcknowledged'), '10:12', AppTheme.warning),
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
  final List<_ModuleGroup> groups;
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

class _ModuleGroup {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<_ModuleItem> items;
  const _ModuleGroup({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.items,
  });
}

class _ModuleItem {
  final String key;
  final String label;
  final String description;
  final IconData icon;
  final List<String> keywords;
  const _ModuleItem(
    this.key,
    this.label,
    this.description,
    this.icon,
    this.keywords,
  );
}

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