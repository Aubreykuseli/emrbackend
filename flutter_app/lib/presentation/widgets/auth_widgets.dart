import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/navigation/nav_config.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/app_language.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/language_selector.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/notification_bell.dart';
import 'package:mustteach_emr/presentation/widgets/messages/message_icon.dart';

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
                  // ADDED (system-wide footer attribution): centered on
                  // every authenticated screen, since they all funnel
                  // through this one shared shell.
                  const _AttributionFooter(),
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
        AppRoutes.goToHomeWithInitialNav(context, key);
        return;
      case 'notifications':
        Navigator.of(context).pushNamed(AppRoutes.notifications);
        return;
      case 'messages':
        Navigator.of(context).pushNamed(AppRoutes.messages);
        return;
      case 'incidents':
        // FIX (incidents screen build-out): was falling into the
        // placeholder group above, same class of bug as
        // 'pharmacy'/'billing'/'theatre'/'audit'/'interop'/'reports'
        // before it. Now routes to the real IncidentsScreen.
        Navigator.of(context).pushNamed(AppRoutes.incidents);
        return;
      case 'pharmacy':
        // FIX (nav wiring audit): was falling into the placeholder group
        // above (goToHomeWithInitialNav), even though PharmacyScreen and
        // AppRoutes.pharmacy both exist. Now routes to the real screen.
        Navigator.of(context).pushNamed(AppRoutes.pharmacy);
        return;
      case 'billing':
        // FIX (nav wiring audit): same class of bug as 'pharmacy' above —
        // AppRoutes.billing already existed but the sidebar never used it.
        Navigator.of(context).pushNamed(AppRoutes.billing);
        return;
      case 'theatre':
        // FIX (nav wiring audit): same class of bug as 'pharmacy' above.
        Navigator.of(context).pushNamed(AppRoutes.theatre);
        return;
      case 'audit':
        // FIX (nav wiring audit): same class of bug as 'pharmacy' above.
        Navigator.of(context).pushNamed(AppRoutes.audit);
        return;
      case 'interop':
        // FIX (nav wiring audit): same class of bug as 'pharmacy' above.
        Navigator.of(context).pushNamed(AppRoutes.interop);
        return;
      case 'reports':
        // FIX (nav wiring audit): same class of bug as 'pharmacy' above.
        Navigator.of(context).pushNamed(AppRoutes.reports);
        return;
      case 'dialysis':
        // FIX (dialysis screen build-out): was falling into the
        // placeholder group above, same class of bug as
        // 'imaging'/'nursing'/'prescriptions' before it. Now routes to
        // the real DialysisScreen.
        Navigator.of(context).pushNamed(AppRoutes.dialysis);
        return;
      case 'imaging':
        // FIX (imaging screen build-out): was falling into the placeholder
        // group above, same class of bug as 'nursing'/'prescriptions'
        // before it. Now routes to the real ImagingScreen.
        Navigator.of(context).pushNamed(AppRoutes.imaging);
        return;
      case 'nursing':
        // FIX (nursing screen build-out): was falling into the placeholder
        // group above, same class of bug as 'prescriptions'/'laboratory'
        // before it. Now routes to the real NursingScreen.
        Navigator.of(context).pushNamed(AppRoutes.nursing);
        return;
      case 'prescriptions':
        // FIX (prescriptions screen build-out): was falling into the
        // placeholder group above (goToHomeWithInitialNav) — same class
        // of bug as 'laboratory'/'vitals'/'encounters' before it. Now
        // routes to the real PrescriptionsScreen.
        Navigator.of(context).pushNamed(AppRoutes.prescriptions);
        return;
      case 'laboratory':
        // FIX: was falling into the placeholder group above, same class of
        // bug as 'vitals'/'encounters' before it. Now routes to LaboratoryScreen.
        Navigator.of(context).pushNamed(AppRoutes.laboratory);
        return;
      case 'labResults':
        Navigator.of(context).pushNamed(AppRoutes.labResults);
        return;
      case 'vitals':
        // FIX: was falling into the placeholder group above, same class of
        // bug as 'encounters' before it. Now routes to VitalsScreen.
        Navigator.of(context).pushNamed(AppRoutes.vitals);
        return;
      case 'encounters':
        // FIX: was falling into the placeholder group above
        // (goToHomeWithInitialNav), which just highlighted the sidebar item
        // on the overview screen — same class of bug as 'emergency' and
        // 'icu' before them. Now routes to the real Encounters screen.
        Navigator.of(context).pushNamed(AppRoutes.encounters);
        return;
      case 'clinical-notes':
        // FIX: was falling into the placeholder group above
        // (goToHomeWithInitialNav) — same class of bug as 'emergency'
        // and 'icu' before them. Notes themselves live on a patient's
        // own Notes tab, but this screen is the entry point: the
        // cross-patient "pending my co-sign" queue plus a patient
        // search, so there's somewhere real to land before a patient
        // is already open.
        Navigator.of(context).pushNamed(AppRoutes.clinicalNotes);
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
      case 'emergency':
        // FIX: was falling into the placeholder group above
        // (goToHomeWithInitialNav), which just highlighted the sidebar
        // item on the overview screen — there was no real Emergency screen
        // to navigate to at all.
        Navigator.of(context).pushNamed(AppRoutes.emergency);
        return;
      case 'icu':
        // FIX: same as 'emergency' above — was a placeholder-only route.
        Navigator.of(context).pushNamed(AppRoutes.icu);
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
                  // FIX (notification bell wiring): NotificationBell already
                  // existed (bell icon + unread-count badge, navigates to
                  // AppRoutes.notifications) and NotificationsBootstrap was
                  // already polling in main.dart, but nothing actually put
                  // the bell in the shared header — so it never showed up
                  // on any screen. Dropped in here.
                  NotificationBell(compact: isMobile),
                  SizedBox(width: isMobile ? 6 : 10),
                  MessageIcon(compact: isMobile),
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

  Widget _buildSidebar(BuildContext context, WidgetRef ref, List<ModuleGroup> groups, UserModel? user) {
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
  final ModuleGroup group;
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
  final List<ModuleGroup> groups;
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

// FIX (RBAC audit): this file used to carry its own full copy of
// ModuleGroup/ModuleItem and the entire role->nav-item filter — a second,
// independently maintained implementation of the exact same logic in
// home_screen.dart. They drifted apart (e.g. this copy's 'patients' item
// was `return true` for every role, and 'appointments' was visible to
// any role that wasn't pharmacy/lab — including billing officers, data
// managers, governance officers, etc. — when the backend only allows
// receptionist/clinician/nurse/medical_director/admins). Since this is
// the copy that actually renders AuthenticatedShell's persistent
// sidebar/drawer on every screen in the app, that drift was the real,
// user-visible bug. Both copies are now replaced by the single shared
// navGroupsForRole() in core/navigation/nav_config.dart.
List<ModuleGroup> _navGroupsForRole(UserModel? user, AppLanguage language) {
  return navGroupsForRole(user, (key) => AppStrings.of(language, key));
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
                    child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1160),
                    child: Container(
                      // Without an explicit width, this Container only gets
                      // loose constraints from Center above and shrink-wraps
                      // to its Row's content size — so the Spacer below has
                      // no room to push the language selector/logo to the
                      // right, and they end up stranded mid-header instead
                      // of flush against the right edge.
                      width: double.infinity,
                      height: 72,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(0),
                        border: Border.all(color: AppTheme.border, width: 1),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // FIX ("language selector / logo stuck mid-header,
                          // not flush right"): this used to wrap both logos
                          // in `Flexible`, which made them compete with the
                          // Spacer below for the row's leftover space (three
                          // flex:1 widgets splitting it evenly) — each logo
                          // only used its own natural width out of its
                          // third, leaving empty space *after* it. That
                          // trailing empty space after the Global Solutions
                          // logo is exactly the gap that was showing up
                          // before the right edge. Using ConstrainedBox
                          // instead still protects against overflow on a
                          // very narrow screen, but doesn't grab any of the
                          // Spacer's space — so Spacer() alone now owns all
                          // the leftover width and pushes the language
                          // selector + logo flush against the right edge.
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 170),
                            child: SizedBox(
                              height: isCompact ? 36 : 60,
                              child: Image.asset(
                                'assets/images/must.png',
                                fit: BoxFit.contain,
                                alignment: Alignment.centerLeft,
                              ),
                            ),
                          ),
                          const Spacer(),
                          LanguageSelector(compact: isCompact),
                          SizedBox(width: isCompact ? 10 : 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 140),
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
                // ADDED (system-wide footer attribution): centered on
                // every pre-login screen (login, password reset, etc.)
                // that uses this shared shell. Light text since this
                // shell sits over the dark background image/overlay,
                // matching the header card's own styling above.
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: _AttributionFooter(light: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────
/// System-wide footer attribution — centered, used by both AuthenticatedShell
/// (every logged-in screen) and AuthShell (login/password-reset screens), so
/// it appears on every screen in the app from a single definition.
/// ─────────────────────────────────────────────────────────────────────────
class _AttributionFooter extends StatelessWidget {
  final bool light;
  const _AttributionFooter({this.light = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Text(
          'Developed by CyberNexus Team',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: light ? Colors.white.withOpacity(0.55) : AppTheme.inkFaint,
          ),
        ),
      ),
    );
  }
}
