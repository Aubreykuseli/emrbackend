import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/lab_order_model.dart';
import 'package:mustteach_emr/presentation/providers/lab_order_provider.dart';
import 'package:mustteach_emr/presentation/screens/lab_order_detail_screen.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

String labResultStatusLabel(WidgetRef ref, String? value) {
  if (value == null) return AppStrings.t(ref, 'allLabStatuses');
  switch (value.toLowerCase()) {
    case 'preliminary':
      return AppStrings.t(ref, 'resultStatusPreliminary');
    case 'verified':
      return AppStrings.t(ref, 'statusVerified');
    case 'reported':
      return AppStrings.t(ref, 'statusReported');
    case 'amended':
      return AppStrings.t(ref, 'resultStatusAmended');
    default:
      return value.isEmpty ? AppStrings.t(ref, 'unknown') : value;
  }
}

/// Standalone list of every lab result across every order/patient — fills
/// the gap noted in the Laboratory handoff: results were previously only
/// ever viewable nested under their order (via [LabOrderDetailScreen]),
/// never as their own paginated list (e.g. "all critical results today").
/// Same shell/search/filter/pagination conventions as [LaboratoryScreen],
/// kept in its own file since it's a distinct resource with its own filters
/// (result status / abnormal / critical) rather than a tab on Laboratory.
class LabResultsScreen extends ConsumerStatefulWidget {
  const LabResultsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LabResultsScreen> createState() => _LabResultsScreenState();
}

