import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/clinical_note_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/clinical_note_provider.dart';
import 'package:mustteach_emr/presentation/screens/clinical_note_detail_screen.dart';
import 'package:mustteach_emr/presentation/widgets/clinical_note_status_badge.dart';
import 'package:mustteach_emr/presentation/widgets/encounter_picker.dart';

/// Embedded in the patient detail screen's Notes tab (showTitle: true,
/// the default) AND in the standalone Clinical Notes screen
/// (showTitle: false, since that screen already has its own "Clinical
/// Notes" page title — showing it twice was the duplicate-heading bug).
class ClinicalNotesPanel extends ConsumerStatefulWidget {
  final String patientId;
  final bool showTitle;
  const ClinicalNotesPanel({super.key, required this.patientId, this.showTitle = true});

  @override
  ConsumerState<ClinicalNotesPanel> createState() => _ClinicalNotesPanelState();
}

class _ClinicalNotesPanelState extends ConsumerState<ClinicalNotesPanel> {
  bool _pendingMyCosignOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    ref.read(clinicalNoteListProvider(widget.patientId).notifier).load(pendingMyCosign: _pendingMyCosignOnly);
  }

  Future<void> _openNewNoteDialog() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => _NewNoteDialog(patientId: widget.patientId),
    );
    if (created == true) _load();
  }

  void _openNote(ClinicalNoteModel note) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ClinicalNoteDetailScreen(noteId: note.id)),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(clinicalNoteListProvider(widget.patientId));
    final user = ref.watch(authProvider).user;
    final canWrite = RolePermissions.canWriteClinicalNote(user?.role);
    final canCosign = RolePermissions.canCosignClinicalNote(user?.role);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (widget.showTitle) ...[
              Text(
                AppStrings.t(ref, 'clinicalNotesTitle'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
            ] else
              const Spacer(),
            if (canCosign)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: FilterChip(
                  label: Text(AppStrings.t(ref, 'pendingMyCosignFilter')),
                  selected: _pendingMyCosignOnly,
                  onSelected: (v) {
                    setState(() => _pendingMyCosignOnly = v);
                    _load();
                  },
                ),
              ),
            if (canWrite)
              ElevatedButton.icon(
                onPressed: _openNewNoteDialog,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(AppStrings.t(ref, 'newNoteAction')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (state.isLoading && state.notes.isEmpty)
          const Padding(padding: EdgeInsets.symmetric(vertical: 30), child: Center(child: CircularProgressIndicator()))
        else if (state.notes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 30),
            child: Center(
              child: Text(AppStrings.t(ref, 'noClinicalNotesYet'), style: const TextStyle(color: AppTheme.inkMuted)),
            ),
          )
        else
          ...state.notes.map((note) => _NoteListTile(note: note, onTap: () => _openNote(note))),
      ],
    );
  }
}

class _NoteListTile extends ConsumerWidget {
  final ClinicalNoteModel note;
  final VoidCallback onTap;
  const _NoteListTile({required this.note, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: AppTheme.border)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        note.noteType.replaceAll('_', ' '),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                      const SizedBox(width: 8),
                      ClinicalNoteStatusBadge(status: note.status),
                    ],
                  ),
                  if (note.preview.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      note.preview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    '${note.authorName ?? note.authorRole} · ${note.createdAt.toFormattedString('dd MMM yyyy, HH:mm')}',
                    style: const TextStyle(fontSize: 11.5, color: AppTheme.inkFaint),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppTheme.inkFaint),
          ],
        ),
      ),
    );
  }
}

class _NewNoteDialog extends ConsumerStatefulWidget {
  final String patientId;
  const _NewNoteDialog({required this.patientId});

  @override
  ConsumerState<_NewNoteDialog> createState() => _NewNoteDialogState();
}

class _NewNoteDialogState extends ConsumerState<_NewNoteDialog> {
  final _contentController = TextEditingController();
  String _noteType = 'progress_note';
  Map<String, dynamic>? _encounter;
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_encounter == null) {
      setState(() => _error = AppStrings.t(ref, 'noEncounterSelected'));
      return;
    }
    setState(() {
      _isSaving = true;
      _error = null;
    });
    final repository = ref.read(clinicalNoteRepositoryProvider);
    try {
      await repository.createDraft(
        patientId: widget.patientId,
        encounterId: _encounter!['id'].toString(),
        noteType: _noteType,
        content: _contentController.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _isSaving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      title: Text(AppStrings.t(ref, 'newNoteTitle')),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EncounterPicker(
                patientId: widget.patientId,
                onSelected: (e) => setState(() => _encounter = e),
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'noteTypeLabel'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _noteType,
                    isExpanded: true,
                    onChanged: (v) => setState(() => _noteType = v ?? 'progress_note'),
                    items: kClinicalNoteTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t.replaceAll('_', ' '))))
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _contentController,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'noteContentLabel'),
                  hintText: AppStrings.t(ref, 'noteContentHint'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: AppTheme.error, fontSize: 12.5)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: Text(AppStrings.t(ref, 'cancel')),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _create,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: AppTheme.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
          ),
          child: _isSaving
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white))
              : Text(AppStrings.t(ref, 'save')),
        ),
      ],
    );
  }
}
