import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/dialysis_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/dialysis_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/dialysis_patient_form.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

String _ckdStageLabel(WidgetRef ref, String value) {
  return '${AppStrings.t(ref, 'ckdStagePrefix')} $value';
}

String _accessTypeLabel(WidgetRef ref, String? value) {
  switch (value) {
    case 'avf':
      return AppStrings.t(ref, 'accessTypeAvf');
    case 'avg':
      return AppStrings.t(ref, 'accessTypeAvg');
    case 'tunnelled_line':
      return AppStrings.t(ref, 'accessTypeTunnelledLine');
    case 'temporary_catheter':
      return AppStrings.t(ref, 'accessTypeTemporaryCatheter');
    case 'pd_catheter':
      return AppStrings.t(ref, 'accessTypePdCatheter');
    default:
      return AppStrings.t(ref, 'notApplicableShort');
  }
}

class DialysisScreen extends ConsumerStatefulWidget {
  const DialysisScreen({super.key});

  @override
  ConsumerState<DialysisScreen> createState() => _DialysisScreenState();
}

class _DialysisScreenState extends ConsumerState<DialysisScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;

  String? _selectedCkdStageFilter;
  String? _selectedAccessTypeFilter;
  bool? _selectedActiveFilter;
  String _sortField = 'created_at';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  int _currentPage = 1;
  final int _limit = 20;

  static const _ckdStageOptions = <String?>[null, '1', '2', '3a', '3b', '4', '5', '5d'];
  static const _accessTypeOptions = <String?>[
    null,
    'avf',
    'avg',
    'tunnelled_line',
    'temporary_catheter',
    'pd_catheter',
  ];
  static const _activeOptions = <bool?>[null, true, false];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'created_at', 'labelKey': 'newestFirst'},
    {'value': 'dialysis_start_date', 'labelKey': 'dialysisStartDateLabel'},
    {'value': 'ckd_stage', 'labelKey': 'ckdStageColumnLabel'},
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

    await ref.read(dialysisProvider.notifier).searchDialysisPatients(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          ckdStage: _selectedCkdStageFilter,
          accessType: _selectedAccessTypeFilter,
          isActive: _selectedActiveFilter,
        );
  }

  Future<void> _refresh() async => _search();

  void _resetFilters() {
    setState(() {
      _selectedCkdStageFilter = null;
      _selectedAccessTypeFilter = null;
      _selectedActiveFilter = null;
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

  Future<void> _handleNew() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const DialysisPatientForm(),
    );
    if (created == true && mounted) {
      AppAlert.success(context, AppStrings.t(ref, 'dialysisPatientRegisteredSuccess'));
      await _refresh();
    }
  }

  Future<void> _handleEdit(DialysisPatientModel patient) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => DialysisPatientForm(existing: patient),
    );
    if (saved == true && mounted) {
      AppAlert.success(context, AppStrings.t(ref, 'dialysisPatientUpdatedSuccess'));
      await _refresh();
    }
  }

  Future<void> _handleToggleActive(DialysisPatientModel patient) async {
    final activating = !patient.isActive;
    if (!activating) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 34,
                          width: 34,
                          decoration: BoxDecoration(
                            color: AppTheme.errorMuted,
                            borderRadius: BorderRadius.circular(0),
                          ),
                          child: const Icon(
                            Icons.warning_amber_rounded,
                            color: AppTheme.error,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            AppStrings.t(ref, 'deactivateDialysisPatientDialogTitle'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.t(ref, 'deactivateDialysisPatientConfirmTemplate')
                          .replaceFirst('{name}', patient.displayName),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(AppStrings.t(ref, 'cancel')),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.error,
                            foregroundColor: AppTheme.white,
                          ),
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text(AppStrings.t(ref, 'deactivateWord')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
      if (confirmed != true) return;
    }

    final ok = await ref.read(dialysisProvider.notifier).setActive(
          patient.dialysisPatientId,
          activating,
        );
    if (!mounted) return;
    if (ok) {
      AppAlert.success(
        context,
        activating
            ? AppStrings.t(ref, 'dialysisPatientReactivatedSuccess')
            : AppStrings.t(ref, 'dialysisPatientDeactivatedSuccess'),
      );
    } else {
      AppAlert.error(
        context,
        ref.read(dialysisProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  String _displayCkdStage(String? value) =>
      value == null ? AppStrings.t(ref, 'allCkdStages') : _ckdStageLabel(ref, value);

  String _displayAccessType(String? value) =>
      value == null ? AppStrings.t(ref, 'allAccessTypes') : _accessTypeLabel(ref, value);

  String _displayActive(bool? value) {
    if (value == null) return AppStrings.t(ref, 'allProgramStatuses');
    return value ? AppStrings.t(ref, 'programStatusActive') : AppStrings.t(ref, 'programStatusInactive');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final state = ref.watch(dialysisProvider);
    final patients = state.searchResult?.patients ?? <DialysisPatientModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;
    final canManage = RolePermissions.canManageDialysisPatients(authState.user?.role);

    return AuthenticatedShell(
      activeNav: 'dialysis',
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
                              labelText: AppStrings.t(ref, 'searchDialysisPatientsLabel'),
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
                        if (canManage) ...[
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _handleNew,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: AppTheme.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            ),
                            child: Text(AppStrings.t(ref, 'newDialysisPatient')),
                          ),
                        ],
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
                              width: 170,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: AppStrings.t(ref, 'ckdStageLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _selectedCkdStageFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedCkdStageFilter = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _ckdStageOptions
                                        .map(
                                          (stage) => DropdownMenuItem(
                                            value: stage,
                                            child: Text(_displayCkdStage(stage)),
                                          ),
                                        )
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
                                  labelText: AppStrings.t(ref, 'accessTypeLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _selectedAccessTypeFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedAccessTypeFilter = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _accessTypeOptions
                                        .map(
                                          (type) => DropdownMenuItem(
                                            value: type,
                                            child: Text(_displayAccessType(type)),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 190,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: AppStrings.t(ref, 'programStatusLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<bool?>(
                                    value: _selectedActiveFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedActiveFilter = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _activeOptions
                                        .map(
                                          (active) => DropdownMenuItem(
                                            value: active,
                                            child: Text(_displayActive(active)),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 200,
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
                                        .map(
                                          (option) => DropdownMenuItem(
                                            value: option['value'],
                                            child: Text(AppStrings.t(ref, option['labelKey']!)),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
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
                  decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: AppTheme.border)),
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
                                child: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: AppTheme.inkMuted,
                                ),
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
                                      body: AppStrings.t(ref, 'liveSearchBodyDialysis'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.remove_red_eye_outlined,
                                      title: AppStrings.t(ref, 'viewingDetailsTitle'),
                                      body: AppStrings.t(ref, 'viewingDetailsBodyDialysis'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.edit_outlined,
                                      title: AppStrings.t(ref, 'editingTitle'),
                                      body: AppStrings.t(ref, 'editingBodyDialysis'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.block_rounded,
                                      title: AppStrings.t(ref, 'deactivatingTitle'),
                                      body: AppStrings.t(ref, 'deactivatingBodyDialysis'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.person_add_rounded,
                                      title: AppStrings.t(ref, 'newDialysisPatientTitle'),
                                      body: AppStrings.t(ref, 'newDialysisPatientBodyHint'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(color: AppTheme.primaryMuted),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.keyboard_rounded, size: 14, color: AppTheme.primary),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          AppStrings.t(ref, 'tipPressEnterDialysis'),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(color: AppTheme.primary),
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
                else if (patients.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 40, color: AppTheme.inkFaint),
                          const SizedBox(height: 10),
                          Text(
                            AppStrings.t(ref, 'noDialysisPatientsFound'),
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
                                        child: _DialysisTable(
                                          patients: patients,
                                          canManage: canManage,
                                          onEdit: _handleEdit,
                                          onToggleActive: _handleToggleActive,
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
                if (patients.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${AppStrings.t(ref, 'showingOfDialysisPatients')} ${patients.length} '
                          '${AppStrings.t(ref, 'ofWord')} $total ${AppStrings.t(ref, 'dialysisPatientsWord')}',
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

/// Compact full-width table matching AdmissionsScreen's `_AdmissionsTable` /
/// PatientsScreen's `_PatientsTable` — flex-proportional columns instead of
/// a [DataTable], so it stretches to fill available width.
class _DialysisTable extends ConsumerWidget {
  final List<DialysisPatientModel> patients;
  final bool canManage;
  final ValueChanged<DialysisPatientModel> onEdit;
  final ValueChanged<DialysisPatientModel> onToggleActive;

  const _DialysisTable({
    required this.patients,
    required this.canManage,
    required this.onEdit,
    required this.onToggleActive,
  });

  static const _flexes = [4, 2, 3, 3, 2, 2];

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
              _HeaderCell(AppStrings.t(ref, 'patientColumnHeader'), flex: _flexes[0]),
              _HeaderCell(AppStrings.t(ref, 'ckdStageColumnLabel'), flex: _flexes[1]),
              _HeaderCell(AppStrings.t(ref, 'accessTypeHeader'), flex: _flexes[2]),
              _HeaderCell(AppStrings.t(ref, 'frequencyHeader'), flex: _flexes[3]),
              _HeaderCell(AppStrings.t(ref, 'statusHeader'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: _flexes[5], alignEnd: true),
            ],
          ),
        ),
        ...patients.asMap().entries.map((entry) {
          final index = entry.key;
          final patient = entry.value;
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        patient.displayName,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        patient.hospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable'),
                        style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[1],
                  child: Text(
                    _ckdStageLabel(ref, patient.ckdStage),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Text(
                    _accessTypeLabel(ref, patient.accessType),
                    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Text(
                    patient.dialysisFrequency?.isNotEmpty == true
                        ? patient.dialysisFrequency!
                        : AppStrings.t(ref, 'notApplicableShort'),
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: _ProgramStatusBadge(isActive: patient.isActive),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: canManage
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _RowIconButton(
                              tooltip: AppStrings.t(ref, 'editDialysisPatientTooltip'),
                              icon: Icons.edit_outlined,
                              onPressed: () => onEdit(patient),
                            ),
                            _RowIconButton(
                              tooltip: patient.isActive
                                  ? AppStrings.t(ref, 'deactivateDialysisPatientTooltip')
                                  : AppStrings.t(ref, 'reactivateDialysisPatientTooltip'),
                              icon: patient.isActive ? Icons.block_rounded : Icons.check_circle_outline_rounded,
                              color: patient.isActive ? AppTheme.error : AppTheme.success,
                              onPressed: () => onToggleActive(patient),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _ProgramStatusBadge extends ConsumerWidget {
  final bool isActive;
  const _ProgramStatusBadge({required this.isActive});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = isActive ? AppTheme.success : AppTheme.inkMuted;
    final bg = isActive ? AppTheme.successMuted : AppTheme.surface;
    final label = isActive
        ? AppStrings.t(ref, 'programStatusActive')
        : AppStrings.t(ref, 'programStatusInactive');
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
