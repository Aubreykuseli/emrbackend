import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/prescription_model.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/prescription_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart' show fetchPatients;
import 'package:mustteach_emr/presentation/widgets/access_denied_view.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

// Shared by the table badge and any dialogs that reference status, same
// pattern as labStatusLabel in laboratory_screen.dart.
String prescriptionStatusLabel(WidgetRef ref, String? value) {
  if (value == null) return AppStrings.t(ref, 'allPrescriptionStatuses');
  switch (value.toLowerCase()) {
    case 'active':
      return AppStrings.t(ref, 'statusActive');
    case 'dispensed':
      return AppStrings.t(ref, 'statusDispensed');
    case 'partially_dispensed':
      return AppStrings.t(ref, 'statusPartiallyDispensed');
    case 'cancelled':
      return AppStrings.t(ref, 'statusCancelled');
    case 'pending_sync':
      return AppStrings.t(ref, 'statusPendingSync');
    default:
      return value.isEmpty ? AppStrings.t(ref, 'unknown') : value;
  }
}

Color prescriptionStatusColor(String value) {
  switch (value.toLowerCase()) {
    case 'active':
      return AppTheme.accent;
    case 'dispensed':
      return AppTheme.success;
    case 'partially_dispensed':
      return AppTheme.warning;
    case 'cancelled':
      return AppTheme.error;
    case 'pending_sync':
      return AppTheme.inkMuted;
    default:
      return AppTheme.inkMuted;
  }
}

class PrescriptionsScreen extends ConsumerStatefulWidget {
  const PrescriptionsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends ConsumerState<PrescriptionsScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  String? _selectedStatusFilter;
  String _sortField = 'created_at';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  int _currentPage = 1;
  final int _limit = 20;

