import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/data/models/clinical_note_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/clinical_note_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/clinical_note_status_badge.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

/// Single clinical note — view for a submitted/cosigned/final note,
/// editable form for a draft (author only), with a comment thread and
/// (for eligible roles) a co-sign action.
class ClinicalNoteDetailScreen extends ConsumerStatefulWidget {
  final String noteId;
  const ClinicalNoteDetailScreen({super.key, required this.noteId});

  @override
  ConsumerState<ClinicalNoteDetailScreen> createState() => _ClinicalNoteDetailScreenState();
}

class _ClinicalNoteDetailScreenState extends ConsumerState<ClinicalNoteDetailScreen> {
  final _contentController = TextEditingController();
  final _assessmentController = TextEditingController();
  final _planController = TextEditingController();
  final _commentController = TextEditingController();
  bool _hydrated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _contentController.dispose();
    _assessmentController.dispose();
    _planController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await ref.read(clinicalNoteDetailProvider(widget.noteId).notifier).load();
    final note = ref.read(clinicalNoteDetailProvider(widget.noteId)).note;
    if (note != null && !_hydrated) {
      _contentController.text = note.content ?? '';
      _assessmentController.text = note.assessment ?? '';
      _planController.text = note.plan ?? '';
      _hydrated = true;
    }
  }

  Future<void> _saveDraft() async {
    if (_contentController.text.trim().isEmpty &&
        _assessmentController.text.trim().isEmpty &&
        _planController.text.trim().isEmpty) {
      AppAlert.error(context, AppStrings.t(ref, 'noteContentRequiredError'));
      return;
    }
    final ok = await ref.read(clinicalNoteDetailProvider(widget.noteId).notifier).saveDraft(
          content: _contentController.text.trim(),
          assessment: _assessmentController.text.trim(),
          plan: _planController.text.trim(),
        );
    if (!mounted) return;
    if (ok) {
      AppAlert.success(context, AppStrings.t(ref, 'save'));
    } else {
      final err = ref.read(clinicalNoteDetailProvider(widget.noteId)).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  Future<void> _submit(bool requiresCosign) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(AppStrings.t(ref, 'submitNoteAction')),
        content: Text(
          requiresCosign ? AppStrings.t(ref, 'submitNoteConfirmStudent') : AppStrings.t(ref, 'submitNoteConfirmFinal'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(AppStrings.t(ref, 'cancel'))),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
            child: Text(AppStrings.t(ref, 'submitNoteAction')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    // Save any unsaved edits first so submit doesn't silently drop them.
    await ref.read(clinicalNoteDetailProvider(widget.noteId).notifier).saveDraft(
          content: _contentController.text.trim(),
          assessment: _assessmentController.text.trim(),
          plan: _planController.text.trim(),
        );
    final ok = await ref.read(clinicalNoteDetailProvider(widget.noteId).notifier).submit();
    if (!mounted) return;
    if (!ok) {
      final err = ref.read(clinicalNoteDetailProvider(widget.noteId)).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  Future<void> _openCosignDialog() async {
    final commentController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(AppStrings.t(ref, 'cosignDialogTitle')),
        content: TextField(
          controller: commentController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: AppStrings.t(ref, 'cosignCommentHint'),
            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(AppStrings.t(ref, 'cancel'))),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.success,
              foregroundColor: AppTheme.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
            child: Text(AppStrings.t(ref, 'cosignAction')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await ref
        .read(clinicalNoteDetailProvider(widget.noteId).notifier)
        .cosign(comment: commentController.text.trim().isEmpty ? null : commentController.text.trim());
    if (!mounted) return;
    if (!ok) {
      final err = ref.read(clinicalNoteDetailProvider(widget.noteId)).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  Future<void> _addComment() async {
    final body = _commentController.text.trim();
    if (body.isEmpty) return;
    final ok = await ref.read(clinicalNoteDetailProvider(widget.noteId).notifier).addComment(body);
    if (ok) {
      _commentController.clear();
    } else if (mounted) {
      final err = ref.read(clinicalNoteDetailProvider(widget.noteId)).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(clinicalNoteDetailProvider(widget.noteId));
    final user = ref.watch(authProvider).user;
    final note = state.note;

    return AuthenticatedShell(
      activeNav: 'clinical-notes',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: state.isLoading && note == null
                ? const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 60), child: CircularProgressIndicator()))
                : note == null
                    ? const SizedBox.shrink()
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildHeaderCard(note, user, state),
                            const SizedBox(height: 12),
                            _buildContentCard(note, user),
                            const SizedBox(height: 12),
                            _buildCommentsCard(note),
                          ],
                        ),
                      ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(ClinicalNoteModel note, UserModel? user, ClinicalNoteDetailState state) {
    final isAuthor = note.authorId == user?.id;
    final canEdit = note.isDraft && isAuthor;
    final canSubmit = note.isDraft && isAuthor;
    final canCosign = note.isPendingCosign && RolePermissions.canCosignClinicalNote(user?.role) && !isAuthor;

    return Container(
      decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: AppTheme.border)),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  note.noteType.toString().replaceAll('_', ' '),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              ClinicalNoteStatusBadge(status: note.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${AppStrings.t(ref, 'authorLabel')}: ${note.authorName ?? note.authorId} (${note.authorRole})'
            '${note.createdAt != null ? ' · ' + note.createdAt.toFormattedString('dd MMM yyyy, HH:mm') : ''}',
            style: const TextStyle(color: AppTheme.inkMuted, fontSize: 12.5),
          ),
          if (note.cosignedByName != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${AppStrings.t(ref, 'cosignedByLabel')}: ${note.cosignedByName}'
                '${note.signedAt != null ? ' · ' + note.signedAt!.toFormattedString('dd MMM yyyy, HH:mm') : ''}',
                style: const TextStyle(color: AppTheme.success, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
          if (note.cosignComment != null && note.cosignComment.toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppTheme.successMuted, border: Border.all(color: AppTheme.success)),
                child: Text(note.cosignComment.toString(), style: const TextStyle(fontSize: 13)),
              ),
            ),
          if (canEdit || canSubmit || canCosign) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                if (canEdit)
                  OutlinedButton.icon(
                    onPressed: state.isSaving ? null : _saveDraft,
                    icon: const Icon(Icons.save_outlined, size: 16),
                    label: Text(AppStrings.t(ref, 'saveDraftAction')),
                    style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
                  ),
                if (canSubmit)
                  ElevatedButton.icon(
                    onPressed: state.isSaving ? null : () => _submit(note.requiresCosign),
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: Text(AppStrings.t(ref, 'submitNoteAction')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: AppTheme.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    ),
                  ),
                if (canCosign)
                  ElevatedButton.icon(
                    onPressed: state.isSaving ? null : _openCosignDialog,
                    icon: const Icon(Icons.verified_outlined, size: 16),
                    label: Text(AppStrings.t(ref, 'cosignAction')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      foregroundColor: AppTheme.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContentCard(ClinicalNoteModel note, UserModel? user) {
    final isAuthor = note.authorId == user?.id;
    final editable = note.isDraft && isAuthor;

    return Container(
      decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: AppTheme.border)),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!editable && !note.isDraft)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                AppStrings.t(ref, 'draftLockedNotice'),
                style: const TextStyle(color: AppTheme.inkMuted, fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ),
          editable
              ? TextField(
                  controller: _contentController,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'noteContentLabel'),
                    hintText: AppStrings.t(ref, 'noteContentHint'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                )
              : Text(note.preview.isEmpty ? '—' : note.preview, style: const TextStyle(fontSize: 14, height: 1.5)),
          if (editable) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _assessmentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Assessment',
                border: OutlineInputBorder(borderRadius: BorderRadius.zero),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _planController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Plan', border: OutlineInputBorder(borderRadius: BorderRadius.zero)),
            ),
          ] else ...[
            if (note.assessment != null && note.assessment.toString().isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('Assessment', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
              const SizedBox(height: 2),
              Text(note.assessment.toString(), style: const TextStyle(fontSize: 14)),
            ],
            if (note.plan != null && note.plan.toString().isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('Plan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
              const SizedBox(height: 2),
              Text(note.plan.toString(), style: const TextStyle(fontSize: 14)),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildCommentsCard(ClinicalNoteModel note) {
    // FIX: `as List` erased the List<ClinicalNoteCommentModel> generic to
    // List<dynamic>, so `c` in the .map() below became dynamic. Extension
    // methods (toFormattedString) resolve statically, not via dynamic
    // dispatch, so calling it through a dynamic reference threw
    // NoSuchMethodError even though the runtime object really was a
    // DateTime. comments is already typed — no cast needed.
    final comments = note.comments;
    return Container(
      decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: AppTheme.border)),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.t(ref, 'commentsTitle'), style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (comments.isEmpty)
            Text(AppStrings.t(ref, 'noCommentsYet'), style: const TextStyle(color: AppTheme.inkMuted, fontSize: 13))
          else
            ...comments.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${c.authorName ?? ''} · ${c.createdAt.toFormattedString('dd MMM, HH:mm')}',
                        style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(c.body, style: const TextStyle(fontSize: 13.5)),
                    ],
                  ),
                )),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  decoration: InputDecoration(
                    hintText: AppStrings.t(ref, 'addCommentHint'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                  onSubmitted: (_) => _addComment(),
                ),
              ),
              IconButton(onPressed: _addComment, icon: const Icon(Icons.send_rounded)),
            ],
          ),
        ],
      ),
    );
  }
}
