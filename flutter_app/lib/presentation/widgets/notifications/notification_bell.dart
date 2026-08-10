// lib/presentation/widgets/notifications/notification_bell.dart
//
// Top-nav bell icon + unread counter badge. Lives inside
// AuthenticatedShell's shared header (auth_widgets.dart), so it appears
// on every screen for every role without each screen wiring it in itself.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/presentation/providers/notification_provider.dart';

class NotificationBell extends ConsumerWidget {
  final bool compact;
  const NotificationBell({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final size = compact ? 34.0 : 36.0;

    return Semantics(
      label: AppStrings.t(ref, 'notificationsTooltip'),
      button: true,
      child: Tooltip(
        message: AppStrings.t(ref, 'notificationsTooltip'),
        child: InkWell(
          borderRadius: BorderRadius.circular(0),
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(
                  unreadCount > 0 ? Icons.notifications_rounded : Icons.notifications_none_rounded,
                  color: AppTheme.ink,
                  size: compact ? 20 : 22,
                ),
                if (unreadCount > 0)
                  Positioned(
                    top: compact ? 3 : 4,
                    right: compact ? 3 : 4,
                    child: _UnreadBadge(count: unreadCount),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  final int count;
  const _UnreadBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : count.toString();
    return Container(
      constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: AppTheme.error,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.surface, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.white,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}
