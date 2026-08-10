import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/app_language.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/language_selector.dart';

/// Shared field label widget for all auth screens
class FieldLabel extends StatelessWidget {
  final String label;
  const FieldLabel(this.label, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontSize: 12.5,
              color: AppTheme.ink,
              fontWeight: FontWeight.w600,
            ),
      );
}

/// Shared error banner widget for all auth screens
class ErrorBanner extends StatelessWidget {
  final String message;
  const ErrorBanner({required this.message, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.errorMuted,
          border: Border.all(color: AppTheme.error.withOpacity(0.3), width: 1),
          borderRadius: BorderRadius.circular(0),
        ),
        child: Row(children: [
          const Icon(Icons.error_outline, color: AppTheme.error, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.error,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
            ),
          ),
        ]),
      );
}

/// ─────────────────────────────────────────────────────────────────────────
/// Shared application header — sticky, MUST mark on the left, Global
/// Solutions mark on the right, plain white surface. Used by every screen
/// (auth and authenticated) so there is exactly one navigation chrome in
/// the whole app and no sidebar.
/// ─────────────────────────────────────────────────────────────────────────
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  /// Optional center navigation (only used on the authenticated shell).
  final List<NavLink>? navLinks;
  final String? activeLink;
  final ValueChanged<String>? onNavTap;

  /// Optional trailing area (e.g. avatar menu) shown instead of the
  /// Global Solutions mark on screens that need account actions.
  final Widget? trailing;

  const AppHeader({
    super.key,
    this.navLinks,
    this.activeLink,
    this.onNavTap,
    this.trailing,
  });

  @override
  Size get preferredSize => const Size.fromHeight(96);

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 900;

    return Container(
      color: AppTheme.canvas,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: isCompact ? 12 : 24),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1160),
              height: 80,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(0),
                border: Border.all(color: AppTheme.border, width: 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const _BrandMark(assetPath: 'assets/images/must.png'),
                  const Spacer(),
                  if (navLinks != null && !isCompact) ...[
                    Row(
                      children: [
                        for (final link in navLinks!)
                          _HeaderNavItem(
                            link: link,
                            active: link.key == activeLink,
                            onTap: () => onNavTap?.call(link.key),
                          ),
                      ],
                    ),
                    const Spacer(),
                  ],
                  const LanguageSelector(compact: true),
                  const SizedBox(width: 10),
                  if (trailing != null)
                    trailing!
                  else
                    const _BrandMark(assetPath: 'assets/images/global.png'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NavLink {
  final String key;
  final String label;
  final IconData icon;
  const NavLink(this.key, this.label, this.icon);
}

class _HeaderNavItem extends StatelessWidget {
  final NavLink link;
  final bool active;
  final VoidCallback onTap;
  const _HeaderNavItem({required this.link, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(link.icon, size: 15, color: active ? AppTheme.accent : AppTheme.inkMuted),
                const SizedBox(width: 6),
                Text(
                  link.label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? AppTheme.accent : AppTheme.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders a partner mark at a clear, legible size. No text label —
/// both logos already contain their own wordmark, so adding a caption
/// next to them just repeats it.
class _BrandMark extends StatelessWidget {
  final String assetPath;
  const _BrandMark({required this.assetPath});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: assetPath.contains('must') ? 60 : 50,
      child: Image.asset(assetPath, fit: BoxFit.contain, alignment: Alignment.centerLeft),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// Authenticated shell for all logged-in pages: shared header + sidebar,
/// mobile drawer, and the same app chrome for every route under auth.
/// ─────────────────────────────────────────────────────────────────────────
class AuthenticatedShell extends ConsumerWidget {
  final Widget child;
  final String activeNav;

  const AuthenticatedShell({
    super.key,
    required this.child,
    required this.activeNav,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    // Watching languageProvider here (rather than only inside
    // LanguageSelector) is what makes the sidebar labels below actually
    // switch instantly when the user changes language, since navGroups is
    // built fresh on every rebuild.
    final language = ref.watch(languageProvider);
    final navGroups = _navGroupsForRole(user, language);
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: AppTheme.canvas,
      drawer: isMobile
          ? _AuthenticatedShellMobileDrawer(groups: navGroups, onTap: (key) {
              Navigator.of(context).pop();
              _handleNavTap(context, key);
            })
          : null,
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMobile) _buildSidebar(context, ref, navGroups, user),
            Expanded(
              child: Column(
                children: [
                  _buildHeader(context, ref, user, isMobile),
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNavTap(BuildContext context, String key) {
    if (key == activeNav) return;

    switch (key) {
      case 'overview':
      case 'emergency':
      case 'encounters':
      case 'vitals':
      case 'clinical-notes':
      case 'laboratory':
      case 'prescriptions':
      case 'nursing':
      case 'imaging':
      case 'pharmacy':
      case 'billing':
      case 'icu':
      case 'dialysis':
      case 'theatre':
      case 'incidents':
      case 'audit':
      case 'interop':
      case 'reports':
        AppRoutes.goToHomeWithInitialNav(context, key);
        return;
      case 'patients':
        Navigator.of(context).pushNamed(AppRoutes.patients);
        return;
      case 'appointments':
        Navigator.of(context).pushNamed(AppRoutes.appointments);
        return;
      case 'admissions':
        Navigator.of(context).pushNamed(AppRoutes.admissions);
        return;
      case 'users':
      case 'admin':
        Navigator.of(context).pushNamed(AppRoutes.users);
        return;
      case 'profile':
        Navigator.of(context).pushNamed(AppRoutes.profile);
        return;
      default:
        AppRoutes.goToHomeWithInitialNav(context, key);
        return;
    }
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, UserModel? user, bool isMobile) {
    final brandLogoHeight = isMobile ? 34.0 : 60.0;
    final partnerLogoHeight = isMobile ? 26.0 : 50.0;

    return Padding(
      padding: EdgeInsets.only(
        top: 12,
        left: isMobile ? 12 : 0,
        right: 12,
        bottom: 6,
      ),
      child: Container(
        height: isMobile ? 60 : 80,
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 10 : 14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(0),
          border: Border.all(color: AppTheme.border, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left: menu button (mobile only) + brand logo. Wrapped in
            // Flexible so it shrinks instead of pushing the right side
            // (account menu + partner logo) off-screen on narrow phones.
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isMobile)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Consumer(
                        builder: (context, ref, _) => IconButton(
                          tooltip: AppStrings.t(ref, 'menuTooltip'),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                          icon: const Icon(Icons.menu_rounded, color: AppTheme.ink),
                        ),
                      ),
                    ),
                  Flexible(
                    child: Image.asset(
                      'assets/images/must.png',
                      height: brandLogoHeight,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: isMobile ? 8 : 12),
            // Right: account menu + partner logo. Also wrapped so the
            // partner logo scales down rather than clipping outside the
            // header bounds on small screens.
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AccountMenu(
                    user: user,
                    onLogout: () async {
                      await ref.read(authProvider.notifier).logout();
                      AppRoutes.goToLogin(context);
                    },
                  ),
                  SizedBox(width: isMobile ? 6 : 10),
                  LanguageSelector(compact: isMobile),
                  SizedBox(width: isMobile ? 6 : 10),
                  Flexible(
                    child: Image.asset(
                      'assets/images/global.png',
                      height: partnerLogoHeight,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerRight,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, WidgetRef ref, List<_ModuleGroup> groups, UserModel? user) {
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
              separatorBuilder: (_, __) => const Divider(height: 1, thickness: 1),
              itemBuilder: (context, groupIndex) {
                final group = groups[groupIndex];
                return _SidebarGroup(
                  group: group,
                  activeNav: activeNav,
                  onItemTap: (key) => _handleNavTap(context, key),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: ElevatedButton.icon(
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                AppRoutes.goToLogin(context);
              },
              icon: const Icon(Icons.logout_rounded, size: 16),
              label: Text(AppStrings.t(ref, 'signOutLabel')),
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
}

class _SidebarGroup extends StatelessWidget {
  final _ModuleGroup group;
  final String activeNav;
  final ValueChanged<String> onItemTap;

  const _SidebarGroup({
    required this.group,
    required this.activeNav,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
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
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      group.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 12, right: 12, bottom: 6),
          child: Column(
            children: group.items.map((item) {
              final active = item.key == activeNav;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Material(
                  color: active ? AppTheme.accentMuted : AppTheme.surface,
                  borderRadius: BorderRadius.circular(0),
                  child: InkWell(
                    onTap: () => onItemTap(item.key),
                    borderRadius: BorderRadius.circular(0),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            height: 28,
                            width: 28,
                            decoration: BoxDecoration(
                              color: active ? AppTheme.accentMuted : AppTheme.canvas,
                              borderRadius: BorderRadius.circular(0),
                            ),
                            child: Icon(item.icon, size: 15, color: active ? AppTheme.accent : AppTheme.inkMuted),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.label,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                    color: active ? AppTheme.accent : AppTheme.ink,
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
  }
}

class _AuthenticatedShellMobileDrawer extends StatelessWidget {
  final List<_ModuleGroup> groups;
  final ValueChanged<String> onTap;

  const _AuthenticatedShellMobileDrawer({required this.groups, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.surface,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            ...groups.expand((group) => [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Text(
                      group.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  ...group.items.map((item) => ListTile(
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                        leading: Icon(item.icon, size: 18, color: AppTheme.inkMuted),
                        title: Text(
                          item.label,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        subtitle: Text(item.description, style: Theme.of(context).textTheme.bodySmall),
                        onTap: () => onTap(item.key),
                      )),
                  const SizedBox(height: 4),
                ]),
          ],
        ),
      ),
    );
  }
}

class AccountMenu extends ConsumerWidget {
  final UserModel? user;
  final VoidCallback onLogout;

  const AccountMenu({super.key, required this.user, required this.onLogout});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showDetails = MediaQuery.of(context).size.width >= 650;
    return PopupMenuButton<String>(
      tooltip: AppStrings.t(ref, 'accountOptions'),
      onSelected: (value) {
        if (value == 'profile') {
          Navigator.of(context).pushNamed(AppRoutes.profile);
          return;
        }
        if (value == 'logout') {
          onLogout();
        }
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
                    user?.fullName ?? AppStrings.t(ref, 'userLabel'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.ink,
                        ),
                  ),
                  Text(
                    user?.role ?? AppStrings.t(ref, 'staffLabel'),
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
              Text(AppStrings.t(ref, 'profile')),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'logout',
          height: 38,
          child: Row(
            children: [
              const Icon(Icons.logout_rounded, size: 18),
              const SizedBox(width: 8),
              Text(AppStrings.t(ref, 'signOut')),
            ],
          ),
        ),
      ],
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

// TODO(i18n): `description` below is still hardcoded English (it's the
// longer explainer text shown under each nav item, not the label itself —
// label is already localized via AppStrings). Add 'ny' translations for
// these to app_strings.dart and swap them in the same way as `label` above
// when someone has time to write the Chichewa copy for all ~24 of them.
class _ModuleItem {
  final String key;
  final String label;
  final String description;
  final IconData icon;
  const _ModuleItem(this.key, this.label, this.description, this.icon);
}

List<_ModuleGroup> _navGroupsForRole(UserModel? user, AppLanguage language) {
  String tr(String key) => AppStrings.of(language, key);
  final role = user?.role;
  final isAdmin = RolePermissions.isAdminRole(role);
  final isClinical = RolePermissions.isClinicalRole(role);
  final isPharmacy = role == UserRoles.pharmacist;
  final isBilling = role == UserRoles.billingOfficer;
  final isReception = role == UserRoles.receptionist;
  final isLab = [UserRoles.labScientist, UserRoles.radiologist, UserRoles.radiographer].contains(role);

  final groups = <_ModuleGroup>[
    _ModuleGroup(
      id: 'ops',
      title: tr('navOperationsTitle'),
      subtitle: tr('navOperationsSubtitle'),
      icon: Icons.layers_rounded,
      items: [
        _ModuleItem('overview', tr('navOverview'), tr('navOverviewDesc'), Icons.grid_view_rounded),
        _ModuleItem('patients', tr('navPatients'), tr('navPatientsDesc'), Icons.people_alt_rounded),
        _ModuleItem('appointments', tr('navAppointments'), tr('navAppointmentsDesc'), Icons.calendar_month_rounded),
        _ModuleItem('admissions', tr('navAdmissions'), tr('navAdmissionsDesc'), Icons.local_hospital_rounded),
        _ModuleItem('emergency', tr('navEmergency'), tr('navEmergencyDesc'), Icons.emergency_rounded),
      ],
    ),
    _ModuleGroup(
      id: 'clinical',
      title: tr('navClinicalTitle'),
      subtitle: tr('navClinicalSubtitle'),
      icon: Icons.healing_rounded,
      items: [
        _ModuleItem('encounters', tr('navEncounters'), tr('navEncountersDesc'), Icons.assignment_rounded),
        _ModuleItem('vitals', tr('navVitals'), tr('navVitalsDesc'), Icons.monitor_heart_rounded),
        _ModuleItem('clinical-notes', tr('navClinicalNotes'), tr('navClinicalNotesDesc'), Icons.note_alt_rounded),
        _ModuleItem('laboratory', tr('navLaboratory'), tr('navLaboratoryDesc'), Icons.science_rounded),
        _ModuleItem('prescriptions', tr('navPrescriptions'), tr('navPrescriptionsDesc'), Icons.medication_rounded),
        _ModuleItem('nursing', tr('navNursing'), tr('navNursingDesc'), Icons.health_and_safety_rounded),
        _ModuleItem('imaging', tr('navImaging'), tr('navImagingDesc'), Icons.radio_rounded),
      ],
    ),
    _ModuleGroup(
      id: 'support',
      title: tr('navSupportTitle'),
      subtitle: tr('navSupportSubtitle'),
      icon: Icons.account_balance_wallet_rounded,
      items: [
        _ModuleItem('pharmacy', tr('navPharmacy'), tr('navPharmacyDesc'), Icons.local_pharmacy_rounded),
        _ModuleItem('billing', tr('navBilling'), tr('navBillingDesc'), Icons.receipt_long_rounded),
        _ModuleItem('icu', tr('navIcu'), tr('navIcuDesc'), Icons.monitor_rounded),
        _ModuleItem('dialysis', tr('navDialysis'), tr('navDialysisDesc'), Icons.water_drop_rounded),
        _ModuleItem('theatre', tr('navTheatre'), tr('navTheatreDesc'), Icons.local_hospital_rounded),
      ],
    ),
    _ModuleGroup(
      id: 'admin',
      title: tr('navAdminTitle'),
      subtitle: tr('navAdminSubtitle'),
      icon: Icons.shield_rounded,
      items: [
        _ModuleItem('incidents', tr('navIncidents'), tr('navIncidentsDesc'), Icons.warning_amber_rounded),
        _ModuleItem('admin', tr('navAdmin'), tr('navAdminDesc'), Icons.admin_panel_settings_rounded),
        _ModuleItem('audit', tr('navAudit'), tr('navAuditDesc'), Icons.fact_check_rounded),
        _ModuleItem('interop', tr('navInterop'), tr('navInteropDesc'), Icons.sync_alt_rounded),
        _ModuleItem('reports', tr('navReports'), tr('navReportsDesc'), Icons.bar_chart_rounded),
      ],
    ),
  ];

  return groups
      .where((group) {
        final visibleItems = group.items.where((item) {
          if (item.key == 'overview') return true;
          if (item.key == 'reports')
            return isAdmin || isClinical || isBilling || isReception || isPharmacy || isLab;
          if (item.key == 'admin') return isAdmin;
          if (item.key == 'audit')
            return isAdmin || RolePermissions.isGovernanceRole(role);
          if (item.key == 'interop')
            return isAdmin || role == UserRoles.dataManager;
          if (item.key == 'incidents')
            return isAdmin || role == UserRoles.governanceOfficer || role == UserRoles.medicalDirector;
          if (item.key == 'patients') return true;
          if (item.key == 'appointments') return !isPharmacy && !isLab;
          if (item.key == 'admissions') return isClinical || isAdmin;
          if (item.key == 'emergency')
            return isClinical || isReception || isAdmin;
          if (item.key == 'encounters') return isClinical || isAdmin;
          if (item.key == 'vitals') return isClinical || isAdmin;
          if (item.key == 'clinical-notes') return isClinical || isAdmin;
          if (item.key == 'laboratory') return isClinical || isLab || isAdmin;
          if (item.key == 'prescriptions') return isClinical || isPharmacy || isAdmin;
          if (item.key == 'nursing') return isClinical || isAdmin;
          if (item.key == 'imaging') return isClinical || isLab || isAdmin;
          if (item.key == 'pharmacy') return isPharmacy || isAdmin;
          if (item.key == 'billing') return isBilling || isReception || isAdmin;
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
              return isAdmin || isClinical || isBilling || isReception || isPharmacy || isLab;
            if (item.key == 'admin') return isAdmin;
            if (item.key == 'audit')
              return isAdmin || RolePermissions.isGovernanceRole(role);
            if (item.key == 'interop')
              return isAdmin || role == UserRoles.dataManager;
            if (item.key == 'incidents')
              return isAdmin || role == UserRoles.governanceOfficer || role == UserRoles.medicalDirector;
            if (item.key == 'patients') return true;
            if (item.key == 'appointments') return !isPharmacy && !isLab;
            if (item.key == 'admissions') return isClinical || isAdmin;
            if (item.key == 'emergency')
              return isClinical || isReception || isAdmin;
            if (item.key == 'encounters') return isClinical || isAdmin;
            if (item.key == 'vitals') return isClinical || isAdmin;
            if (item.key == 'clinical-notes') return isClinical || isAdmin;
            if (item.key == 'laboratory') return isClinical || isLab || isAdmin;
            if (item.key == 'prescriptions') return isClinical || isPharmacy || isAdmin;
            if (item.key == 'nursing') return isClinical || isAdmin;
            if (item.key == 'imaging') return isClinical || isLab || isAdmin;
            if (item.key == 'pharmacy') return isPharmacy || isAdmin;
            if (item.key == 'billing') return isBilling || isReception || isAdmin;
            if (item.key == 'icu') return isClinical || isAdmin;
            if (item.key == 'dialysis') return isClinical || isAdmin;
            if (item.key == 'theatre') return isClinical || isAdmin;
            return true;
          }).toList(),
        ),
      )
      .toList();
}

/// ─────────────────────────────────────────────────────────────────────────
/// Shared shell for auth screens (login / register / MFA): sticky header
/// on top, a single centered card below — no split hero panel, no photo,
/// no gradient, no stat chips.
/// ─────────────────────────────────────────────────────────────────────────
class AuthShell extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const AuthShell({super.key, required this.child, this.maxWidth = 460});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-bleed background image covers entire screen incl. header area
          Image.network(
            'assets/images/auth_background.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: const Color(0xFF0D1117)),
          ),
          // Dark overlay for readability
          Container(color: Colors.black.withOpacity(0.58)),
          // Full-height scrollable content: header + centered card
          SafeArea(
            child: Column(
              children: [
                // Floating transparent header
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: isCompact ? 12 : 24,
                  ),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1160),
                      height: 72,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(0),
                        border: Border.all(color: AppTheme.border, width: 1),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: SizedBox(
                              height: isCompact ? 36 : 60,
                              child: Image.asset(
                                'assets/images/must.png',
                                fit: BoxFit.contain,
                                alignment: Alignment.centerLeft,
                              ),
                            ),
                          ),
                          SizedBox(width: isCompact ? 10 : 16),
                          LanguageSelector(compact: isCompact),
                          SizedBox(width: isCompact ? 10 : 16),
                          Flexible(
                            child: SizedBox(
                              height: isCompact ? 28 : 50,
                              child: Image.asset(
                                'assets/images/global.png',
                                fit: BoxFit.contain,
                                alignment: Alignment.centerRight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Centered auth card — fills remaining height and centers vertically
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
                      child: Center(
                        child: Container(
                          constraints: BoxConstraints(maxWidth: maxWidth),
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(0),
                            border: Border.all(color: AppTheme.border, width: 1),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.35),
                                blurRadius: 40,
                                spreadRadius: 0,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: child,
                        ),
                      ),
                    ),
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
