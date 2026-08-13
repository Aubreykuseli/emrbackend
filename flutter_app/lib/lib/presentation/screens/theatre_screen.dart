import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/providers/theatre_provider.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/data/models/theatre_model.dart';
import 'package:mustteach_emr/presentation/widgets/theatre_form.dart';
import 'package:mustteach_emr/presentation/widgets/theatre_action_dialogs.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/screens/theatre_detail_screen.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

/// Theatre screen — search/filter/sort/paginated table over
/// `theatre_bookings`. Built to match [AdmissionsScreen]'s screen shape
/// exactly (same search-bar card, filter/sort card, collapsible help
/// section, bordered table, and pagination footer) so the theatre module
/// feels like the same app as patients/admissions rather than a bolted-on
/// screen. RBAC follows RolePermissions.canAccessTheatreModule /
/// canBookTheatre / canUpdateTheatreBooking / canCancelTheatreBooking,
/// which mirror theatre.routes.js's role sets on the backend exactly.
class TheatreScreen extends ConsumerStatefulWidget {
  const TheatreScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<TheatreScreen> createState() => _TheatreScreenState();
}

class _TheatreScreenState extends ConsumerState<TheatreScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;

  String? _selectedStatusFilter;
  String? _selectedUrgencyFilter;
  String _sortField = 'scheduled_date';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  int _currentPage = 1;
  final int _limit = 20;

  static const _statusOptions = <String?>[
    null,
    'booked',
    'in_progress',
    'completed',
    'cancelled',
  ];

  static const _urgencyOptions = <String?>[
    null,
    'elective',
    'urgent',
    'emergency',
  ];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'scheduled_date', 'labelKey': 'scheduledDateLabel'},
    {'value': 'created_at', 'labelKey': 'newestFirst'},
    {'value': 'procedure_name', 'labelKey': 'procedureNameLabel'},
    {'value': 'theatre_no', 'labelKey': 'theatreNoLabel'},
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

    await ref.read(theatreProvider.notifier).searchBookings(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          status: _selectedStatusFilter,
          urgency: _selectedUrgencyFilter,
        );
  }

  Future<void> _refresh() async {
    await _search();
  }

  void _resetFilters() {
    setState(() {
      _selectedStatusFilter = null;
      _selectedUrgencyFilter = null;
      _sortField = 'scheduled_date';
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

  Future<void> _showBookingDetails(TheatreBookingModel booking) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => TheatreDetailScreen(booking: booking)),
    );
    if (changed == true) {
      await _search();
    }
  }

  Future<void> _handleCancel(TheatreBookingModel booking) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => TheatreCancelDialog(booking: booking),
    );
    if (reason == null) return;

    final success = await ref.read(theatreProvider.notifier).cancelBooking(booking.bookingId, reason: reason);
    if (!mounted) return;
    if (success) {
      AppAlert.success(context, AppStrings.t(ref, 'bookingCancelledSuccess'));
      await _search();
    } else {
      AppAlert.error(
        context,
        ref.read(theatreProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  String _displayStatus(String? value) {
    if (value == null) return AppStrings.t(ref, 'allStatuses');
    switch (value.toLowerCase()) {
      case 'booked':
        return AppStrings.t(ref, 'theatreStatusBooked');
      case 'in_progress':
        return AppStrings.t(ref, 'theatreStatusInProgress');
      case 'completed':
        return AppStrings.t(ref, 'theatreStatusCompleted');
      case 'cancelled':
        return AppStrings.t(ref, 'theatreStatusCancelled');
      default:
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  String _displayUrgency(String? value) {
    if (value == null) return AppStrings.t(ref, 'allUrgencyLevels');
    switch (value.toLowerCase()) {
      case 'elective':
        return AppStrings.t(ref, 'urgencyElective');
      case 'urgent':
        return AppStrings.t(ref, 'urgencyUrgent');
      case 'emergency':
        return AppStrings.t(ref, 'urgencyEmergency');
      default:
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(theatreProvider);
    final bookings = state.searchResult?.bookings ?? <TheatreBookingModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;
    final user = ref.watch(authProvider).user;
    final canBook = RolePermissions.canBookTheatre(user?.role);
    final canCancel = RolePermissions.canCancelTheatreBooking(user?.role);

    return AuthenticatedShell(
      activeNav: 'theatre',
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
                              labelText: AppStrings.t(ref, 'searchTheatreLabel'),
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
                        if (canBook) ...[
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () async {
                              final created = await showDialog<bool>(
                                context: context,
                                builder: (_) => const TheatreForm(),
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
                            child: Text(AppStrings.t(ref, 'newTheatreBooking')),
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
                                  labelText: AppStrings.t(ref, 'urgencyLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _selectedUrgencyFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedUrgencyFilter = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _urgencyOptions
                                        .map((u) => DropdownMenuItem(value: u, child: Text(_displayUrgency(u))))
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
                                      body: AppStrings.t(ref, 'theatreLiveSearchBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.remove_red_eye_outlined,
                                      title: AppStrings.t(ref, 'viewingDetailsTitle'),
                                      body: AppStrings.t(ref, 'theatreViewingDetailsBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.checklist_rounded,
                                      title: AppStrings.t(ref, 'preOpChecklistTitle'),
                                      body: AppStrings.t(ref, 'preOpChecklistHelpBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.close_rounded,
                                      title: AppStrings.t(ref, 'cancellationsTitle'),
                                      body: AppStrings.t(ref, 'cancellationsBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.add_circle_outline,
                                      title: AppStrings.t(ref, 'newTheatreBookingsTitle'),
                                      body: AppStrings.t(ref, 'newTheatreBookingsBody'),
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
                                          AppStrings.t(ref, 'tipPressEnterTheatre'),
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
                else if (bookings.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 40, color: AppTheme.inkFaint),
                          const SizedBox(height: 10),
                          Text(
                            AppStrings.t(ref, 'noTheatreBookingsFound'),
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
                                        child: _TheatreTable(
                                          bookings: bookings,
                                          onView: _showBookingDetails,
                                          onCancel: canCancel ? _handleCancel : null,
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
                if (bookings.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${AppStrings.t(ref, 'showingOfTheatreBookings')} ${bookings.length} ${AppStrings.t(ref, 'ofWord')} $total ${AppStrings.t(ref, 'theatreBookingsWord')}',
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

class _TheatreTable extends ConsumerWidget {
  final List<TheatreBookingModel> bookings;
  final ValueChanged<TheatreBookingModel> onView;
  final ValueChanged<TheatreBookingModel>? onCancel;

  const _TheatreTable({
    required this.bookings,
    required this.onView,
    required this.onCancel,
  });

  // Procedure, Patient, Theatre No, Surgeon, Scheduled, Urgency, Status, Actions
  static const _flexes = [3, 3, 2, 2, 2, 2, 2, 2];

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
              _HeaderCell(AppStrings.t(ref, 'procedureHeader'), flex: _flexes[0]),
              _HeaderCell(AppStrings.t(ref, 'patientHeader'), flex: _flexes[1]),
              _HeaderCell(AppStrings.t(ref, 'theatreNoHeader'), flex: _flexes[2]),
              _HeaderCell(AppStrings.t(ref, 'surgeonHeader'), flex: _flexes[3]),
              _HeaderCell(AppStrings.t(ref, 'scheduledHeader'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'urgencyHeader'), flex: _flexes[5]),
              _HeaderCell(AppStrings.t(ref, 'statusHeader'), flex: _flexes[6]),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: _flexes[7], alignEnd: true),
            ],
          ),
        ),
        ...bookings.asMap().entries.map((entry) {
          final index = entry.key;
          final booking = entry.value;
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Quick at-a-glance pre-op safety indicator — green
                      // check once all five checklist items are done, so
                      // theatre staff don't have to open every row to see
                      // whether a case is ready to proceed.
                      Icon(
                        booking.preOpReady ? Icons.check_circle_rounded : Icons.pending_outlined,
                        size: 14,
                        color: booking.preOpReady ? AppTheme.success : AppTheme.inkFaint,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          booking.procedureName,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[1],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        booking.patientName ?? AppStrings.t(ref, 'unknown'),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        booking.hospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable'),
                        style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Text(
                    booking.theatreNo,
                    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Text(
                    booking.surgeonName ?? '—',
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        booking.scheduledDate.toLocal().toString().split(' ').first,
                        style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (booking.scheduledTime != null)
                        Text(
                          booking.scheduledTime!,
                          style: const TextStyle(fontSize: 11, color: AppTheme.inkFaint),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: TheatreUrgencyBadge(urgency: booking.urgency),
                ),
                Expanded(
                  flex: _flexes[6],
                  child: TheatreStatusBadge(status: booking.status),
                ),
                Expanded(
                  flex: _flexes[7],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _RowIconButton(
                        tooltip: AppStrings.t(ref, 'viewBookingTooltip'),
                        icon: Icons.remove_red_eye_outlined,
                        onPressed: () => onView(booking),
                      ),
                      if (onCancel != null &&
                          (booking.status.toLowerCase() == 'booked' || booking.status.toLowerCase() == 'in_progress'))
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'cancelBookingTooltip'),
                          icon: Icons.close_rounded,
                          color: AppTheme.error,
                          onPressed: () => onCancel!(booking),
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
