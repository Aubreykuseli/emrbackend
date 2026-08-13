import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/nursing_model.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/nursing_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart' show fetchPatients;
import 'package:mustteach_emr/presentation/widgets/access_denied_view.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

String nursingRecordTypeLabel(WidgetRef ref, String? value) {
  switch (value) {
    case 'assessment':
      return AppStrings.t(ref, 'recordTypeAssessment');
    case 'care_plan':
      return AppStrings.t(ref, 'recordTypeCarePlan');
    case 'wound_care':
      return AppStrings.t(ref, 'recordTypeWoundCare');
    case 'mar':
      return AppStrings.t(ref, 'recordTypeMar');
    default:
      return AppStrings.t(ref, 'allRecordTypes');
  }
}

/// The sidebar's "Nursing" destination.
///
/// REBUILT: this used to require selecting a patient before any data
/// appeared at all. Every other list screen in the system — Vitals,
/// Clinical Notes, Lab Results, Prescriptions, Imaging — pulls all its
/// data up front into one searchable/filterable/sortable table with no
/// patient pre-selection required, so this now does the same: GET
/// /api/nursing/all merges assessments, care plans, wound care, and
/// medication administration records from every patient into one feed.
/// Adding or reviewing a specific patient's full nursing record still
/// needs a patient, same as before — that now lives behind the "Record
/// for patient" button, which opens _NursingWorkspaceDialog below.
class NursingScreen extends ConsumerStatefulWidget {
  const NursingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<NursingScreen> createState() => _NursingScreenState();
}