class _LabResultsScreenState extends ConsumerState<LabResultsScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;

  String? _selectedStatusFilter;
  bool? _selectedAbnormalFilter;
  bool? _selectedCriticalFilter;
  String _sortField = 'created_at';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  int _currentPage = 1;
  final int _limit = 20;
  bool _isBusy = false;

  static const _statusOptions = <String?>[null, 'preliminary', 'verified', 'reported', 'amended'];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'created_at', 'labelKey': 'newestFirst'},
    {'value': 'result_status', 'labelKey': 'statusLabel'},
    {'value': 'test_name', 'labelKey': 'testNameLabel'},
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
    await ref.read(labResultProvider.notifier).searchLabResults(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          resultStatus: _selectedStatusFilter,
          isAbnormal: _selectedAbnormalFilter,
          isCritical: _selectedCriticalFilter,
        );
  }

  Future<void> _refresh() async => _search();

  void _resetFilters() {
    setState(() {
      _selectedStatusFilter = null;
      _selectedAbnormalFilter = null;
      _selectedCriticalFilter = null;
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

  /// Results don't carry the full order object, only `orderId` — fetch it
  /// (works whether it's cached locally or needs an API round trip, same
  /// as any other getLabOrderById call) before pushing the order's detail
  /// screen, where verify/add-result already live.
  Future<void> _openOrder(LabResultModel result) async {
    setState(() => _isBusy = true);
    try {
      final order = await ref.read(labOrderProvider.notifier).getLabOrderById(result.orderId);
      if (!mounted) return;
      final changed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => LabOrderDetailScreen(order: order)),
      );
      if (changed == true) await _search();
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.toString().replaceFirst('Exception: ', ''), title: AppStrings.t(ref, 'errorLabel'));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _verify(LabResultModel result) async {
    setState(() => _isBusy = true);
    final success = await ref.read(labResultProvider.notifier).verifyLabResult(result.resultId);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      AppAlert.success(context, AppStrings.t(ref, 'resultVerifiedSuccess'));
    } else {
      AppAlert.error(
        context,
        ref.read(labResultProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(labResultProvider);
    final results = state.searchResult?.results ?? <LabResultModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;

    return AuthenticatedShell(
      activeNav: 'labResults',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.t(ref, 'labResultsBreadcrumb'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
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
                        labelText: AppStrings.t(ref, 'searchLabResultsLabel'),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              AppStrings.t(ref, 'filterAndSort'),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700, color: AppTheme.ink),
                            ),
                            const Spacer(),
                            TextButton(onPressed: _resetFilters, child: Text(AppStrings.t(ref, 'resetLabel'))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            SizedBox(
                              width: 220,
                              child: DropdownButtonFormField<String?>(
                                value: _selectedStatusFilter,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: AppStrings.t(ref, 'statusHeader'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                items: _statusOptions
                                    .map((s) => DropdownMenuItem(value: s, child: Text(labResultStatusLabel(ref, s))))
                                    .toList(),
                                onChanged: (v) {
                                  setState(() {
                                    _selectedStatusFilter = v;
                                    _currentPage = 1;
                                  });
                                  _search();
                                },
                              ),
                            ),
                            FilterChip(
                              label: Text(AppStrings.t(ref, 'abnormalLabel')),
                              selected: _selectedAbnormalFilter == true,
                              onSelected: (sel) {
                                setState(() {
                                  _selectedAbnormalFilter = sel ? true : null;
                                  _currentPage = 1;
                                });
                                _search();
                              },
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                              selectedColor: AppTheme.warningMuted,
                            ),
                            FilterChip(
                              label: Text(AppStrings.t(ref, 'criticalLabel')),
                              selected: _selectedCriticalFilter == true,
                              onSelected: (sel) {
                                setState(() {
                                  _selectedCriticalFilter = sel ? true : null;
                                  _currentPage = 1;
                                });
                                _search();
                              },
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                              selectedColor: AppTheme.error.withOpacity(0.15),
                            ),
                            SizedBox(
                              width: 220,
                              child: DropdownButtonFormField<String>(
                                value: _sortField,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: AppStrings.t(ref, 'sortByLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                items: _sortOptions
                                    .map((o) => DropdownMenuItem(
                                          value: o['value'],
                                          child: Text(AppStrings.t(ref, o['labelKey']!)),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  if (v == null) return;
                                  setState(() => _sortField = v);
                                  _search();
                                },
                              ),
                            ),
                            IconButton(
                              tooltip: AppStrings.t(ref, _sortAscending ? 'sortAscending' : 'sortDescending'),
                              icon: Icon(_sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded),
                              onPressed: () {
                                setState(() => _sortAscending = !_sortAscending);
                                _search();
                              },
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
                                      icon: Icons.list_alt_rounded,
                                      title: AppStrings.t(ref, 'labResultsHelpAllTitle'),
                                      body: AppStrings.t(ref, 'labResultsHelpAllBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.priority_high_rounded,
                                      title: AppStrings.t(ref, 'labResultsHelpFlagsTitle'),
                                      body: AppStrings.t(ref, 'labResultsHelpFlagsBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.fact_check_outlined,
                                      title: AppStrings.t(ref, 'labResultsHelpVerifyTitle'),
                                      body: AppStrings.t(ref, 'labResultsHelpVerifyBody'),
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
                const SizedBox(height: 10),
                // FIX: overflow — none of these three branches were
                // constrained, so the table's internal SingleChildScrollView
                // (line ~429) got an unbounded height from its LayoutBuilder
                // parent and just rendered at full content height instead of
                // scrolling within the available space, pushing the whole
                // page Column past its bounded height. Wrapping each branch
                // in Expanded gives LayoutBuilder a real height to work
                // with — same pattern _AppointmentsTable's container uses
                // in appointments_screen.dart.
                if (state.isLoading && results.isEmpty)
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  )
                else if (results.isEmpty)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(AppStrings.t(ref, 'noLabResultsFound'), style: const TextStyle(color: AppTheme.inkMuted)),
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
                                        child: _LabResultsTable(
                                          results: results,
                                          busy: _isBusy,
                                          onOpenOrder: _openOrder,
                                          onVerify: _verify,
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
                if (results.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${AppStrings.t(ref, 'showingOfLabOrders')} ${results.length} ${AppStrings.t(ref, 'ofWord')} $total ${AppStrings.t(ref, 'labResultsWord')}',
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

class _LabResultsTable extends ConsumerWidget {
  final List<LabResultModel> results;
  final bool busy;
  final void Function(LabResultModel) onOpenOrder;
  final void Function(LabResultModel) onVerify;

  const _LabResultsTable({
    required this.results,
    required this.busy,
    required this.onOpenOrder,
    required this.onVerify,
  });

  static const _flexes = [3, 3, 2, 2, 2, 2, 2];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Container(
          color: AppTheme.accentMuted,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              _HeaderCell(AppStrings.t(ref, 'testNameLabel'), flex: _flexes[0]),
              _HeaderCell(AppStrings.t(ref, 'patientHeader'), flex: _flexes[1]),
              _HeaderCell(AppStrings.t(ref, 'resultLabel'), flex: _flexes[2]),
              _HeaderCell(AppStrings.t(ref, 'flagsLabel'), flex: _flexes[3]),
              _HeaderCell(AppStrings.t(ref, 'statusHeader'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'dateHeader'), flex: _flexes[5]),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: _flexes[6], alignEnd: true),
            ],
          ),
        ),
        ...results.asMap().entries.map((entry) {
          final index = entry.key;
          final r = entry.value;
          return Container(
            decoration: BoxDecoration(
              color: r.isCritical
                  ? AppTheme.error.withOpacity(0.06)
                  : r.isAbnormal
                      ? AppTheme.warningMuted
                      : (index.isEven ? AppTheme.surface : AppTheme.canvas.withOpacity(0.4)),
              border: const Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: _flexes[0],
                  child: Text(
                    r.testName,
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
                  flex: _flexes[2],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${r.resultValue ?? r.resultNumeric ?? '—'} ${r.unit ?? ''}'.trim(),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (r.referenceRange != null)
                        Text(
                          'Ref: ${r.referenceRange}',
                          style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: r.isCritical
                      ? Text(AppStrings.t(ref, 'criticalLabel'),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.error))
                      : r.isAbnormal
                          ? Text(AppStrings.t(ref, 'abnormalLabel'),
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.warning))
                          : const Text('—', style: TextStyle(fontSize: 12.5, color: AppTheme.inkMuted)),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: Text(
                    labResultStatusLabel(ref, r.resultStatus),
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: Text(
                    r.createdAt != null ? r.createdAt!.toLocal().toString().split(' ').first : '—',
                    style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[6],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _RowIconButton(
                        tooltip: AppStrings.t(ref, 'viewLabResultTooltip'),
                        icon: Icons.remove_red_eye_outlined,
                        onPressed: busy ? () {} : () => onOpenOrder(r),
                      ),
                      if (r.resultStatus != 'verified')
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'verifyResultAction'),
                          icon: Icons.fact_check_outlined,
                          color: AppTheme.success,
                          onPressed: busy ? () {} : () => onVerify(r),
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
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: AppTheme.ink),
                ),
                const SizedBox(height: 4),
                Text(body, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
