import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/providers/interop_provider.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:intl/intl.dart';

class InteroperabilityScreen extends ConsumerStatefulWidget {
  const InteroperabilityScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<InteroperabilityScreen> createState() =>
      _InteroperabilityScreenState();
}

class _InteroperabilityScreenState
    extends ConsumerState<InteroperabilityScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  int _currentPage = 1;
  final int _pageSize = 20;
  String _sortField = 'created_at';
  bool _sortAsc = false;
  String? _typeFilter;
  String? _statusFilter;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(interopProvider.notifier)
          .searchExports(page: _currentPage, limit: _pageSize);
    });
    _searchController.addListener(() {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 400), () {
        setState(() => _currentPage = 1);
        ref
            .read(interopProvider.notifier)
            .searchExports(
              query: _searchController.text.trim(),
              page: _currentPage,
              limit: _pageSize,
              orderBy: _sortField,
              orderDir: _sortAsc ? 'asc' : 'desc',
              type: _typeFilter,
              status: _statusFilter,
            );
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  bool _canExport(String? role) => RolePermissions.canAccessInteropModule(role);

  Future<void> _exportMoh() async {
    try {
      await ref
          .read(interopProvider.notifier)
          .exportMoh(query: _searchController.text.trim());
      AppAlert.success(context, AppStrings.t(ref, 'exportStartedInBrowser'));
      ref.read(interopProvider.notifier).searchExports();
    } catch (e) {
      AppAlert.error(context, e.toString());
    }
  }

  Future<void> _exportHl7() async {
    try {
      await ref
          .read(interopProvider.notifier)
          .exportHl7(query: _searchController.text.trim());
      AppAlert.success(context, AppStrings.t(ref, 'exportStartedInBrowser'));
      ref.read(interopProvider.notifier).searchExports();
    } catch (e) {
      AppAlert.error(context, e.toString());
    }
  }

  Future<void> _exportFhir() async {
    try {
      await ref.read(interopProvider.notifier).exportFhir();
      AppAlert.success(context, AppStrings.t(ref, 'exportStartedInBrowser'));
      ref.read(interopProvider.notifier).searchExports();
    } catch (e) {
      AppAlert.error(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final state = ref.watch(interopProvider);
    final items = state.exports;
    final isMobile = MediaQuery.of(context).size.width < 760;

    return AuthenticatedShell(
      activeNav: 'interop',
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: AppStrings.t(ref, 'searchPatientsHint'),
                          prefixIcon:
                              state.isLoading &&
                                  _searchController.text.isNotEmpty
                              ? const Padding(
                                  padding: EdgeInsets.all(11),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : const Icon(Icons.search_rounded, size: 19),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                        ),
                        onSubmitted: (_) => ref
                            .read(interopProvider.notifier)
                            .searchExports(
                              query: _searchController.text.trim(),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _canExport(auth.user?.role) ? _exportMoh : null,
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: Text(AppStrings.t(ref, 'exportLabel')),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _canExport(auth.user?.role) ? _exportHl7 : null,
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: Text('Export HL7'),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _canExport(auth.user?.role) ? _exportFhir : null,
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: Text('Export FHIR'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Filters row
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    const SizedBox(width: 6),
                    DropdownButton<String?>(
                      value: _typeFilter,
                      hint: Text('Type'),
                      items: <String?>[null, 'moh', 'hl7', 'fhir']
                          .map(
                            (t) => DropdownMenuItem<String?>(
                              value: t,
                              child: Text(
                                t == null ? 'All types' : t.toUpperCase(),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        setState(() => _typeFilter = v);
                        ref
                            .read(interopProvider.notifier)
                            .searchExports(
                              query: _searchController.text.trim(),
                              page: 1,
                              limit: _pageSize,
                              orderBy: _sortField,
                              orderDir: _sortAsc ? 'asc' : 'desc',
                              type: _typeFilter,
                              status: _statusFilter,
                            );
                      },
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String?>(
                      value: _statusFilter,
                      hint: Text('Status'),
                      items: <String?>[null, 'pending', 'completed', 'failed']
                          .map(
                            (s) => DropdownMenuItem<String?>(
                              value: s,
                              child: Text(
                                s == null
                                    ? 'All statuses'
                                    : s[0].toUpperCase() + s.substring(1),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        setState(() => _statusFilter = v);
                        ref
                            .read(interopProvider.notifier)
                            .searchExports(
                              query: _searchController.text.trim(),
                              page: 1,
                              limit: _pageSize,
                              orderBy: _sortField,
                              orderDir: _sortAsc ? 'asc' : 'desc',
                              type: _typeFilter,
                              status: _statusFilter,
                            );
                      },
                    ),
                    const Spacer(),
                    Text(
                      '${state.currentPage} / ${state.totalPages}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      onPressed: state.currentPage > 1 && !state.isLoading
                          ? () {
                              setState(() => _currentPage -= 1);
                              ref
                                  .read(interopProvider.notifier)
                                  .searchExports(
                                    page: _currentPage,
                                    query: _searchController.text.trim(),
                                    limit: _pageSize,
                                    orderBy: _sortField,
                                    orderDir: _sortAsc ? 'asc' : 'desc',
                                    type: _typeFilter,
                                    status: _statusFilter,
                                  );
                            }
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios_rounded),
                      onPressed:
                          _currentPage < state.totalPages && !state.isLoading
                          ? () {
                              setState(() => _currentPage += 1);
                              ref
                                  .read(interopProvider.notifier)
                                  .searchExports(
                                    page: _currentPage,
                                    query: _searchController.text.trim(),
                                    limit: _pageSize,
                                    orderBy: _sortField,
                                    orderDir: _sortAsc ? 'asc' : 'desc',
                                    type: _typeFilter,
                                    status: _statusFilter,
                                  );
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : items.isEmpty
                  ? Center(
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
                            AppStrings.t(ref, 'exportingBody') ??
                                'No exports found',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  : Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(0),
                          ),
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: 900,
                              child: Column(
                                children: [
                                  Container(
                                    color: AppTheme.accentMuted,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 11,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _sortField = 'type';
                                                _sortAsc = !_sortAsc;
                                              });
                                              ref
                                                  .read(
                                                    interopProvider.notifier,
                                                  )
                                                  .searchExports(
                                                    page: 1,
                                                    limit: _pageSize,
                                                    orderBy: _sortField,
                                                    orderDir: _sortAsc
                                                        ? 'asc'
                                                        : 'desc',
                                                    type: _typeFilter,
                                                    status: _statusFilter,
                                                  );
                                            },
                                            child: Text(
                                              'Type',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _sortField = 'status';
                                                _sortAsc = !_sortAsc;
                                              });
                                              ref
                                                  .read(
                                                    interopProvider.notifier,
                                                  )
                                                  .searchExports(
                                                    page: 1,
                                                    limit: _pageSize,
                                                    orderBy: _sortField,
                                                    orderDir: _sortAsc
                                                        ? 'asc'
                                                        : 'desc',
                                                    type: _typeFilter,
                                                    status: _statusFilter,
                                                  );
                                            },
                                            child: Text(
                                              'Status',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            'Notes',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _sortField = 'created_at';
                                                _sortAsc = !_sortAsc;
                                              });
                                              ref
                                                  .read(
                                                    interopProvider.notifier,
                                                  )
                                                  .searchExports(
                                                    page: 1,
                                                    limit: _pageSize,
                                                    orderBy: _sortField,
                                                    orderDir: _sortAsc
                                                        ? 'asc'
                                                        : 'desc',
                                                    type: _typeFilter,
                                                    status: _statusFilter,
                                                  );
                                            },
                                            child: Text(
                                              'Created',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            AppStrings.t(ref, 'actionsHeader'),
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ...items.asMap().entries.map((e) {
                                    final idx = e.key;
                                    final it = e.value;
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: idx.isEven
                                            ? AppTheme.surface
                                            : AppTheme.canvas.withOpacity(0.4),
                                        border: const Border(
                                          bottom: BorderSide(
                                            color: AppTheme.border,
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 9,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              it.type,
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              it.status,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme.inkMuted,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              it.notes ?? '-',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              DateFormat.yMd().add_jm().format(
                                                it.createdAt,
                                              ),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme.inkMuted,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.refresh_rounded,
                                                    size: 17,
                                                  ),
                                                  onPressed: () => ref
                                                      .read(
                                                        interopProvider
                                                            .notifier,
                                                      )
                                                      .searchExports(),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
