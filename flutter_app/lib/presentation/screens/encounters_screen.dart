import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/providers/encounter_provider.dart';
import 'package:mustteach_emr/data/models/encounter_model.dart';
import 'package:mustteach_emr/presentation/widgets/encounter_form.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/screens/encounter_detail_screen.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

// FIX: shared by both _EncountersScreenState (filter dropdown) and
// _EncountersTable (table column) — kept as one top-level function so the
// two never drift into inconsistent labels for the same values. Same
// reasoning as _admissionTypeLabel in admissions_screen.dart.
String encounterTypeLabel(WidgetRef ref, String value) {
  switch (value.toLowerCase()) {
    case 'outpatient':
      return AppStrings.t(ref, 'encounterTypeOutpatient');
    case 'inpatient':
      return AppStrings.t(ref, 'encounterTypeInpatient');
    case 'emergency':
      return AppStrings.t(ref, 'encounterTypeEmergency');
    case 'dialysis':
      return AppStrings.t(ref, 'encounterTypeDialysis');
    case 'icu':
      return AppStrings.t(ref, 'encounterTypeIcu');
    case 'theatre':
      return AppStrings.t(ref, 'encounterTypeTheatre');
    case 'antenatal':
      return AppStrings.t(ref, 'encounterTypeAntenatal');
    case 'postnatal':
      return AppStrings.t(ref, 'encounterTypePostnatal');
    default:
      return value.isEmpty ? AppStrings.t(ref, 'unknown') : value[0].toUpperCase() + value.substring(1);
  }
}

class EncountersScreen extends ConsumerStatefulWidget {
  const EncountersScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EncountersScreen> createState() => _EncountersScreenState();
}

