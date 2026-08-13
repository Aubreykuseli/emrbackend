// lib/presentation/screens/notifications_screen.dart
//
// The Notifications screen every role lands on from the top-nav bell
// (see notification_bell.dart / auth_widgets.dart's AuthenticatedShell).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/notification_model.dart';
import 'package:mustteach_emr/presentation/providers/notification_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final _scrollController = ScrollController();
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationProvider.notifier).loadFirstPage(unreadOnly: _unreadOnly);
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(notificationProvider.notifier).loadMore(unreadOnly: _unreadOnly);
    }
  }

  Future<void> _refresh() {
    return ref.read(notificationProvider.notifier).loadFirstPage(unreadOnly: _unreadOnly);
  }

  void _setUnreadOnly(bool value) {
    if (value == _unreadOnly) return;
    setState(() => _unreadOnly = value);
    ref.read(notificationProvider.notifier).loadFirstPage(unreadOnly: _unreadOnly);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationProvider);

    return AuthenticatedShell(
      activeNav: 'notifications',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildToolbar(context, state),
          const Divider(height: 1, thickness: 1),
          Expanded(child: _buildBody(context, state)),
        ],
      ),
    );
  }

  Widget _buildToolbar(BuildContext context, NotificationState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(
            AppStrings.t(ref, 'notificationsTitle'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 14),
          _FilterChip(
            label: AppStrings.t(ref, 'allNotificationsLabel'),
            selected: !_unreadOnly,
            onTap: () => _setUnreadOnly(false),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: AppStrings.t(ref, 'unreadOnlyLabel'),
            selected: _unreadOnly,
            onTap: () => _setUnreadOnly(true),
          ),
          const Spacer(),
          if (state.unreadCount > 0)
            TextButton.icon(
              onPressed: () async {
                await ref.read(notificationProvider.notifier).markAllRead();
              },
              icon: const Icon(Icons.done_all_rounded, size: 16),
              label: Text(AppStrings.t(ref, 'markAllReadLabel')),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, NotificationState state) {
    if (state.isLoading && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    AppStrings.t(ref, 'notificationsLoadFailed'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.inkMuted),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.notifications_off_outlined, size: 40, color: AppTheme.inkFaint),
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.t(ref, 'notificationsEmptyTitle'),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.t(ref, 'notificationsEmptyBody'),
                      style: const TextStyle(color: AppTheme.inkMuted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }
          final item = state.items[index];
          return _NotificationTile(
            notification: item,
            onTap: () async {
              if (!item.isRead) {
                await ref.read(notificationProvider.notifier).markRead(item.id);
              }
            },
            onDelete: () async {
              await ref.read(notificationProvider.notifier).deleteNotification(item.id);
              if (context.mounted) {
                AppAlert.toast(context, AppStrings.t(ref, 'deleteNotificationLabel'));
              }
            },
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryMuted : Colors.transparent,
          border: Border.all(color: selected ? AppTheme.primary : AppTheme.border, width: 1),
          borderRadius: BorderRadius.circular(0),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? AppTheme.primary : AppTheme.inkMuted,
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  Color get _severityColor {
    switch (notification.severity) {
      case NotificationSeverity.critical:
        return AppTheme.error;
      case NotificationSeverity.warning:
        return AppTheme.warning;
      default:
        return AppTheme.info;
    }
  }

  IconData get _severityIcon {
    switch (notification.severity) {
      case NotificationSeverity.critical:
        return Icons.error_rounded;
      case NotificationSeverity.warning:
        return Icons.warning_amber_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  String _relativeTime() {
    final diff = DateTime.now().difference(notification.createdAt);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    final d = notification.createdAt;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppTheme.errorMuted,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        color: AppTheme.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        child: InkWell(
          onTap: onTap,
          child: Container(
            color: notification.isRead ? Colors.transparent : AppTheme.primaryMuted.withOpacity(0.35),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6, right: 10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: notification.isRead ? Colors.transparent : AppTheme.primary,
                  ),
                ),
                Icon(_severityIcon, size: 18, color: _severityColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: notification.isRead ? FontWeight.w600 : FontWeight.w700,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notification.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _relativeTime(),
                      style: const TextStyle(fontSize: 11, color: AppTheme.inkFaint),
                    ),
                  ],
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
