// lib/presentation/screens/messages_screen.dart
//
// The Messages inbox every role lands on from the top-nav message icon
// (see message_icon.dart / auth_widgets.dart's AuthenticatedShell).
// Mirrors notifications_screen.dart's structure: toolbar + list, pull to
// refresh, swipe actions — but each row opens a full chat thread instead
// of just marking something read.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/message_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/message_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

class MessagesScreen extends ConsumerStatefulWidget {
  const MessagesScreen({super.key});

  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(inboxProvider.notifier).load();
    });
  }

  Future<void> _refresh() => ref.read(inboxProvider.notifier).load();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(inboxProvider);
    final role = ref.watch(authProvider).user?.role;
    final canBroadcast = RolePermissions.canBroadcastMessages(role);

    final visible = _unreadOnly
        ? state.conversations.where((c) => c.unreadCount > 0).toList()
        : state.conversations;

    return AuthenticatedShell(
      activeNav: 'messages',
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildToolbar(context),
              const Divider(height: 1, thickness: 1),
              Expanded(child: _buildBody(context, state, visible)),
            ],
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: _ComposeFab(canBroadcast: canBroadcast),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(
            AppStrings.t(ref, 'messagesTitle'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 14),
          _FilterChip(
            label: AppStrings.t(ref, 'allMessagesLabel'),
            selected: !_unreadOnly,
            onTap: () => setState(() => _unreadOnly = false),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: AppStrings.t(ref, 'unreadOnlyMessagesLabel'),
            selected: _unreadOnly,
            onTap: () => setState(() => _unreadOnly = true),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, InboxState state, List<ConversationSummary> visible) {
    if (state.isLoading && state.conversations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.conversations.isEmpty) {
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
                    AppStrings.t(ref, 'messagesLoadFailed'),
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

    if (visible.isEmpty) {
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
                    const Icon(Icons.mail_outline_rounded, size: 40, color: AppTheme.inkFaint),
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.t(ref, 'messagesEmptyTitle'),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        AppStrings.t(ref, 'messagesEmptyBody'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.inkMuted, fontSize: 12.5),
                      ),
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
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: visible.length,
        separatorBuilder: (_, __) => const SizedBox(height: 1),
        itemBuilder: (context, index) {
          final item = visible[index];
          return _ConversationTile(
            conversation: item,
            onTap: () {
              if (item.unreadCount > 0) {
                ref.read(inboxProvider.notifier).markRead(item.id);
              }
              AppRoutes.goToMessageThread(context, conversationId: item.id, title: item.title);
            },
            onMarkRead: item.unreadCount > 0
                ? () async {
                    await ref.read(inboxProvider.notifier).markRead(item.id);
                    if (context.mounted) {
                      AppAlert.toast(context, AppStrings.t(ref, 'markConversationReadAction'));
                    }
                  }
                : null,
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

class _ConversationTile extends StatelessWidget {
  final ConversationSummary conversation;
  final VoidCallback onTap;
  final VoidCallback? onMarkRead;

  const _ConversationTile({required this.conversation, required this.onTap, this.onMarkRead});

  IconData get _typeIcon {
    switch (conversation.type) {
      case ConversationType.broadcast:
        return Icons.campaign_rounded;
      case ConversationType.group:
        return Icons.groups_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  Color get _typeColor {
    switch (conversation.type) {
      case ConversationType.broadcast:
        return AppTheme.warning;
      case ConversationType.group:
        return AppTheme.accent;
      default:
        return AppTheme.primary;
    }
  }

  String _relativeTime() {
    final at = conversation.lastMessageAt;
    if (at == null) return '';
    final diff = DateTime.now().difference(at);
    if (diff.inSeconds < 60) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${at.year}-${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final unread = conversation.unreadCount > 0;
    final content = Container(
      color: unread ? AppTheme.primaryMuted.withOpacity(0.35) : AppTheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: _typeColor.withOpacity(0.12), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Icon(_typeIcon, size: 18, color: _typeColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        conversation.title.isEmpty ? '—' : conversation.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                          color: AppTheme.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(_relativeTime(), style: const TextStyle(fontSize: 11, color: AppTheme.inkFaint)),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  conversation.lastMessagePreview ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                ),
              ],
            ),
          ),
          if (unread) ...[
            const SizedBox(width: 8),
            Container(
              constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: Text(
                conversation.unreadCount > 99 ? '99+' : '${conversation.unreadCount}',
                style: const TextStyle(color: AppTheme.white, fontSize: 10.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );

    if (onMarkRead == null) {
      return InkWell(onTap: onTap, child: content);
    }

    return Dismissible(
      key: ValueKey(conversation.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onMarkRead?.call();
        return false;
      },
      background: Container(
        color: AppTheme.primaryMuted,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.done_all_rounded, color: AppTheme.primary),
      ),
      child: InkWell(onTap: onTap, child: content),
    );
  }
}

class _ComposeFab extends ConsumerWidget {
  final bool canBroadcast;
  const _ComposeFab({required this.canBroadcast});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FloatingActionButton.extended(
      backgroundColor: AppTheme.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      icon: const Icon(Icons.edit_rounded, color: AppTheme.white),
      label: Text(AppStrings.t(ref, 'newMessageAction'), style: const TextStyle(color: AppTheme.white)),
      onPressed: () => _showComposeSheet(context, ref, canBroadcast),
    );
  }

  void _showComposeSheet(BuildContext context, WidgetRef ref, bool canBroadcast) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (sheetContext) => _ComposeSheet(canBroadcast: canBroadcast),
    );
  }
}

class _ComposeSheet extends ConsumerStatefulWidget {
  final bool canBroadcast;
  const _ComposeSheet({required this.canBroadcast});

  @override
  ConsumerState<_ComposeSheet> createState() => _ComposeSheetState();
}

class _ComposeSheetState extends ConsumerState<_ComposeSheet> {
  bool _isGroup = false;
  final _searchController = TextEditingController();
  String _search = '';
  final Map<String, DirectoryUser> _selected = {};
  final _titleController = TextEditingController();
  bool _isCreating = false;

  @override
  void dispose() {
    _searchController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selected.isEmpty) return;
    if (_isGroup && _titleController.text.trim().isEmpty) return;
    setState(() => _isCreating = true);
    try {
      final id = await ref.read(messageRepositoryProvider).createConversation(
            type: _isGroup ? ConversationType.group : ConversationType.direct,
            participantIds: _selected.keys.toList(),
            title: _isGroup ? _titleController.text.trim() : null,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      ref.read(inboxProvider.notifier).load();
      AppRoutes.goToMessageThread(
        context,
        conversationId: id,
        title: _isGroup ? _titleController.text.trim() : _selected.values.first.fullName,
      );
    } catch (e) {
      setState(() => _isCreating = false);
      if (mounted) AppAlert.toast(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final directoryAsync = ref.watch(directorySearchProvider(_search));

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isGroup ? AppStrings.t(ref, 'newGroupAction') : AppStrings.t(ref, 'newMessageAction'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (widget.canBroadcast)
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          AppRoutes.goToBroadcastCompose(context);
                        },
                        icon: const Icon(Icons.campaign_outlined, size: 16),
                        label: Text(AppStrings.t(ref, 'newBroadcastAction')),
                        style: TextButton.styleFrom(foregroundColor: AppTheme.warning),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(AppStrings.t(ref, 'directMessageLabel')),
                      selected: !_isGroup,
                      onSelected: (_) => setState(() => _isGroup = false),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(AppStrings.t(ref, 'groupLabel')),
                      selected: _isGroup,
                      onSelected: (_) => setState(() => _isGroup = true),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    ),
                  ],
                ),
              ),
              if (_isGroup)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'groupTitleHint'),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(0)),
                      isDense: true,
                    ),
                  ),
                ),
              if (_selected.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _selected.values
                        .map((u) => Chip(
                              label: Text(u.fullName, style: const TextStyle(fontSize: 12)),
                              onDeleted: () => setState(() => _selected.remove(u.id)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                            ))
                        .toList(),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: AppStrings.t(ref, 'searchPeopleHint'),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(0)),
                    isDense: true,
                  ),
                ),
              ),
              Expanded(
                child: directoryAsync.when(
                  data: (users) => ListView.builder(
                    controller: scrollController,
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];
                      final isSelected = _selected.containsKey(user.id);
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryMuted,
                          child: Text(
                            user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
                            style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700),
                          ),
                        ),
                        title: Text(user.fullName, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                        subtitle: Text(user.role, style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted)),
                        trailing: isSelected ? const Icon(Icons.check_circle, color: AppTheme.primary) : null,
                        onTap: () {
                          setState(() {
                            if (!_isGroup) _selected.clear();
                            if (isSelected) {
                              _selected.remove(user.id);
                            } else {
                              _selected[user.id] = user;
                            }
                          });
                          if (!_isGroup && !isSelected) _submit();
                        },
                      );
                    },
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text(e.toString(), style: const TextStyle(color: AppTheme.error))),
                ),
              ),
              if (_isGroup)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selected.length >= 2 && !_isCreating ? _submit : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _isCreating
                          ? const SizedBox(
                              width: 18, height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white),
                            )
                          : Text(AppStrings.t(ref, 'createGroupAction'), style: const TextStyle(color: AppTheme.white)),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
