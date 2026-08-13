import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/imaging_model.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/imaging_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart' show fetchPatients;
import 'package:mustteach_emr/presentation/widgets/access_denied_view.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

String _priorityLabel(WidgetRef ref, String? p) {
  switch (p) {
    case null:
      return AppStrings.t(ref, 'allPriorities');
    case 'stat':
      return AppStrings.t(ref, 'priorityStat');
    case 'urgent':
      return AppStrings.t(ref, 'priorityUrgent');
    default:
      return AppStrings.t(ref, 'priorityRoutine');
  }
}

Color _priorityColor(String p) {
  switch (p) {
    case 'stat':
      return AppTheme.error;
    case 'urgent':
      return AppTheme.warning;
    default:
      return AppTheme.inkMuted;
  }
}

String _modalityLabel(WidgetRef ref, String? m) {
  if (m == null || m.isEmpty) return AppStrings.t(ref, 'allModalities');
  switch (m) {
    case 'xray':
      return 'X-Ray';
    case 'ct':
      return 'CT';
    case 'mri':
      return 'MRI';
    case 'ultrasound':
      return 'Ultrasound';
    case 'fluoroscopy':
      return 'Fluoroscopy';
    case 'nuclear':
      return 'Nuclear Medicine';
    default:
      return m;
  }
}

/// The sidebar's "Imaging" destination.
///
/// REBUILT: this used to require selecting a patient before any data
/// appeared at all. Every other list screen in the system — Vitals,
/// Prescriptions, Lab Results, Clinical Notes — pulls all its data up
/// front into one searchable/filterable/sortable table with no patient
/// pre-selection required, so this now does the same: GET
/// /api/imaging/requests lists every request across every patient.
/// Creating a new request still needs a patient, same as ordering any
/// study does in real life — that's now asked for inside the "New
/// imaging request" dialog itself instead of gating the whole screen.
class ImagingScreen extends ConsumerStatefulWidget {
  const ImagingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ImagingScreen> createState() => _ImagingScreenState();
}

