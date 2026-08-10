import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/emergency_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/emergency_provider.dart';
import 'package:mustteach_emr/presentation/widgets/allergy_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/emergency_action_dialogs.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

/// Full-screen ED case view — same "patient-details-style" pattern as
/// AdmissionDetailScreen/PatientDetailScreen: pushed via Navigator.push,
/// wrapped in AuthenticatedShell so the sidebar/header stay visible, tabs
/// for Overview/Vitals/Resuscitation/Disposition instead of a bare AppBar
/// screen.
class EmergencyDetailScreen extends ConsumerStatefulWidget {
  final EmergencyCaseModel emergencyCase;
  const EmergencyDetailScreen({super.key, required this.emergencyCase});

  @override
  ConsumerState<EmergencyDetailScreen> createState() => _EmergencyDetailScreenState();
}

class _EmergencyDetailScreenState extends ConsumerState<EmergencyDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late EmergencyCaseModel _emergencyCase;
  ResuscitationModel? _resuscitation;
  bool _wasChanged = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _emergencyCase = widget.emergencyCase;
    _tabController = TabController(length: 4, vsync: this);
    // The queue list only carries a resuscitation-active hint via
    // outcome=='resuscitation_active' — there's no resuscitation ID on the
    // ED case itself (no FK either way between the two tables), so the
    // Resuscitation tab is action-only (start/lookup) rather than
    // auto-loading a specific record.
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool get _isActive => _emergencyCase.outcome == null;

  Future<void> _reload() async {
    try {
      final fresh = await ref.read(emergencyProvider.notifier).getCaseById(_emergencyCase.emergencyRegistrationId);
      if (fresh != null && mounted) setState(() => _emergencyCase = fresh);
    } catch (_) {
      // Keep showing the last-known copy if a refresh fails.
    }
  }

  Future<void> _handleUpdateTriage() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => UpdateTriageDialog(emergencyCase: _emergencyCase),
    );
    if (result == null || _isBusy) return;

    int? asInt(dynamic v) => (v == null || (v is String && v.isEmpty)) ? null : int.tryParse(v.toString());
    double? asDouble(dynamic v) => (v == null || (v is String && v.isEmpty)) ? null : double.tryParse(v.toString());

    setState(() => _isBusy = true);
    final updated = await ref.read(emergencyProvider.notifier).updateTriage(
          _emergencyCase.emergencyRegistrationId,
          triageCategory: result['triageCategory'] as String?,
          systolicBP: asInt(result['systolicBP']),
          diastolicBP: asInt(result['diastolicBP']),
          heartRate: asInt(result['heartRate']),
          respiratoryRate: asInt(result['respiratoryRate']),
          temperature: asDouble(result['temperature']),
          spO2: asDouble(result['spO2']),
          consciousnessLevel: result['consciousnessLevel'] as String?,
          painScore: asInt(result['painScore']),
          outcome: result['outcome'] as String?,
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (updated != null) {
      _wasChanged = true;
      await _reload();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'triageUpdatedSuccess'));
    } else {
      AppAlert.error(context, ref.read(emergencyProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  Future<void> _handleResuscitate() async {
    if (_emergencyCase.patientId == null || _isBusy) return;
    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (_) => StartResuscitationDialog(emergencyCase: _emergencyCase),
    );
    if (result == null) return;

    setState(() => _isBusy = true);
    final created = await ref.read(emergencyProvider.notifier).startResuscitation(
          patientId: _emergencyCase.patientId!,
          emergencyRegistrationId: _emergencyCase.emergencyRegistrationId,
          rhythmAtArrest: (result['rhythmAtArrest']?.isEmpty ?? true) ? null : result['rhythmAtArrest'],
          notes: (result['notes']?.isEmpty ?? true) ? null : result['notes'],
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (created != null) {
      _wasChanged = true;
      setState(() => _resuscitation = created);
      await _reload();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'resuscitationStartedSuccess'));
      _tabController.animateTo(2);
    } else {
      AppAlert.error(context, ref.read(emergencyProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  Future<void> _handleRecordResuscitationOutcome() async {
    if (_resuscitation == null || _isBusy) return;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => RecordResuscitationOutcomeDialog(resuscitation: _resuscitation!),
    );
    if (result == null) return;

    int? asInt(dynamic v) => (v == null || (v is String && v.isEmpty)) ? null : int.tryParse(v.toString());

    setState(() => _isBusy = true);
    final updated = await ref.read(emergencyProvider.notifier).updateResuscitation(
          _resuscitation!.resuscitationId,
          outcome: result['outcome'] as String?,
          medicationsGiven: (result['medicationsGiven'] as String?)?.isEmpty ?? true ? null : result['medicationsGiven'] as String?,
          defibrillationCount: asInt(result['defibrillationCount']),
          totalCprDurationMins: asInt(result['totalCprDurationMins']),
          notes: (result['notes'] as String?)?.isEmpty ?? true ? null : result['notes'] as String?,
          roscTime: result['outcome'] == 'rosc_achieved' ? DateTime.now().toIso8601String() : null,
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (updated != null) {
      _wasChanged = true;
      setState(() => _resuscitation = updated);
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'resuscitationUpdatedSuccess'));
    } else {
      AppAlert.error(context, ref.read(emergencyProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  Future<void> _handleEscalate() async {
    if (_isBusy) return;
    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (_) => EscalateEmergencyDialog(emergencyCase: _emergencyCase),
    );
    if (result == null) return;

    setState(() => _isBusy = true);
    final ok = await ref.read(emergencyProvider.notifier).escalate(
          emergencyRegistrationId: _emergencyCase.emergencyRegistrationId,
          escalationType: result['escalationType']!,
          reason: result['reason']!,
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (ok) {
      _wasChanged = true;
      await _reload();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'patientEscalatedSuccess'));
    } else {
      AppAlert.error(context, ref.read(emergencyProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  String _categoryLabel(String category) {
    switch (category) {
      case 'immediate':
        return AppStrings.t(ref, 'triageImmediate');
      case 'urgent':
        return AppStrings.t(ref, 'triageUrgent');
      case 'less_urgent':
        return AppStrings.t(ref, 'triageLessUrgent');
      case 'non_urgent':
        return AppStrings.t(ref, 'triageNonUrgent');
      default:
        return AppStrings.t(ref, 'triageDeceased');
    }
  }

  Widget _detailSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.inkFaint, letterSpacing: 0.8),
      ),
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
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 20, 14),
      decoration: const BoxDecoration(color: AppTheme.white, border: Border(bottom: BorderSide(color: AppTheme.border))),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            tooltip: AppStrings.t(ref, 'backToEmergencyQueue'),
            onPressed: () => Navigator.of(context).pop(_wasChanged),
          ),
          const SizedBox(width: 4),
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(color: TriageCategoryBadge.bgFor(_emergencyCase.triageCategory), borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.emergency_outlined, color: TriageCategoryBadge.colorFor(_emergencyCase.triageCategory), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${AppStrings.t(ref, 'emergencyBreadcrumb')} / ${_emergencyCase.patientName ?? AppStrings.t(ref, 'unknown')}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.inkMuted, letterSpacing: 0.2),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _emergencyCase.patientName ?? AppStrings.t(ref, 'unknown'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.ink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    TriageCategoryBadge(category: _emergencyCase.triageCategory),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (RolePermissions.canStartResuscitation(user?.role) && _isActive) ...[
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _handleResuscitate,
              icon: const Icon(Icons.monitor_heart_outlined, size: 16),
              label: Text(isMobile ? '' : AppStrings.t(ref, 'startResuscitationAction')),
              style: OutlinedButton.styleFrom(foregroundColor: AppTheme.error, side: const BorderSide(color: AppTheme.error), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
            ),
            const SizedBox(width: 8),
          ],
          if (RolePermissions.canEscalateEmergency(user?.role) && _isActive) ...[
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _handleEscalate,
              icon: const Icon(Icons.arrow_upward_rounded, size: 16),
              label: Text(isMobile ? '' : AppStrings.t(ref, 'escalateAction')),
              style: OutlinedButton.styleFrom(foregroundColor: AppTheme.accent, side: const BorderSide(color: AppTheme.accent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
            ),
            const SizedBox(width: 8),
          ],
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(_wasChanged),
            icon: const Icon(Icons.close_rounded, size: 16),
            label: Text(AppStrings.t(ref, 'backToEmergencyQueue')),
            style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
          ),
          if (RolePermissions.canUpdateTriage(user?.role)) ...[
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _isBusy ? null : _handleUpdateTriage,
              icon: const Icon(Icons.edit_outlined, size: 15),
              label: Text(AppStrings.t(ref, 'updateTriageDialogTitle')),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
            ),
          ],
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
                      _infoTile(AppStrings.t(ref, 'patientLabel'), _emergencyCase.patientName ?? ''),
                      _infoTile(AppStrings.t(ref, 'fieldHospitalNo'), _emergencyCase.hospitalNo ?? ''),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionArrivalInfo')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(
                        AppStrings.t(ref, 'fieldAdmitted'),
                        _emergencyCase.arrivalTime != null ? _emergencyCase.arrivalTime!.toFormattedString('dd MMM yyyy, HH:mm') : '',
                      ),
                      _infoTile(AppStrings.t(ref, 'arrivalModeLabel'), _emergencyCase.arrivalMode ?? ''),
                      _infoTile(AppStrings.t(ref, 'presentingEmergencyLabel'), _emergencyCase.presentingEmergency),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionTriageInfo')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(AppStrings.t(ref, 'triageCategoryLabel'), _categoryLabel(_emergencyCase.triageCategory)),
                      _infoTile(
                        AppStrings.t(ref, 'fieldAdmitted'),
                        _emergencyCase.triageTime != null ? _emergencyCase.triageTime!.toFormattedString('dd MMM yyyy, HH:mm') : '',
                      ),
                      _infoTile(AppStrings.t(ref, 'triagedByLabel'), _emergencyCase.triagedByName ?? ''),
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

  Widget _buildVitalsTab() {
    final c = _emergencyCase;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailSection(AppStrings.t(ref, 'sectionVitalSigns')),
                const SizedBox(height: 4),
                _grid([
                  _infoTile(AppStrings.t(ref, 'systolicBPLabel'), c.systolicBP?.toString() ?? ''),
                  _infoTile(AppStrings.t(ref, 'diastolicBPLabel'), c.diastolicBP?.toString() ?? ''),
                  _infoTile(AppStrings.t(ref, 'heartRateLabel'), c.heartRate?.toString() ?? ''),
                  _infoTile(AppStrings.t(ref, 'respiratoryRateLabel'), c.respiratoryRate?.toString() ?? ''),
                  _infoTile(AppStrings.t(ref, 'temperatureLabel'), c.temperature?.toString() ?? ''),
                  _infoTile(AppStrings.t(ref, 'spo2Label'), c.spO2?.toString() ?? ''),
                  _infoTile(AppStrings.t(ref, 'consciousnessLevelLabel'), c.consciousnessLevel ?? ''),
                  _infoTile(AppStrings.t(ref, 'painScoreLabel'), c.painScore?.toString() ?? ''),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResuscitationTab() {
    final user = ref.read(authProvider).user;
    final r = _resuscitation;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (r == null)
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _detailSection(AppStrings.t(ref, 'tabResuscitation')),
                      Text(
                        AppStrings.t(ref, 'noOutcomeYetMessage'),
                        style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted),
                      ),
                      if (RolePermissions.canStartResuscitation(user?.role) && _isActive) ...[
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _isBusy ? null : _handleResuscitate,
                          icon: const Icon(Icons.monitor_heart_outlined, size: 16),
                          label: Text(AppStrings.t(ref, 'startResuscitationAction')),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: AppTheme.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
                        ),
                      ],
                    ],
                  ),
                )
              else ...[
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _detailSection(AppStrings.t(ref, 'tabResuscitation')),
                      const SizedBox(height: 4),
                      _grid([
                        _infoTile(AppStrings.t(ref, 'rhythmAtArrestLabel'), r.rhythmAtArrest ?? ''),
                        _infoTile(AppStrings.t(ref, 'outcomeLabel'), r.outcome ?? AppStrings.t(ref, 'resusOutcomeOngoing')),
                        _infoTile(AppStrings.t(ref, 'defibrillationCountLabel'), r.defibrillationCount?.toString() ?? ''),
                        _infoTile(AppStrings.t(ref, 'totalCprDurationLabel'), r.totalCprDurationMins?.toString() ?? ''),
                        _infoTile(AppStrings.t(ref, 'medicationsGivenLabel'), r.medicationsGiven ?? ''),
                      ]),
                    ],
                  ),
                ),
                if (RolePermissions.canStartResuscitation(user?.role)) ...[
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ElevatedButton.icon(
                      onPressed: _isBusy ? null : _handleRecordResuscitationOutcome,
                      icon: const Icon(Icons.fact_check_outlined, size: 16),
                      label: Text(AppStrings.t(ref, 'recordOutcomeAction')),
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDispositionTab() {
    final user = ref.read(authProvider).user;
    final hasOutcome = _emergencyCase.outcome != null;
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
                if (hasOutcome)
                  _grid([
                    _infoTile(AppStrings.t(ref, 'outcomeLabel'), _emergencyCase.outcome ?? ''),
                    _infoTile(
                      AppStrings.t(ref, 'fieldActualDischarge'),
                      _emergencyCase.outcomeTime != null ? _emergencyCase.outcomeTime!.toFormattedString('dd MMM yyyy, HH:mm') : '',
                    ),
                  ])
                else ...[
                  Text(AppStrings.t(ref, 'noOutcomeYetMessage'), style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted)),
                  if (RolePermissions.canEscalateEmergency(user?.role) && _isActive) ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isBusy ? null : _handleEscalate,
                      icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                      label: Text(AppStrings.t(ref, 'escalateAction')),
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accent, foregroundColor: AppTheme.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0))),
                    ),
                  ],
                ],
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
      activeNav: 'emergency',
      child: Column(
        children: [
          _buildHeader(context),
          if (_emergencyCase.patientId != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: AllergyBanner(patientId: _emergencyCase.patientId!),
            ),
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
                Tab(text: AppStrings.t(ref, 'tabVitals')),
                Tab(text: AppStrings.t(ref, 'tabResuscitation')),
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
                _buildVitalsTab(),
                _buildResuscitationTab(),
                _buildDispositionTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
