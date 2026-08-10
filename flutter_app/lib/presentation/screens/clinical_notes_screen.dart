import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/clinical_note_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/clinical_note_provider.dart';
import 'package:mustteach_emr/presentation/screens/clinical_note_detail_screen.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/clinical_note_status_badge.dart';

String clinicalNoteTypeLabel(WidgetRef ref, String? value) {
  if (value == null || value.isEmpty) return AppStrings.t(ref, 'allNoteTypes');
  const keys = {
    'history_physical': 'noteTypeHistoryPhysical',
    'admission_note': 'noteTypeAdmissionNote',
    'progress_note': 'noteTypeProgressNote',
    'consultation_note': 'noteTypeConsultationNote',
    'procedure_note': 'noteTypeProcedureNote',
    'discharge_summary': 'noteTypeDischargeSummary',
    'nursing_note': 'noteTypeNursingNote',
    'handover_note': 'noteTypeHandoverNote',
    'emergency_note': 'noteTypeEmergencyNote',
  };
  final key = keys[value];
  return key != null ? AppStrings.t(ref, key) : value;
}

/// The sidebar's "Clinical Notes" destination.
///
/// REBUILT: this used to require picking a patient (or, failing that,
/// showed nothing but a co-sign queue) before any data appeared at all.
/// Every other list screen in the system — Admissions, Vitals,
/// Prescriptions, Lab Results — pulls all its data up front into one
/// searchable/filterable/sortable table with no patient pre-selection
/// required, so this now does the same: GET /api/clinical-notes lists
/// every visible note across every patient (a draft stays private to
/// its author — see the backend's assertVisible/listNotes for that
/// rule), and writing a new note still happens from the patient's own
/// chart (ClinicalNotesPanel on patient_detail_screen.dart), same as
/// before.
class ClinicalNotesScreen extends ConsumerStatefulWidget {
  const ClinicalNotesScreen({super.key});

  @override
  ConsumerState<ClinicalNotesScreen> createState() => _ClinicalNotesScreenState();
}

