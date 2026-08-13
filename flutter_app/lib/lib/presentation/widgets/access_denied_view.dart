import 'package:flutter/material.dart';
import 'package:mustteach_emr/config/theme.dart';

/// Screen-level RBAC guard content.
///
/// FIX (RBAC audit): the backend already blocks unauthorized requests with
/// a 403 (that's the real security boundary — this widget changes
/// nothing about what data reaches the client). But before this, a screen
/// reached via direct navigation/deep-link by a role that shouldn't see it
/// (e.g. a receptionist opening /admin/users) would fire its API call,
/// get the 403, and land on a blank or half-broken list/error state with
/// no explanation.
///
/// Screens should check the relevant `RolePermissions.can...` helper
/// (the same one used to hide the nav item in home_screen.dart) *before*
/// dispatching their data-loading call, and render this instead of the
/// real screen body when it fails. This is UX/defense-in-depth only —
/// it must never be the only thing standing between a role and data it
/// shouldn't see.
///
/// Usage inside a screen's build():
/// ```dart
/// if (!RolePermissions.canListUsers(authState.user?.role)) {
///   return AuthenticatedShell(
///     activeNav: 'admin',
///     child: const AccessDeniedView(
///       message: 'You do not have permission to view user accounts.',
///     ),
///   );
/// }
/// ```
class AccessDeniedView extends StatelessWidget {
  final String message;
  final String title;

  const AccessDeniedView({
    super.key,
    this.title = 'Access restricted',
    this.message = 'You do not have permission to view this page.',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.mustRed.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: 32,
                  color: AppTheme.mustRed,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black.withOpacity(0.6),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'If you believe this is a mistake, contact your system administrator.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black.withOpacity(0.45),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
