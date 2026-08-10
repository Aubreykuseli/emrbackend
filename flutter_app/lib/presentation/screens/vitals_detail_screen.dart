import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/vitals_model.dart';
import 'package:mustteach_emr/presentation/providers/vitals_provider.dart';
import 'package:mustteach_emr/presentation/screens/vitals_screen.dart' show ewsColor, ewsBg;
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

/// Full-screen vitals record view — same shell/header/card conventions as
/// [EncounterDetailScreen]. Pops with `true` if the record was edited, so
/// the list screen knows to refresh.
class VitalsDetailScreen extends ConsumerStatefulWidget {
  final VitalsModel vital;
  const VitalsDetailScreen({super.key, required this.vital});

  @override
  ConsumerState<VitalsDetailScreen> createState() => _VitalsDetailScreenState();
}

class _VitalsDetailScreenState extends ConsumerState<VitalsDetailScreen> {
  late VitalsModel _vital;
  bool _wasChanged = false;
  bool _editing = false;
  bool _isBusy = false;

  final _notesController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _bpSystolicController = TextEditingController();
  final _bpDiastolicController = TextEditingController();
  final _pulseController = TextEditingController();
  final _respiratoryController = TextEditingController();
  final _spo2Controller = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _painScoreController = TextEditingController();
  final _bloodGlucoseController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vital = widget.vital;
    _resetControllers();
  }

  void _resetControllers() {
    _notesController.text = _vital.notes ?? '';
    _temperatureController.text = _vital.temperature?.toString() ?? '';
    _bpSystolicController.text = _vital.bpSystolic?.toString() ?? '';
    _bpDiastolicController.text = _vital.bpDiastolic?.toString() ?? '';
    _pulseController.text = _vital.pulseRate?.toString() ?? '';
    _respiratoryController.text = _vital.respiratoryRate?.toString() ?? '';
    _spo2Controller.text = _vital.oxygenSaturation?.toString() ?? '';
    _weightController.text = _vital.weight?.toString() ?? '';
    _heightController.text = _vital.height?.toString() ?? '';
    _painScoreController.text = _vital.painScore?.toString() ?? '';
    _bloodGlucoseController.text = _vital.bloodGlucose?.toString() ?? '';
  }

  @override
  void dispose() {
    _notesController.dispose();
    _temperatureController.dispose();
    _bpSystolicController.dispose();
    _bpDiastolicController.dispose();
    _pulseController.dispose();
    _respiratoryController.dispose();
    _spo2Controller.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _painScoreController.dispose();
    _bloodGlucoseController.dispose();
    super.dispose();
  }

  double? _d(TextEditingController c) => c.text.trim().isEmpty ? null : double.tryParse(c.text.trim());
  int? _i(TextEditingController c) => c.text.trim().isEmpty ? null : int.tryParse(c.text.trim());

  Future<void> _reload() async {
    try {
      final fresh = await ref.read(vitalsProvider.notifier).getVitalById(_vital.vitalId);
      if (mounted) {
        setState(() {
          _vital = fresh;
          _resetControllers();
        });
      }
    } catch (_) {
      // Keep showing the last-known copy — see EncounterDetailScreen._reload.
    }
  }

  Future<void> _saveChanges() async {
    setState(() => _isBusy = true);
    final success = await ref.read(vitalsProvider.notifier).updateVitals(
          _vital.vitalId,
          temperature: _d(_temperatureController),
          bpSystolic: _i(_bpSystolicController),
          bpDiastolic: _i(_bpDiastolicController),
          pulseRate: _i(_pulseController),
          respiratoryRate: _i(_respiratoryController),
          oxygenSaturation: _d(_spo2Controller),
          weight: _d(_weightController),
          height: _d(_heightController),
          painScore: _i(_painScoreController),
          bloodGlucose: _d(_bloodGlucoseController),
          notes: _notesController.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _editing = false;
    });
    if (success) {
      _wasChanged = true;
      AppAlert.success(context, AppStrings.t(ref, 'vitalsUpdatedSuccess'));
      await _reload();
    } else {
      AppAlert.error(
        context,
        ref.read(vitalsProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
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
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppTheme.inkFaint,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.inkMuted,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.trim().isNotEmpty ? value : AppStrings.t(ref, 'unknown'),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.ink),
        ),
      ],
    );
  }

  Widget _numberField(TextEditingController controller, String label, {String? suffixText, bool decimal = true}) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffixText,
        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
        isDense: true,
      ),
    );
  }

  Widget _grid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final child in children) ...[child, const SizedBox(height: 16)],
            ],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += 3) {
          final rowChildren = <Widget>[];
          for (var j = i; j < i + 3; j++) {
            if (j > i) rowChildren.add(const SizedBox(width: 24));
            rowChildren.add(Expanded(child: j < children.length ? children[j] : const SizedBox.shrink()));
          }
          rows.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: rowChildren));
          rows.add(const SizedBox(height: 16));
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 760;
    final score = _vital.earlyWarningScore;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 20, 14),
      decoration: const BoxDecoration(
        color: AppTheme.white,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            tooltip: AppStrings.t(ref, 'backToVitals'),
            onPressed: () => Navigator.of(context).pop(_wasChanged),
          ),
          const SizedBox(width: 4),
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(color: AppTheme.primaryMuted, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.monitor_heart_rounded, color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${AppStrings.t(ref, 'vitalsBreadcrumb')} / ${_vital.patientName ?? AppStrings.t(ref, 'unknown')}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.inkMuted,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _vital.patientName ?? AppStrings.t(ref, 'unknown'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.ink),
                      ),
                    ),
                    if (score != null) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: ewsBg(score), borderRadius: BorderRadius.circular(0)),
                        child: Text(
                          '${AppStrings.t(ref, 'ewsHeader')} $score',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ewsColor(score)),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: _isBusy
                ? null
                : () => setState(() {
                      if (_editing) _resetControllers(); // discard unsaved edits
                      _editing = !_editing;
                    }),
            icon: Icon(_editing ? Icons.close_rounded : Icons.edit_outlined, size: 16),
            label: Text(isMobile ? '' : AppStrings.t(ref, _editing ? 'cancelAction' : 'editVitalTooltip')),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: const BorderSide(color: AppTheme.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(_wasChanged),
            icon: const Icon(Icons.close_rounded, size: 16),
            label: Text(AppStrings.t(ref, 'backToVitals')),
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

  @override
  Widget build(BuildContext context) {
    final v = _vital;
    final bp = (v.bpSystolic != null && v.bpDiastolic != null) ? '${v.bpSystolic}/${v.bpDiastolic} mmHg' : '—';

    return AuthenticatedShell(
      activeNav: 'vitals',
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
                            _sectionTitle(AppStrings.t(ref, 'vitalsSectionLabel').toUpperCase()),
                            const SizedBox(height: 14),
                            if (_editing)
                              _grid([
                                _numberField(_bpSystolicController, AppStrings.t(ref, 'systolicBPLabel'), decimal: false),
                                _numberField(_bpDiastolicController, AppStrings.t(ref, 'diastolicBPLabel'), decimal: false),
                                _numberField(_pulseController, AppStrings.t(ref, 'heartRateLabel'), decimal: false),
                                _numberField(_respiratoryController, AppStrings.t(ref, 'respiratoryRateLabel'), decimal: false),
                                _numberField(_temperatureController, AppStrings.t(ref, 'temperatureLabel'), suffixText: '°C'),
                                _numberField(_spo2Controller, AppStrings.t(ref, 'spo2Label'), suffixText: '%'),
                                _numberField(_painScoreController, AppStrings.t(ref, 'painScoreLabel'), decimal: false),
                                _numberField(_weightController, AppStrings.t(ref, 'weightLabel'), suffixText: 'kg'),
                                _numberField(_heightController, AppStrings.t(ref, 'heightLabel'), suffixText: 'cm'),
                                _numberField(_bloodGlucoseController, AppStrings.t(ref, 'bloodGlucoseLabel')),
                              ])
                            else
                              _grid([
                                _infoTile(AppStrings.t(ref, 'bloodPressureHeader'), bp),
                                _infoTile(AppStrings.t(ref, 'heartRateLabel'), v.pulseRate != null ? '${v.pulseRate} bpm' : '—'),
                                _infoTile(AppStrings.t(ref, 'respiratoryRateLabel'), v.respiratoryRate != null ? '${v.respiratoryRate}' : '—'),
                                _infoTile(AppStrings.t(ref, 'temperatureLabel'), v.temperature != null ? '${v.temperature}°C' : '—'),
                                _infoTile(AppStrings.t(ref, 'spo2Label'), v.oxygenSaturation != null ? '${v.oxygenSaturation}%' : '—'),
                                _infoTile(AppStrings.t(ref, 'painScoreLabel'), v.painScore != null ? '${v.painScore}' : '—'),
                                _infoTile(AppStrings.t(ref, 'weightLabel'), v.weight != null ? '${v.weight} kg' : '—'),
                                _infoTile(AppStrings.t(ref, 'heightLabel'), v.height != null ? '${v.height} cm' : '—'),
                                _infoTile(AppStrings.t(ref, 'bmiLabel'), v.bmi != null ? '${v.bmi}' : '—'),
                                _infoTile(AppStrings.t(ref, 'bloodGlucoseLabel'), v.bloodGlucose != null ? '${v.bloodGlucose}' : '—'),
                                _infoTile(AppStrings.t(ref, 'earlyWarningScoreLabel'), v.earlyWarningScore != null ? '${v.earlyWarningScore}' : '—'),
                                _infoTile(AppStrings.t(ref, 'positionOptionalLabel').replaceAll(' (optional)', ''), v.position ?? '—'),
                              ]),
                            if (_editing) ...[
                              const SizedBox(height: 8),
                              Text(
                                AppStrings.t(ref, 'ewsPositionNotEditableNote'),
                                style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted, fontStyle: FontStyle.italic),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionTitle(AppStrings.t(ref, 'patientHeader').toUpperCase()),
                            const SizedBox(height: 14),
                            _grid([
                              _infoTile(AppStrings.t(ref, 'patientHeader'), v.patientName ?? AppStrings.t(ref, 'unknown')),
                              _infoTile('${AppStrings.t(ref, 'patientHeader')} No', v.hospitalNo ?? '—'),
                              _infoTile(AppStrings.t(ref, 'recordedByHeader'), v.recordedByName ?? '—'),
                              _infoTile(AppStrings.t(ref, 'recordedAtHeader'), '${v.recordedAt.toLocal()}'.split('.').first),
                            ]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionTitle(AppStrings.t(ref, 'notesOptionalLabel').replaceAll(' (optional)', '').toUpperCase()),
                            const SizedBox(height: 14),
                            if (_editing)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextField(
                                    controller: _notesController,
                                    maxLines: 3,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ElevatedButton(
                                      onPressed: _isBusy ? null : _saveChanges,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primary,
                                        foregroundColor: AppTheme.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                                      ),
                                      child: Text(AppStrings.t(ref, 'saveAction')),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Text(
                                v.notes?.isNotEmpty == true ? v.notes! : '—',
                                style: const TextStyle(fontSize: 14, color: AppTheme.ink),
                              ),
                          ],
                        ),
                      ),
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