class _ClinicalNotesScreenState extends ConsumerState<ClinicalNotesScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  String? _selectedStatusFilter;
  String? _selectedNoteTypeFilter;
  bool _pendingMyCosignOnly = false;
  String _sortField = 'created_at';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  int _currentPage = 1;
  final int _limit = 20;

  static const _statusOptions = <String?>[null, 'draft', 'pending_cosign', 'cosigned', 'final'];
  static const _noteTypeOptions = <String?>[
    null,
    'history_physical',
    'admission_note',
    'progress_note',
    'consultation_note',
    'procedure_note',
    'discharge_summary',
    'nursing_note',
    'handover_note',
    'emergency_note',
  ];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'created_at', 'labelKey': 'newestFirst'},
    {'value': 'status', 'labelKey': 'statusLabel'},
    {'value': 'note_type', 'labelKey': 'noteTypeLabel'},
    {'value': 'patient_name', 'labelKey': 'patientNameLabel'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _scheduleSearch() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 320), () {
      _currentPage = 1;
      _search();
    });
  }

  Future<void> _search() async {
    final query = _searchController.text.trim().isEmpty ? null : _searchController.text.trim();
    await ref.read(clinicalNoteSearchProvider.notifier).search(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          status: _pendingMyCosignOnly ? 'pending_cosign' : _selectedStatusFilter,
          noteType: _selectedNoteTypeFilter,
        );
  }

  void _resetFilters() {
    setState(() {
      _selectedStatusFilter = null;
      _selectedNoteTypeFilter = null;
      _pendingMyCosignOnly = false;
      _sortField = 'created_at';
      _sortAscending = false;
      _currentPage = 1;
      _searchController.clear();
    });
    _search();
  }

  void _clearSearch() {
    if (_searchController.text.isEmpty) return;
    _searchController.clear();
    _scheduleSearch();
  }

  void _goToPage(int page) {
    setState(() => _currentPage = page);
    _search();
  }

  void _openNote(ClinicalNoteModel note) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ClinicalNoteDetailScreen(noteId: note.id)))
        .then((_) => _search());
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final canCosign = RolePermissions.canCosignClinicalNote(user?.role);

    final state = ref.watch(clinicalNoteSearchProvider);
    final notes = state.searchResult?.notes ?? <ClinicalNoteModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;

    return AuthenticatedShell(
      activeNav: 'clinical-notes',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  color: AppTheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => _scheduleSearch(),
                      onSubmitted: (_) => _search(),
                      decoration: InputDecoration(
                        labelText: AppStrings.t(ref, 'searchClinicalNotesLabel'),
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: AppStrings.t(ref, 'clearSearchTooltip'),
                                icon: const Icon(Icons.close_rounded, size: 17),
                                onPressed: _clearSearch,
                              ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  color: AppTheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Text(
                          AppStrings.t(ref, 'filterAndSort'),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.ink,
                              ),
                        ),
                        SizedBox(
                          width: 190,
                          child: DropdownButtonFormField<String?>(
                            value: _selectedStatusFilter,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            items: _statusOptions
                                .map((s) => DropdownMenuItem<String?>(
                                      value: s,
                                      child: Text(
                                        s == null ? AppStrings.t(ref, 'allNoteStatuses') : AppStrings.t(ref, {
                                              'draft': 'noteStatusDraft',
                                              'pending_cosign': 'noteStatusPendingCosign',
                                              'cosigned': 'noteStatusCosigned',
                                              'final': 'noteStatusFinal',
                                            }[s]!),
                                        style: const TextStyle(fontSize: 12.5),
                                      ),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedStatusFilter = value;
                                _pendingMyCosignOnly = false;
                                _currentPage = 1;
                              });
                              _search();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 200,
                          child: DropdownButtonFormField<String?>(
                            value: _selectedNoteTypeFilter,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            items: _noteTypeOptions
                                .map((t) => DropdownMenuItem<String?>(
                                      value: t,
                                      child: Text(clinicalNoteTypeLabel(ref, t), style: const TextStyle(fontSize: 12.5)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedNoteTypeFilter = value;
                                _currentPage = 1;
                              });
                              _search();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 180,
                          child: DropdownButtonFormField<String>(
                            value: _sortField,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            items: _sortOptions
                                .map((s) => DropdownMenuItem<String>(
                                      value: s['value'],
                                      child: Text(AppStrings.t(ref, s['labelKey']!), style: const TextStyle(fontSize: 12.5)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _sortField = value);
                              _search();
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: AppStrings.t(ref, 'toggleSortDirectionTooltip'),
                          icon: Icon(_sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 18),
                          onPressed: () {
                            setState(() => _sortAscending = !_sortAscending);
                            _search();
                          },
                        ),
                        if (canCosign)
                          FilterChip(
                            label: Text(AppStrings.t(ref, 'pendingMyCosignFilterLabel'), style: const TextStyle(fontSize: 12)),
                            selected: _pendingMyCosignOnly,
                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                            onSelected: (selected) {
                              setState(() {
                                _pendingMyCosignOnly = selected;
                                if (selected) _selectedStatusFilter = null;
                                _currentPage = 1;
                              });
                              _search();
                            },
                          ),
                        TextButton(
                          onPressed: _resetFilters,
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                          child: Text(AppStrings.t(ref, 'resetLabel')),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => setState(() => _helpExpanded = !_helpExpanded),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.help_outline_rounded, size: 15, color: AppTheme.inkMuted),
                              const SizedBox(width: 8),
                              Text(
                                AppStrings.t(ref, 'helpAndQuickReference'),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.inkMuted,
                                    ),
                              ),
                              const Spacer(),
                              AnimatedRotation(
                                turns: _helpExpanded ? 0.5 : 0,
                                duration: const Duration(milliseconds: 220),
                                child: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppTheme.inkMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                      AnimatedCrossFade(
                        firstChild: const SizedBox(width: double.infinity),
                        secondChild: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 260),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Divider(height: 1),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 10,
                                  children: [
                                    _HelpTip(
                                      icon: Icons.search_rounded,
                                      title: AppStrings.t(ref, 'liveSearchTitle'),
                                      body: AppStrings.t(ref, 'liveSearchBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.list_alt_rounded,
                                      title: AppStrings.t(ref, 'clinicalNotesHelpAllTitle'),
                                      body: AppStrings.t(ref, 'clinicalNotesHelpAllBody'),
                                    ),
                                    if (canCosign)
                                      _HelpTip(
                                        icon: Icons.verified_outlined,
                                        title: AppStrings.t(ref, 'clinicalNotesHelpCosignTitle'),
                                        body: AppStrings.t(ref, 'clinicalNotesHelpCosignBody'),
                                      ),
                                    _HelpTip(
                                      icon: Icons.lock_outline_rounded,
                                      title: AppStrings.t(ref, 'clinicalNotesHelpPrivacyTitle'),
                                      body: AppStrings.t(ref, 'clinicalNotesHelpPrivacyBody'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        crossFadeState: _helpExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 220),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    color: AppTheme.surface,
                    child: state.isLoading && notes.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : notes.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.description_outlined, size: 40, color: AppTheme.inkFaint),
                                      const SizedBox(height: 10),
                                      Text(AppStrings.t(ref, 'noResultsFound')),
                                    ],
                                  ),
                                ),
                              )
                            : SingleChildScrollView(
                                child: _ClinicalNotesTable(notes: notes, onView: _openNote),
                              ),
                  ),
                ),
                if (totalPages > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left_rounded),
                          onPressed: _currentPage > 1 ? () => _goToPage(_currentPage - 1) : null,
                        ),
                        Text('$_currentPage / $totalPages  ($total)', style: const TextStyle(fontSize: 12.5)),
                        IconButton(
                          icon: const Icon(Icons.chevron_right_rounded),
                          onPressed: _currentPage < totalPages ? () => _goToPage(_currentPage + 1) : null,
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

class _ClinicalNotesTable extends ConsumerWidget {
  final List<ClinicalNoteModel> notes;
  final ValueChanged<ClinicalNoteModel> onView;

  const _ClinicalNotesTable({required this.notes, required this.onView});

  // Patient, Type, Status, Author, Date, Actions.
  static const _flexes = [3, 3, 2, 2, 2, 1];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: AppTheme.accentMuted,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              _HeaderCell(AppStrings.t(ref, 'patientHeader'), flex: _flexes[0]),
              _HeaderCell(AppStrings.t(ref, 'noteTypeLabel'), flex: _flexes[1]),
              _HeaderCell(AppStrings.t(ref, 'statusHeader'), flex: _flexes[2]),
              _HeaderCell(AppStrings.t(ref, 'authorHeader'), flex: _flexes[3]),
              _HeaderCell(AppStrings.t(ref, 'dateHeader'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: _flexes[5], alignEnd: true),
            ],
          ),
        ),
        ...notes.asMap().entries.map((entry) {
          final index = entry.key;
          final n = entry.value;
          return InkWell(
            onTap: () => onView(n),
            child: Container(
              decoration: BoxDecoration(
                color: index.isEven ? AppTheme.surface : AppTheme.canvas.withOpacity(0.4),
                border: const Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: _flexes[0],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          n.queuePatientName?.trim().isNotEmpty == true
                              ? n.queuePatientName!.trim()
                              : AppStrings.t(ref, 'unknown'),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          n.queuePatientHospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable'),
                          style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: _flexes[1],
                    child: Text(
                      clinicalNoteTypeLabel(ref, n.noteType),
                      style: const TextStyle(fontSize: 12.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: _flexes[2],
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ClinicalNoteStatusBadge(status: n.status),
                    ),
                  ),
                  Expanded(
                    flex: _flexes[3],
                    child: Text(
                      n.authorName ?? AppStrings.t(ref, 'unknown'),
                      style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: _flexes[4],
                    child: Text(
                      n.createdAt.toLocal().toString().split(' ').first,
                      style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: _flexes[5],
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: AppStrings.t(ref, 'viewNoteTooltip'),
                        icon: const Icon(Icons.remove_red_eye_outlined, size: 17, color: AppTheme.inkMuted),
                        onPressed: () => onView(n),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String label;
  final int flex;
  final bool alignEnd;
  const _HeaderCell(this.label, {required this.flex, this.alignEnd = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        textAlign: alignEnd ? TextAlign.right : TextAlign.left,
        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.ink),
      ),
    );
  }
}

class _HelpTip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _HelpTip({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.inkMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