class _EncountersScreenState extends ConsumerState<EncountersScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;

  String? _selectedStatusFilter;
  String? _selectedTypeFilter;
  String _sortField = 'created_at';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  int _currentPage = 1;
  final int _limit = 20;

  static const _statusOptions = <String?>[
    null,
    'open',
    'completed',
    'cancelled',
    'transferred',
    'deceased',
  ];

  static const _encounterTypeOptions = <String?>[
    null,
    'outpatient',
    'inpatient',
    'emergency',
    'dialysis',
    'icu',
    'theatre',
    'antenatal',
    'postnatal',
  ];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'created_at', 'labelKey': 'newestFirst'},
    {'value': 'encounter_type', 'labelKey': 'encounterTypeLabel'},
    {'value': 'department_name', 'labelKey': 'departmentNameLabel'},
    {'value': 'patient_name', 'labelKey': 'patientNameLabel'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _search();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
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

    await ref.read(encounterProvider.notifier).searchEncounters(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          status: _selectedStatusFilter,
          encounterType: _selectedTypeFilter,
        );
  }

  Future<void> _refresh() async {
    await _search();
  }

  void _resetFilters() {
    setState(() {
      _selectedStatusFilter = null;
      _selectedTypeFilter = null;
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

  Future<void> _showEncounterDetails(EncounterModel encounter) async {
    // Same contract as admissions_screen.dart's _showAdmissionDetails: the
    // detail screen returns `true` if the encounter was edited or closed
    // from within it, so the list can refresh instead of showing stale rows.
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EncounterDetailScreen(encounter: encounter),
      ),
    );
    if (changed == true) {
      await _search();
    }
  }

  Future<void> _handleClose(EncounterModel encounter) async {
    final outcomeController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(AppStrings.t(ref, 'closeEncounterDialogTitle')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.t(ref, 'confirmCloseEncounterQuestion')),
            const SizedBox(height: 12),
            TextField(
              controller: outcomeController,
              decoration: InputDecoration(
                labelText: AppStrings.t(ref, 'outcomeOptionalLabel'),
                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppStrings.t(ref, 'cancelAction')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppStrings.t(ref, 'closeAction')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final success = await ref.read(encounterProvider.notifier).closeEncounter(
          encounter.encounterId,
          outcome: outcomeController.text.trim().isEmpty ? null : outcomeController.text.trim(),
        );
    if (!mounted) return;
    if (success) {
      AppAlert.success(context, AppStrings.t(ref, 'encounterClosedSuccess'));
      await _search();
    } else {
      AppAlert.error(
        context,
        ref.read(encounterProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  String _displayStatus(String? value) {
    if (value == null) return AppStrings.t(ref, 'allStatuses');
    switch (value.toLowerCase()) {
      case 'open':
        return AppStrings.t(ref, 'statusOpen');
      case 'completed':
        return AppStrings.t(ref, 'statusCompleted');
      case 'cancelled':
        return AppStrings.t(ref, 'statusCancelled');
      case 'transferred':
        return AppStrings.t(ref, 'statusTransferred');
      case 'deceased':
        return AppStrings.t(ref, 'statusDeceased');
      default:
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  String _displayEncounterType(String? value) {
    if (value == null) return AppStrings.t(ref, 'allEncounterTypes');
    return encounterTypeLabel(ref, value);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(encounterProvider);
    final encounters = state.searchResult?.encounters ?? <EncounterModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;

    return AuthenticatedShell(
      activeNav: 'encounters',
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
                              labelText: AppStrings.t(ref, 'searchEncountersLabel'),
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
                        ElevatedButton(
                          onPressed: () async {
                            final created = await showDialog<bool>(
                              context: context,
                              builder: (_) => const EncounterForm(),
                            );
                            if (created == true) {
                              _refresh();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: AppTheme.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                          ),
                          child: Text(AppStrings.t(ref, 'newEncounter')),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              AppStrings.t(ref, 'filterAndSort'),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.ink,
                                  ),
                            ),
                            const Spacer(),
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
                        const SizedBox(height: 8),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            SizedBox(
                              width: 180,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: AppStrings.t(ref, 'statusLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _selectedStatusFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedStatusFilter = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _statusOptions
                                        .map((status) => DropdownMenuItem(
                                              value: status,
                                              child: Text(_displayStatus(status)),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 220,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: AppStrings.t(ref, 'encounterTypeLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _selectedTypeFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedTypeFilter = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _encounterTypeOptions
                                        .map((type) => DropdownMenuItem(
                                              value: type,
                                              child: Text(_displayEncounterType(type)),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 220,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: AppStrings.t(ref, 'sortByLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _sortField,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      if (value == null) return;
                                      setState(() {
                                        _sortField = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _sortOptions
                                        .map((option) => DropdownMenuItem(
                                              value: option['value'],
                                              child: Text(AppStrings.t(ref, option['labelKey']!)),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: AppTheme.border),
                                borderRadius: BorderRadius.circular(0),
                              ),
                              child: IconButton(
                                tooltip: _sortAscending
                                    ? AppStrings.t(ref, 'sortDescending')
                                    : AppStrings.t(ref, 'sortAscending'),
                                onPressed: () {
                                  setState(() {
                                    _sortAscending = !_sortAscending;
                                    _currentPage = 1;
                                  });
                                  _search();
                                },
                                icon: Icon(
                                  _sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                                ),
                              ),
                            ),
                          ],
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
                                      icon: Icons.remove_red_eye_outlined,
                                      title: AppStrings.t(ref, 'viewingEncounterDetailsTitle'),
                                      body: AppStrings.t(ref, 'viewingEncounterDetailsBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.check_circle_outline_rounded,
                                      title: AppStrings.t(ref, 'closingEncountersTitle'),
                                      body: AppStrings.t(ref, 'closingEncountersBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.add_circle_outline,
                                      title: AppStrings.t(ref, 'newEncountersTitle'),
                                      body: AppStrings.t(ref, 'newEncountersBody'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryMuted,
                                    borderRadius: BorderRadius.circular(0),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.keyboard_rounded, size: 14, color: AppTheme.primary),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          AppStrings.t(ref, 'tipPressEnterEncounters'),
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.primary),
                                        ),
                                      ),
                                    ],
                                  ),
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
                const SizedBox(height: 10),
                if (state.isLoading)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                  )
                else if (encounters.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 40, color: AppTheme.inkFaint),
                          const SizedBox(height: 10),
                          Text(
                            AppStrings.t(ref, 'noEncountersFound'),
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                          clipBehavior: Clip.antiAlias,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Scrollbar(
                                controller: _scrollController,
                                child: SingleChildScrollView(
                                  controller: _scrollController,
                                  scrollDirection: Axis.vertical,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: SizedBox(
                                        width: constraints.maxWidth,
                                        child: _EncountersTable(
                                          encounters: encounters,
                                          onView: _showEncounterDetails,
                                          onClose: _handleClose,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                if (encounters.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${AppStrings.t(ref, 'showingOfEncounters')} ${encounters.length} ${AppStrings.t(ref, 'ofWord')} $total ${AppStrings.t(ref, 'encountersWord')}',
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            tooltip: AppStrings.t(ref, 'previousPageTooltip'),
                            iconSize: 18,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                            onPressed: _currentPage > 1 && !state.isLoading
                                ? () {
                                    setState(() => _currentPage -= 1);
                                    _refresh();
                                  }
                                : null,
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          ),
                          Text('$_currentPage / $totalPages', style: Theme.of(context).textTheme.bodySmall),
                          IconButton(
                            tooltip: AppStrings.t(ref, 'nextPageTooltip'),
                            iconSize: 18,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                            onPressed: _currentPage < totalPages && !state.isLoading
                                ? () {
                                    setState(() => _currentPage += 1);
                                    _refresh();
                                  }
                                : null,
                            icon: const Icon(Icons.arrow_forward_ios_rounded),
                          ),
                        ],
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

class _EncountersTable extends ConsumerWidget {
  final List<EncounterModel> encounters;
  final ValueChanged<EncounterModel> onView;
  final ValueChanged<EncounterModel> onClose;

  const _EncountersTable({
    required this.encounters,
    required this.onView,
    required this.onClose,
  });

  // Type, Patient, Department, Clinician, Status, Date, Actions.
  static const _flexes = [2, 4, 2, 2, 2, 2, 2];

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
              _HeaderCell(AppStrings.t(ref, 'encounterTypeHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'patientHeader'), flex: 4),
              _HeaderCell(AppStrings.t(ref, 'departmentHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'clinicianHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'statusHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'dateHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: 2, alignEnd: true),
            ],
          ),
        ),
        ...encounters.asMap().entries.map((entry) {
          final index = entry.key;
          final encounter = entry.value;
          final isOpen = encounter.status.toLowerCase() == 'open';
          return Container(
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
                  child: Text(
                    encounterTypeLabel(ref, encounter.encounterType),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[1],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        encounter.patientName ?? AppStrings.t(ref, 'unknown'),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        encounter.hospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable'),
                        style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Text(
                    encounter.departmentName ?? '—',
                    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Text(
                    encounter.clinicianFullName ?? '—',
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: _EncounterStatusBadge(status: encounter.status),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: Text(
                    encounter.createdAt.toLocal().toString().split(' ').first,
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[6],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _RowIconButton(
                        tooltip: AppStrings.t(ref, 'viewEncounterTooltip'),
                        icon: Icons.remove_red_eye_outlined,
                        onPressed: () => onView(encounter),
                      ),
                      if (isOpen)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'closeEncounterTooltip'),
                          icon: Icons.check_circle_outline_rounded,
                          color: AppTheme.error,
                          onPressed: () => onClose(encounter),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _EncounterStatusBadge extends ConsumerWidget {
  final String status;
  const _EncounterStatusBadge({required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalized = status.toLowerCase();
    final color = normalized == 'open'
        ? AppTheme.success
        : normalized == 'completed'
            ? AppTheme.secondary
            : normalized == 'transferred'
                ? AppTheme.warning
                : normalized == 'cancelled' || normalized == 'deceased'
                    ? AppTheme.error
                    : AppTheme.inkMuted;
    final bg = normalized == 'open'
        ? AppTheme.successMuted
        : normalized == 'completed'
            ? AppTheme.primaryMuted
            : normalized == 'transferred'
                ? AppTheme.warningMuted
                : AppTheme.surface;
    final label = switch (normalized) {
      'open' => AppStrings.t(ref, 'statusOpen'),
      'completed' => AppStrings.t(ref, 'statusCompleted'),
      'cancelled' => AppStrings.t(ref, 'statusCancelled'),
      'transferred' => AppStrings.t(ref, 'statusTransferred'),
      'deceased' => AppStrings.t(ref, 'statusDeceased'),
      _ => status.isNotEmpty ? '${status[0].toUpperCase()}${status.substring(1)}' : AppStrings.t(ref, 'unknownStatus'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(0)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
        overflow: TextOverflow.ellipsis,
      ),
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

class _RowIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color? color;
  final VoidCallback onPressed;

  const _RowIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon, size: 17, color: color ?? AppTheme.inkMuted),
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
      visualDensity: VisualDensity.compact,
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
