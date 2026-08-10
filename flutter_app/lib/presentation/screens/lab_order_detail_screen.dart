import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/lab_order_model.dart';
import 'package:mustteach_emr/presentation/providers/lab_order_provider.dart';
import 'package:mustteach_emr/presentation/screens/laboratory_screen.dart' show priorityLabel, priorityColor, labStatusLabel;
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

/// Full-screen lab order view — same shell/header/card conventions as
/// [EncounterDetailScreen]. Status transitions and results entry are
/// online-only (see LabOrderRepositoryImpl's file header) — the
/// underlying calls will simply surface a network error via AppAlert if
/// tried while offline, same as any other online-only action in the app.
class LabOrderDetailScreen extends ConsumerStatefulWidget {
  final LabOrderModel order;
  const LabOrderDetailScreen({super.key, required this.order});

  @override
  ConsumerState<LabOrderDetailScreen> createState() => _LabOrderDetailScreenState();
}

class _LabOrderDetailScreenState extends ConsumerState<LabOrderDetailScreen> {
  late LabOrderModel _order;
  bool _wasChanged = false;
  bool _isBusy = false;
  List<LabResultModel> _results = [];
  bool _loadingResults = true;

  static const _statusFlow = <String>[
    'ordered',
    'specimen_collected',
    'processing',
    'resulted',
    'verified',
    'reported',
  ];

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    // FIX: _loadResults()'s first line (setState) ran synchronously as
    // part of initState()'s call stack — same class of bug as
    // mfa_setup_screen.dart's "modify provider while building" crash,
    // just with the widget's own setState instead of a Riverpod
    // provider. Future.microtask defers it past the current build.
    Future.microtask(_loadResults);
  }

  Future<void> _loadResults() async {
    setState(() => _loadingResults = true);
    try {
      final results = await ref.read(labOrderProvider.notifier).getOrderResults(_order.orderId);
      if (mounted) setState(() => _results = results);
    } catch (_) {
      // Leave the list empty — likely offline or order not yet synced.
    } finally {
      if (mounted) setState(() => _loadingResults = false);
    }
  }

  Future<void> _reload() async {
    try {
      final fresh = await ref.read(labOrderProvider.notifier).getLabOrderById(_order.orderId);
      if (mounted) setState(() => _order = fresh);
    } catch (_) {
      // Keep showing the last-known copy — see EncounterDetailScreen._reload.
    }
    await _loadResults();
  }

  String? get _nextStatus {
    final idx = _statusFlow.indexOf(_order.status.toLowerCase());
    if (idx < 0 || idx >= _statusFlow.length - 1) return null;
    return _statusFlow[idx + 1];
  }

  String _nextStatusActionLabel(String next) {
    switch (next) {
      case 'specimen_collected':
        return AppStrings.t(ref, 'markSpecimenCollected');
      case 'processing':
        return AppStrings.t(ref, 'markProcessing');
      case 'resulted':
        return AppStrings.t(ref, 'markResulted');
      case 'reported':
        return AppStrings.t(ref, 'markReported');
      default:
        return next;
    }
  }

  Future<void> _advanceStatus() async {
    final next = _nextStatus;
    if (next == null) return;
    setState(() => _isBusy = true);
    final success = await ref.read(labOrderProvider.notifier).updateLabOrderStatus(_order.orderId, next);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      _wasChanged = true;
      AppAlert.success(context, AppStrings.t(ref, 'labOrderUpdatedSuccess'));
      await _reload();
    } else {
      AppAlert.error(
        context,
        ref.read(labOrderProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Future<void> _cancelOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(AppStrings.t(ref, 'cancelOrderAction')),
        content: Text(AppStrings.t(ref, 'confirmCloseEncounterQuestion')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppStrings.t(ref, 'cancelAction')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: AppTheme.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppStrings.t(ref, 'cancelOrderAction')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isBusy = true);
    final success = await ref.read(labOrderProvider.notifier).updateLabOrderStatus(_order.orderId, 'cancelled');
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      _wasChanged = true;
      AppAlert.success(context, AppStrings.t(ref, 'labOrderUpdatedSuccess'));
      await _reload();
    } else {
      AppAlert.error(
        context,
        ref.read(labOrderProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Future<void> _showAddResultDialog() async {
    final formKey = GlobalKey<FormState>();
    final valueController = TextEditingController();
    final numericController = TextEditingController();
    final unitController = TextEditingController();
    final refRangeController = TextEditingController();
    final interpretationController = TextEditingController();
    bool isAbnormal = false;
    bool isCritical = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
          title: Text(AppStrings.t(ref, 'addResultAction')),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: valueController,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'resultValueLabel'),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: numericController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'resultNumericOptionalLabel'),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: unitController,
                          decoration: InputDecoration(
                            labelText: AppStrings.t(ref, 'unitOptionalLabel'),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: refRangeController,
                          decoration: InputDecoration(
                            labelText: AppStrings.t(ref, 'referenceRangeOptionalLabel'),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: interpretationController,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'interpretationOptionalLabel'),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                  const SizedBox(height: 6),
                  CheckboxListTile(
                    value: isAbnormal,
                    onChanged: (v) => setDialogState(() => isAbnormal = v ?? false),
                    title: Text(AppStrings.t(ref, 'abnormalLabel')),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    value: isCritical,
                    onChanged: (v) => setDialogState(() => isCritical = v ?? false),
                    title: Text(AppStrings.t(ref, 'criticalLabel')),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(AppStrings.t(ref, 'cancelAction')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
              onPressed: () async {
                final success = await ref.read(labOrderProvider.notifier).createLabResult(
                      orderId: _order.orderId,
                      patientId: _order.patientId,
                      testName: _order.testName ?? '',
                      resultValue: valueController.text.trim().isEmpty ? null : valueController.text.trim(),
                      resultNumeric: double.tryParse(numericController.text.trim()),
                      unit: unitController.text.trim().isEmpty ? null : unitController.text.trim(),
                      referenceRange: refRangeController.text.trim().isEmpty ? null : refRangeController.text.trim(),
                      interpretation:
                          interpretationController.text.trim().isEmpty ? null : interpretationController.text.trim(),
                      isAbnormal: isAbnormal,
                      isCritical: isCritical,
                    );
                Navigator.of(dialogContext).pop(success);
              },
              child: Text(AppStrings.t(ref, 'saveAction')),
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;
    if (saved == true) {
      _wasChanged = true;
      AppAlert.success(context, AppStrings.t(ref, 'resultAddedSuccess'));
      await _loadResults();
    } else if (saved == false && ref.read(labOrderProvider).error != null) {
      AppAlert.error(context, AppStrings.t(ref, 'failedToAddResult'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  Future<void> _verifyResult(LabResultModel result) async {
    setState(() => _isBusy = true);
    final success = await ref.read(labOrderProvider.notifier).verifyLabResult(result.resultId);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      AppAlert.success(context, AppStrings.t(ref, 'resultVerifiedSuccess'));
      await _loadResults();
    } else {
      AppAlert.error(
        context,
        ref.read(labOrderProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Widget _card({required Widget child}) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(0),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.inkFaint, letterSpacing: 0.8),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.inkMuted)),
        const SizedBox(height: 4),
        Text(
          value.trim().isNotEmpty ? value : AppStrings.t(ref, 'unknown'),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.ink),
        ),
      ],
    );
  }

  Widget _grid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final child in children) ...[child, const SizedBox(height: 16)]],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += 2) {
          final hasSecond = i + 1 < children.length;
          rows.add(Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: 24),
              Expanded(child: hasSecond ? children[i + 1] : const SizedBox.shrink()),
            ],
          ));
          rows.add(const SizedBox(height: 16));
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 760;
    final next = _nextStatus;
    final canModify = _order.status.toLowerCase() != 'cancelled' && _order.status.toLowerCase() != 'reported';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 20, 14),
      decoration: const BoxDecoration(color: AppTheme.white, border: Border(bottom: BorderSide(color: AppTheme.border))),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            tooltip: AppStrings.t(ref, 'backToLabOrders'),
            onPressed: () => Navigator.of(context).pop(_wasChanged),
          ),
          const SizedBox(width: 4),
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(color: AppTheme.primaryMuted, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.science_rounded, color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${AppStrings.t(ref, 'labOrdersBreadcrumb')} / ${_order.patientName ?? AppStrings.t(ref, 'unknown')}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.inkMuted),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _order.testName ?? AppStrings.t(ref, 'unknown'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.ink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: priorityColor(_order.priority).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(0),
                      ),
                      child: Text(
                        priorityLabel(ref, _order.priority),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: priorityColor(_order.priority)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (canModify && next != null) ...[
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _advanceStatus,
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: Text(isMobile ? '' : _nextStatusActionLabel(next)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                side: const BorderSide(color: AppTheme.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
            ),
            const SizedBox(width: 8),
          ],
          if (canModify) ...[
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _cancelOrder,
              icon: const Icon(Icons.cancel_outlined, size: 16),
              label: Text(isMobile ? '' : AppStrings.t(ref, 'cancelOrderAction')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: const BorderSide(color: AppTheme.error),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
            ),
            const SizedBox(width: 8),
          ],
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(_wasChanged),
            icon: const Icon(Icons.close_rounded, size: 16),
            label: Text(AppStrings.t(ref, 'backToLabOrders')),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.inkMuted,
              side: const BorderSide(color: AppTheme.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _sectionTitle(AppStrings.t(ref, 'resultsSectionLabel').toUpperCase()),
              const Spacer(),
              TextButton.icon(
                onPressed: _isBusy ? null : _showAddResultDialog,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(AppStrings.t(ref, 'addResultAction')),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_loadingResults)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (_results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(AppStrings.t(ref, 'noResultsYet'), style: const TextStyle(color: AppTheme.inkMuted)),
            )
          else
            ..._results.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: r.isCritical
                        ? AppTheme.error.withOpacity(0.06)
                        : r.isAbnormal
                            ? AppTheme.warningMuted
                            : AppTheme.canvas.withOpacity(0.4),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${r.resultValue ?? r.resultNumeric ?? '—'} ${r.unit ?? ''}'.trim(),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.ink),
                            ),
                            if (r.referenceRange != null)
                              Text('Ref: ${r.referenceRange}', style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted)),
                            if (r.interpretation != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(r.interpretation!, style: const TextStyle(fontSize: 12.5, color: AppTheme.ink)),
                              ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (r.isCritical)
                            Text(AppStrings.t(ref, 'criticalLabel'),
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.error))
                          else if (r.isAbnormal)
                            Text(AppStrings.t(ref, 'abnormalLabel'),
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.warning)),
                          const SizedBox(height: 6),
                          if (r.resultStatus != 'verified')
                            TextButton(
                              onPressed: _isBusy ? null : () => _verifyResult(r),
                              child: Text(AppStrings.t(ref, 'verifyResultAction')),
                            )
                          else
                            Text(AppStrings.t(ref, 'statusVerified'),
                                style: const TextStyle(fontSize: 11, color: AppTheme.success, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final o = _order;

    return AuthenticatedShell(
      activeNav: 'laboratory',
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionTitle(AppStrings.t(ref, 'navOverview').toUpperCase()),
                            const SizedBox(height: 14),
                            _grid([
                              _infoTile(AppStrings.t(ref, 'patientHeader'), o.patientName ?? AppStrings.t(ref, 'unknown')),
                              _infoTile('${AppStrings.t(ref, 'patientHeader')} No', o.hospitalNo ?? '—'),
                              _infoTile(AppStrings.t(ref, 'statusHeader'), labStatusLabel(ref, o.status)),
                              _infoTile(AppStrings.t(ref, 'sampleTypeSortLabel'), o.sampleType ?? '—'),
                              _infoTile(AppStrings.t(ref, 'orderedByHeader'), o.orderedByName ?? '—'),
                              _infoTile(AppStrings.t(ref, 'dateHeader'), o.createdAt.toLocal().toString().split(' ').first),
                              if (o.clinicalIndication != null)
                                _infoTile(AppStrings.t(ref, 'clinicalIndicationOptional').replaceAll(' (optional)', ''), o.clinicalIndication!),
                            ]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildResultsSection(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
