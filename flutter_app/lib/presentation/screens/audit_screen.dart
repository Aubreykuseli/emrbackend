import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/audit_model.dart';
import 'package:mustteach_emr/presentation/providers/audit_provider.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/access_denied_view.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';

/// Curated, common values for the Action/Table filter dropdowns. The
/// `audit_logs` table stores these as free text written by whichever
/// service/trigger created the entry, so this list is a best-effort
/// convenience (mirrors the curated role list pattern in users_screen.dart)
/// rather than an exhaustive enum — the free-text search box covers
/// anything not listed here.
const List<String> _auditActions = [
  'INSERT',
  'UPDATE',
  'DELETE',
  'LOGIN',
  'LOGOUT',
  'VIEW',
  'EXPORT',
];

const List<String> _auditTables = [
  'patients',
  'encounters',
  'admissions',
  'appointments',
  'clinical_notes',
  'prescriptions',
  'lab_orders',
  'vitals',
  'imaging_requests',
  'theatre_bookings',
  'icu_admissions',
  'dialysis_patients',
  'billing_invoices',
  'incidents',
  'profiles',
];

/// A few raw `table_name` values read better with a specific label than
/// a mechanical Title Case of the snake_case (e.g. "profiles" is really
/// "Users" from an admin's point of view, "icu" shouldn't become "Icu").
/// Anything not listed here falls through to [_titleCaseTableName].
const Map<String, String> _tableNameOverrides = {
  'profiles': 'Users',
  'icu_admissions': 'ICU Admissions',
  'icu_observations': 'ICU Observations',
  'icu_infusions': 'ICU Infusions',
  'lab_orders': 'Lab Orders',
  'mfa': 'MFA',
};

