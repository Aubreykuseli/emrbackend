import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/providers/incident_provider.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/data/models/incident_model.dart';
import 'package:mustteach_emr/presentation/widgets/incident_form.dart';
import 'package:mustteach_emr/presentation/widgets/incident_action_dialogs.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/screens/incident_detail_screen.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

/// Incidents screen — search/filter/sort/paginated table over
/// `incidents`. Built to match [TheatreScreen]'s screen shape exactly
/// (same search-bar card, filter/sort card, collapsible help section,
/// bordered table, and pagination footer) so this module feels like the
/// same app rather than a bolted-on screen. RBAC follows
/// RolePermissions.canViewIncidentReports (nav-gated at
/// AuthenticatedShell/nav_config.dart) / canManageIncidents /
/// canReportIncident, which mirror incidents.routes.js's role sets on
/// the backend exactly.
class IncidentsScreen extends ConsumerStatefulWidget {
  const IncidentsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<IncidentsScreen> createState() => _IncidentsScreenState();
}

class _IncidentsScreenState extends ConsumerState<IncidentsScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;

  String? _selectedSeverityFilter;
  String? _selectedStatusFilter;
  String _sortField = 'incident_date';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  int _currentPage = 1;
  final int _limit = 20;

  static const _statusOptions = <String?>[
    null,
    'reported',
    'under_review',
    'resolved',
    'closed',
  ];

  static const _severityOptions = <String?>[
    null,
    'near_miss',
    'no_harm',
    'minor',
    'moderate',
    'severe',
    'death',
  ];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'incident_date', 'labelKey': 'incidentDateLabel'},
    {'value': 'reported_at', 'labelKey': 'newestFirst'},
    {'value': 'severity', 'labelKey': 'severityLabel'},
    {'value': 'incident_type', 'labelKey': 'incidentTypeLabel'},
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

    await ref.read(incidentProvider.notifier).searchIncidents(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          severity: _selectedSeverityFilter,
          status: _selectedStatusFilter,
        );
  }

  Future<void> _refresh() async {
    await _search();
  }

  void _resetFilters() {
    setState(() {
      _selectedSeverityFilter = null;
      _selectedStatusFilter = null;
      _sortField = 'incident_date';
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

  Future<void> _showIncidentDetails(IncidentModel incident) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => IncidentDetailScreen(incident: incident)),
    );
    if (changed == true) {
      await _search();
    }
  }

  Future<void> _handleReview(IncidentModel incident) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => IncidentReviewDialog(incident: incident),
    );
    if (result == null) return;

    final success = await ref.read(incidentProvider.notifier).reviewIncident(
          incident.incidentId,
          status: result['status'],
          reviewNotes: result['reviewNotes'],
          rootCause: result['rootCause'],
          correctiveAction: result['correctiveAction'],
        );
    if (!mounted) return;
    if (success) {
      AppAlert.success(context, AppStrings.t(ref, 'incidentReviewedSuccess'));
      await _search();
    } else {
      AppAlert.error(
        context,
        ref.read(incidentProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Future<void> _handleClose(IncidentModel incident) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => IncidentCloseDialog(incident: incident),
    );
    if (result == null) return;

    final success = await ref.read(incidentProvider.notifier).closeIncident(
          incident.incidentId,
          resolutionNotes: result['resolutionNotes'],
          correctiveActions: result['correctiveActions'],
        );
    if (!mounted) return;
    if (success) {
      AppAlert.success(context, AppStrings.t(ref, 'incidentClosedSuccess'));
      await _search();
    } else {
      AppAlert.error(
        context,
        ref.read(incidentProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  String _displayStatus(String? value) {
    if (value == null) return AppStrings.t(ref, 'allStatuses');
    switch (value.toLowerCase()) {
      case 'reported':
        return AppStrings.t(ref, 'incidentStatusReported');
      case 'under_review':
        return AppStrings.t(ref, 'incidentStatusUnderReview');
      case 'resolved':
        return AppStrings.t(ref, 'incidentStatusResolved');
      case 'closed':
        return AppStrings.t(ref, 'incidentStatusClosed');
      default:
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  String _displaySeverity(String? value) {
    if (value == null) return AppStrings.t(ref, 'allSeverities');
    switch (value.toLowerCase()) {
      case 'near_miss':
        return AppStrings.t(ref, 'severityNearMiss');
      case 'no_harm':
        return AppStrings.t(ref, 'severityNoHarm');
      case 'minor':
        return AppStrings.t(ref, 'severityMinor');
      case 'moderate':
        return AppStrings.t(ref, 'severityModerate');
      case 'severe':
        return AppStrings.t(ref, 'severitySevere');
      case 'death':
        return AppStrings.t(ref, 'severityDeath');
      default:
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(incidentProvider);
    final incidents = state.searchResult?.incidents ?? <IncidentModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;
    final user = ref.watch(authProvider).user;
    final canReport = RolePermissions.canReportIncident(user?.role);
    final canManage = RolePermissions.canManageIncidents(user?.role);

    return AuthenticatedShell(
      activeNav: 'incidents',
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
                              labelText: AppStrings.t(ref, 'searchIncidentsLabel'),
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
                        if (canReport) ...[
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () async {
                              final created = await showDialog<bool>(
                                context: context,
                                builder: (_) => const IncidentForm(),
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
                            child: Text(AppStrings.t(ref, 'reportIncidentAction')),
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
                                        .map((status) => DropdownMenuItem(value: status, child: Text(_displayStatus(status))))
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
                                  labelText: AppStrings.t(ref, 'severityLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _selectedSeverityFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedSeverityFilter = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _severityOptions
                                        .map((s) => DropdownMenuItem(value: s, child: Text(_displaySeverity(s))))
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
                                tooltip: _sortAscending ? AppStrings.t(ref, 'sortDescending') : AppStrings.t(ref, 'sortAscending'),
                                onPressed: () {
                                  setState(() {
                                    _sortAscending = !_sortAscending;
                                    _currentPage = 1;
                                  });
                                  _search();
                                },
                                icon: Icon(_sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded),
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
                                      body: AppStrings.t(ref, 'incidentsLiveSearchBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.remove_red_eye_outlined,
                                      title: AppStrings.t(ref, 'viewingDetailsTitle'),
                                      body: AppStrings.t(ref, 'incidentsViewingDetailsBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.rate_review_outlined,
                                      title: AppStrings.t(ref, 'reviewProcessTitle'),
                                      body: AppStrings.t(ref, 'reviewProcessBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.check_circle_outline,
                                      title: AppStrings.t(ref, 'closingIncidentsTitle'),
                                      body: AppStrings.t(ref, 'closingIncidentsBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.add_circle_outline,
                                      title: AppStrings.t(ref, 'reportingIncidentsTitle'),
                                      body: AppStrings.t(ref, 'reportingIncidentsBody'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(color: AppTheme.primaryMuted, borderRadius: BorderRadius.circular(0)),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.keyboard_rounded, size: 14, color: AppTheme.primary),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          AppStrings.t(ref, 'tipPressEnterIncidents'),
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
                else if (incidents.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 40, color: AppTheme.inkFaint),
                          const SizedBox(height: 10),
                          Text(
                            AppStrings.t(ref, 'noIncidentsFound'),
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
                                        child: _IncidentsTable(
                                          incidents: incidents,
                                          onView: _showIncidentDetails,
                                          onReview: canManage ? _handleReview : null,
                                          onClose: canManage ? _handleClose : null,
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
                if (incidents.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${AppStrings.t(ref, 'showingOfIncidents')} ${incidents.length} ${AppStrings.t(ref, 'ofWord')} $total ${AppStrings.t(ref, 'incidentsWord')}',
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

class _IncidentsTable extends ConsumerWidget {
  final List<IncidentModel> incidents;
  final ValueChanged<IncidentModel> onView;
  final ValueChanged<IncidentModel>? onReview;
  final ValueChanged<IncidentModel>? onClose;

  const _IncidentsTable({
    required this.incidents,
    required this.onView,
    required this.onReview,
    required this.onClose,
  });

  // Type, Patient, Description, Reported By, Date, Severity, Status, Actions
  static const _flexes = [2, 2, 3, 2, 2, 2, 2, 2];

  String _typeLabel(WidgetRef ref, String type) {
    switch (type) {
      case 'medication_error':
        return AppStrings.t(ref, 'incidentTypeMedicationError');
      case 'fall':
        return AppStrings.t(ref, 'incidentTypeFall');
      case 'procedure_complication':
        return AppStrings.t(ref, 'incidentTypeProcedureComplication');
      case 'equipment':
        return AppStrings.t(ref, 'incidentTypeEquipment');
      case 'near_miss':
        return AppStrings.t(ref, 'incidentTypeNearMiss');
      case 'patient_safety':
        return AppStrings.t(ref, 'incidentTypePatientSafety');
      case 'infection_control':
        return AppStrings.t(ref, 'incidentTypeInfectionControl');
      default:
        return AppStrings.t(ref, 'incidentTypeOther');
    }
  }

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
              _HeaderCell(AppStrings.t(ref, 'typeHeader'), flex: _flexes[0]),
              _HeaderCell(AppStrings.t(ref, 'patientHeader'), flex: _flexes[1]),
              _HeaderCell(AppStrings.t(ref, 'descriptionHeader'), flex: _flexes[2]),
              _HeaderCell(AppStrings.t(ref, 'reportedByHeader'), flex: _flexes[3]),
              _HeaderCell(AppStrings.t(ref, 'dateHeader'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'severityHeader'), flex: _flexes[5]),
              _HeaderCell(AppStrings.t(ref, 'statusHeader'), flex: _flexes[6]),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: _flexes[7], alignEnd: true),
            ],
          ),
        ),
        ...incidents.asMap().entries.map((entry) {
          final index = entry.key;
          final incident = entry.value;
          final status = incident.status.toLowerCase();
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
                    _typeLabel(ref, incident.incidentType),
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
                        incident.patientName ?? AppStrings.t(ref, 'unspecifiedPatient'),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        incident.hospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable'),
                        style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Text(
                    incident.description,
                    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Text(
                    incident.reportedByName ?? AppStrings.t(ref, 'unknown'),
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: Text(
                    incident.incidentDate.toLocal().toString().split(' ').first,
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: IncidentSeverityBadge(severity: incident.severity),
                ),
                Expanded(
                  flex: _flexes[6],
                  child: IncidentStatusBadge(status: incident.status),
                ),
                Expanded(
                  flex: _flexes[7],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _RowIconButton(
                        tooltip: AppStrings.t(ref, 'viewIncidentTooltip'),
                        icon: Icons.remove_red_eye_outlined,
                        onPressed: () => onView(incident),
                      ),
                      if (onReview != null && status != 'closed')
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'reviewAction'),
                          icon: Icons.rate_review_outlined,
                          color: AppTheme.accent,
                          onPressed: () => onReview!(incident),
                        ),
                      if (onClose != null && (status == 'under_review' || status == 'resolved'))
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'closeIncidentAction'),
                          icon: Icons.check_circle_outline,
                          color: AppTheme.primary,
                          onPressed: () => onClose!(incident),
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