  static const _statusOptions = <String?>[null, 'active', 'partially_dispensed', 'dispensed', 'cancelled'];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'created_at', 'labelKey': 'newestFirst'},
    {'value': 'status', 'labelKey': 'statusLabel'},
    {'value': 'drug_name', 'labelKey': 'drugNameLabel'},
    {'value': 'patient_name', 'labelKey': 'patientNameLabel'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _search();
      ref.read(prescriptionProvider.notifier).refreshPendingCount();
    });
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
    await ref.read(prescriptionProvider.notifier).searchPrescriptions(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          status: _selectedStatusFilter,
        );
  }

  void _resetFilters() {
    setState(() {
      _selectedStatusFilter = null;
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

  void _goToPage(int page) {
    setState(() => _currentPage = page);
    _search();
  }

  Future<void> _openCreateDialog() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const _PrescriptionFormDialog(),
    );
    if (created == true) {
      _currentPage = 1;
      await _search();
    }
  }

  Future<void> _openDispenseDialog(PrescriptionModel p) async {
    final dispensed = await showDialog<bool>(
      context: context,
      builder: (_) => _DispenseDialog(prescription: p),
    );
    if (dispensed == true) {
      await _search();
    }
  }

  Future<void> _confirmCancel(PrescriptionModel p) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(AppStrings.t(ref, 'cancelPrescriptionTitle')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.t(ref, 'cancelPrescriptionBody'),
              style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: AppStrings.t(ref, 'cancellationReasonOptionalLabel'),
                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppStrings.t(ref, 'keepPrescriptionButton')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: AppTheme.white,
            ),
            child: Text(AppStrings.t(ref, 'cancelPrescriptionButton')),
          ),
        ],
      ),
    );
    reasonController.dispose();
    if (confirmed != true || !mounted) return;

    final ok = await ref.read(prescriptionProvider.notifier).cancelPrescription(
          p.prescriptionId,
          reason: reasonController.text.trim().isEmpty ? null : reasonController.text.trim(),
        );
    if (!mounted) return;
    if (ok) {
      AppAlert.success(context, AppStrings.t(ref, 'prescriptionCancelledSuccess'));
    } else {
      final err = ref.read(prescriptionProvider).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  Future<void> _showDetails(PrescriptionModel p) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(p.drugName),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(label: AppStrings.t(ref, 'patientLabel'), value: p.patientName ?? '—'),
              _DetailRow(
                label: AppStrings.t(ref, 'doseLabel'),
                value: '${p.dose} · ${p.route} · ${p.frequency}',
              ),
              if (p.formulation != null || p.strength != null)
                _DetailRow(
                  label: AppStrings.t(ref, 'formulationLabel'),
                  value: [p.formulation, p.strength].where((v) => v != null && v.isNotEmpty).join(' · '),
                ),
              if (p.duration != null && p.duration!.isNotEmpty)
                _DetailRow(label: AppStrings.t(ref, 'durationLabel'), value: p.duration!),
              if (p.quantity != null)
                _DetailRow(label: AppStrings.t(ref, 'quantityLabel'), value: '${p.quantity}'),
              if (p.indication != null && p.indication!.isNotEmpty)
                _DetailRow(label: AppStrings.t(ref, 'indicationLabel'), value: p.indication!),
              if (p.specialInstructions != null && p.specialInstructions!.isNotEmpty)
                _DetailRow(label: AppStrings.t(ref, 'specialInstructionsLabel'), value: p.specialInstructions!),
              _DetailRow(label: AppStrings.t(ref, 'statusLabel'), value: prescriptionStatusLabel(ref, p.status)),
              _DetailRow(label: AppStrings.t(ref, 'prescribedByLabel'), value: p.prescribedByName ?? '—'),
              _DetailRow(
                label: AppStrings.t(ref, 'dateHeader'),
                value: p.createdAt.toLocal().toString().split(' ').first,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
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

    // FIX (RBAC audit pattern, applied here too): explicit access-denied
    // state rather than relying only on the hidden nav item — see
    // AccessDeniedView's doc comment for why.
    if (!RolePermissions.canAccessPrescriptionsModule(role)) {
      return AuthenticatedShell(
        activeNav: 'prescriptions',
        child: AccessDeniedView(
          message: AppStrings.t(ref, 'prescriptionsAccessRestrictedMessage'),
        ),
      );
    }

    final state = ref.watch(prescriptionProvider);
    final prescriptions = state.searchResult?.prescriptions ?? <PrescriptionModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;
    final canCreate = RolePermissions.canCreatePrescription(role);
    final canDispense = RolePermissions.canDispensePrescription(role);
    final canCancel = RolePermissions.canAccessPrescriptionsModule(role);

    return AuthenticatedShell(
      activeNav: 'prescriptions',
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
                              labelText: AppStrings.t(ref, 'searchPrescriptionsLabel'),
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
                        if (canCreate) ...[
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _openCreateDialog,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: AppTheme.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            ),
                            child: Text(AppStrings.t(ref, 'newPrescriptionButton')),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (state.pendingSyncCount > 0) ...[
                  const SizedBox(height: 8),
                  _PendingSyncBanner(
                    count: state.pendingSyncCount,
                    syncing: state.isSaving,
                    onSyncNow: () => ref.read(prescriptionProvider.notifier).syncNow(),
                  ),
                ],
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  color: AppTheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Text(
                          AppStrings.t(ref, 'filterAndSort'),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.ink,
                              ),
                        ),
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 200,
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
                                      child: Text(prescriptionStatusLabel(ref, s), style: const TextStyle(fontSize: 12.5)),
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
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 200,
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
                                      title: AppStrings.t(ref, 'prescriptionsHelpAllTitle'),
                                      body: AppStrings.t(ref, 'prescriptionsHelpAllBody'),
                                    ),
                                    if (canDispense)
                                      _HelpTip(
                                        icon: Icons.local_pharmacy_outlined,
                                        title: AppStrings.t(ref, 'prescriptionsHelpDispenseTitle'),
                                        body: AppStrings.t(ref, 'prescriptionsHelpDispenseBody'),
                                      ),
                                    _HelpTip(
                                      icon: Icons.cancel_outlined,
                                      title: AppStrings.t(ref, 'prescriptionsHelpCancelTitle'),
                                      body: AppStrings.t(ref, 'prescriptionsHelpCancelBody'),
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
                    child: state.isLoading && prescriptions.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : prescriptions.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.medication_outlined, size: 40, color: AppTheme.inkFaint),
                                      const SizedBox(height: 10),
                                      Text(AppStrings.t(ref, 'noResultsFound')),
                                    ],
                                  ),
                                ),
                              )
                            : SingleChildScrollView(
                                child: _PrescriptionsTable(
                                  prescriptions: prescriptions,
                                  onView: _showDetails,
                                  onDispense: canDispense ? _openDispenseDialog : null,
                                  onCancel: canCancel ? _confirmCancel : null,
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

class _PendingSyncBanner extends ConsumerWidget {
  final int count;
  final bool syncing;
  final VoidCallback onSyncNow;

  const _PendingSyncBanner({
    required this.count,
    required this.syncing,
    required this.onSyncNow,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.warning.withOpacity(0.08),
        border: Border.all(color: AppTheme.warning.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 18, color: AppTheme.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppStrings.t(ref, 'pendingSyncBannerMessage').replaceFirst('{n}', '$count'),
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.ink),
            ),
          ),
          TextButton.icon(
            onPressed: syncing ? null : onSyncNow,
            icon: syncing
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded, size: 16),
            label: Text(AppStrings.t(ref, syncing ? 'syncingLabel' : 'syncNowButton')),
          ),
        ],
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class _PrescriptionsTable extends ConsumerWidget {
  final List<PrescriptionModel> prescriptions;
  final ValueChanged<PrescriptionModel> onView;
  final ValueChanged<PrescriptionModel>? onDispense;
  final ValueChanged<PrescriptionModel>? onCancel;

  const _PrescriptionsTable({
    required this.prescriptions,
    required this.onView,
    this.onDispense,
    this.onCancel,
  });

  // Drug, Patient, Dose/Route/Freq, Status, Prescribed by, Date, Actions.
  static const _flexes = [2, 2, 3, 2, 2, 2, 2];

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
              _HeaderCell(AppStrings.t(ref, 'drugNameLabel'), flex: _flexes[0]),
              _HeaderCell(AppStrings.t(ref, 'patientHeader'), flex: _flexes[1]),
              _HeaderCell(AppStrings.t(ref, 'doseRouteFrequencyLabel'), flex: _flexes[2]),
              _HeaderCell(AppStrings.t(ref, 'statusHeader'), flex: _flexes[3]),
              _HeaderCell(AppStrings.t(ref, 'prescribedByLabel'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'dateHeader'), flex: _flexes[5]),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: _flexes[6], alignEnd: true),
            ],
          ),
        ),
        ...prescriptions.asMap().entries.map((entry) {
          final index = entry.key;
          final p = entry.value;
          final canDispenseThis = onDispense != null && p.status == 'active';
          final canCancelThis =
              onCancel != null && p.status != 'cancelled' && p.status != 'dispensed' && p.status != 'pending_sync';
          final isPending = p.status == 'pending_sync';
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
                      if (isPending) ...[
                        Tooltip(
                          message: AppStrings.t(ref, 'pendingSyncTooltip'),
                          child: const Icon(Icons.cloud_off_rounded, size: 14, color: AppTheme.inkMuted),
                        ),
                        const SizedBox(width: 5),
                      ],
                      Flexible(
                        child: Text(
                          p.drugName,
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
                        p.patientName ?? AppStrings.t(ref, 'unknown'),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.hospitalNo ?? AppStrings.t(ref, 'hospitalNoUnavailable'),
                        style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Text(
                    '${p.dose} · ${p.route} · ${p.frequency}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: prescriptionStatusColor(p.status).withOpacity(0.12)),
                    child: Text(
                      prescriptionStatusLabel(ref, p.status),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: prescriptionStatusColor(p.status)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: Text(
                    p.prescribedByName ?? '—',
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: Text(
                    p.createdAt.toLocal().toString().split(' ').first,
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
                        tooltip: AppStrings.t(ref, 'viewPrescriptionTooltip'),
                        icon: Icons.remove_red_eye_outlined,
                        onPressed: () => onView(p),
                      ),
                      if (canDispenseThis)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'dispenseButton'),
                          icon: Icons.medication_liquid_rounded,
                          color: AppTheme.success,
                          onPressed: () => onDispense!(p),
                        ),
                      if (canCancelThis)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'cancelPrescriptionButton'),
                          icon: Icons.cancel_outlined,
                          color: AppTheme.error,
                          onPressed: () => onCancel!(p),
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

/// New-prescription form. Self-contained dialog (patient picker + drug
/// fields), mirroring LabOrderForm's shape but for prescriptions.
class _PrescriptionFormDialog extends ConsumerStatefulWidget {
  const _PrescriptionFormDialog();

  @override
  ConsumerState<_PrescriptionFormDialog> createState() => _PrescriptionFormDialogState();
}

class _PrescriptionFormDialogState extends ConsumerState<_PrescriptionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _drugNameController = TextEditingController();
  final _formulationController = TextEditingController();
  final _strengthController = TextEditingController();
  final _doseController = TextEditingController();
  final _routeController = TextEditingController();
  final _frequencyController = TextEditingController();
  final _durationController = TextEditingController();
  final _quantityController = TextEditingController();
  final _indicationController = TextEditingController();
  final _instructionsController = TextEditingController();

  String? _selectedPatientId;
  String? _selectedPatientLabel;
  bool _submitting = false;
  Map<String, String?> _fieldErrors = {};

  @override
  void dispose() {
    _drugNameController.dispose();
    _formulationController.dispose();
    _strengthController.dispose();
    _doseController.dispose();
    _routeController.dispose();
    _frequencyController.dispose();
    _durationController.dispose();
    _quantityController.dispose();
    _indicationController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _fieldErrors = {});
    if (_selectedPatientId == null || _selectedPatientId!.isEmpty) {
      setState(() => _fieldErrors['patient'] = AppStrings.t(ref, 'patientRequiredError'));
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    final created = await ref.read(prescriptionProvider.notifier).createPrescription(
          patientId: _selectedPatientId!,
          drugName: _drugNameController.text.trim(),
          formulation: _formulationController.text.trim().isEmpty ? null : _formulationController.text.trim(),
          strength: _strengthController.text.trim().isEmpty ? null : _strengthController.text.trim(),
          dose: _doseController.text.trim(),
          route: _routeController.text.trim(),
          frequency: _frequencyController.text.trim(),
          duration: _durationController.text.trim().isEmpty ? null : _durationController.text.trim(),
          quantity: int.tryParse(_quantityController.text.trim()),
          indication: _indicationController.text.trim().isEmpty ? null : _indicationController.text.trim(),
          specialInstructions:
              _instructionsController.text.trim().isEmpty ? null : _instructionsController.text.trim(),
          patientDisplayName: _selectedPatientLabel,
        );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (created != null) {
      Navigator.of(context).pop(true);
      if (created.status == 'pending_sync') {
        AppAlert.info(context, AppStrings.t(ref, 'prescriptionQueuedOfflineMessage'));
      } else {
        AppAlert.success(context, AppStrings.t(ref, 'prescriptionCreatedSuccess'));
      }
    } else {
      final err = ref.read(prescriptionProvider).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = ref.read(apiClientProvider);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.t(ref, 'newPrescriptionTitle'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      SearchableSelectField<PatientLookup>(
                        label: AppStrings.t(ref, 'patientLabel'),
                        hint: AppStrings.t(ref, 'searchByNameOrHospitalNo'),
                        prefixIcon: Icons.person_rounded,
                        isRequired: true,
                        fetchOptions: (q) => fetchPatients(api, q),
                        onSelected: (opt) => setState(() {
                          _selectedPatientId = opt?.id;
                          _selectedPatientLabel = opt?.label;
                          _fieldErrors.remove('patient');
                        }),
                      ),
                      if (_fieldErrors['patient'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(_fieldErrors['patient']!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                        ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _drugNameController,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'drugNameLabel'),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? AppStrings.t(ref, 'drugNameRequiredError')
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _formulationController,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'formulationOptionalLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _strengthController,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'strengthOptionalLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _doseController,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'doseLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                              ),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? AppStrings.t(ref, 'doseRequiredError') : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _routeController,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'routeLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                              ),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? AppStrings.t(ref, 'routeRequiredError') : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _frequencyController,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'frequencyLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? AppStrings.t(ref, 'frequencyRequiredError')
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _durationController,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'durationOptionalLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'quantityOptionalLabel'),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _indicationController,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'indicationOptionalLabel'),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _instructionsController,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'specialInstructionsOptionalLabel'),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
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
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: AppTheme.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white),
                            )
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

/// Dispense dialog — pharmacist records quantity dispensed (+ optional
/// batch/expiry/counselling), matching POST /:id/dispense's payload.
class _DispenseDialog extends ConsumerStatefulWidget {
  final PrescriptionModel prescription;
  const _DispenseDialog({required this.prescription});

  @override
  ConsumerState<_DispenseDialog> createState() => _DispenseDialogState();
}

class _DispenseDialogState extends ConsumerState<_DispenseDialog> {
  late final TextEditingController _quantityController;
  final _batchController = TextEditingController();
  final _expiryController = TextEditingController();
  bool _counsellingGiven = false;
  bool _submitting = false;
  String? _quantityError;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: widget.prescription.quantity != null ? '${widget.prescription.quantity}' : '',
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _batchController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      _expiryController.text = picked.toIso8601String().split('T').first;
    }
  }

  Future<void> _submit() async {
    final qty = int.tryParse(_quantityController.text.trim());
    if (qty == null || qty < 1) {
      setState(() => _quantityError = AppStrings.t(ref, 'quantityDispensedRequiredError'));
      return;
    }
    setState(() {
      _quantityError = null;
      _submitting = true;
    });

    final result = await ref.read(prescriptionProvider.notifier).dispensePrescription(
          widget.prescription.prescriptionId,
          quantityDispensed: qty,
          batchNo: _batchController.text.trim().isEmpty ? null : _batchController.text.trim(),
          expiryDate: _expiryController.text.trim().isEmpty ? null : _expiryController.text.trim(),
          counsellingGiven: _counsellingGiven,
        );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (result != null) {
      Navigator.of(context).pop(true);
      AppAlert.success(context, AppStrings.t(ref, 'prescriptionDispensedSuccess'));
    } else {
      final err = ref.read(prescriptionProvider).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.prescription;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      title: Text(AppStrings.t(ref, 'dispenseDialogTitle')),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${p.drugName} · ${p.dose} · ${p.route} · ${p.frequency}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Text(p.patientName ?? '—', style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted)),
            const SizedBox(height: 14),
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppStrings.t(ref, 'quantityDispensedLabel'),
                errorText: _quantityError,
                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _batchController,
              decoration: InputDecoration(
                labelText: AppStrings.t(ref, 'batchNoOptionalLabel'),
                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _expiryController,
              readOnly: true,
              onTap: _pickExpiryDate,
              decoration: InputDecoration(
                labelText: AppStrings.t(ref, 'expiryDateOptionalLabel'),
                suffixIcon: const Icon(Icons.calendar_today_rounded, size: 16),
                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
              ),
            ),
            const SizedBox(height: 6),
            CheckboxListTile(
              value: _counsellingGiven,
              onChanged: (v) => setState(() => _counsellingGiven = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(AppStrings.t(ref, 'counsellingGivenLabel'), style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
          child: Text(AppStrings.t(ref, 'cancel')),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: AppTheme.white,
          ),
          child: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white),
                )
              : Text(AppStrings.t(ref, 'dispenseButton')),
        ),
      ],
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
