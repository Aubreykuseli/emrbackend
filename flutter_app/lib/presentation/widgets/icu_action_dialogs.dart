import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/icu_model.dart';

/// Colored pill for a computed early-warning level ('critical' / 'escalate'
/// / 'stable') — this is never persisted server-side (icu_observations has
/// no score column, see icu.controller.js), so it's only ever shown right
/// after recordObservation returns one in its response.
class EarlyWarningBadge extends ConsumerWidget {
  final String level;
  const EarlyWarningBadge({super.key, required this.level});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = switch (level) {
      'critical' => AppTheme.error,
      'escalate' => AppTheme.warning,
      _ => AppTheme.success,
    };
    final bg = switch (level) {
      'critical' => AppTheme.errorMuted,
      'escalate' => AppTheme.warningMuted,
      _ => AppTheme.successMuted,
    };
    final label = switch (level) {
      'critical' => AppStrings.t(ref, 'earlyWarningCritical'),
      'escalate' => AppStrings.t(ref, 'earlyWarningEscalate'),
      _ => AppStrings.t(ref, 'earlyWarningStable'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(0)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

/// Records a critical-care flowsheet entry. Returns a field-map via
/// Navigator.pop on save, or null on cancel.
class RecordIcuObservationDialog extends StatefulWidget {
  const RecordIcuObservationDialog({super.key});

  @override
  State<RecordIcuObservationDialog> createState() => _RecordIcuObservationDialogState();
}

class _RecordIcuObservationDialogState extends State<RecordIcuObservationDialog> {
  final _temperature = TextEditingController();
  final _bpSystolic = TextEditingController();
  final _bpDiastolic = TextEditingController();
  final _map = TextEditingController();
  final _heartRate = TextEditingController();
  final _respiratoryRate = TextEditingController();
  final _spo2 = TextEditingController();
  final _etco2 = TextEditingController();
  final _gcsTotal = TextEditingController();
  final _rassScore = TextEditingController();
  final _pupilLeft = TextEditingController();
  final _pupilRight = TextEditingController();
  final _urineOutput = TextEditingController();
  final _cvp = TextEditingController();
  final _icp = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _temperature, _bpSystolic, _bpDiastolic, _map, _heartRate, _respiratoryRate,
      _spo2, _etco2, _gcsTotal, _rassScore, _pupilLeft, _pupilRight, _urineOutput, _cvp, _icp, _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(WidgetRef ref, TextEditingController controller, String label, {bool decimal = false, double width = 150}) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal, signed: true),
        decoration: InputDecoration(labelText: label, isDense: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'recordObservationDialogTitle')),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _field(ref, _temperature, AppStrings.t(ref, 'temperatureLabel'), decimal: true),
                  _field(ref, _bpSystolic, AppStrings.t(ref, 'bpSystolicLabel')),
                  _field(ref, _bpDiastolic, AppStrings.t(ref, 'bpDiastolicLabel')),
                  _field(ref, _map, AppStrings.t(ref, 'meanArterialPressureLabel')),
                  _field(ref, _heartRate, AppStrings.t(ref, 'heartRateLabel')),
                  _field(ref, _respiratoryRate, AppStrings.t(ref, 'respiratoryRateLabel')),
                  _field(ref, _spo2, AppStrings.t(ref, 'spo2Label'), decimal: true),
                  _field(ref, _etco2, AppStrings.t(ref, 'etco2Label'), decimal: true),
                  _field(ref, _gcsTotal, AppStrings.t(ref, 'gcsTotalLabel')),
                  _field(ref, _rassScore, AppStrings.t(ref, 'rassScoreLabel')),
                  _field(ref, _pupilLeft, AppStrings.t(ref, 'pupilLeftLabel'), width: 130),
                  _field(ref, _pupilRight, AppStrings.t(ref, 'pupilRightLabel'), width: 130),
                  _field(ref, _urineOutput, AppStrings.t(ref, 'urineOutputLabel'), decimal: true, width: 190),
                  _field(ref, _cvp, AppStrings.t(ref, 'cvpLabel')),
                  _field(ref, _icp, AppStrings.t(ref, 'icpLabel')),
                  SizedBox(
                    width: 480,
                    child: TextField(
                      controller: _notes,
                      maxLines: 2,
                      decoration: InputDecoration(labelText: AppStrings.t(ref, 'clinicalNotesOptional'), alignLabelWithHint: true),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(AppStrings.t(ref, 'cancel'))),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop({
                'temperature': _temperature.text.trim(),
                'bpSystolic': _bpSystolic.text.trim(),
                'bpDiastolic': _bpDiastolic.text.trim(),
                'meanArterialPressure': _map.text.trim(),
                'heartRate': _heartRate.text.trim(),
                'respiratoryRate': _respiratoryRate.text.trim(),
                'spo2': _spo2.text.trim(),
                'etco2': _etco2.text.trim(),
                'gcsTotal': _gcsTotal.text.trim(),
                'rassScore': _rassScore.text.trim(),
                'pupilLeft': _pupilLeft.text.trim(),
                'pupilRight': _pupilRight.text.trim(),
                'urineOutputMlHr': _urineOutput.text.trim(),
                'cvp': _cvp.text.trim(),
                'icp': _icp.text.trim(),
                'notes': _notes.text.trim(),
              }),
              child: Text(AppStrings.t(ref, 'recordObservationAction')),
            ),
          ],
        );
      },
    );
  }
}

