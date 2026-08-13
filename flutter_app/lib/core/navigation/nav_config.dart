import 'package:flutter/material.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';

/// ======================================================================
/// nav_config.dart — SINGLE SOURCE OF TRUTH for "which nav items does
/// this role see".
///
/// FIX (RBAC audit): there used to be TWO independent, hand-written
/// copies of this exact role→nav-item mapping — one in home_screen.dart
/// (for the dashboard's module cards) and one in auth_widgets.dart (for
/// AuthenticatedShell's actual persistent sidebar/drawer, which wraps
/// every screen in the app). They were edited separately over time and
/// drifted apart. The sidebar copy — the one people actually see and
/// click on every screen — ended up with real holes:
///   - 'patients' unconditionally `return true` for every role, instead
///     of checking RolePermissions.canAccessPatients (so roles the
///     backend doesn't allow onto /api/patients still saw the tab).
///   - 'appointments' was `!isPharmacy && !isLab`, i.e. visible to
///     billing officers, data managers, governance officers, ward
///     clerks, students, etc. — none of whom the backend's
///     canViewAppointments allow — instead of just those roles.
/// This file replaces both copies. Screens should always go through
/// `navGroupsForRole` here; do not re-implement this switch anywhere
/// else. When a route's backend authorize() list changes, update the
/// matching RolePermissions.canAccessX helper in role_constants.dart —
/// that's the only other place this logic should live.
/// ======================================================================

class ModuleItem {
  final String key;
  final String label;
  final String description;
  final IconData icon;
  const ModuleItem(this.key, this.label, this.description, this.icon);
}

class ModuleGroup {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<ModuleItem> items;
  const ModuleGroup({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.items,
  });
}