/// Converts a raw `audit_logs.table_name` value (snake_case, as stored by
/// the backend) into a readable label for display — e.g.
/// "medication_administration_records" -> "Medication Administration
/// Records". The raw value is still what's sent to the API for filtering;
/// this is display-only.
String _readableTableName(String raw) {
  if (raw.isEmpty) return raw;
  final override = _tableNameOverrides[raw];
  if (override != null) return override;
  return raw
      .split('_')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

class AuditScreen extends ConsumerStatefulWidget {
  const AuditScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends ConsumerState<AuditScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  late ScrollController _scrollController;
  int _currentPage = 1;
  final int _pageSize = 20;
  String? _selectedActionFilter;
  String? _selectedTableFilter;
  DateTime? _fromDate;
  DateTime? _toDate;
  String _sortField = 'created_at';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  Timer? _debounce;

  static final DateFormat _rowDateFmt = DateFormat('dd MMM yyyy, HH:mm');
  static final DateFormat _filterDateFmt = DateFormat('dd MMM yyyy');

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Screen-level RBAC guard — matches the backend's authorize() list
      // on GET /api/audit/logs (audit.routes.js). The backend would 403
      // regardless, but this avoids firing a wasted request and shows a
      // clear AccessDeniedView instead of a blank/error list when this
      // screen is reached via a deep link by a role that shouldn't see it.
      final role = ref.read(authProvider).user?.role;
      if (!RolePermissions.canAccessAudit(role)) return;
      ref
          .read(auditProvider.notifier)
          .searchAuditLogs(page: _currentPage, limit: _pageSize);
    });
    _searchController.addListener(() {
      setState(() {});
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 400), () {
        setState(() => _currentPage = 1);
        _fetch();
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetch() {
    return ref.read(auditProvider.notifier).searchAuditLogs(
          query: _searchController.text.trim(),
          page: _currentPage,
          limit: _pageSize,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          action: _selectedActionFilter,
          tableName: _selectedTableFilter,
          fromDate: _fromDate,
          toDate: _toDate,
        );
  }

  Future<void> _refresh() => _fetch();

  void _clearSearch() {
    _searchController.clear();
    setState(() => _currentPage = 1);
    _fetch();
  }

  void _clearFilters() {
    setState(() {
      _selectedActionFilter = null;
      _selectedTableFilter = null;
      _fromDate = null;
      _toDate = null;
      _currentPage = 1;
    });
    _fetch();
  }

  void _onSort(String field) {
    setState(() {
      if (_sortField == field) {
        _sortAscending = !_sortAscending;
      } else {
        _sortField = field;
        _sortAscending = false;
      }
      _currentPage = 1;
    });
    _fetch();
  }

  Future<void> _pickFromDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _fromDate = picked;
        _currentPage = 1;
      });
      _fetch();
    }
  }

  Future<void> _pickToDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _toDate = picked;
        _currentPage = 1;
      });
      _fetch();
    }
  }

  void _showLogDetail(AuditLogModel log) {
    const encoder = JsonEncoder.withIndent('  ');
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Row(
          children: [
            const Icon(Icons.fact_check_rounded, color: AppTheme.primary, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(AppStrings.t(ref, 'auditDetailTitle'))),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _DetailRow(label: AppStrings.t(ref, 'auditColumnTimestamp'), value: _rowDateFmt.format(log.createdAt)),
                _DetailRow(label: AppStrings.t(ref, 'auditColumnUser'), value: log.actorLabel),
                _DetailRow(label: AppStrings.t(ref, 'auditColumnAction'), value: log.action),
                _DetailRow(label: AppStrings.t(ref, 'auditColumnTable'), value: _readableTableName(log.tableName)),
                if (log.recordId != null && log.recordId!.isNotEmpty)
                  _DetailRow(label: AppStrings.t(ref, 'auditColumnRecordId'), value: log.recordId!),
                if (log.ipAddress != null && log.ipAddress!.isNotEmpty)
                  _DetailRow(label: AppStrings.t(ref, 'auditColumnIpAddress'), value: log.ipAddress!),
                const SizedBox(height: 12),
                if (log.oldData == null && log.newData == null)
                  Text(
                    AppStrings.t(ref, 'auditDetailNoChangeData'),
                    style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                  )
                else ...[
                  if (log.oldData != null) ...[
                    Text(
                      AppStrings.t(ref, 'auditDetailOldData'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    _JsonBox(text: encoder.convert(log.oldData)),
                    const SizedBox(height: 12),
                  ],
                  if (log.newData != null) ...[
                    Text(
                      AppStrings.t(ref, 'auditDetailNewData'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    _JsonBox(text: encoder.convert(log.newData)),
                  ],
                ],
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
            child: Text(AppStrings.t(ref, 'closeButton')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final role = authState.user?.role;

    if (!RolePermissions.canAccessAudit(role)) {
      return AuthenticatedShell(
        activeNav: 'audit',
        child: AccessDeniedView(
          title: AppStrings.t(ref, 'navAudit'),
          message: AppStrings.t(ref, 'auditAccessDeniedMessage'),
        ),
      );
    }

    final auditState = ref.watch(auditProvider);
    final logs = auditState.searchResult?.logs ?? [];
    final totalPages = auditState.searchResult?.totalPages ?? 1;
    final total = auditState.searchResult?.total ?? 0;
    final hasActiveFilters = _selectedActionFilter != null ||
        _selectedTableFilter != null ||
        _fromDate != null ||
        _toDate != null;

    return AuthenticatedShell(
      activeNav: 'audit',
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.t(ref, 'auditScreenTitle'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(
              AppStrings.t(ref, 'auditScreenSubtitle'),
              style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
            ),
            const SizedBox(height: 10),

            // ── Search bar ────────────────────────────────────────────
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  style: const TextStyle(fontSize: 13.5),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: AppStrings.t(ref, 'searchAuditHint'),
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: auditState.isLoading && _searchController.text.isNotEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(11),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary),
                            ),
                          )
                        : const Icon(Icons.search_rounded, size: 19),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryMuted,
                                  borderRadius: BorderRadius.circular(0),
                                ),
                                child: Text(
                                  AppStrings.t(ref, 'liveLabel'),
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: AppStrings.t(ref, 'clearSearchTooltip'),
                                icon: const Icon(Icons.close_rounded, size: 17),
                                onPressed: _clearSearch,
                              ),
                            ],
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  ),
                  onSubmitted: (_) => _fetch(),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ── Filter row ────────────────────────────────────────────
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 720;
                    final fields = <Widget>[
                      _buildActionFilter(),
                      _buildTableFilter(),
                      _buildDateFilter(
                        label: AppStrings.t(ref, 'auditFilterFromDate'),
                        value: _fromDate,
                        onTap: _pickFromDate,
                      ),
                      _buildDateFilter(
                        label: AppStrings.t(ref, 'auditFilterToDate'),
                        value: _toDate,
                        onTap: _pickToDate,
                      ),
                    ];
                    final clearButton = TextButton.icon(
                      onPressed: hasActiveFilters ? _clearFilters : null,
                      icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                      label: Text(AppStrings.t(ref, 'auditClearFilters')),
                    );
                    if (isNarrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...fields.map((f) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: f)),
                          Align(alignment: Alignment.centerRight, child: clearButton),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        for (final f in fields)
                          Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: f)),
                        clearButton,
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ── Collapsable help section (same pattern as other screens) ──
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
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
                            AppStrings.t(ref, 'helpQuickReference'),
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
                                  body: AppStrings.t(ref, 'liveSearchBodyAudit'),
                                ),
                                _HelpTip(
                                  icon: Icons.filter_alt_outlined,
                                  title: AppStrings.t(ref, 'filteringTitle'),
                                  body: AppStrings.t(ref, 'filteringBodyAudit'),
                                ),
                                _HelpTip(
                                  icon: Icons.swap_vert_rounded,
                                  title: AppStrings.t(ref, 'sortingTitle'),
                                  body: AppStrings.t(ref, 'sortingBodyAudit'),
                                ),
                                _HelpTip(
                                  icon: Icons.remove_red_eye_outlined,
                                  title: AppStrings.t(ref, 'viewingDetailsTitle'),
                                  body: AppStrings.t(ref, 'viewingDetailsBodyAudit'),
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
                                      AppStrings.t(ref, 'tipPressEnterAudit'),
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
            const SizedBox(height: 8),

            Expanded(child: _buildAuditTable(auditState, logs, totalPages)),

            if (logs.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      AppStrings.t(ref, 'auditShowingOfTemplate')
                          .replaceFirst('{shown}', '${logs.length}')
                          .replaceFirst('{total}', '$total'),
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
                        onPressed: _currentPage > 1 && !auditState.isLoading
                            ? () {
                                setState(() => _currentPage -= 1);
                                _fetch();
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
                        onPressed: _currentPage < totalPages && !auditState.isLoading
                            ? () {
                                setState(() => _currentPage += 1);
                                _fetch();
                              }
                            : null,
                        icon: const Icon(Icons.arrow_forward_ios_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionFilter() {
    return DropdownButtonFormField<String>(
      value: _selectedActionFilter,
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        labelText: AppStrings.t(ref, 'auditFilterAction'),
      ),
      items: [
        DropdownMenuItem(value: null, child: Text(AppStrings.t(ref, 'auditFilterAllActions'))),
        ..._auditActions.map((a) => DropdownMenuItem(value: a, child: Text(a))),
      ],
      onChanged: (v) {
        setState(() {
          _selectedActionFilter = v;
          _currentPage = 1;
        });
        _fetch();
      },
    );
  }

  Widget _buildTableFilter() {
    return DropdownButtonFormField<String>(
      value: _selectedTableFilter,
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        labelText: AppStrings.t(ref, 'auditFilterTable'),
      ),
      items: [
        DropdownMenuItem(value: null, child: Text(AppStrings.t(ref, 'auditFilterAllTables'))),
        ..._auditTables.map((t) => DropdownMenuItem(value: t, child: Text(_readableTableName(t)))),
      ],
      onChanged: (v) {
        setState(() {
          _selectedTableFilter = v;
          _currentPage = 1;
        });
        _fetch();
      },
    );
  }

  Widget _buildDateFilter({required String label, required DateTime? value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(isDense: true, labelText: label),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value != null ? _filterDateFmt.format(value) : '—',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const Icon(Icons.calendar_today_rounded, size: 15, color: AppTheme.inkMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildAuditTable(AuditState auditState, List<AuditLogModel> logs, int totalPages) {
    if (auditState.isLoading && logs.isEmpty) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
    }
    if (logs.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              auditState.error != null ? Icons.error_outline_rounded : Icons.search_off_rounded,
              size: 40,
              color: auditState.error != null ? AppTheme.error : AppTheme.inkFaint,
            ),
            const SizedBox(height: 10),
            Text(
              auditState.error != null
                  ? AppStrings.t(ref, 'auditCouldNotLoadTemplate').replaceFirst('{error}', '${auditState.error}')
                  : AppStrings.t(ref, 'auditNoLogsFound'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: auditState.error != null ? AppTheme.error : null,
                  ),
              textAlign: TextAlign.center,
            ),
            if (auditState.error != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(AppStrings.t(ref, 'retry')),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Center(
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
                        child: _AuditTable(
                          logs: logs,
                          sortField: _sortField,
                          sortAscending: _sortAscending,
                          onSort: _onSort,
                          onView: _showLogDetail,
                          dateFormat: _rowDateFmt,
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
    );
  }
}

/// A custom, compact, full-width table mirroring the pattern used by
/// _PatientsTable / _UsersTable: stretches its columns proportionally to
/// fill the available width while still allowing horizontal scroll on
/// very small screens. Adds clickable, sortable column headers, which
/// none of the other list screens in this app currently expose — added
/// here since the audit trail specifically needs it.
class _AuditTable extends ConsumerWidget {
  final List<AuditLogModel> logs;
  final String sortField;
  final bool sortAscending;
  final ValueChanged<String> onSort;
  final ValueChanged<AuditLogModel> onView;
  final DateFormat dateFormat;

  const _AuditTable({
    required this.logs,
    required this.sortField,
    required this.sortAscending,
    required this.onSort,
    required this.onView,
    required this.dateFormat,
  });

  static const _flexes = [3, 3, 2, 2, 2, 2, 1];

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
              _SortableHeaderCell(
                label: AppStrings.t(ref, 'auditColumnTimestamp'),
                flex: _flexes[0],
                field: 'created_at',
                sortField: sortField,
                sortAscending: sortAscending,
                onSort: onSort,
              ),
              _HeaderCell(AppStrings.t(ref, 'auditColumnUser'), flex: _flexes[1]),
              _SortableHeaderCell(
                label: AppStrings.t(ref, 'auditColumnAction'),
                flex: _flexes[2],
                field: 'action',
                sortField: sortField,
                sortAscending: sortAscending,
                onSort: onSort,
              ),
              _SortableHeaderCell(
                label: AppStrings.t(ref, 'auditColumnTable'),
                flex: _flexes[3],
                field: 'table_name',
                sortField: sortField,
                sortAscending: sortAscending,
                onSort: onSort,
              ),
              _HeaderCell(AppStrings.t(ref, 'auditColumnRecordId'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'auditColumnIpAddress'), flex: _flexes[5]),
              _HeaderCell(AppStrings.t(ref, 'auditColumnDetails'), flex: _flexes[6], alignEnd: true),
            ],
          ),
        ),
        ...logs.asMap().entries.map((entry) {
          final index = entry.key;
          final log = entry.value;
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
                    dateFormat.format(log.createdAt),
                    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                  ),
                ),
                Expanded(
                  flex: _flexes[1],
                  child: Text(
                    log.actorLabel,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _ActionBadge(action: log.action),
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Text(
                    log.tableName,
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: Text(
                    log.recordId?.isNotEmpty == true ? log.recordId! : '—',
                    style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: Text(
                    log.ipAddress?.isNotEmpty == true ? log.ipAddress! : '—',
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
                        tooltip: AppStrings.t(ref, 'auditColumnDetails'),
                        icon: Icons.remove_red_eye_outlined,
                        onPressed: () => onView(log),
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

class _SortableHeaderCell extends ConsumerWidget {
  final String label;
  final int flex;
  final String field;
  final String sortField;
  final bool sortAscending;
  final ValueChanged<String> onSort;

  const _SortableHeaderCell({
    required this.label,
    required this.flex,
    required this.field,
    required this.sortField,
    required this.sortAscending,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = sortField == field;
    return Expanded(
      flex: flex,
      child: InkWell(
        onTap: () => onSort(field),
        child: Tooltip(
          message: AppStrings.t(ref, 'auditSortTooltip'),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isActive ? AppTheme.primary : AppTheme.ink,
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                isActive
                    ? (sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded)
                    : Icons.unfold_more_rounded,
                size: 13,
                color: isActive ? AppTheme.primary : AppTheme.inkFaint,
              ),
            ],
          ),
        ),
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
      icon: Icon(icon, size: 18, color: color ?? AppTheme.inkMuted),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      onPressed: onPressed,
    );
  }
}

/// Small colored badge for the Action column — green for creates, amber
/// for updates, red for deletes, blue for auth events, neutral otherwise.
class _ActionBadge extends StatelessWidget {
  final String action;
  const _ActionBadge({required this.action});

  @override
  Widget build(BuildContext context) {
    final upper = action.toUpperCase();
    Color color;
    if (upper.contains('DELETE')) {
      color = AppTheme.error;
    } else if (upper.contains('UPDATE') || upper.contains('EDIT')) {
      color = AppTheme.warning;
    } else if (upper.contains('INSERT') || upper.contains('CREATE')) {
      color = AppTheme.success;
    } else if (upper.contains('LOGIN') || upper.contains('LOGOUT')) {
      color = AppTheme.accent;
    } else {
      color = AppTheme.inkMuted;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(0),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        upper,
        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted)),
          ),
          Expanded(
            child: SelectableText(value, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _JsonBox extends StatelessWidget {
  final String text;
  const _JsonBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.canvas,
        border: Border.all(color: AppTheme.border),
      ),
      child: SelectableText(
        text,
        style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace', height: 1.4),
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
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260, minWidth: 180),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.primaryMuted,
              borderRadius: BorderRadius.circular(0),
            ),
            child: Icon(icon, size: 14, color: AppTheme.primary),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}