/// Starts an infusion. Returns a field-map via Navigator.pop, or null on
/// cancel.
class StartInfusionDialog extends StatefulWidget {
  const StartInfusionDialog({super.key});

  @override
  State<StartInfusionDialog> createState() => _StartInfusionDialogState();
}

class _StartInfusionDialogState extends State<StartInfusionDialog> {
  final _drugName = TextEditingController();
  final _concentration = TextEditingController();
  final _rate = TextEditingController();
  final _totalVolume = TextEditingController();
  final _route = TextEditingController(text: 'IV');
  final _reason = TextEditingController();

  @override
  void dispose() {
    for (final c in [_drugName, _concentration, _rate, _totalVolume, _route, _reason]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'startInfusionDialogTitle')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _drugName,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'drugNameLabel')),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _concentration,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'concentrationLabel')),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _rate,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(labelText: AppStrings.t(ref, 'rateMlHrLabel')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _totalVolume,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(labelText: AppStrings.t(ref, 'totalVolumeLabel')),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _route,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'routeLabel')),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _reason,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'reasonLabel')),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(AppStrings.t(ref, 'cancel'))),
            ElevatedButton(
              onPressed: _drugName.text.trim().isEmpty
                  ? null
                  : () => Navigator.of(context).pop({
                        'drugName': _drugName.text.trim(),
                        'concentration': _concentration.text.trim(),
                        'rateMlHr': _rate.text.trim(),
                        'totalVolumeMl': _totalVolume.text.trim(),
                        'route': _route.text.trim().isEmpty ? 'IV' : _route.text.trim(),
                        'reason': _reason.text.trim(),
                      }),
              child: Text(AppStrings.t(ref, 'startInfusionAction')),
            ),
          ],
        );
      },
    );
  }
}

/// Discharges an ICU episode (closes out critical-care documentation).
/// Returns the destination string via Navigator.pop, or null on cancel.
class DischargeFromIcuDialog extends StatefulWidget {
  const DischargeFromIcuDialog({super.key});

  @override
  State<DischargeFromIcuDialog> createState() => _DischargeFromIcuDialogState();
}

class _DischargeFromIcuDialogState extends State<DischargeFromIcuDialog> {
  final _destination = TextEditingController(text: 'ward');

  @override
  void dispose() {
    _destination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'dischargeFromIcuDialogTitle')),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _destination,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'dischargeDestinationLabel')),
                ),
                const SizedBox(height: 10),
                Text(
                  AppStrings.t(ref, 'stepDownNoteMessage'),
                  style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(AppStrings.t(ref, 'cancel'))),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_destination.text.trim()),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: AppTheme.white),
              child: Text(AppStrings.t(ref, 'dischargeFromIcuAction')),
            ),
          ],
        );
      },
    );
  }
}