/// [tr] is a plain key→string translator so this works both from a
/// widget with a WidgetRef (`(k) => AppStrings.t(ref, k)`) and from a
/// plain AppLanguage value (`(k) => AppStrings.of(language, k)`).
List<ModuleGroup> navGroupsForRole(
  UserModel? user,
  String Function(String key) tr,
) {
  final role = user?.role;

  // FIX (RBAC audit): the two old copies each used a *different* i18n key
  // namespace for the same labels ('cardX' in home_screen.dart, 'navX' in
  // auth_widgets.dart) — yet another symptom of hand-duplicated code.
  // Standardized on 'navX' here since it's the complete set (the 'cardX'
  // set never had lab-results translations at all).
  final groups = <ModuleGroup>[
    ModuleGroup(
      id: 'ops',
      title: tr('navOperationsTitle'),
      subtitle: tr('navOperationsSubtitle'),
      icon: Icons.layers_rounded,
      items: [
        ModuleItem('overview', tr('navOverview'), tr('navOverviewDesc'), Icons.grid_view_rounded),
        ModuleItem('notifications', tr('navNotifications'), tr('navNotificationsDesc'), Icons.notifications_rounded),
        ModuleItem('messages', tr('navMessages'), tr('navMessagesDesc'), Icons.mail_rounded),
        ModuleItem('patients', tr('navPatients'), tr('navPatientsDesc'), Icons.people_alt_rounded),
        ModuleItem('appointments', tr('navAppointments'), tr('navAppointmentsDesc'), Icons.calendar_month_rounded),
        ModuleItem('admissions', tr('navAdmissions'), tr('navAdmissionsDesc'), Icons.local_hospital_rounded),
        ModuleItem('emergency', tr('navEmergency'), tr('navEmergencyDesc'), Icons.emergency_rounded),
      ],
    ),
    ModuleGroup(
      id: 'clinical',
      title: tr('navClinicalTitle'),
      subtitle: tr('navClinicalSubtitle'),
      icon: Icons.healing_rounded,
      items: [
        ModuleItem('encounters', tr('navEncounters'), tr('navEncountersDesc'), Icons.assignment_rounded),
        ModuleItem('vitals', tr('navVitals'), tr('navVitalsDesc'), Icons.monitor_heart_rounded),
        ModuleItem('clinical-notes', tr('navClinicalNotes'), tr('navClinicalNotesDesc'), Icons.note_alt_rounded),
        ModuleItem('laboratory', tr('navLaboratory'), tr('navLaboratoryDesc'), Icons.science_rounded),
        ModuleItem('labResults', tr('navLabResults'), tr('navLabResultsDesc'), Icons.biotech_rounded),
        ModuleItem('prescriptions', tr('navPrescriptions'), tr('navPrescriptionsDesc'), Icons.medication_rounded),
        ModuleItem('nursing', tr('navNursing'), tr('navNursingDesc'), Icons.health_and_safety_rounded),
        ModuleItem('imaging', tr('navImaging'), tr('navImagingDesc'), Icons.radio_rounded),
      ],
    ),
    ModuleGroup(
      id: 'support',
      title: tr('navSupportTitle'),
      subtitle: tr('navSupportSubtitle'),
      icon: Icons.account_balance_wallet_rounded,
      items: [
        ModuleItem('pharmacy', tr('navPharmacy'), tr('navPharmacyDesc'), Icons.local_pharmacy_rounded),
        ModuleItem('billing', tr('navBilling'), tr('navBillingDesc'), Icons.receipt_long_rounded),
        ModuleItem('icu', tr('navIcu'), tr('navIcuDesc'), Icons.monitor_rounded),
        ModuleItem('dialysis', tr('navDialysis'), tr('navDialysisDesc'), Icons.water_drop_rounded),
        ModuleItem('theatre', tr('navTheatre'), tr('navTheatreDesc'), Icons.local_hospital_rounded),
      ],
    ),
    ModuleGroup(
      id: 'admin',
      title: tr('navAdminTitle'),
      subtitle: tr('navAdminSubtitle'),
      icon: Icons.shield_rounded,
      items: [
        ModuleItem('incidents', tr('navIncidents'), tr('navIncidentsDesc'), Icons.warning_amber_rounded),
        ModuleItem('admin', tr('navAdmin'), tr('navAdminDesc'), Icons.admin_panel_settings_rounded),
        ModuleItem('audit', tr('navAudit'), tr('navAuditDesc'), Icons.fact_check_rounded),
        ModuleItem('interop', tr('navInterop'), tr('navInteropDesc'), Icons.sync_alt_rounded),
        ModuleItem('reports', tr('navReports'), tr('navReportsDesc'), Icons.bar_chart_rounded),
      ],
    ),
  ];

  // Every branch below calls the matching RolePermissions.canAccessX
  // helper — the same helpers screens use for their own initState/build
  // guards — so the nav can never show an item a screen would itself
  // refuse to load, and can never drift from the backend's authorize()
  // lists the way the two old hand-rolled copies did.
  bool isVisible(String key) {
    switch (key) {
      case 'overview':
        return true;
      case 'notifications':
        // No backend authorize() restriction — every role gets their own
        // per-user notification inbox, same as the header bell.
        return true;
      case 'messages':
        // No backend authorize() restriction — every role can message
        // every other role, same as the header message icon. Broadcasting
        // (not this nav item, just the compose action inside the screen)
        // is separately gated by RolePermissions.canBroadcastMessages.
        return true;
      case 'patients':
        return RolePermissions.canAccessPatients(role);
      case 'appointments':
        return RolePermissions.canViewAppointments(role);
      case 'admissions':
        return RolePermissions.canAccessAdmissions(role);
      case 'emergency':
        return RolePermissions.canAccessEmergency(role);
      case 'encounters':
        return RolePermissions.canAccessEncounters(role);
      case 'vitals':
        return RolePermissions.canRecordVitals(role);
      case 'clinical-notes':
        return RolePermissions.canAccessClinicalNotes(role);
      case 'laboratory':
        return RolePermissions.canAccessLaboratory(role);
      case 'labResults':
        return RolePermissions.canAccessLaboratory(role);
      case 'prescriptions':
        return RolePermissions.canAccessPrescriptionsModule(role);
      case 'nursing':
        return RolePermissions.canAccessNursingModule(role);
      case 'imaging':
        return RolePermissions.canAccessImagingModule(role);
      case 'pharmacy':
        return RolePermissions.canAccessPharmacy(role);
      case 'billing':
        return RolePermissions.canAccessBillingModule(role);
      case 'icu':
        return RolePermissions.canAccessICU(role);
      case 'dialysis':
        return RolePermissions.canAccessDialysisModule(role);
      case 'theatre':
        return RolePermissions.canAccessTheatreModule(role);
      case 'incidents':
        return RolePermissions.canViewIncidentReports(role);
      case 'admin':
        return RolePermissions.canListUsers(role);
      case 'audit':
        return RolePermissions.canAccessAudit(role);
      case 'interop':
        return RolePermissions.canAccessInteropModule(role);
      case 'reports':
        return RolePermissions.canAccessReportsModule(role);
      default:
        // FIX (RBAC audit): the old copies both ended with a bare
        // `return true`, so any nav item key that fell through the
        // if-chain (e.g. a new module added later without updating this
        // switch) was silently visible to *every* role — fail-open
        // instead of fail-closed. Any new key must be added above on
        // purpose; until then it stays hidden.
        return false;
    }
  }

  return groups
      .map((group) => ModuleGroup(
            id: group.id,
            title: group.title,
            subtitle: group.subtitle,
            icon: group.icon,
            items: group.items.where((item) => isVisible(item.key)).toList(),
          ))
      .where((group) => group.items.isNotEmpty)
      .toList();
}