class _ImagingScreenState extends ConsumerState<ImagingScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  String? _selectedStatusFilter;
  String? _selectedPriorityFilter;
  String? _selectedModalityFilter;
  String _sortField = 'requested_at';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  int _currentPage = 1;
  final int _limit = 20;

  static const _statusOptions = <String?>[null, 'requested', 'scheduled', 'completed', 'cancelled'];
  static const _priorityOptions = <String?>[null, 'routine', 'urgent', 'stat'];
  static const _modalityOptions = <String?>[null, 'xray', 'ct', 'mri', 'ultrasound', 'fluoroscopy', 'nuclear', 'other'];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'requested_at', 'labelKey': 'newestFirst'},
    {'value': 'status', 'labelKey': 'statusLabel'},
    {'value': 'priority', 'labelKey': 'priorityHeader'},
    {'value': 'modality', 'labelKey': 'modalityHeader'},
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
    await ref.read(imagingProvider.notifier).search(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          status: _selectedStatusFilter,
          priority: _selectedPriorityFilter,
          modality: _selectedModalityFilter,
        );
  }

  void _resetFilters() {
    setState(() {
      _selectedStatusFilter = null;
      _selectedPriorityFilter = null;
      _selectedModalityFilter = null;
      _sortField = 'requested_at';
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

  Future<void> _openRequestDetail(ImagingRequestModel request, {required bool canCreateResult, required bool canSign}) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _ImagingDetailDialog(request: request, canCreateResult: canCreateResult, canSign: canSign),
    );
    _search();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final role = authState.user?.role;

    if (!RolePermissions.canAccessImagingModule(role)) {
      return AuthenticatedShell(
        activeNav: 'imaging',
        child: AccessDeniedView(message: AppStrings.t(ref, 'imagingAccessRestrictedMessage')),
      );
    }

    final state = ref.watch(imagingProvider);
    final requests = state.searchResult?.requests ?? <ImagingRequestModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;
    final canCreateRequest = RolePermissions.canCreateImagingRequest(role);
    final canCreateResult = RolePermissions.canCreateImagingResult(role);
    final canSign = RolePermissions.canSignImagingResult(role);

    return AuthenticatedShell(
      activeNav: 'imaging',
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
                              labelText: AppStrings.t(ref, 'searchImagingLabel'),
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
                        if (canCreateRequest) ...[
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () async {
                              final created = await showDialog<bool>(
                                context: context,
                                builder: (_) => const _ImagingRequestFormDialog(),
                              );
                              if (created == true) {
                                _currentPage = 1;
                                await _search();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: AppTheme.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(AppStrings.t(ref, 'newImagingRequestButton')),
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
                          width: 170,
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
                                      child: Text(s ?? AppStrings.t(ref, 'allStatuses'), style: const TextStyle(fontSize: 12.5)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedStatusFilter = value;
                                _currentPage = 1;
                              });
                              _search();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: DropdownButtonFormField<String?>(
                            value: _selectedPriorityFilter,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            items: _priorityOptions
                                .map((p) => DropdownMenuItem<String?>(
                                      value: p,
                                      child: Text(_priorityLabel(ref, p), style: const TextStyle(fontSize: 12.5)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedPriorityFilter = value;
                                _currentPage = 1;
                              });
                              _search();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 180,
                          child: DropdownButtonFormField<String?>(
                            value: _selectedModalityFilter,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            items: _modalityOptions
                                .map((m) => DropdownMenuItem<String?>(
                                      value: m,
                                      child: Text(_modalityLabel(ref, m), style: const TextStyle(fontSize: 12.5)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedModalityFilter = value;
                                _currentPage = 1;
                              });
                              _search();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 170,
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
                                      title: AppStrings.t(ref, 'imagingHelpAllTitle'),
                                      body: AppStrings.t(ref, 'imagingHelpAllBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.warning_amber_rounded,
                                      title: AppStrings.t(ref, 'imagingHelpSafetyTitle'),
                                      body: AppStrings.t(ref, 'imagingHelpSafetyBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.fact_check_outlined,
                                      title: AppStrings.t(ref, 'imagingHelpReportTitle'),
                                      body: AppStrings.t(ref, 'imagingHelpReportBody'),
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
                    child: state.isLoading && requests.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : requests.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.image_search_rounded, size: 40, color: AppTheme.inkFaint),
                                      const SizedBox(height: 10),
                                      Text(AppStrings.t(ref, 'noResultsFound')),
                                    ],
                                  ),
                                ),
                              )
                            : SingleChildScrollView(
                                child: _ImagingTable(
                                  requests: requests,
                                  onView: (r) => _openRequestDetail(r, canCreateResult: canCreateResult, canSign: canSign),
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

class _ImagingTable extends ConsumerWidget {
  final List<ImagingRequestModel> requests;
  final ValueChanged<ImagingRequestModel> onView;

  const _ImagingTable({required this.requests, required this.onView});

  // Patient, Modality/Body part, Priority, Status, Requested, Actions.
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
              _HeaderCell(AppStrings.t(ref, 'modalityHeader'), flex: _flexes[1]),
              _HeaderCell(AppStrings.t(ref, 'priorityHeader'), flex: _flexes[2]),
              _HeaderCell(AppStrings.t(ref, 'statusHeader'), flex: _flexes[3]),
              _HeaderCell(AppStrings.t(ref, 'dateHeader'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: _flexes[5], alignEnd: true),
            ],
          ),
        ),
        ...requests.asMap().entries.map((entry) {
          final index = entry.key;
          final r = entry.value;
          return InkWell(
            onTap: () => onView(r),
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
                          r.queuePatientName ?? AppStrings.t(ref, 'unknown'),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          r.queuePatientHospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable'),
                          style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: _flexes[1],
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (r.isPregnant)
                          const Padding(
                            padding: EdgeInsets.only(right: 5),
                            child: Icon(Icons.pregnant_woman_rounded, size: 15, color: AppTheme.warning),
                          ),
                        if (r.contrastAllergy)
                          const Padding(
                            padding: EdgeInsets.only(right: 5),
                            child: Icon(Icons.warning_amber_rounded, size: 15, color: AppTheme.error),
                          ),
                        Flexible(
                          child: Text(
                            '${_modalityLabel(ref, r.modality)} — ${r.bodyPart}',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: _flexes[2],
                    child: Container(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        color: _priorityColor(r.priority).withOpacity(0.12),
                        child: Text(
                          _priorityLabel(ref, r.priority),
                          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: _priorityColor(r.priority)),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: _flexes[3],
                    child: Text(
                      r.status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: r.status == 'completed' ? AppTheme.success : AppTheme.accent,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: _flexes[4],
                    child: Text(
                      r.requestedAt.toLocal().toString().split(' ').first,
                      style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: _flexes[5],
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: AppStrings.t(ref, 'viewRequestTooltip'),
                        icon: const Icon(Icons.remove_red_eye_outlined, size: 17, color: AppTheme.inkMuted),
                        onPressed: () => onView(r),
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

/// Row-tap destination — shows the full request plus its result (if any),
/// with report/sign actions. Replaces the old inline-expanding card now
/// that requests are rows in a shared table rather than a per-patient
/// card list.
class _ImagingDetailDialog extends ConsumerStatefulWidget {
  final ImagingRequestModel request;
  final bool canCreateResult;
  final bool canSign;

  const _ImagingDetailDialog({required this.request, required this.canCreateResult, required this.canSign});

  @override
  ConsumerState<_ImagingDetailDialog> createState() => _ImagingDetailDialogState();
}

class _ImagingDetailDialogState extends ConsumerState<_ImagingDetailDialog> {
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(imagingProvider.notifier).loadResultFor(widget.request.id);
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    final result = ref.watch(imagingProvider).resultsByRequestId[r.id];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${_modalityLabel(ref, r.modality)} — ${r.bodyPart}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  '${r.queuePatientName ?? AppStrings.t(ref, 'unknown')} · ${r.queuePatientHospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable')}',
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      color: _priorityColor(r.priority).withOpacity(0.12),
                      child: Text(
                        _priorityLabel(ref, r.priority),
                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: _priorityColor(r.priority)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (r.isPregnant)
                      const Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: Icon(Icons.pregnant_woman_rounded, size: 18, color: AppTheme.warning),
                      ),
                    if (r.contrastAllergy)
                      const Icon(Icons.warning_amber_rounded, size: 18, color: AppTheme.error),
                    const Spacer(),
                    Text(
                      r.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: r.status == 'completed' ? AppTheme.success : AppTheme.accent,
                      ),
                    ),
                  ],
                ),
                if (r.clinicalIndication != null && r.clinicalIndication!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(AppStrings.t(ref, 'indicationLabel'),
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.inkMuted)),
                  Text(r.clinicalIndication!, style: const TextStyle(fontSize: 13)),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 20,
                  runSpacing: 6,
                  children: [
                    if (r.requestedByName != null && r.requestedByName!.isNotEmpty)
                      _metaKv(AppStrings.t(ref, 'requestedByLabel'), r.requestedByName!),
                    _metaKv(AppStrings.t(ref, 'requestedAtLabel'), _formatDateTime(r.requestedAt)),
                    _metaKv(
                      AppStrings.t(ref, 'contrastRequiredLabel'),
                      r.contrastRequired ? AppStrings.t(ref, 'yes') : AppStrings.t(ref, 'no'),
                    ),
                    if (r.contrastAllergy) _metaKv(AppStrings.t(ref, 'contrastAllergyLabel'), AppStrings.t(ref, 'yes')),
                  ],
                ),
                const Divider(height: 24),
                if (!_loaded)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  )
                else
                  _buildResultSection(result),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(AppStrings.t(ref, 'close')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _metaKv(String label, String value) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 11.5, color: AppTheme.ink),
        children: [
          TextSpan(text: '$label: ', style: const TextStyle(color: AppTheme.inkMuted, fontWeight: FontWeight.w600)),
          TextSpan(text: value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime d) {
    final local = d.toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day} ${months[local.month - 1]} ${local.year}, $hh:$mm';
  }

  Widget _buildResultSection(ImagingResultModel? result) {
    final r = widget.request;

    if (result == null) {
      if (!widget.canCreateResult) {
        return Text(AppStrings.t(ref, 'noReportYet'), style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted));
      }
      return Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: () async {
            final saved = await showDialog<bool>(
              context: context,
              builder: (_) => _ImagingResultFormDialog(requestId: r.id, patientId: r.patientId),
            );
            if (saved == true && mounted) setState(() {});
          },
          icon: const Icon(Icons.description_outlined, size: 16),
          label: Text(AppStrings.t(ref, 'reportFindingsButton')),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (result.isCritical)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            color: AppTheme.error.withOpacity(0.1),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, size: 16, color: AppTheme.error),
                const SizedBox(width: 6),
                Text(AppStrings.t(ref, 'criticalFindingLabel'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.error)),
              ],
            ),
          ),
        if (result.isAbnormal)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 15, color: AppTheme.warning),
                const SizedBox(width: 6),
                Text(AppStrings.t(ref, 'abnormalLabel'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.warning)),
              ],
            ),
          ),
        if (result.findings != null && result.findings!.isNotEmpty) ...[
          Text(AppStrings.t(ref, 'findingsLabel'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.inkMuted)),
          Text(result.findings!, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 8),
        ],
        if (result.impressions != null && result.impressions!.isNotEmpty) ...[
          Text(AppStrings.t(ref, 'impressionsLabel'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.inkMuted)),
          Text(result.impressions!, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 8),
        ],
        if (result.recommendations != null && result.recommendations!.isNotEmpty) ...[
          Text(AppStrings.t(ref, 'recommendationsLabel'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.inkMuted)),
          Text(result.recommendations!, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Text(
              result.status == 'signed' ? AppStrings.t(ref, 'signedLabel') : AppStrings.t(ref, 'awaitingSignatureLabel'),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: result.status == 'signed' ? AppTheme.success : AppTheme.warning,
              ),
            ),
            const Spacer(),
            if (widget.canSign && result.status != 'signed')
              TextButton.icon(
                onPressed: () async {
                  final ok = await ref.read(imagingProvider.notifier).signResult(result.id, r.id);
                  if (context.mounted && ok) {
                    AppAlert.success(context, AppStrings.t(ref, 'reportSignedSuccess'));
                    setState(() {});
                  }
                },
                icon: const Icon(Icons.verified_rounded, size: 16),
                label: Text(AppStrings.t(ref, 'signReportButton')),
              ),
          ],
        ),
        if ((result.reportedByName != null && result.reportedByName!.isNotEmpty) || result.signedAt != null) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 20,
            runSpacing: 6,
            children: [
              if (result.reportedByName != null && result.reportedByName!.isNotEmpty)
                _metaKv(AppStrings.t(ref, 'reportedByLabel'), result.reportedByName!),
              if (result.signedAt != null) _metaKv(AppStrings.t(ref, 'signedAtLabel'), _formatDateTime(result.signedAt!)),
            ],
          ),
        ],
      ],
    );
  }
}

