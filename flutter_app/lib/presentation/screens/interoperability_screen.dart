import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/interop_export_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/interop_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

/// FIX: rebuilt to match the layout every other list screen uses
/// (emergency, admissions, patients): a search card, a filter/sort card
/// with a reset button, a collapsible help & quick-reference panel, and a
/// header/row table with a trailing count line — plus full CRUD
/// (create/edit/delete) over the interop_exports log, gated the same way
/// admin CRUD is gated elsewhere (data_manager+ can add/edit, admins-only
/// can delete). Previously this screen called a GET /interop/exports
/// endpoint that didn't exist on the backend at all, so the list never
/// loaded; see interop.controller.js / interop.routes.js for the new
/// endpoints this now talks to.
class InteroperabilityScreen extends ConsumerStatefulWidget {
  const InteroperabilityScreen({super.key});

  @override
  ConsumerState<InteroperabilityScreen> createState() => _InteroperabilityScreenState();
}

class _InteroperabilityScreenState extends ConsumerState<InteroperabilityScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  int _currentPage = 1;
  final int _pageSize = 20;
  String _sortField = 'created_at';
  bool _sortAscending = false;
  String? _typeFilter;
  String? _statusFilter;
  bool _helpExpanded = false;

  static const _typeOptions = <String?>[null, 'moh', 'hl7', 'fhir'];
  static const _statusOptions = <String?>[null, 'pending', 'completed', 'failed'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> _load({int? page}) {
    if (page != null) _currentPage = page;
    return ref.read(interopProvider.notifier).searchExports(
          query: _searchController.text.trim(),
          page: _currentPage,
          limit: _pageSize,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          type: _typeFilter,
          status: _statusFilter,
        );
  }

  void _scheduleSearch() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _load(page: 1);
    });
  }

  void _clearSearch() {
    if (_searchController.text.isEmpty) return;
    _searchController.clear();
    _load(page: 1);
  }

  void _resetFilters() {
    setState(() {
      _typeFilter = null;
      _statusFilter = null;
      _sortField = 'created_at';
      _sortAscending = false;
      _searchController.clear();
    });
    _load(page: 1);
  }

  void _toggleSort(String field) {
    setState(() {
      if (_sortField == field) {
        _sortAscending = !_sortAscending;
      } else {
        _sortField = field;
        _sortAscending = false;
      }
    });
    _load(page: 1);
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'moh':
        return AppStrings.t(ref, 'typeMohLabel');
      case 'hl7':
        return AppStrings.t(ref, 'typeHl7Label');
      case 'fhir':
        return AppStrings.t(ref, 'typeFhirLabel');
      default:
        return type.toUpperCase();
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return AppStrings.t(ref, 'statusPendingLabel');
      case 'completed':
        return AppStrings.t(ref, 'statusCompletedLabel');
      case 'failed':
        return AppStrings.t(ref, 'statusFailedLabel');
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return AppTheme.success;
      case 'failed':
        return AppTheme.error;
      default:
        return AppTheme.warning;
    }
  }

  Future<void> _exportMoh() async {
    await ref.read(interopProvider.notifier).exportMoh(query: _searchController.text.trim());
    if (!mounted) return;
    final err = ref.read(interopProvider).error;
    if (err != null) {
      AppAlert.error(context, err, title: AppStrings.t(ref, 'errorLabel'));
    } else {
      AppAlert.success(context, AppStrings.t(ref, 'exportStartedInBrowser'));
      await _load();
    }
  }

  Future<void> _exportHl7() async {
    await ref.read(interopProvider.notifier).exportHl7(query: _searchController.text.trim());
    if (!mounted) return;
    final err = ref.read(interopProvider).error;
    if (err != null) {
      AppAlert.error(context, err, title: AppStrings.t(ref, 'errorLabel'));
    } else {
      AppAlert.success(context, AppStrings.t(ref, 'exportStartedInBrowser'));
      await _load();
    }
  }

  Future<void> _exportFhir() async {
    await ref.read(interopProvider.notifier).exportFhir();
    if (!mounted) return;
    final err = ref.read(interopProvider).error;
    if (err != null) {
      AppAlert.error(context, err, title: AppStrings.t(ref, 'errorLabel'));
    } else {
      AppAlert.success(context, AppStrings.t(ref, 'exportStartedInBrowser'));
      await _load();
    }
  }

  Future<void> _handleCreate() async {
    final result = await showDialog<_ExportFormSaveResult>(
      context: context,
      builder: (_) => const _ExportFormDialog(),
    );
    if (result == null) return;
    final ok = await ref.read(interopProvider.notifier).createExport(
          type: result.type,
          status: result.status,
          notes: result.notes,
          query: result.query,
          patientId: result.patientId,
        );
    if (!mounted) return;
    if (ok) {
      AppAlert.success(context, AppStrings.t(ref, 'exportRecordCreatedSuccess'));
      await _load();
    } else {
      AppAlert.error(
        context,
        ref.read(interopProvider).error ?? AppStrings.t(ref, 'unableToSaveExportRecord'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Future<void> _handleEdit(InteropExportModel item) async {
    final result = await showDialog<_ExportFormSaveResult>(
      context: context,
      builder: (_) => _ExportFormDialog(existing: item),
    );
    if (result == null) return;
    final ok = await ref.read(interopProvider.notifier).updateExport(
          item.id,
          status: result.status,
          notes: result.notes,
          query: result.query,
        );
    if (!mounted) return;
    if (ok) {
      AppAlert.success(context, AppStrings.t(ref, 'exportRecordUpdatedSuccess'));
      await _load();
    } else {
      AppAlert.error(
        context,
        ref.read(interopProvider).error ?? AppStrings.t(ref, 'unableToSaveExportRecord'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Future<void> _handleDelete(InteropExportModel item) async {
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
                        decoration: const BoxDecoration(color: AppTheme.errorMuted),
                        child: const Icon(Icons.warning_amber_rounded, color: AppTheme.error, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppStrings.t(ref, 'deleteExportTitle'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.t(ref, 'deleteExportConfirmTemplate').replaceFirst('{type}', _typeLabel(item.type)),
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
                        child: Text(AppStrings.t(ref, 'deleteWord')),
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
    final ok = await ref.read(interopProvider.notifier).deleteExport(item.id);
    if (!mounted) return;
    if (ok) {
      AppAlert.success(context, AppStrings.t(ref, 'exportRecordDeletedSuccess'));
      await _load();
    } else {
      AppAlert.error(
        context,
        ref.read(interopProvider).error ?? AppStrings.t(ref, 'unableToDeleteExportRecord'),
        title: AppStrings.t(ref, 'deleteFailedTitle'),
      );
    }
  }

  Future<void> _showDetail(InteropExportModel item) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppStrings.t(ref, 'viewExportDetailsTitle'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  _detailRow(AppStrings.t(ref, 'exportTypeLabel'), _typeLabel(item.type)),
                  _detailRow(AppStrings.t(ref, 'statusLabel'), _statusLabel(item.status)),
                  if (item.query != null && item.query!.isNotEmpty)
                    _detailRow(AppStrings.t(ref, 'queryOptionalLabel'), item.query!),
                  if (item.notes != null && item.notes!.isNotEmpty)
                    _detailRow(AppStrings.t(ref, 'notesLabel'), item.notes!),
                  _detailRow(AppStrings.t(ref, 'requestedByLabel'), item.requestedByName ?? AppStrings.t(ref, 'unknown')),
                  _detailRow(AppStrings.t(ref, 'createdAtLabel'), item.createdAt.toFormattedString('dd MMM yyyy, HH:mm')),
                  if (item.updatedAt != null)
                    _detailRow(AppStrings.t(ref, 'updatedAtLabel'), item.updatedAt!.toFormattedString('dd MMM yyyy, HH:mm')),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.t(ref, 'payloadLabel'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppTheme.ink),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxHeight: 160),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppTheme.canvas, border: Border.all(color: AppTheme.border)),
                    child: SingleChildScrollView(
                      child: Text(
                        item.payload != null && item.payload!.isNotEmpty
                            ? const JsonEncoder.withIndent('  ').convert(item.payload)
                            : AppStrings.t(ref, 'noPayloadAvailable'),
                        style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted, fontFamily: 'monospace'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.inkMuted)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 13.5)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final state = ref.watch(interopProvider);
    final items = state.exports;
    final isMobile = MediaQuery.of(context).size.width < 760;
    final role = auth.user?.role;
    final canExport = RolePermissions.canAccessInteropModule(role);
    final canCreate = RolePermissions.canCreateInteropRecord(role);
    final canEdit = RolePermissions.canEditInteropRecord(role);
    final canDelete = RolePermissions.canDeleteInteropRecord(role);
    final hasActiveFilters = _searchController.text.trim().isNotEmpty || _typeFilter != null || _statusFilter != null;

    return AuthenticatedShell(
      activeNav: 'interop',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Search card ──────────────────────────────────────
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
                            decoration: InputDecoration(
                              labelText: AppStrings.t(ref, 'searchInteropLabel'),
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: AppStrings.t(ref, 'clearSearchTooltip'),
                                      icon: const Icon(Icons.close_rounded, size: 17),
                                      onPressed: _clearSearch,
                                    ),
                              border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            onSubmitted: (_) => _load(page: 1),
                          ),
                        ),
                        if (canCreate) ...[
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: _handleCreate,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(AppStrings.t(ref, 'newExportRecordLabel')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: AppTheme.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // ── Quick export actions ─────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: canExport ? _exportMoh : null,
                        icon: const Icon(Icons.download_rounded, size: 16),
                        label: Text(AppStrings.t(ref, 'exportLabel')),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: canExport ? _exportHl7 : null,
                        icon: const Icon(Icons.download_rounded, size: 16),
                        label: Text(AppStrings.t(ref, 'typeHl7Label')),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: canExport ? _exportFhir : null,
                        icon: const Icon(Icons.download_rounded, size: 16),
                        label: Text(AppStrings.t(ref, 'typeFhirLabel')),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // ── Filter & sort card ───────────────────────────────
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
                              width: 200,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: AppStrings.t(ref, 'interopTypeFilterLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _typeFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (v) {
                                      setState(() => _typeFilter = v);
                                      _load(page: 1);
                                    },
                                    items: _typeOptions
                                        .map((t) => DropdownMenuItem(
                                              value: t,
                                              child: Text(t == null ? AppStrings.t(ref, 'allInteropTypes') : _typeLabel(t)),
                                            ))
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
                                  labelText: AppStrings.t(ref, 'interopStatusFilterLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _statusFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (v) {
                                      setState(() => _statusFilter = v);
                                      _load(page: 1);
                                    },
                                    items: _statusOptions
                                        .map((s) => DropdownMenuItem(
                                              value: s,
                                              child: Text(s == null ? AppStrings.t(ref, 'allInteropStatuses') : _statusLabel(s)),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
                              child: IconButton(
                                tooltip: _sortAscending ? AppStrings.t(ref, 'sortDescending') : AppStrings.t(ref, 'sortAscending'),
                                onPressed: () => _toggleSort(_sortField),
                                icon: Icon(_sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
                              child: IconButton(
                                tooltip: AppStrings.t(ref, 'refresh'),
                                icon: const Icon(Icons.refresh_rounded),
                                onPressed: () => _load(),
                              ),
                            ),
                            if (!isMobile) ...[
                              const Spacer(),
                              Container(
                                decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
                                child: IconButton(
                                  tooltip: 'Previous page',
                                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 15),
                                  onPressed: state.currentPage > 1 && !state.isLoading
                                      ? () => _load(page: state.currentPage - 1)
                                      : null,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  '${state.currentPage} / ${state.totalPages}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
                                child: IconButton(
                                  tooltip: 'Next page',
                                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                                  onPressed: state.currentPage < state.totalPages && !state.isLoading
                                      ? () => _load(page: state.currentPage + 1)
                                      : null,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // ── Help & quick reference ───────────────────────────
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  decoration: const BoxDecoration(color: AppTheme.surface, border: Border.fromBorderSide(BorderSide(color: AppTheme.border))),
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
                                      title: AppStrings.t(ref, 'liveSearchInteropTitle'),
                                      body: AppStrings.t(ref, 'liveSearchInteropBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.sync_alt_rounded,
                                      title: AppStrings.t(ref, 'exportTypesTitle'),
                                      body: AppStrings.t(ref, 'exportTypesBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.edit_outlined,
                                      title: AppStrings.t(ref, 'managingRecordsTitle'),
                                      body: AppStrings.t(ref, 'managingRecordsBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.remove_red_eye_outlined,
                                      title: AppStrings.t(ref, 'viewingInteropDetailsTitle'),
                                      body: AppStrings.t(ref, 'viewingInteropDetailsBody'),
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
                // ── Table ─────────────────────────────────────────────
                if (state.isLoading && items.isEmpty)
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (items.isEmpty)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.search_off_rounded, size: 40, color: AppTheme.inkFaint),
                            const SizedBox(height: 10),
                            Text(
                              hasActiveFilters
                                  ? AppStrings.t(ref, 'noExportRecordsFound')
                                  : AppStrings.t(ref, 'noExportRecordsYet'),
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: AppTheme.border)),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              color: AppTheme.accentMuted,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              child: Row(
                                children: [
                                  _SortableHeaderCell(
                                    label: AppStrings.t(ref, 'typeColumnHeader'),
                                    flex: 2,
                                    active: _sortField == 'type',
                                    ascending: _sortAscending,
                                    onTap: () => _toggleSort('type'),
                                  ),
                                  _SortableHeaderCell(
                                    label: AppStrings.t(ref, 'statusColumnHeader'),
                                    flex: 2,
                                    active: _sortField == 'status',
                                    ascending: _sortAscending,
                                    onTap: () => _toggleSort('status'),
                                  ),
                                  if (!isMobile)
                                    _HeaderCell(AppStrings.t(ref, 'notesColumnHeader'), flex: 3),
                                  if (!isMobile)
                                    _HeaderCell(AppStrings.t(ref, 'requestedByColumnHeader'), flex: 2),
                                  _SortableHeaderCell(
                                    label: AppStrings.t(ref, 'createdColumnHeader'),
                                    flex: 2,
                                    active: _sortField == 'created_at',
                                    ascending: _sortAscending,
                                    onTap: () => _toggleSort('created_at'),
                                  ),
                                  _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: 2, alignEnd: true),
                                ],
                              ),
                            ),
                            ...items.asMap().entries.map(
                                  (e) => _exportRow(e.value, isMobile, e.key, canEdit, canDelete),
                                ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (items.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${AppStrings.t(ref, 'showingOfExportRecords')} ${items.length} ${AppStrings.t(ref, 'ofWord')} ${state.total} ${AppStrings.t(ref, 'exportRecordsWord')}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _exportRow(InteropExportModel item, bool isMobile, int index, bool canEdit, bool canDelete) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: index.isEven ? AppTheme.surface : AppTheme.canvas.withOpacity(0.4),
        border: const Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              _typeLabel(item.type),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: _statusColor(item.status), shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _statusLabel(item.status),
                    style: TextStyle(fontSize: 12.5, color: _statusColor(item.status), fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (!isMobile)
            Expanded(
              flex: 3,
              child: Text(
                item.notes?.isNotEmpty == true ? item.notes! : '—',
                style: const TextStyle(fontSize: 12.5),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
          if (!isMobile)
            Expanded(
              flex: 2,
              child: Text(
                item.requestedByName ?? '—',
                style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          Expanded(
            flex: 2,
            child: Text(
              item.createdAt.toFormattedString('dd MMM, HH:mm'),
              style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _RowIconButton(
                  tooltip: AppStrings.t(ref, 'viewExportTooltip'),
                  icon: Icons.remove_red_eye_outlined,
                  onPressed: () => _showDetail(item),
                ),
                if (canEdit)
                  _RowIconButton(
                    tooltip: AppStrings.t(ref, 'editExportTooltip'),
                    icon: Icons.edit_outlined,
                    onPressed: () => _handleEdit(item),
                  ),
                if (canDelete)
                  _RowIconButton(
                    tooltip: AppStrings.t(ref, 'deleteExportTooltip'),
                    icon: Icons.delete_outline_rounded,
                    color: AppTheme.error,
                    onPressed: () => _handleDelete(item),
                  ),
              ],
            ),
          ),
        ],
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

class _SortableHeaderCell extends StatelessWidget {
  final String label;
  final int flex;
  final bool active;
  final bool ascending;
  final VoidCallback onTap;

  const _SortableHeaderCell({
    required this.label,
    required this.flex,
    required this.active,
    required this.ascending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: active ? AppTheme.primary : AppTheme.ink,
              ),
            ),
            if (active) ...[
              const SizedBox(width: 3),
              Icon(
                ascending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                size: 12,
                color: AppTheme.primary,
              ),
            ],
          ],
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

class _ExportFormSaveResult {
  final String type;
  final String status;
  final String? notes;
  final String? query;
  final String? patientId;

  _ExportFormSaveResult({
    required this.type,
    required this.status,
    this.notes,
    this.query,
    this.patientId,
  });
}

/// Create/edit dialog for a single interop_exports record. When [existing]
/// is null this is a create form (type is editable); when editing, type is
/// fixed — only status/notes/query can change, matching what
/// updateExportRecord (interop.controller.js) accepts.
class _ExportFormDialog extends ConsumerStatefulWidget {
  final InteropExportModel? existing;
  const _ExportFormDialog({this.existing});

  @override
  ConsumerState<_ExportFormDialog> createState() => _ExportFormDialogState();
}

class _ExportFormDialogState extends ConsumerState<_ExportFormDialog> {
  late String _type;
  late String _status;
  late TextEditingController _notesController;
  late TextEditingController _queryController;
  late TextEditingController _patientIdController;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _type = existing?.type ?? 'moh';
    _status = existing?.status ?? 'completed';
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _queryController = TextEditingController(text: existing?.query ?? '');
    _patientIdController = TextEditingController(text: existing?.patientId ?? '');
  }

  @override
  void dispose() {
    _notesController.dispose();
    _queryController.dispose();
    _patientIdController.dispose();
    super.dispose();
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'moh':
        return AppStrings.t(ref, 'typeMohLabel');
      case 'hl7':
        return AppStrings.t(ref, 'typeHl7Label');
      case 'fhir':
        return AppStrings.t(ref, 'typeFhirLabel');
      default:
        return type.toUpperCase();
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return AppStrings.t(ref, 'statusPendingLabel');
      case 'completed':
        return AppStrings.t(ref, 'statusCompletedLabel');
      case 'failed':
        return AppStrings.t(ref, 'statusFailedLabel');
      default:
        return status;
    }
  }

  void _save() {
    Navigator.of(context).pop(
      _ExportFormSaveResult(
        type: _type,
        status: _status,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        query: _queryController.text.trim().isEmpty ? null : _queryController.text.trim(),
        patientId: _patientIdController.text.trim().isEmpty ? null : _patientIdController.text.trim(),
      ),
    );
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEdit
                      ? AppStrings.t(ref, 'editExportRecordDialogTitle')
                      : AppStrings.t(ref, 'addExportRecordDialogTitle'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                if (!_isEdit) ...[
                  InputDecorator(
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: AppStrings.t(ref, 'exportTypeLabel'),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _type,
                        isDense: true,
                        isExpanded: true,
                        onChanged: (v) => setState(() => _type = v ?? _type),
                        items: const ['moh', 'hl7', 'fhir']
                            .map((t) => DropdownMenuItem(value: t, child: Text(_typeLabel(t))))
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                InputDecorator(
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: AppStrings.t(ref, 'statusLabel'),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _status,
                      isDense: true,
                      isExpanded: true,
                      onChanged: (v) => setState(() => _status = v ?? _status),
                      items: const ['pending', 'completed', 'failed']
                          .map((s) => DropdownMenuItem(value: s, child: Text(_statusLabel(s))))
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _queryController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'queryOptionalLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'notesLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                if (!_isEdit) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _patientIdController,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'patientIdOptionalLabel'),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(AppStrings.t(ref, 'cancel')),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: AppTheme.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                      ),
                      child: Text(AppStrings.t(ref, 'save')),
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
