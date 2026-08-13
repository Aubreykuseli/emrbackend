// lib/presentation/providers/message_provider.dart
//
// Message icon (header) + Messages inbox + chat thread state. Same shape
// as notification_provider.dart: a plain online API client with a poll
// timer rather than a websocket, since there's no realtime channel in
// this codebase. Unread badge polls every 45s (matches the bell); an
// open chat thread polls faster (every 5s) so a conversation feels
// reasonably live while you're actually looking at it.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/models/message_model.dart';
import 'package:mustteach_emr/data/repositories/message_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';

final messageRepositoryProvider = Provider<MessageRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MessageRepositoryImpl(apiClient: apiClient);
});

const _unreadPollInterval = Duration(seconds: 45);
const _threadPollInterval = Duration(seconds: 5);

// ─────────────────────────────────────────────────────────────────────
// Unread badge (header icon)
// ─────────────────────────────────────────────────────────────────────

class MessagesUnreadNotifier extends StateNotifier<int> {
  final MessageRepository _repository;
  Timer? _pollTimer;

  MessagesUnreadNotifier(this._repository) : super(0);

  void start() {
    if (_pollTimer != null) return;
    refresh();
    _pollTimer = Timer.periodic(_unreadPollInterval, (_) => refresh());
  }

  Future<void> refresh() async {
    try {
      final count = await _repository.getUnreadCount();
      if (!mounted) return;
      state = count;
    } catch (_) {
      // Silent — background poll, same rationale as NotificationNotifier.
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}

final messagesUnreadProvider = StateNotifierProvider<MessagesUnreadNotifier, int>((ref) {
  final repository = ref.watch(messageRepositoryProvider);
  final notifier = MessagesUnreadNotifier(repository);

  String? previousUserId = ref.read(authProvider).user?.id;
  ref.listen(authProvider, (previous, next) {
    final newUserId = next.user?.id;
    if (previousUserId == null && newUserId != null) {
      notifier.refresh();
    } else if (previousUserId != null && newUserId == null) {
      notifier.state = 0;
    }
    previousUserId = newUserId;
  });

  return notifier;
});

/// Starts the unread-count poll exactly once per app launch — wrap the
/// app in this alongside NotificationsBootstrap (see main.dart).
class MessagesBootstrap extends ConsumerStatefulWidget {
  final Widget child;
  const MessagesBootstrap({super.key, required this.child});

  @override
  ConsumerState<MessagesBootstrap> createState() => _MessagesBootstrapState();
}

class _MessagesBootstrapState extends ConsumerState<MessagesBootstrap> {
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(messagesUnreadProvider.notifier).start();
      });
    }
    return widget.child;
  }
}

// ─────────────────────────────────────────────────────────────────────
// Inbox (conversation list)
// ─────────────────────────────────────────────────────────────────────

class InboxState {
  final List<ConversationSummary> conversations;
  final bool isLoading;
  final String? error;

  const InboxState({this.conversations = const [], this.isLoading = false, this.error});

  InboxState copyWith({List<ConversationSummary>? conversations, bool? isLoading, bool clearError = false, String? error}) {
    return InboxState(
      conversations: conversations ?? this.conversations,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class InboxNotifier extends StateNotifier<InboxState> {
  final MessageRepository _repository;
  final Ref _ref;

  InboxNotifier(this._repository, this._ref) : super(const InboxState());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final conversations = await _repository.listConversations();
      state = state.copyWith(conversations: conversations, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markRead(String conversationId) async {
    final updated = state.conversations
        .map((c) => c.id == conversationId
            ? ConversationSummary(
                id: c.id,
                type: c.type,
                title: c.title,
                lastMessageAt: c.lastMessageAt,
                lastMessagePreview: c.lastMessagePreview,
                unreadCount: 0,
                isMuted: c.isMuted,
                isOwner: c.isOwner,
                participantCount: c.participantCount,
                otherParticipants: c.otherParticipants,
              )
            : c)
        .toList();
    state = state.copyWith(conversations: updated);
    try {
      await _repository.markConversationRead(conversationId);
      _ref.read(messagesUnreadProvider.notifier).refresh();
    } catch (_) {
      await load();
    }
  }
}

final inboxProvider = StateNotifierProvider<InboxNotifier, InboxState>((ref) {
  return InboxNotifier(ref.watch(messageRepositoryProvider), ref);
});

// ─────────────────────────────────────────────────────────────────────
// Chat thread (one open conversation)
// ─────────────────────────────────────────────────────────────────────

class ThreadState {
  final List<MessageModel> messages;
  final ConversationDetail? conversation;
  final bool isLoading;
  final bool isSending;
  final String? error;

  const ThreadState({
    this.messages = const [],
    this.conversation,
    this.isLoading = false,
    this.isSending = false,
    this.error,
  });

  ThreadState copyWith({
    List<MessageModel>? messages,
    ConversationDetail? conversation,
    bool? isLoading,
    bool? isSending,
    bool clearError = false,
    String? error,
  }) {
    return ThreadState(
      messages: messages ?? this.messages,
      conversation: conversation ?? this.conversation,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ThreadNotifier extends StateNotifier<ThreadState> {
  final MessageRepository _repository;
  final String conversationId;
  final Ref _ref;
  Timer? _pollTimer;

  ThreadNotifier(this._repository, this.conversationId, this._ref) : super(const ThreadState());

  Future<void> load({bool silent = false}) async {
    if (!silent) state = state.copyWith(isLoading: true, clearError: true);
    try {
      final page = await _repository.listMessages(conversationId, page: 1);
      state = state.copyWith(messages: page.messages, conversation: page.conversation, isLoading: false);
      _ref.read(messagesUnreadProvider.notifier).refresh();
    } catch (e) {
      if (!silent) state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Polls for new messages while the thread screen is open. Cheap re-fetch
  /// of page 1 — this app's threads aren't high-volume enough to need a
  /// delta/since-cursor endpoint.
  void startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(_threadPollInterval, (_) => load(silent: true));
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<bool> send(String body) async {
    if (body.trim().isEmpty) return false;
    state = state.copyWith(isSending: true, clearError: true);
    try {
      final message = await _repository.sendMessage(conversationId, body.trim());
      state = state.copyWith(messages: [...state.messages, message], isSending: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSending: false, error: e.toString());
      return false;
    }
  }

  Future<void> deleteMessage(String messageId) async {
    final updated = state.messages
        .map((m) => m.id == messageId
            ? MessageModel(
                id: m.id,
                conversationId: m.conversationId,
                senderId: m.senderId,
                senderName: m.senderName,
                senderRole: m.senderRole,
                body: null,
                isDeleted: true,
                isMine: m.isMine,
                editedAt: m.editedAt,
                createdAt: m.createdAt,
              )
            : m)
        .toList();
    state = state.copyWith(messages: updated);
    try {
      await _repository.deleteMessage(messageId);
    } catch (_) {
      await load(silent: true);
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}

final threadProvider = StateNotifierProvider.autoDispose.family<ThreadNotifier, ThreadState, String>(
  (ref, conversationId) {
    return ThreadNotifier(ref.watch(messageRepositoryProvider), conversationId, ref);
  },
);

// ─────────────────────────────────────────────────────────────────────
// Directory (recipient picker) — one-shot fetch, not persisted state.
// ─────────────────────────────────────────────────────────────────────

final directorySearchProvider = FutureProvider.autoDispose.family<List<DirectoryUser>, String>((ref, search) async {
  final repository = ref.watch(messageRepositoryProvider);
  return repository.getDirectory(search: search.isEmpty ? null : search);
});
