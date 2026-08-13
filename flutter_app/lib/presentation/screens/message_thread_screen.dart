// lib/presentation/screens/message_thread_screen.dart
//
// One open conversation — direct, group, or a read-only broadcast.
// Polls for new messages every 5s while open (see ThreadNotifier), same
// "no websocket, poll instead" approach as the rest of this codebase.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/message_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/message_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

class MessageThreadScreen extends ConsumerStatefulWidget {
  final String conversationId;
  final String? title;

  const MessageThreadScreen({super.key, required this.conversationId, this.title});

  @override
  ConsumerState<MessageThreadScreen> createState() => _MessageThreadScreenState();
}

class _MessageThreadScreenState extends ConsumerState<MessageThreadScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(threadProvider(widget.conversationId).notifier).load();
      ref.read(threadProvider(widget.conversationId).notifier).startPolling();
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    ref.read(threadProvider(widget.conversationId).notifier).stopPolling();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send() async {
    final text = _inputController.text;
    if (text.trim().isEmpty) return;
    _inputController.clear();
    final ok = await ref.read(threadProvider(widget.conversationId).notifier).send(text);
    if (ok) {
      _scrollToBottom();
    } else if (mounted) {
      final error = ref.read(threadProvider(widget.conversationId)).error;
      AppAlert.toast(context, error ?? 'Failed to send');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(threadProvider(widget.conversationId));
    final myId = ref.watch(authProvider).user?.id;
    final conversation = state.conversation;
    final canPost = conversation?.canPost ?? true;
    final isBroadcast = conversation?.type == ConversationType.broadcast;

    return AuthenticatedShell(
      activeNav: 'messages',
      child: Column(
        children: [
          _buildThreadHeader(context, conversation),
          if (isBroadcast)
            Container(
              width: double.infinity,
              color: AppTheme.warningMuted,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.campaign_rounded, size: 16, color: AppTheme.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.t(ref, 'broadcastReadOnlyNotice'),
                      style: const TextStyle(fontSize: 12, color: AppTheme.warning, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: state.isLoading && state.messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    itemCount: state.messages.length,
                    itemBuilder: (context, index) {
                      final msg = state.messages[index];
                      final isMine = msg.senderId == myId || msg.isMine;
                      return _MessageBubble(
                        message: msg,
                        isMine: isMine,
                        showSender: conversation?.type != ConversationType.direct,
                        onDelete: isMine && !msg.isDeleted
                            ? () => _confirmDelete(context, msg.id)
                            : null,
                      );
                    },
                  ),
          ),
          if (canPost) _buildInputBar() else const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildThreadHeader(BuildContext context, ConversationDetail? conversation) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 16, 14),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            tooltip: AppStrings.t(ref, 'back'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              conversation?.title?.isNotEmpty == true ? conversation!.title! : (widget.title ?? ''),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (conversation?.type == ConversationType.group)
            IconButton(
              icon: const Icon(Icons.exit_to_app_rounded),
              tooltip: AppStrings.t(ref, 'leaveGroupAction'),
              onPressed: () => _confirmLeave(context),
            ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    final state = ref.watch(threadProvider(widget.conversationId));
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inputController,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: AppStrings.t(ref, 'typeMessageHint'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(0)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: state.isSending ? null : _send,
              style: IconButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
              icon: state.isSending
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white),
                    )
                  : const Icon(Icons.send_rounded, color: AppTheme.white, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String messageId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(AppStrings.t(ref, 'deleteMessageAction')),
        content: Text(AppStrings.t(ref, 'deleteMessageConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ref.read(threadProvider(widget.conversationId).notifier).deleteMessage(messageId);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: Text(AppStrings.t(ref, 'deleteMessageAction')),
          ),
        ],
      ),
    );
  }

  void _confirmLeave(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(AppStrings.t(ref, 'leaveGroupAction')),
        content: Text(AppStrings.t(ref, 'leaveGroupConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await ref.read(messageRepositoryProvider).leaveConversation(widget.conversationId);
              ref.read(inboxProvider.notifier).load();
              if (context.mounted) Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: Text(AppStrings.t(ref, 'leaveGroupAction')),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMine;
  final bool showSender;
  final VoidCallback? onDelete;

  const _MessageBubble({
    required this.message,
    required this.isMine,
    required this.showSender,
    this.onDelete,
  });

  String _time() {
    final d = message.createdAt;
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isMine ? AppTheme.primary : AppTheme.surface;
    final textColor = isMine ? AppTheme.white : AppTheme.ink;

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: bubbleColor,
        border: isMine ? null : Border.all(color: AppTheme.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showSender && !isMine && message.senderName != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                message.senderName!,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primary),
              ),
            ),
          Text(
            message.isDeleted ? '[deleted]' : (message.body ?? ''),
            style: TextStyle(
              fontSize: 13.5,
              color: message.isDeleted ? (isMine ? AppTheme.white.withOpacity(0.7) : AppTheme.inkFaint) : textColor,
              fontStyle: message.isDeleted ? FontStyle.italic : FontStyle.normal,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _time(),
            style: TextStyle(fontSize: 10, color: isMine ? AppTheme.white.withOpacity(0.7) : AppTheme.inkFaint),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (onDelete != null)
            GestureDetector(
              onLongPress: onDelete,
              child: bubble,
            )
          else
            bubble,
        ],
      ),
    );
  }
}
