import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/icu_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/icu_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/icu_action_dialogs.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

/// Full-screen ICU episode view, same "patient-details-style" pattern as
/// Admission/Emergency detail screens: AuthenticatedShell (sidebar/header
/// stay visible) + tabs, instead of a bare separate screen.
class IcuDetailScreen extends ConsumerStatefulWidget {
  final IcuAdmissionModel icuAdmission;
  const IcuDetailScreen({super.key, required this.icuAdmission});

  @override
  ConsumerState<IcuDetailScreen> createState() => _IcuDetailScreenState();
}

class _IcuDetailScreenState extends ConsumerState<IcuDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late IcuAdmissionModel _icuAdmission;
  List<IcuObservationModel> _observations = [];
  List<InfusionModel> _infusions = [];
  bool _loadingObservations = false;
  bool _loadingInfusions = false;
  String? _lastEarlyWarningLevel;
  bool _wasChanged = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _icuAdmission = widget.icuAdmission;
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadObservations();
      _loadInfusions();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadObservations() async {
    setState(() => _loadingObservations = true);
    final obs = await ref.read(icuProvider.notifier).getObservations(_icuAdmission.icuAdmissionId);
    if (!mounted) return;
    setState(() {
      _observations = obs;
      _loadingObservations = false;
    });
  }

  Future<void> _loadInfusions() async {
    if (_icuAdmission.admissionId == null) return;
    setState(() => _loadingInfusions = true);
    final infusions = await ref.read(icuProvider.notifier).getInfusions(_icuAdmission.admissionId!);
    if (!mounted) return;
    setState(() {
      _infusions = infusions;
      _loadingInfusions = false;
    });
  }

  Future<void> _reload() async {
    final fresh = await ref.read(icuProvider.notifier).getIcuAdmissionById(_icuAdmission.icuAdmissionId);
    if (fresh != null && mounted) setState(() => _icuAdmission = fresh);
  }

  Future<void> _handleRecordObservation() async {
    final formResult = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const RecordIcuObservationDialog(),
    );
    if (formResult == null || _isBusy) return;

    int? asInt(dynamic v) => (v == null || (v is String && v.isEmpty)) ? null : int.tryParse(v.toString());
    double? asDouble(dynamic v) => (v == null || (v is String && v.isEmpty)) ? null : double.tryParse(v.toString());

    setState(() => _isBusy = true);
    final result = await ref.read(icuProvider.notifier).recordObservation(
          icuAdmissionId: _icuAdmission.icuAdmissionId,
          temperature: asDouble(formResult['temperature']),
          bpSystolic: asInt(formResult['bpSystolic']),
          bpDiastolic: asInt(formResult['bpDiastolic']),
          meanArterialPressure: asInt(formResult['meanArterialPressure']),
          heartRate: asInt(formResult['heartRate']),
          respiratoryRate: asInt(formResult['respiratoryRate']),
          spo2: asDouble(formResult['spo2']),
          etco2: asDouble(formResult['etco2']),
          gcsTotal: asInt(formResult['gcsTotal']),
          rassScore: asInt(formResult['rassScore']),
          pupilLeft: (formResult['pupilLeft'] as String?)?.isEmpty ?? true ? null : formResult['pupilLeft'] as String?,
          pupilRight: (formResult['pupilRight'] as String?)?.isEmpty ?? true ? null : formResult['pupilRight'] as String?,
          urineOutputMlHr: asDouble(formResult['urineOutputMlHr']),
          cvp: asInt(formResult['cvp']),
          icp: asInt(formResult['icp']),
          notes: (formResult['notes'] as String?)?.isEmpty ?? true ? null : formResult['notes'] as String?,
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (result != null) {
      _wasChanged = true;
      setState(() => _lastEarlyWarningLevel = result.earlyWarningLevel);
      await _loadObservations();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'observationRecordedSuccess'));
    } else {
      AppAlert.error(context, ref.read(icuProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  Future<void> _handleStartInfusion() async {
    if (_icuAdmission.admissionId == null || _icuAdmission.patientId == null || _isBusy) return;
    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (_) => const StartInfusionDialog(),
    );
    if (result == null) return;

    double? asDouble(String? v) => (v == null || v.isEmpty) ? null : double.tryParse(v);

    setState(() => _isBusy = true);
    final created = await ref.read(icuProvider.notifier).startInfusion(
          admissionId: _icuAdmission.admissionId!,
          patientId: _icuAdmission.patientId!,
          drugName: result['drugName']!,
          concentration: (result['concentration']?.isEmpty ?? true) ? null : result['concentration'],
          rateMlHr: asDouble(result['rateMlHr']),
          totalVolumeMl: asDouble(result['totalVolumeMl']),
          route: result['route'] ?? 'IV',
          reason: (result['reason']?.isEmpty ?? true) ? null : result['reason'],
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (created != null) {
      _wasChanged = true;
      await _loadInfusions();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'infusionStartedSuccess'));
    } else {
      AppAlert.error(context, ref.read(icuProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  Future<void> _handleStopInfusion(InfusionModel infusion) async {
    if (_isBusy) return;
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(AppStrings.t(ref, 'stopInfusionDialogTitle')),
            content: Text(infusion.drugName),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(AppStrings.t(ref, 'cancel'))),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: AppTheme.white),
                child: Text(AppStrings.t(ref, 'stopInfusionAction')),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;

    setState(() => _isBusy = true);
    final updated = await ref.read(icuProvider.notifier).stopInfusion(infusion.infusionId);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (updated != null) {
      _wasChanged = true;
      await _loadInfusions();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'infusionStoppedSuccess'));
    } else {
      AppAlert.error(context, ref.read(icuProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  Future<void> _handleDischarge() async {
    if (_isBusy) return;
    final destination = await showDialog<String>(context: context, builder: (_) => const DischargeFromIcuDialog());
    if (destination == null) return;

    setState(() => _isBusy = true);
    final result = await ref.read(icuProvider.notifier).dischargeFromICU(
          icuAdmissionId: _icuAdmission.icuAdmissionId,
          dischargeDestination: destination.isEmpty ? null : destination,
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (result != null) {
      _wasChanged = true;
      await _reload();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'icuDischargedSuccess'));
    } else {
      AppAlert.error(context, ref.read(icuProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  Widget _detailSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.inkFaint, letterSpacing: 0.8)),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.inkMuted, letterSpacing: 0.2)),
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
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final c in children) ...[c, const SizedBox(height: 16)]]);
        }
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += 2) {
          final hasSecond = i + 1 < children.length;
          rows.add(Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: children[i]), const SizedBox(width: 24), Expanded(child: hasSecond ? children[i + 1] : const SizedBox.shrink())],
          ));
          rows.add(const SizedBox(height: 16));
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
      },
    );
  }

  Widget _card({required Widget child}) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0), side: const BorderSide(color: AppTheme.border)),
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 760;
    final user = ref.read(authProvider).user;
    final unitLabel = _icuAdmission.icuType == 'hdu' ? AppStrings.t(ref, 'icuTypeHdu') : AppStrings.t(ref, 'icuTypeIcu');
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 20, 14),
      decoration: const BoxDecoration(color: AppTheme.white, border: Border(bottom: BorderSide(color: AppTheme.border))),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            tooltip: AppStrings.t(ref, 'backToIcu'),
            onPressed: () => Navigator.of(context).pop(_wasChanged),
          ),
          const SizedBox(width: 4),
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(color: AppTheme.accentMuted, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.monitor_heart_rounded, color: AppTheme.accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${AppStrings.t(ref, 'icuBreadcrumb')} / ${_icuAdmission.patientName ?? AppStrings.t(ref, 'unknown')}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.inkMuted, letterSpacing: 0.2),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _icuAdmission.patientName ?? AppStrings.t(ref, 'unknown'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.ink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      color: AppTheme.accentMuted,
                      child: Text(unitLabel, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.accent)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (RolePermissions.canDischargeFromICU(user?.role) && _icuAdmission.isActive) ...[
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _handleDischarge,
              icon: const Icon(Icons.logout_rounded, size: 16),
              label: Text(isMobile ? '' : AppStrings.t(ref, 'dischargeFromIcuAction')),
              style: OutlinedButton.styleFrom(foregroundColor: AppTheme.error, side: const BorderSide(color: AppTheme.error), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
            ),
            const SizedBox(width: 8),
          ],
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(_wasChanged),
            icon: const Icon(Icons.close_rounded, size: 16),
            label: Text(AppStrings.t(ref, 'backToIcu')),
            style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionPatientInfo')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(AppStrings.t(ref, 'patientLabel'), _icuAdmission.patientName ?? ''),
                      _infoTile(AppStrings.t(ref, 'fieldHospitalNo'), _icuAdmission.hospitalNo ?? ''),
                      _infoTile(AppStrings.t(ref, 'fieldWard'), _icuAdmission.wardName ?? ''),
                      _infoTile(AppStrings.t(ref, 'fieldBed'), _icuAdmission.bedNumber ?? ''),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionCriticalCareInfo')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(AppStrings.t(ref, 'admissionReasonLabel'), _icuAdmission.admissionReason),
                      _infoTile(
                        AppStrings.t(ref, 'fieldAdmitted'),
                        _icuAdmission.admittedAt != null ? _icuAdmission.admittedAt!.toFormattedString('dd MMM yyyy, HH:mm') : '',
                      ),
                      _infoTile(AppStrings.t(ref, 'apacheScoreLabel'), _icuAdmission.apacheScore?.toString() ?? ''),
                      _infoTile(AppStrings.t(ref, 'sofaScoreLabel'), _icuAdmission.sofaScore?.toString() ?? ''),
                      _infoTile(AppStrings.t(ref, 'sedationScoreLabel'), _icuAdmission.sedationScore ?? ''),
                      _infoTile(AppStrings.t(ref, 'sepsisAlertLabel'), _icuAdmission.sepsisAlert ? AppStrings.t(ref, 'yes') : AppStrings.t(ref, 'no')),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionVentilationSupport')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(AppStrings.t(ref, 'ventilatedLabel'), _icuAdmission.ventilated ? AppStrings.t(ref, 'yes') : AppStrings.t(ref, 'no')),
                      _infoTile(AppStrings.t(ref, 'ventilationModeLabel'), _icuAdmission.ventilationMode ?? ''),
                      _infoTile(AppStrings.t(ref, 'fio2Label'), _icuAdmission.fio2?.toString() ?? ''),
                      _infoTile(AppStrings.t(ref, 'peepLabel'), _icuAdmission.peep?.toString() ?? ''),
                      _infoTile(AppStrings.t(ref, 'onVasopressorsLabel'), _icuAdmission.onVasopressors ? (_icuAdmission.vasopressorDetails ?? AppStrings.t(ref, 'yes')) : AppStrings.t(ref, 'no')),
                      _infoTile(AppStrings.t(ref, 'onRenalSupportLabel'), _icuAdmission.onRenalSupport ? (_icuAdmission.renalSupportDetails ?? AppStrings.t(ref, 'yes')) : AppStrings.t(ref, 'no')),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildObservationsTab() {
    final user = ref.read(authProvider).user;
    return Column(
      children: [
        if (RolePermissions.canRecordICUObservation(user?.role) && _icuAdmission.isActive)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (_lastEarlyWarningLevel != null) ...[
                  EarlyWarningBadge(level: _lastEarlyWarningLevel!),
                  const Spacer(),
                ] else
                  const Spacer(),
                ElevatedButton.icon(
                  onPressed: _isBusy ? null : _handleRecordObservation,
                  icon: const Icon(Icons.add_chart_rounded, size: 16),
                  label: Text(AppStrings.t(ref, 'recordObservationAction')),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
                ),
              ],
            ),
          ),
        Expanded(
          child: _loadingObservations
              ? const Center(child: CircularProgressIndicator())
              : _observations.isEmpty
                  ? Center(child: Text(AppStrings.t(ref, 'noObservationsYetMessage'), style: const TextStyle(color: AppTheme.inkMuted)))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _observations.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final o = _observations[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                o.observedAt != null ? o.observedAt!.toFormattedString('dd MMM yyyy, HH:mm') : '',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 14,
                                runSpacing: 4,
                                children: [
                                  if (o.temperature != null) Text('${AppStrings.t(ref, 'temperatureLabel')}: ${o.temperature}', style: const TextStyle(fontSize: 12)),
                                  if (o.bpSystolic != null || o.bpDiastolic != null)
                                    Text('BP: ${o.bpSystolic ?? '-'}/${o.bpDiastolic ?? '-'}', style: const TextStyle(fontSize: 12)),
                                  if (o.heartRate != null) Text('HR: ${o.heartRate}', style: const TextStyle(fontSize: 12)),
                                  if (o.respiratoryRate != null) Text('RR: ${o.respiratoryRate}', style: const TextStyle(fontSize: 12)),
                                  if (o.spo2 != null) Text('SpO₂: ${o.spo2}%', style: const TextStyle(fontSize: 12)),
                                  if (o.gcsTotal != null) Text('GCS: ${o.gcsTotal}', style: const TextStyle(fontSize: 12)),
                                  if (o.rassScore != null) Text('RASS: ${o.rassScore}', style: const TextStyle(fontSize: 12)),
                                ],
                              ),
                              if (o.notes != null && o.notes!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(o.notes!, style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted)),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildInfusionsTab() {
    final user = ref.read(authProvider).user;
    return Column(
      children: [
        if (RolePermissions.canRecordInfusion(user?.role) && _icuAdmission.isActive)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(child: Text(AppStrings.t(ref, 'activeInfusionsLabel'), style: const TextStyle(fontWeight: FontWeight.w700))),
                ElevatedButton.icon(
                  onPressed: _isBusy ? null : _handleStartInfusion,
                  icon: const Icon(Icons.opacity_rounded, size: 16),
                  label: Text(AppStrings.t(ref, 'startInfusionAction')),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
                ),
              ],
            ),
          ),
        Expanded(
          child: _loadingInfusions
              ? const Center(child: CircularProgressIndicator())
              : _infusions.isEmpty
                  ? Center(child: Text(AppStrings.t(ref, 'noActiveInfusionsMessage'), style: const TextStyle(color: AppTheme.inkMuted)))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _infusions.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final infusion = _infusions[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(infusion.drugName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                          subtitle: Text(
                            [
                              if (infusion.rateMlHr != null) '${infusion.rateMlHr} mL/hr',
                              if (infusion.route != null) infusion.route!,
                              infusion.startedAt != null ? infusion.startedAt!.toFormattedString('dd MMM, HH:mm') : '',
                            ].where((s) => s.isNotEmpty).join(' · '),
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: infusion.isActive
                              ? (RolePermissions.canRecordInfusion(user?.role)
                                  ? TextButton(
                                      onPressed: _isBusy ? null : () => _handleStopInfusion(infusion),
                                      child: Text(AppStrings.t(ref, 'stopInfusionAction')),
                                    )
                                  : null)
                              : Text(AppStrings.t(ref, 'stopInfusionAction'), style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted)),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildDispositionTab() {
    final isDischarged = !_icuAdmission.isActive;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailSection(AppStrings.t(ref, 'sectionDispositionInfo')),
                const SizedBox(height: 4),
                if (isDischarged)
                  _grid([
                    _infoTile(
                      AppStrings.t(ref, 'fieldActualDischarge'),
                      _icuAdmission.dischargedAt != null ? _icuAdmission.dischargedAt!.toFormattedString('dd MMM yyyy, HH:mm') : '',
                    ),
                    _infoTile(AppStrings.t(ref, 'dischargeDestinationLabel'), _icuAdmission.dischargeDestination ?? ''),
                  ])
                else
                  Text(AppStrings.t(ref, 'noOutcomeYetMessage'), style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthenticatedShell(
      activeNav: 'icu',
      child: Column(
        children: [
          _buildHeader(context),
          Material(
            color: AppTheme.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.inkMuted,
              indicatorColor: AppTheme.primary,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: AppStrings.t(ref, 'tabOverview')),
                Tab(text: AppStrings.t(ref, 'tabObservations')),
                Tab(text: AppStrings.t(ref, 'tabInfusions')),
                Tab(text: AppStrings.t(ref, 'tabDisposition')),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildObservationsTab(),
                _buildInfusionsTab(),
                _buildDispositionTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
