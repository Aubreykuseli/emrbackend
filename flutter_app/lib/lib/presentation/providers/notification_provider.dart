// lib/presentation/providers/notification_provider.dart
//
// Bell icon + Notifications screen state. Deliberately NOT part of the
// offline-first sync engine (SyncService/pending_mutations) — notifications
// are server-authoritative, ephemeral, and there's nothing meaningful to
// queue offline (you can't "mark as read" a notification you can't see
// yet), so this is a plain online API client + a lightweight poll timer,
// same shape as SyncService/SyncBootstrap in sync_service_provider.dart /
// sync_status_chip.dart but without the local DB or mutation ledger.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/models/notification_model.dart';
import 'package:mustteach_emr/data/repositories/notification_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return NotificationRepositoryImpl(apiClient: apiClient);
});

class NotificationState {
  final int unreadCount;
  final List<NotificationModel> items;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;

  const NotificationState({
    this.unreadCount = 0,
    this.items = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
  });

  NotificationState copyWith({
    int? unreadCount,
    List<NotificationModel>? items,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    bool clearError = false,
    String? error,
  }) {
    return NotificationState(
      unreadCount: unreadCount ?? this.unreadCount,
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Polling interval for the unread-count badge. 45s balances "feels live"
/// against not hammering the API — there's no realtime/websocket channel
/// in this codebase to push notifications instead (see sync_service.dart's
/// own 5-minute periodic pull for the closest existing precedent).
const _pollInterval = Duration(seconds: 45);

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationRepository _repository;
  Timer? _pollTimer;
  int _page = 1;
  static const _pageSize = 20;

  NotificationNotifier(this._repository) : super(const NotificationState());

  /// Starts background polling of the unread count. Safe to call more than
  /// once — only the first call actually starts a timer. Mirrors
  /// SyncService.start()/SyncBootstrap's "start exactly once" contract.
  void start() {
    if (_pollTimer != null) return;
    refreshUnreadCount();
    _pollTimer = Timer.periodic(_pollInterval, (_) => refreshUnreadCount());
  }

  Future<void> refreshUnreadCount() async {
    try {
      final count = await _repository.getUnreadCount();
      if (!mounted) return;
      state = state.copyWith(unreadCount: count, clearError: true);
    } catch (_) {
      // Silent — this runs unattended in the background every 45s; a
      // transient network blip shouldn't surface an error banner nobody's
      // looking at. The Notifications screen's own load surfaces real
      // errors when the user actually opens it.
    }
  }

  /// Loads the first page — call when the Notifications screen opens or is
  /// pulled-to-refresh.
  Future<void> loadFirstPage({bool unreadOnly = false}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    _page = 1;
    try {
      final result = await _repository.listNotifications(
        page: _page,
        limit: _pageSize,
        unreadOnly: unreadOnly,
      );
      state = state.copyWith(
        items: result.notifications,
        isLoading: false,
        hasMore: _page < result.totalPages,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore({bool unreadOnly = false}) async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    final nextPage = _page + 1;
    try {
      final result = await _repository.listNotifications(
        page: nextPage,
        limit: _pageSize,
        unreadOnly: unreadOnly,
      );
      _page = nextPage;
      state = state.copyWith(
        items: [...state.items, ...result.notifications],
        isLoadingMore: false,
        hasMore: _page < result.totalPages,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  Future<void> markRead(String id) async {
    // Optimistic — the whole point of the bell badge is to feel instant.
    final updated = state.items
        .map((n) => n.id == id ? n.copyWith(isRead: true, readAt: DateTime.now()) : n)
        .toList();
    final wasUnread = state.items.any((n) => n.id == id && !n.isRead);
    state = state.copyWith(
      items: updated,
      unreadCount: wasUnread ? (state.unreadCount - 1).clamp(0, 1 << 30) : state.unreadCount,
    );
    try {
      await _repository.markRead(id);
    } catch (_) {
      // Reconcile with the server rather than leaving a stale optimistic
      // badge count if the request actually failed.
      await refreshUnreadCount();
    }
  }

  Future<void> markAllRead() async {
    final updated = state.items.map((n) => n.copyWith(isRead: true, readAt: DateTime.now())).toList();
    state = state.copyWith(items: updated, unreadCount: 0);
    try {
      await _repository.markAllRead();
    } catch (_) {
      await refreshUnreadCount();
    }
  }

  Future<void> deleteNotification(String id) async {
    final wasUnread = state.items.any((n) => n.id == id && !n.isRead);
    state = state.copyWith(
      items: state.items.where((n) => n.id != id).toList(),
      unreadCount: wasUnread ? (state.unreadCount - 1).clamp(0, 1 << 30) : state.unreadCount,
    );
    try {
      await _repository.deleteNotification(id);
    } catch (_) {
      await refreshUnreadCount();
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}

final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  final notifier = NotificationNotifier(repository);

  // Same "logged-out -> logged-in kicks an immediate refresh" pattern as
  // syncServiceProvider — plus stop-and-clear on logout so the bell
  // doesn't briefly show the previous user's stale unread count.
  String? previousUserId = ref.read(authProvider).user?.id;
  ref.listen(authProvider, (previous, next) {
    final newUserId = next.user?.id;
    if (previousUserId == null && newUserId != null) {
      notifier.refreshUnreadCount();
    } else if (previousUserId != null && newUserId == null) {
      notifier.state = const NotificationState();
    }
    previousUserId = newUserId;
  });

  return notifier;
});

/// Convenience provider the bell badge watches directly, so it doesn't
/// rebuild on every NotificationState field change (list loads, etc.) —
/// only when the count itself changes.
final unreadNotificationCountProvider = Provider<int>((ref) {
  return ref.watch(notificationProvider.select((s) => s.unreadCount));
});

/// Starts NotificationNotifier's background poll exactly once per app
/// launch — same role as SyncBootstrap for SyncService. Wrap the app in
/// this alongside SyncBootstrap (see main.dart).
class NotificationsBootstrap extends ConsumerStatefulWidget {
  final Widget child;
  const NotificationsBootstrap({super.key, required this.child});

  @override
  ConsumerState<NotificationsBootstrap> createState() => _NotificationsBootstrapState();
}

class _NotificationsBootstrapState extends ConsumerState<NotificationsBootstrap> {
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(notificationProvider.notifier).start();
      });
    }
    return widget.child;
  }
}
