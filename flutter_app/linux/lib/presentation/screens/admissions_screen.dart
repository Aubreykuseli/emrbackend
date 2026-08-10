import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/providers/admission_provider.dart';
import 'package:mustteach_emr/data/models/admission_model.dart';
import 'package:mustteach_emr/presentation/widgets/admission_form.dart';
import 'package:mustteach_emr/presentation/widgets/ward_bed_picker.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/screens/admission_detail_screen.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/core/localization/app_language.dart';

class AdmissionsScreen extends ConsumerStatefulWidget {
  const AdmissionsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdmissionsScreen> createState() => _AdmissionsScreenState();
}

class _AdmissionsScreenState extends ConsumerState<AdmissionsScreen> {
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
    'admitted',
    'discharged',
    'transferred',
    'pending',
  ];

  static const _admissionTypeOptions = <String?>[
    null,
    'elective',
    'emergency',
    'medical',
    'surgical',
  ];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'created_at', 'labelKey': 'newestFirst'},
    {'value': 'admission_date', 'labelKey': 'admissionDateLabel'},
    {'value': 'ward_name', 'labelKey': 'wardNameLabel'},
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
    final query = _searchController.text.trim().isEmpty
        ? null
        : _searchController.text.trim();

    await ref.read(admissionProvider.notifier).searchAdmissions(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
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

  Future<void> _showAdmissionDetails(AdmissionModel admission) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdmissionDetailScreen(admission: admission),
      ),
    );
  }

  Future<void> _handleTransfer(AdmissionModel admission) async {
    // FIX: was a bare text field asking the admin to type a raw ward UUID
    // by hand ("Transfer to ward ID") — nobody can guess a UUID. Reuses the
    // same searchable ward/available-bed picker from the admission form.
    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (_) => _TransferDialog(admission: admission),
    );
    if (result == null) return;
    final toWardId = result['wardId'];
    if (toWardId == null || toWardId.isEmpty) return;

    final success = await ref.read(admissionProvider.notifier).transferPatient(
          admission.admissionId,
          toWardId: toWardId,
          toBedId: result['bedId'],
          reason: result['reason'],
        );
    if (success && mounted) {
      AppAlert.success(context, AppStrings.t(ref, 'patientTransferredSuccess'));
    }
  }

  Future<void> _handleDischarge(AdmissionModel admission) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(AppStrings.t(ref, 'dischargePatientDialogTitle')),
            content: Text(AppStrings.t(ref, 'confirmDischargeQuestion')),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(AppStrings.t(ref, 'cancel')),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.error,
                  foregroundColor: AppTheme.white,
                ),
                child: Text(AppStrings.t(ref, 'dischargeAction')),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    final success = await ref.read(admissionProvider.notifier).dischargePatient(
          admission.admissionId,
          dischargeDestination: 'home',
        );
    if (success) {
      AppAlert.success(context, AppStrings.t(ref, 'patientDischargedSuccess'));
    }
  }

  String _displayStatus(String? value) {
    if (value == null) return AppStrings.t(ref, 'allStatuses');
    switch (value.toLowerCase()) {
      case 'admitted':
        return AppStrings.t(ref, 'statusAdmitted');
      case 'discharged':
        return AppStrings.t(ref, 'statusDischarged');
      case 'transferred':
        return AppStrings.t(ref, 'statusTransferred');
      case 'pending':
        return AppStrings.t(ref, 'statusPending');
      default:
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  String _displayAdmissionType(String? value) {
    if (value == null) return AppStrings.t(ref, 'allAdmissionTypes');
    switch (value.toLowerCase()) {
      case 'elective':
        return AppStrings.t(ref, 'admissionTypeElective');
      case 'emergency':
        return AppStrings.t(ref, 'admissionTypeEmergency');
      case 'medical':
        return AppStrings.t(ref, 'admissionTypeMedical');
      case 'surgical':
        return AppStrings.t(ref, 'admissionTypeSurgical');
      default:
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(admissionProvider);
    final admissions = state.searchResult?.admissions ?? <AdmissionModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;

    return AuthenticatedShell(
      activeNav: 'admissions',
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
                              labelText: AppStrings.t(ref, 'searchAdmissionsLabel'),
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: AppStrings.t(ref, 'clearSearchTooltip'),
                                      icon: const Icon(Icons.close_rounded, size: 17),
                                      onPressed: _clearSearch,
                                    ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () async {
                            final created = await showDialog<bool>(
                              context: context,
                              builder: (_) => const AdmissionForm(),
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
                          child: Text(AppStrings.t(ref, 'newAdmission')),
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
                                        .map(
                                          (status) => DropdownMenuItem(
                                            value: status,
                                            child: Text(_displayStatus(status)),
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
                                  labelText: AppStrings.t(ref, 'admissionTypeLabel'),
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
                                    items: _admissionTypeOptions
                                        .map(
                                          (type) => DropdownMenuItem(
                                            value: type,
                                            child: Text(_displayAdmissionType(type)),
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
                              decoration: BoxDecoration(
                                border: Border.all(color: AppTheme.border),
                                borderRadius: BorderRadius.circular(0),
                              ),
                              child: IconButton(
                                tooltip: _sortAscending ? AppStrings.t(ref, 'sortDescending') : AppStrings.t(ref, 'sortAscending'),
                                onPressed: () {
                                  setState(() {
                                    _sortAscending = !_sortAscending;
                                    _currentPage = 1;
                                  });
                                  _search();
                                },
                                icon: Icon(
                                  _sortAscending
                                      ? Icons.arrow_upward_rounded
                                      : Icons.arrow_downward_rounded,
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
                              const Icon(
                                Icons.help_outline_rounded,
                                size: 15,
                                color: AppTheme.inkMuted,
                              ),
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
                                    body: AppStrings.t(ref, 'liveSearchBody'),
                                  ),
                                  _HelpTip(
                                    icon: Icons.remove_red_eye_outlined,
                                    title: AppStrings.t(ref, 'viewingDetailsTitle'),
                                    body: AppStrings.t(ref, 'viewingDetailsBody'),
                                  ),
                                  _HelpTip(
                                    icon: Icons.swap_horiz_rounded,
                                    title: AppStrings.t(ref, 'transfersTitle'),
                                    body: AppStrings.t(ref, 'transfersBody'),
                                  ),
                                  _HelpTip(
                                    icon: Icons.exit_to_app_rounded,
                                    title: AppStrings.t(ref, 'dischargeTitle'),
                                    body: AppStrings.t(ref, 'dischargeBody'),
                                  ),
                                  _HelpTip(
                                    icon: Icons.add_circle_outline,
                                    title: AppStrings.t(ref, 'newAdmissionsTitle'),
                                    body: AppStrings.t(ref, 'newAdmissionsBody'),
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
                                    const Icon(
                                      Icons.keyboard_rounded,
                                      size: 14,
                                      color: AppTheme.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        AppStrings.t(ref, 'tipPressEnterAdmissions'),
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
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  )
                else if (admissions.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 40,
                            color: AppTheme.inkFaint,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            AppStrings.t(ref, 'noAdmissionsFound'),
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
                                        child: _AdmissionsTable(
                                          admissions: admissions,
                                          onView: _showAdmissionDetails,
                                          onTransfer: _handleTransfer,
                                          onDischarge: _handleDischarge,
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
                if (admissions.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${AppStrings.t(ref, 'showingOfAdmissions')} ${admissions.length} ${AppStrings.t(ref, 'ofWord')} $total ${AppStrings.t(ref, 'admissionsWord')}',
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
                          Text(
                            '$_currentPage / $totalPages',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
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

class _AdmissionsTable extends ConsumerWidget {
  final List<AdmissionModel> admissions;
  final ValueChanged<AdmissionModel> onView;
  final ValueChanged<AdmissionModel> onTransfer;
  final ValueChanged<AdmissionModel> onDischarge;

  const _AdmissionsTable({
    required this.admissions,
    required this.onView,
    required this.onTransfer,
    required this.onDischarge,
  });

  // FIX: was `[2, 4, 2, 2, 2, 2]` — only 6 entries for 7 header columns
  // (Admission ID, Patient, Ward, Bed, Status, Admitted, Actions). The row
  // below reads _flexes[6] for the Actions column, which threw
  // "RangeError: Index out of range: index should be less than 6: 6" as
  // soon as there was at least one admission to render — the header row
  // hardcodes its own 7 flex values directly, so this list going stale
  // wasn't caught until real data made it through.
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
              _HeaderCell(AppStrings.t(ref, 'admissionIdHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'patientHeader'), flex: 4),
              _HeaderCell(AppStrings.t(ref, 'wardHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'bedHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'statusHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'admittedHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: 2, alignEnd: true),
            ],
          ),
        ),
        ...admissions.asMap().entries.map((entry) {
          final index = entry.key;
          final admission = entry.value;
          return Container(
            decoration: BoxDecoration(
              color: index.isEven
                  ? AppTheme.surface
                  : AppTheme.canvas.withOpacity(0.4),
              border: const Border(
                bottom: BorderSide(color: AppTheme.border, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: _flexes[0],
                  child: Text(
                    admission.admissionId,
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
                        admission.patientName ?? admission.patientId,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        admission.hospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable'),
                        style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Text(
                    admission.wardName ?? admission.wardId ?? '—',
                    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Text(
                    admission.bedNumber ?? admission.bedId ?? '—',
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: _StatusBadge(status: admission.status),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: Text(
                    admission.admissionDate.toLocal().toString().split(' ').first,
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
                        tooltip: AppStrings.t(ref, 'viewAdmissionTooltip'),
                        icon: Icons.remove_red_eye_outlined,
                        onPressed: () => onView(admission),
                      ),
                      _RowIconButton(
                        tooltip: AppStrings.t(ref, 'transferPatientTooltip'),
                        icon: Icons.swap_horiz_rounded,
                        onPressed: () => onTransfer(admission),
                      ),
                      _RowIconButton(
                        tooltip: AppStrings.t(ref, 'dischargePatientTooltip'),
                        icon: Icons.exit_to_app_rounded,
                        color: AppTheme.error,
                        onPressed: () => onDischarge(admission),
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

class _TransferDialog extends StatefulWidget {
  final AdmissionModel admission;
  const _TransferDialog({required this.admission});

  @override
  State<_TransferDialog> createState() => _TransferDialogState();
}

class _TransferDialogState extends State<_TransferDialog> {
  String? _wardId;
  String? _bedId;
  final _reasonController = TextEditingController();
  bool _touched = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admission = widget.admission;

    return Consumer(
      builder: (context, ref, _) {
        final currentLocation = [
          admission.wardName,
          if (admission.bedNumber != null) '${AppStrings.t(ref, 'bedWord')} ${admission.bedNumber}',
        ].where((s) => s != null && s.isNotEmpty).join(', ');
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'transferPatientDialogTitle')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    admission.patientName ?? admission.patientId,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  if (currentLocation.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 14),
                      child: Text(
                        '${AppStrings.t(ref, 'currentlyInLabel')} $currentLocation',
                        style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                      ),
                    )
                  else
                    const SizedBox(height: 14),
                  // Same searchable ward + available-beds-only picker used on
                  // the admission form — the admin picks a ward/bed by name,
                  // never by typing an ID.
                  WardBedPicker(
                    onChanged: (wardId, bedId) {
                      setState(() {
                        _wardId = wardId;
                        _bedId = bedId;
                        _touched = true;
                      });
                    },
                  ),
                  if (_touched && (_wardId == null || _wardId!.isEmpty))
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        AppStrings.t(ref, 'pleaseSelectDestinationWard'),
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _reasonController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'reasonForTransferOptional'),
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.t(ref, 'cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() => _touched = true);
                if (_wardId == null || _wardId!.isEmpty) return;
                Navigator.of(context).pop({
                  'wardId': _wardId,
                  'bedId': _bedId,
                  'reason': _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
                });
              },
              child: Text(AppStrings.t(ref, 'transferAction')),
            ),
          ],
        );
      },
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

class _StatusBadge extends ConsumerWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalized = status.toLowerCase();
    final color = normalized == 'admitted'
        ? AppTheme.success
        : normalized == 'discharged'
            ? AppTheme.secondary
            : normalized == 'transferred'
                ? AppTheme.warning
                : AppTheme.inkMuted;
    final bg = normalized == 'admitted'
      ? AppTheme.successMuted
      : normalized == 'discharged'
        ? AppTheme.primaryMuted
        : normalized == 'transferred'
          ? AppTheme.warningMuted
          : AppTheme.surface;
    final label = switch (normalized) {
      'admitted' => AppStrings.t(ref, 'statusAdmitted'),
      'discharged' => AppStrings.t(ref, 'statusDischarged'),
      'transferred' => AppStrings.t(ref, 'statusTransferred'),
      'pending' => AppStrings.t(ref, 'statusPending'),
      _ => status.isNotEmpty
          ? '${status[0].toUpperCase()}${status.substring(1)}'
          : AppStrings.t(ref, 'unknownStatus'),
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