class _NursingScreenState extends ConsumerState<NursingScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  String? _selectedRecordTypeFilter;
  bool _sortAscending = false;
  bool _helpExpanded = false;
  int _currentPage = 1;
  final int _limit = 20;

  static const _recordTypeOptions = <String?>[null, 'assessment', 'care_plan', 'wound_care', 'mar'];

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
    await ref.read(nursingSearchProvider.notifier).search(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderDir: _sortAscending ? 'asc' : 'desc',
          recordType: _selectedRecordTypeFilter,
        );
  }

  void _resetFilters() {
    setState(() {
      _selectedRecordTypeFilter = null;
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

  Future<void> _openWorkspace(String? role, {String? patientId, String? patientLabel}) async {
    if (patientId != null) {
      ref.read(nursingProvider.notifier).selectPatient(patientId, patientLabel ?? '');
    }
    await showDialog<void>(
      context: context,
      builder: (_) => _NursingWorkspaceDialog(role: role),
    );
    _search();
  }

  Future<void> _openRecordDetail(NursingRecordModel record, String? role) async {
    final manage = await showDialog<bool>(
      context: context,
      builder: (_) => _NursingRecordDetailDialog(record: record),
    );
    if (manage == true) {
      await _openWorkspace(role, patientId: record.patientId, patientLabel: record.patientName);
    } else {
      _search();
    }
  }


  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final role = authState.user?.role;

    if (!RolePermissions.canAccessNursingModule(role)) {
      return AuthenticatedShell(
        activeNav: 'nursing',
        child: AccessDeniedView(message: AppStrings.t(ref, 'nursingAccessRestrictedMessage')),
      );
    }

    final state = ref.watch(nursingSearchProvider);
    final records = state.searchResult?.records ?? <NursingRecordModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;

    return AuthenticatedShell(
      activeNav: 'nursing',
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
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => _scheduleSearch(),
                            onSubmitted: (_) => _search(),
                            decoration: InputDecoration(
                              labelText: AppStrings.t(ref, 'searchNursingLabel'),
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
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => _openWorkspace(role),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: AppTheme.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(AppStrings.t(ref, 'recordForPatientButton')),
                        ),
                      ],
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
                          width: 210,
                          child: DropdownButtonFormField<String?>(
                            value: _selectedRecordTypeFilter,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            items: _recordTypeOptions
                                .map((t) => DropdownMenuItem<String?>(
                                      value: t,
                                      child: Text(nursingRecordTypeLabel(ref, t), style: const TextStyle(fontSize: 12.5)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedRecordTypeFilter = value;
                                _currentPage = 1;
                              });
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
                                      title: AppStrings.t(ref, 'nursingHelpAllTitle'),
                                      body: AppStrings.t(ref, 'nursingHelpAllBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.add_circle_outline_rounded,
                                      title: AppStrings.t(ref, 'nursingHelpRecordTitle'),
                                      body: AppStrings.t(ref, 'nursingHelpRecordBody'),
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
                    child: state.isLoading && records.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : records.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.health_and_safety_outlined, size: 40, color: AppTheme.inkFaint),
                                      const SizedBox(height: 10),
                                      Text(AppStrings.t(ref, 'noResultsFound')),
                                    ],
                                  ),
                                ),
                              )
                            : SingleChildScrollView(
                                child: _NursingRecordsTable(
                                  records: records,
                                  onOpenRecord: (r) => _openRecordDetail(r, role),
                                ),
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

class _NursingRecordsTable extends ConsumerWidget {
  final List<NursingRecordModel> records;
  final ValueChanged<NursingRecordModel> onOpenRecord;
  const _NursingRecordsTable({required this.records, required this.onOpenRecord});

  // Patient, Type, Summary, Date, Recorded by, Actions.
  static const _flexes = [3, 2, 4, 2, 2, 1];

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
              _HeaderCell(AppStrings.t(ref, 'recordTypeLabel'), flex: _flexes[1]),
              _HeaderCell(AppStrings.t(ref, 'summaryHeader'), flex: _flexes[2]),
              _HeaderCell(AppStrings.t(ref, 'dateHeader'), flex: _flexes[3]),
              _HeaderCell(AppStrings.t(ref, 'recordedByHeader'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: _flexes[5]),
            ],
          ),
        ),
        ...records.asMap().entries.map((entry) {
          final index = entry.key;
          final r = entry.value;
          return InkWell(
            onTap: () => onOpenRecord(r),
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
                        r.patientName ?? AppStrings.t(ref, 'unknown'),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        r.hospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable'),
                        style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[1],
                  child: Container(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      color: AppTheme.accentMuted,
                      child: Text(
                        nursingRecordTypeLabel(ref, r.recordType),
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppTheme.accent),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Text(
                    r.summary,
                    style: const TextStyle(fontSize: 12.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Text(
                    r.date != null ? r.date!.toLocal().toString().split(' ').first : '—',
                    style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: Text(
                    r.recordedByName ?? AppStrings.t(ref, 'unknown'),
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: AppStrings.t(ref, 'viewDetailsTooltip'),
                      icon: const Icon(Icons.visibility_outlined, size: 19),
                      splashRadius: 18,
                      onPressed: () => onOpenRecord(r),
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
  const _HeaderCell(this.label, {required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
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

/// Per-patient nursing record workspace — assessments/care plans/wound
/// care/MAR creation and history, one patient at a time. REBUILT: this
/// used to BE the "Nursing" sidebar destination (so nothing showed until
/// a patient was picked). It's now reached via the "Record for patient"
/// button on the unified NursingScreen below instead, which shows every
/// patient's records by default — same reasoning as Imaging's create
/// dialog.
class _NursingWorkspaceDialog extends ConsumerStatefulWidget {
  final String? role;
  const _NursingWorkspaceDialog({required this.role});

  @override
  ConsumerState<_NursingWorkspaceDialog> createState() => _NursingWorkspaceDialogState();
}

class _NursingWorkspaceDialogState extends ConsumerState<_NursingWorkspaceDialog> {
  @override
  Widget build(BuildContext context) {
    final nursingState = ref.watch(nursingProvider);
    final api = ref.read(apiClientProvider);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: SizedBox(
          height: 640,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.t(ref, 'recordForPatientButton'),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  color: AppTheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: SearchableSelectField<PatientLookup>(
                            // FIX (workspace patient box out of sync): this
                            // used to omit initialId/initialLabel entirely,
                            // so the box always rendered blank on open even
                            // when a patient was already selected (e.g.
                            // arriving here via the table's View → Manage
                            // flow, which pre-selects the patient before this
                            // dialog even opens). The tabs below were showing
                            // the right patient's data the whole time — the
                            // search box just never reflected it, making it
                            // look like an unrelated "search any patient"
                            // field with no connection to what you were
                            // already managing.
                            key: ValueKey(nursingState.selectedPatientId),
                            initialId: nursingState.selectedPatientId,
                            initialLabel: nursingState.selectedPatientLabel,
                            label: AppStrings.t(ref, 'patientLabel'),
                            hint: AppStrings.t(ref, 'searchByNameOrHospitalNo'),
                            prefixIcon: Icons.person_search_rounded,
                            fetchOptions: (q) => fetchPatients(api, q),
                            onSelected: (opt) {
                              if (opt == null) {
                                ref.read(nursingProvider.notifier).clearPatient();
                              } else {
                                ref.read(nursingProvider.notifier).selectPatient(opt.id, opt.label);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (nursingState.selectedPatientId == null)
                  Expanded(
                    child: Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                      color: AppTheme.surface,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.health_and_safety_outlined, size: 40, color: AppTheme.inkFaint),
                              const SizedBox(height: 10),
                              Text(AppStrings.t(ref, 'selectPatientToStartNursing')),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: _NursingTabs(
                      patientId: nursingState.selectedPatientId!,
                      patientLabel: nursingState.selectedPatientLabel ?? '',
                      role: widget.role,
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

class _NursingRecordDetailDialog extends ConsumerWidget {
  final NursingRecordModel record;
  const _NursingRecordDetailDialog({required this.record});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = record;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    color: AppTheme.accentMuted,
                    child: Text(
                      nursingRecordTypeLabel(ref, r.recordType),
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppTheme.accent),
                    ),
                  ),
                  const Spacer(),
                  if (r.status != null)
                    Text(r.status!, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.inkMuted)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                r.patientName ?? AppStrings.t(ref, 'unknown'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                r.hospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable'),
                style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
              ),
              const Divider(height: 24),
              Text(AppStrings.t(ref, 'summaryHeader'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.inkMuted)),
              const SizedBox(height: 4),
              Text(r.summary, style: const TextStyle(fontSize: 13.5)),
              const SizedBox(height: 12),
              Text(AppStrings.t(ref, 'dateHeader'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.inkMuted)),
              const SizedBox(height: 4),
              Text(r.date != null ? r.date!.toLocal().toString().split('.').first : '—', style: const TextStyle(fontSize: 13.5)),
              const SizedBox(height: 12),
              Text(AppStrings.t(ref, 'recordedByHeader'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.inkMuted)),
              const SizedBox(height: 4),
              Text(r.recordedByName ?? AppStrings.t(ref, 'unknown'), style: const TextStyle(fontSize: 13.5)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(AppStrings.t(ref, 'close')),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white),
                    child: Text(AppStrings.t(ref, 'recordForPatientButton')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NursingTabs extends ConsumerStatefulWidget {
  final String patientId;
  final String patientLabel;
  final String? role;

  const _NursingTabs({required this.patientId, required this.patientLabel, required this.role});

  @override
  ConsumerState<_NursingTabs> createState() => _NursingTabsState();
}

class _NursingTabsState extends ConsumerState<_NursingTabs> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(nursingProvider);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      color: AppTheme.surface,
      child: Column(
        children: [
          Container(
            color: AppTheme.accentMuted,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.inkMuted,
              indicatorColor: AppTheme.primary,
              labelStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              tabs: [
                Tab(text: AppStrings.t(ref, 'assessmentTab')),
                Tab(text: AppStrings.t(ref, 'carePlanTab')),
                Tab(text: AppStrings.t(ref, 'woundCareTab')),
                Tab(text: AppStrings.t(ref, 'marTab')),
              ],
            ),
          ),
          if (state.isLoading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _AssessmentTab(role: widget.role),
                _CarePlanTab(role: widget.role),
                _WoundCareTab(role: widget.role),
                _MarTab(role: widget.role),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Assessment tab
// ─────────────────────────────────────────────────────────────────────────
class _AssessmentTab extends ConsumerWidget {
  final String? role;
  const _AssessmentTab({required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assessments = ref.watch(nursingProvider).assessments;
    final canCreate = RolePermissions.canCreateNursingAssessment(role);

    return Stack(
      children: [
        assessments.isEmpty
            ? _EmptyState(icon: Icons.assignment_outlined, messageKey: 'noAssessmentsYet')
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 80),
                itemCount: assessments.length,
                itemBuilder: (context, i) {
                  final a = assessments[i];
                  return _RecordCard(
                    title: _assessmentTypeLabel(ref, a.assessmentType),
                    subtitle: [
                      if (a.data['consciousnessLevel'] != null) 'AVPU: ${a.data['consciousnessLevel']}',
                      if (a.data['painLevel'] != null) 'Pain: ${a.data['painLevel']}/10',
                      if (a.data['mobilityStatus'] != null) '${a.data['mobilityStatus']}',
                    ].join(' · '),
                    notes: a.data['notes']?.toString(),
                    byName: a.assessedByName,
                    date: a.assessmentDate,
                    trailing: IconButton(
                      tooltip: AppStrings.t(ref, 'viewDetailsTooltip'),
                      icon: const Icon(Icons.visibility_outlined, size: 20),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => _RecordDetailDialog(
                          title: _assessmentTypeLabel(ref, a.assessmentType),
                          date: a.assessmentDate,
                          byName: a.assessedByName,
                          rows: [
                            MapEntry(AppStrings.t(ref, 'consciousnessLevelOptionalLabel'), a.data['consciousnessLevel']?.toString()),
                            MapEntry(AppStrings.t(ref, 'mobilityStatusOptionalLabel'), a.data['mobilityStatus']?.toString()),
                            MapEntry(AppStrings.t(ref, 'nutritionalStatusOptionalLabel'), a.data['nutritionalStatus']?.toString()),
                            MapEntry(AppStrings.t(ref, 'skinIntegrityOptionalLabel'), a.data['skinIntegrity']?.toString()),
                            MapEntry(AppStrings.t(ref, 'painLevelOptionalLabel'), a.data['painLevel'] != null ? '${a.data['painLevel']}/10' : null),
                            MapEntry(AppStrings.t(ref, 'notesOptionalLabel'), a.data['notes']?.toString()),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
        if (canCreate)
          Positioned(
            right: 14,
            bottom: 14,
            child: FloatingActionButton.extended(
              heroTag: 'new_assessment',
              onPressed: () => showDialog(context: context, builder: (_) => const _AssessmentFormDialog()),
              backgroundColor: AppTheme.primary,
              icon: const Icon(Icons.add_rounded),
              label: Text(AppStrings.t(ref, 'newAssessmentButton')),
            ),
          ),
      ],
    );
  }

  String _assessmentTypeLabel(WidgetRef ref, String type) {
    switch (type) {
      case 'initial':
        return AppStrings.t(ref, 'assessmentTypeInitial');
      case 'follow_up':
        return AppStrings.t(ref, 'assessmentTypeFollowUp');
      case 'discharge':
        return AppStrings.t(ref, 'assessmentTypeDischarge');
      case 'screening':
        return AppStrings.t(ref, 'assessmentTypeScreening');
      default:
        return type;
    }
  }
}

class _AssessmentFormDialog extends ConsumerStatefulWidget {
  const _AssessmentFormDialog();

  @override
  ConsumerState<_AssessmentFormDialog> createState() => _AssessmentFormDialogState();
}

class _AssessmentFormDialogState extends ConsumerState<_AssessmentFormDialog> {
  String _type = 'initial';
  final _consciousnessController = TextEditingController();
  final _mobilityController = TextEditingController();
  final _nutritionController = TextEditingController();
  final _skinController = TextEditingController();
  final _notesController = TextEditingController();
  int? _painLevel;
  bool _submitting = false;

  @override
  void dispose() {
    _consciousnessController.dispose();
    _mobilityController.dispose();
    _nutritionController.dispose();
    _skinController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final ok = await ref.read(nursingProvider.notifier).createAssessment(
          assessmentType: _type,
          consciousnessLevel: _consciousnessController.text.trim().isEmpty ? null : _consciousnessController.text.trim(),
          mobilityStatus: _mobilityController.text.trim().isEmpty ? null : _mobilityController.text.trim(),
          nutritionalStatus: _nutritionController.text.trim().isEmpty ? null : _nutritionController.text.trim(),
          skinIntegrity: _skinController.text.trim().isEmpty ? null : _skinController.text.trim(),
          painLevel: _painLevel,
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop();
      AppAlert.success(context, AppStrings.t(ref, 'assessmentRecordedSuccess'));
    } else {
      final err = ref.read(nursingProvider).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.t(ref, 'newAssessmentButton'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _type,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'assessmentTypeLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  items: [
                    DropdownMenuItem(value: 'initial', child: Text(AppStrings.t(ref, 'assessmentTypeInitial'))),
                    DropdownMenuItem(value: 'follow_up', child: Text(AppStrings.t(ref, 'assessmentTypeFollowUp'))),
                    DropdownMenuItem(value: 'discharge', child: Text(AppStrings.t(ref, 'assessmentTypeDischarge'))),
                    DropdownMenuItem(value: 'screening', child: Text(AppStrings.t(ref, 'assessmentTypeScreening'))),
                  ],
                  onChanged: (v) => setState(() => _type = v ?? 'initial'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _consciousnessController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'consciousnessLevelOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _mobilityController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'mobilityStatusOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _nutritionController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'nutritionalStatusOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _skinController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'skinIntegrityOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int?>(
                  value: _painLevel,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'painLevelOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  items: [
                    DropdownMenuItem(value: null, child: Text(AppStrings.t(ref, 'notAssessedLabel'))),
                    ...List.generate(11, (i) => i)
                        .map((i) => DropdownMenuItem(value: i, child: Text('$i / 10'))),
                  ],
                  onChanged: (v) => setState(() => _painLevel = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'notesOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                      child: Text(AppStrings.t(ref, 'cancel')),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white),
                      child: _submitting
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white))
                          : Text(AppStrings.t(ref, 'save')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Care Plan tab — single active plan, not a list
// ─────────────────────────────────────────────────────────────────────────
class _CarePlanTab extends ConsumerWidget {
  final String? role;
  const _CarePlanTab({required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(nursingProvider).activeCarePlan;
    final canCreate = RolePermissions.canCreateCarePlan(role);
    final canUpdate = RolePermissions.canUpdateCarePlan(role);

    if (plan == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.assignment_late_outlined, size: 40, color: AppTheme.inkFaint),
              const SizedBox(height: 10),
              Text(AppStrings.t(ref, 'noActiveCarePlan')),
              if (canCreate) ...[
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () => showDialog(context: context, builder: (_) => const _CarePlanFormDialog()),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(AppStrings.t(ref, 'newCarePlanButton')),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0), side: const BorderSide(color: AppTheme.border)),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      plan.diagnosis?.isNotEmpty == true ? plan.diagnosis! : AppStrings.t(ref, 'carePlanTab'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    color: AppTheme.accent.withOpacity(0.12),
                    child: Text(plan.status, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.accent)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _LabeledText(label: AppStrings.t(ref, 'interventionsLabel'), value: plan.interventions),
              const SizedBox(height: 8),
              _LabeledText(label: AppStrings.t(ref, 'expectedOutcomesLabel'), value: plan.expectedOutcomes),
              if (plan.reviewDate != null) ...[
                const SizedBox(height: 8),
                _LabeledText(
                  label: AppStrings.t(ref, 'reviewDateLabel'),
                  value: plan.reviewDate!.toLocal().toString().split(' ').first,
                ),
              ],
              const SizedBox(height: 10),
              Text(
                '${AppStrings.t(ref, 'createdOnLabel')}: ${plan.createdDate.toLocal().toString().split(' ').first}'
                '${plan.createdByName != null ? ' · ${plan.createdByName}' : ''}',
                style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted),
              ),
              if (canUpdate && plan.status == 'active') ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () async {
                        final ok = await ref.read(nursingProvider.notifier).updateCarePlanStatus(plan.id, 'completed');
                        if (context.mounted && ok) AppAlert.success(context, AppStrings.t(ref, 'carePlanUpdatedSuccess'));
                      },
                      child: Text(AppStrings.t(ref, 'markCompletedButton')),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () async {
                        final ok = await ref.read(nursingProvider.notifier).updateCarePlanStatus(plan.id, 'on_hold');
                        if (context.mounted && ok) AppAlert.success(context, AppStrings.t(ref, 'carePlanUpdatedSuccess'));
                      },
                      child: Text(AppStrings.t(ref, 'putOnHoldButton')),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CarePlanFormDialog extends ConsumerStatefulWidget {
  const _CarePlanFormDialog();

  @override
  ConsumerState<_CarePlanFormDialog> createState() => _CarePlanFormDialogState();
}

class _CarePlanFormDialogState extends ConsumerState<_CarePlanFormDialog> {
  final _diagnosisController = TextEditingController();
  final _interventionsController = TextEditingController();
  final _outcomesController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _diagnosisController.dispose();
    _interventionsController.dispose();
    _outcomesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_interventionsController.text.trim().isEmpty || _outcomesController.text.trim().isEmpty) {
      setState(() => _error = AppStrings.t(ref, 'interventionsAndOutcomesRequiredError'));
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    final ok = await ref.read(nursingProvider.notifier).createCarePlan(
          diagnosis: _diagnosisController.text.trim().isEmpty ? null : _diagnosisController.text.trim(),
          interventions: _interventionsController.text.trim(),
          expectedOutcomes: _outcomesController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop();
      AppAlert.success(context, AppStrings.t(ref, 'carePlanCreatedSuccess'));
    } else {
      final err = ref.read(nursingProvider).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.t(ref, 'newCarePlanButton'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              TextField(
                controller: _diagnosisController,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'diagnosisOptionalLabel'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _interventionsController,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'interventionsLabel'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _outcomesController,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'expectedOutcomesLabel'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                ),
                maxLines: 3,
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
              ],
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                    child: Text(AppStrings.t(ref, 'cancel')),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white),
                    child: _submitting
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white))
                        : Text(AppStrings.t(ref, 'save')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Wound Care tab
// ─────────────────────────────────────────────────────────────────────────
class _WoundCareTab extends ConsumerWidget {
  final String? role;
  const _WoundCareTab({required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(nursingProvider).woundCareHistory;
    final canCreate = RolePermissions.canRecordWoundCare(role);

    return Stack(
      children: [
        records.isEmpty
            ? _EmptyState(icon: Icons.healing_outlined, messageKey: 'noWoundCareRecordsYet')
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 80),
                itemCount: records.length,
                itemBuilder: (context, i) {
                  final w = records[i];
                  return _RecordCard(
                    title: '${w.woundLocation} — ${w.woundType}',
                    subtitle: [
                      if (w.painScore != null) 'Pain: ${w.painScore}/10',
                      if (w.drainage != null && w.drainage!.isNotEmpty) 'Drainage: ${w.drainage}',
                    ].join(' · '),
                    notes: w.treatmentProvided,
                    byName: w.assessedByName,
                    date: w.assessmentDate,
                    trailing: IconButton(
                      tooltip: AppStrings.t(ref, 'viewDetailsTooltip'),
                      icon: const Icon(Icons.visibility_outlined, size: 20),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => _RecordDetailDialog(
                          title: '${w.woundLocation} — ${w.woundType}',
                          date: w.assessmentDate,
                          byName: w.assessedByName,
                          rows: [
                            MapEntry('Wound colour', w.woundColor),
                            MapEntry('Drainage', w.drainage),
                            MapEntry('Pain score', w.painScore != null ? '${w.painScore}/10' : null),
                            MapEntry('Treatment provided', w.treatmentProvided),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
        if (canCreate)
          Positioned(
            right: 14,
            bottom: 14,
            child: FloatingActionButton.extended(
              heroTag: 'new_wound_care',
              onPressed: () => showDialog(context: context, builder: (_) => const _WoundCareFormDialog()),
              backgroundColor: AppTheme.primary,
              icon: const Icon(Icons.add_rounded),
              label: Text(AppStrings.t(ref, 'newWoundCareButton')),
            ),
          ),
      ],
    );
  }
}

class _WoundCareFormDialog extends ConsumerStatefulWidget {
  const _WoundCareFormDialog();

  @override
  ConsumerState<_WoundCareFormDialog> createState() => _WoundCareFormDialogState();
}

class _WoundCareFormDialogState extends ConsumerState<_WoundCareFormDialog> {
  final _locationController = TextEditingController();
  String _type = 'surgical';
  final _colorController = TextEditingController();
  final _drainageController = TextEditingController();
  final _treatmentController = TextEditingController();
  int? _painScore;
  bool _submitting = false;
  String? _error;

  static const _types = ['surgical', 'pressure', 'diabetic', 'traumatic', 'burn', 'other'];

  @override
  void dispose() {
    _locationController.dispose();
    _colorController.dispose();
    _drainageController.dispose();
    _treatmentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_locationController.text.trim().isEmpty || _treatmentController.text.trim().isEmpty) {
      setState(() => _error = AppStrings.t(ref, 'woundLocationAndTreatmentRequiredError'));
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    final ok = await ref.read(nursingProvider.notifier).recordWoundCare(
          woundLocation: _locationController.text.trim(),
          woundType: _type,
          woundColor: _colorController.text.trim().isEmpty ? null : _colorController.text.trim(),
          drainage: _drainageController.text.trim().isEmpty ? null : _drainageController.text.trim(),
          painScore: _painScore,
          treatmentProvided: _treatmentController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop();
      AppAlert.success(context, AppStrings.t(ref, 'woundCareRecordedSuccess'));
    } else {
      final err = ref.read(nursingProvider).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.t(ref, 'newWoundCareButton'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                TextField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'woundLocationLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _type,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'woundTypeLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  items: _types
                      .map((t) => DropdownMenuItem(value: t, child: Text(t[0].toUpperCase() + t.substring(1))))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v ?? 'surgical'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _colorController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'woundColorOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _drainageController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'drainageOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int?>(
                  value: _painScore,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'painScoreOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  items: [
                    DropdownMenuItem(value: null, child: Text(AppStrings.t(ref, 'notAssessedLabel'))),
                    ...List.generate(11, (i) => i).map((i) => DropdownMenuItem(value: i, child: Text('$i / 10'))),
                  ],
                  onChanged: (v) => setState(() => _painScore = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _treatmentController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'treatmentProvidedLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  maxLines: 3,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 6),
                  Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                ],
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                      child: Text(AppStrings.t(ref, 'cancel')),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white),
                      child: _submitting
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white))
                          : Text(AppStrings.t(ref, 'save')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// MAR tab
// ─────────────────────────────────────────────────────────────────────────
class _MarTab extends ConsumerWidget {
  final String? role;
  const _MarTab({required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(nursingProvider).marRecords;
    final canCreate = RolePermissions.canRecordMedicationAdministration(role);
    final canVerify = RolePermissions.canVerifyMedicationAdministration(role);

    return Stack(
      children: [
        records.isEmpty
            ? _EmptyState(icon: Icons.medication_liquid_outlined, messageKey: 'noMarRecordsYet')
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 80),
                itemCount: records.length,
                itemBuilder: (context, i) {
                  final m = records[i];
                  return _RecordCard(
                    title: '${m.drugName}${m.dose != null ? ' · ${m.dose}' : ''} · ${m.route}',
                    subtitle: m.status == 'verified'
                        ? '${AppStrings.t(ref, 'verifiedLabel')}${m.verifiedByName != null ? ' — ${m.verifiedByName}' : ''}'
                        : AppStrings.t(ref, 'awaitingVerificationLabel'),
                    subtitleColor: m.status == 'verified' ? AppTheme.success : AppTheme.warning,
                    notes: m.notes,
                    byName: m.administeredByName,
                    date: m.administrationTime,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: AppStrings.t(ref, 'viewDetailsTooltip'),
                          icon: const Icon(Icons.visibility_outlined, size: 20),
                          onPressed: () => showDialog(
                            context: context,
                            builder: (_) => _RecordDetailDialog(
                              title: '${m.drugName}${m.dose != null ? ' · ${m.dose}' : ''}',
                              date: m.administrationTime,
                              byName: m.administeredByName,
                              rows: [
                                MapEntry('Route', m.route),
                                MapEntry('Status', m.status == 'verified' ? AppStrings.t(ref, 'verifiedLabel') : AppStrings.t(ref, 'awaitingVerificationLabel')),
                                MapEntry('Verified by', m.verifiedByName),
                                MapEntry('Notes', m.notes),
                              ],
                            ),
                          ),
                        ),
                        if (canVerify && m.status != 'verified')
                          TextButton(
                            onPressed: () async {
                              final ok = await ref.read(nursingProvider.notifier).verifyMedicationAdministration(m.id);
                              if (context.mounted && ok) {
                                AppAlert.success(context, AppStrings.t(ref, 'marVerifiedSuccess'));
                              }
                            },
                            child: Text(AppStrings.t(ref, 'verifyButton')),
                          ),
                      ],
                    ),
                  );
                },
              ),
        if (canCreate)
          Positioned(
            right: 14,
            bottom: 14,
            child: FloatingActionButton.extended(
              heroTag: 'new_mar',
              onPressed: () => showDialog(context: context, builder: (_) => const _MarFormDialog()),
              backgroundColor: AppTheme.primary,
              icon: const Icon(Icons.add_rounded),
              label: Text(AppStrings.t(ref, 'newMarButton')),
            ),
          ),
      ],
    );
  }
}

class _MarFormDialog extends ConsumerStatefulWidget {
  const _MarFormDialog();

  @override
  ConsumerState<_MarFormDialog> createState() => _MarFormDialogState();
}

class _MarFormDialogState extends ConsumerState<_MarFormDialog> {
  final _drugNameController = TextEditingController();
  final _doseController = TextEditingController();
  String _route = 'oral';
  final _notesController = TextEditingController();
  bool _submitting = false;
  String? _error;

  static const _routes = ['oral', 'iv', 'im', 'subcutaneous', 'topical', 'inhalation', 'rectal', 'other'];

  @override
  void dispose() {
    _drugNameController.dispose();
    _doseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_drugNameController.text.trim().isEmpty || _doseController.text.trim().isEmpty) {
      setState(() => _error = AppStrings.t(ref, 'drugNameAndDoseRequiredError'));
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    final ok = await ref.read(nursingProvider.notifier).recordMedicationAdministration(
          drugName: _drugNameController.text.trim(),
          dose: _doseController.text.trim(),
          route: _route,
          timeAdministered: DateTime.now().toUtc().toIso8601String(),
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop();
      AppAlert.success(context, AppStrings.t(ref, 'marRecordedSuccess'));
    } else {
      final err = ref.read(nursingProvider).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.t(ref, 'newMarButton'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(AppStrings.t(ref, 'marRecordedAtNowNote'), style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted)),
              const SizedBox(height: 16),
              TextField(
                controller: _drugNameController,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'drugNameLabel'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _doseController,
                      decoration: InputDecoration(
                        labelText: AppStrings.t(ref, 'doseLabel'),
                        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _route,
                      decoration: InputDecoration(
                        labelText: AppStrings.t(ref, 'routeLabel'),
                        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                      ),
                      items: _routes.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                      onChanged: (v) => setState(() => _route = v ?? 'oral'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'notesOptionalLabel'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                ),
                maxLines: 2,
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
              ],
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                    child: Text(AppStrings.t(ref, 'cancel')),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white),
                    child: _submitting
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white))
                        : Text(AppStrings.t(ref, 'save')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Shared small widgets
// ─────────────────────────────────────────────────────────────────────────
class _EmptyState extends ConsumerWidget {
  final IconData icon;
  final String messageKey;
  const _EmptyState({required this.icon, required this.messageKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: AppTheme.inkFaint),
            const SizedBox(height: 10),
            Text(AppStrings.t(ref, messageKey)),
          ],
        ),
      ),
    );
  }
}

class _RecordDetailDialog extends StatelessWidget {
  final String title;
  final DateTime date;
  final String? byName;
  final List<MapEntry<String, String?>> rows;

  const _RecordDetailDialog({
    required this.title,
    required this.date,
    this.byName,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final populated = rows.where((r) => r.value != null && r.value!.isNotEmpty).toList();
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '${date.toLocal().toString().substring(0, 16)}${byName != null ? ' · $byName' : ''}',
                  style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                ),
                const SizedBox(height: 16),
                if (populated.isEmpty)
                  Text('No further details recorded.', style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted))
                else
                  ...populated.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _LabeledText(label: r.key, value: r.value!),
                      )),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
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

class _RecordCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final String? notes;
  final String? byName;
  final DateTime date;
  final Widget? trailing;

  const _RecordCard({
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.notes,
    this.byName,
    required this.date,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: TextStyle(fontSize: 12, color: subtitleColor ?? AppTheme.inkMuted)),
                ],
                if (notes != null && notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(notes!, style: const TextStyle(fontSize: 12, color: AppTheme.ink)),
                ],
                const SizedBox(height: 6),
                Text(
                  '${date.toLocal().toString().substring(0, 16)}${byName != null ? ' · $byName' : ''}',
                  style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _LabeledText extends StatelessWidget {
  final String label;
  final String value;
  const _LabeledText({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