class _ImagingRequestFormDialog extends ConsumerStatefulWidget {
  const _ImagingRequestFormDialog();

  @override
  ConsumerState<_ImagingRequestFormDialog> createState() => _ImagingRequestFormDialogState();
}

class _ImagingRequestFormDialogState extends ConsumerState<_ImagingRequestFormDialog> {
  PatientLookup? _selectedPatient;
  String _modality = 'xray';
  final _bodyPartController = TextEditingController();
  final _indicationController = TextEditingController();
  String _priority = 'routine';
  bool _isPregnant = false;
  bool _contrastRequired = false;
  bool _contrastAllergy = false;
  bool _submitting = false;
  String? _error;

  static const _modalities = ['xray', 'ct', 'mri', 'ultrasound', 'fluoroscopy', 'nuclear', 'other'];

  @override
  void dispose() {
    _bodyPartController.dispose();
    _indicationController.dispose();
    super.dispose();
  }

  Future<void> _submit({bool acknowledgeRisk = false, String? riskAcknowledgmentReason}) async {
    if (_selectedPatient == null) {
      setState(() => _error = AppStrings.t(ref, 'patientRequiredError'));
      return;
    }
    if (_bodyPartController.text.trim().isEmpty) {
      setState(() => _error = AppStrings.t(ref, 'bodyPartRequiredError'));
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    final result = await ref.read(imagingProvider.notifier).createRequest(
          patientId: _selectedPatient!.id,
          modalityType: _modality,
          bodyPart: _bodyPartController.text.trim(),
          clinicalIndication: _indicationController.text.trim().isEmpty ? null : _indicationController.text.trim(),
          priority: _priority,
          isPregnant: _isPregnant,
          contrastRequired: _contrastRequired,
          contrastAllergy: _contrastAllergy,
          acknowledgeRisk: acknowledgeRisk,
          riskAcknowledgmentReason: riskAcknowledgmentReason,
        );
    if (!mounted) return;
    setState(() => _submitting = false);

    switch (result.outcome) {
      case ImagingSaveOutcome.success:
        Navigator.of(context).pop(true);
        AppAlert.success(context, AppStrings.t(ref, 'imagingRequestCreatedSuccess'));
        break;
      case ImagingSaveOutcome.needsAcknowledgment:
        // ADDED (imaging safety build-out): this is the server telling us
        // the order genuinely is dangerous as specified — not a generic
        // error. Show exactly what it flagged and require an explicit,
        // reasoned override rather than silently retrying or failing.
        final acknowledged = await _showSafetyAcknowledgmentDialog(result.risks);
        if (acknowledged != null && mounted) {
          await _submit(acknowledgeRisk: true, riskAcknowledgmentReason: acknowledged);
        }
        break;
      case ImagingSaveOutcome.failure:
        AppAlert.error(context, result.errorMessage ?? AppStrings.t(ref, 'somethingWentWrong'));
        break;
    }
  }

  /// Returns the typed override reason if the clinician confirms, or null
  /// if they back out instead.
  Future<String?> _showSafetyAcknowledgmentDialog(List<ImagingSafetyRisk> risks) {
    final reasonController = TextEditingController();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppTheme.error, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(AppStrings.t(ref, 'safetyAcknowledgmentTitle'))),
          ],
        ),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...risks.map((r) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    color: AppTheme.error.withOpacity(0.08),
                    child: Text(r.message, style: const TextStyle(fontSize: 13, color: AppTheme.ink)),
                  )),
              const SizedBox(height: 8),
              Text(AppStrings.t(ref, 'safetyAcknowledgmentPrompt'),
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted)),
              const SizedBox(height: 10),
              TextField(
                controller: reasonController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'overrideReasonLabel'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppStrings.t(ref, 'backOutButton')),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) return;
              Navigator.of(dialogContext).pop(reason);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: AppTheme.white),
            child: Text(AppStrings.t(ref, 'proceedAnywayButton')),
          ),
        ],
      ),
    ).whenComplete(reasonController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    // A dangerous-contraindication signal, not a hard block — the brief
    // calls for a *warning*, not preventing the order outright (the
    // clinician may have already weighed this, e.g. planning a
    // non-contrast protocol or accepting documented pre-medication risk).
    final showContrastWarning = _contrastRequired && _contrastAllergy;
    final api = ref.watch(apiClientProvider);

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
                Text(AppStrings.t(ref, 'newImagingRequestButton'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                SearchableSelectField<PatientLookup>(
                  label: AppStrings.t(ref, 'selectPatientLabel'),
                  hint: AppStrings.t(ref, 'searchByNameOrHospitalNo'),
                  prefixIcon: Icons.person_search_rounded,
                  fetchOptions: (q) => fetchPatients(api, q),
                  onSelected: (opt) => setState(() => _selectedPatient = opt?.data),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _modality,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'modalityLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  items: _modalities.map((m) => DropdownMenuItem(value: m, child: Text(_modalityLabel(ref, m)))).toList(),
                  onChanged: (v) => setState(() => _modality = v ?? 'xray'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _bodyPartController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'bodyPartLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _indicationController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'clinicalIndicationOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _priority,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'priorityLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  items: [
                    DropdownMenuItem(value: 'routine', child: Text(_priorityLabel(ref, 'routine'))),
                    DropdownMenuItem(value: 'urgent', child: Text(_priorityLabel(ref, 'urgent'))),
                    DropdownMenuItem(value: 'stat', child: Text(_priorityLabel(ref, 'stat'))),
                  ],
                  onChanged: (v) => setState(() => _priority = v ?? 'routine'),
                ),
                const SizedBox(height: 4),
                CheckboxListTile(
                  value: _isPregnant,
                  onChanged: (v) => setState(() => _isPregnant = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(AppStrings.t(ref, 'patientIsPregnantLabel'), style: const TextStyle(fontSize: 13)),
                ),
                CheckboxListTile(
                  value: _contrastRequired,
                  onChanged: (v) => setState(() => _contrastRequired = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(AppStrings.t(ref, 'contrastRequiredLabel'), style: const TextStyle(fontSize: 13)),
                ),
                CheckboxListTile(
                  value: _contrastAllergy,
                  onChanged: (v) => setState(() => _contrastAllergy = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(AppStrings.t(ref, 'contrastAllergyLabel'), style: const TextStyle(fontSize: 13)),
                ),
                if (showContrastWarning)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(10),
                    color: AppTheme.error.withOpacity(0.1),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, size: 18, color: AppTheme.error),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppStrings.t(ref, 'contrastAllergyWarning'),
                            style: const TextStyle(fontSize: 12, color: AppTheme.error, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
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

class _ImagingResultFormDialog extends ConsumerStatefulWidget {
  final String requestId;
  final String patientId;
  const _ImagingResultFormDialog({required this.requestId, required this.patientId});

  @override
  ConsumerState<_ImagingResultFormDialog> createState() => _ImagingResultFormDialogState();
}

class _ImagingResultFormDialogState extends ConsumerState<_ImagingResultFormDialog> {
  final _findingsController = TextEditingController();
  final _impressionsController = TextEditingController();
  final _recommendationsController = TextEditingController();
  bool _isAbnormal = false;
  bool _isCritical = false;
  bool _submitting = false;

  @override
  void dispose() {
    _findingsController.dispose();
    _impressionsController.dispose();
    _recommendationsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final ok = await ref.read(imagingProvider.notifier).createResult(
          requestId: widget.requestId,
          patientId: widget.patientId,
          findings: _findingsController.text.trim().isEmpty ? null : _findingsController.text.trim(),
          impressions: _impressionsController.text.trim().isEmpty ? null : _impressionsController.text.trim(),
          recommendations: _recommendationsController.text.trim().isEmpty ? null : _recommendationsController.text.trim(),
          isAbnormal: _isAbnormal,
          isCritical: _isCritical,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop(true);
      AppAlert.success(context, AppStrings.t(ref, 'imagingReportSavedSuccess'));
    } else {
      final err = ref.read(imagingProvider).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.t(ref, 'reportFindingsButton'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                TextField(
                  controller: _findingsController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'findingsOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _impressionsController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'impressionsOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _recommendationsController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'recommendationsOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 4),
                CheckboxListTile(
                  value: _isAbnormal,
                  onChanged: (v) => setState(() => _isAbnormal = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(AppStrings.t(ref, 'abnormalFindingLabel'), style: const TextStyle(fontSize: 13)),
                ),
                CheckboxListTile(
                  value: _isCritical,
                  onChanged: (v) => setState(() => _isCritical = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(AppStrings.t(ref, 'criticalFindingCheckboxLabel'), style: const TextStyle(fontSize: 13, color: AppTheme.error)),
                ),
                const SizedBox(height: 14),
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
