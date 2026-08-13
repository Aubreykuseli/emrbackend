import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/emergency_model.dart';

/// Colored pill for an emergency case's triage_category (public.triage_category:
/// immediate/urgent/less_urgent/non_urgent/deceased).
class TriageCategoryBadge extends ConsumerWidget {
  final String category;
  const TriageCategoryBadge({super.key, required this.category});

  static Color colorFor(String category) {
    switch (category) {
      case 'immediate':
        return AppTheme.error;
      case 'urgent':
        return AppTheme.warning;
      case 'less_urgent':
        return AppTheme.accent;
      case 'non_urgent':
        return AppTheme.success;
      case 'deceased':
        return AppTheme.inkMuted;
      default:
        return AppTheme.inkMuted;
    }
  }

  static Color bgFor(String category) {
    switch (category) {
      case 'immediate':
        return AppTheme.errorMuted;
      case 'urgent':
        return AppTheme.warningMuted;
      case 'less_urgent':
        return AppTheme.accentMuted;
      case 'non_urgent':
        return AppTheme.successMuted;
      case 'deceased':
        return AppTheme.surface;
      default:
        return AppTheme.surface;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = switch (category) {
      'immediate' => AppStrings.t(ref, 'triageImmediate'),
      'urgent' => AppStrings.t(ref, 'triageUrgent'),
      'less_urgent' => AppStrings.t(ref, 'triageLessUrgent'),
      'non_urgent' => AppStrings.t(ref, 'triageNonUrgent'),
      'deceased' => AppStrings.t(ref, 'triageDeceased'),
      _ => category,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bgFor(category), borderRadius: BorderRadius.circular(0)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colorFor(category)),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Update-triage dialog — vitals + triage category + optional outcome.
/// Returns a field-map via Navigator.pop on save, or null on cancel.
class UpdateTriageDialog extends StatefulWidget {
  final EmergencyCaseModel emergencyCase;
  const UpdateTriageDialog({super.key, required this.emergencyCase});

  @override
  State<UpdateTriageDialog> createState() => _UpdateTriageDialogState();
}

class _UpdateTriageDialogState extends State<UpdateTriageDialog> {
  late String? _triageCategory;
  late final TextEditingController _systolic;
  late final TextEditingController _diastolic;
  late final TextEditingController _heartRate;
  late final TextEditingController _respRate;
  late final TextEditingController _temperature;
  late final TextEditingController _spo2;
  String? _consciousness;
  late final TextEditingController _painScore;
  String? _outcome;

  @override
  void initState() {
    super.initState();
    final c = widget.emergencyCase;
    _triageCategory = c.triageCategory;
    _systolic = TextEditingController(text: c.systolicBP?.toString() ?? '');
    _diastolic = TextEditingController(text: c.diastolicBP?.toString() ?? '');
    _heartRate = TextEditingController(text: c.heartRate?.toString() ?? '');
    _respRate = TextEditingController(text: c.respiratoryRate?.toString() ?? '');
    _temperature = TextEditingController(text: c.temperature?.toString() ?? '');
    _spo2 = TextEditingController(text: c.spO2?.toString() ?? '');
    _consciousness = c.consciousnessLevel;
    _painScore = TextEditingController(text: c.painScore?.toString() ?? '');
  }

  @override
  void dispose() {
    for (final ctrl in [_systolic, _diastolic, _heartRate, _respRate, _temperature, _spo2, _painScore]) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Widget _numberField(WidgetRef ref, TextEditingController controller, String label) {
    return SizedBox(
      width: 150,
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, isDense: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final categories = <String, String>{
          'immediate': AppStrings.t(ref, 'triageImmediate'),
          'urgent': AppStrings.t(ref, 'triageUrgent'),
          'less_urgent': AppStrings.t(ref, 'triageLessUrgent'),
          'non_urgent': AppStrings.t(ref, 'triageNonUrgent'),
          'deceased': AppStrings.t(ref, 'triageDeceased'),
        };
        final consciousnessOptions = <String, String>{
          'alert': AppStrings.t(ref, 'consciousAlert'),
          'confused': AppStrings.t(ref, 'consciousConfused'),
          'unresponsive': AppStrings.t(ref, 'consciousUnresponsive'),
        };
        final outcomeOptions = <String, String>{
          'admitted': AppStrings.t(ref, 'outcomeAdmitted'),
          'discharged': AppStrings.t(ref, 'outcomeDischarged'),
          'referred': AppStrings.t(ref, 'outcomeReferred'),
          'left_without_being_seen': AppStrings.t(ref, 'outcomeLeftWithoutBeingSeen'),
        };

        return AlertDialog(
          title: Text(AppStrings.t(ref, 'updateTriageDialogTitle')),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.emergencyCase.patientName ?? AppStrings.t(ref, 'unknown'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _triageCategory,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'triageCategoryLabel')),
                    items: categories.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                    onChanged: (v) => setState(() => _triageCategory = v),
                  ),
                  const SizedBox(height: 14),
                  Text(AppStrings.t(ref, 'vitalsSectionLabel'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _numberField(ref, _systolic, AppStrings.t(ref, 'systolicBPLabel')),
                      _numberField(ref, _diastolic, AppStrings.t(ref, 'diastolicBPLabel')),
                      _numberField(ref, _heartRate, AppStrings.t(ref, 'heartRateLabel')),
                      _numberField(ref, _respRate, AppStrings.t(ref, 'respiratoryRateLabel')),
                      _numberField(ref, _temperature, AppStrings.t(ref, 'temperatureLabel')),
                      _numberField(ref, _spo2, AppStrings.t(ref, 'spo2Label')),
                      _numberField(ref, _painScore, AppStrings.t(ref, 'painScoreLabel')),
                      SizedBox(
                        width: 200,
                        child: DropdownButtonFormField<String>(
                          value: _consciousness,
                          decoration: InputDecoration(labelText: AppStrings.t(ref, 'consciousnessLevelLabel'), isDense: true),
                          items: consciousnessOptions.entries
                              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                              .toList(),
                          onChanged: (v) => setState(() => _consciousness = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _outcome,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'setOutcomeOptional')),
                    items: outcomeOptions.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                    onChanged: (v) => setState(() => _outcome = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(AppStrings.t(ref, 'cancel'))),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop({
                'triageCategory': _triageCategory,
                'systolicBP': _systolic.text.trim(),
                'diastolicBP': _diastolic.text.trim(),
                'heartRate': _heartRate.text.trim(),
                'respiratoryRate': _respRate.text.trim(),
                'temperature': _temperature.text.trim(),
                'spO2': _spo2.text.trim(),
                'consciousnessLevel': _consciousness,
                'painScore': _painScore.text.trim(),
                'outcome': _outcome,
              }),
              child: Text(AppStrings.t(ref, 'saveChangesAction')),
            ),
          ],
        );
      },
    );
  }
}

/// Starts a resuscitation record for the patient behind this ED case.
/// Returns a field-map via Navigator.pop, or null on cancel.
class StartResuscitationDialog extends StatefulWidget {
  final EmergencyCaseModel emergencyCase;
  const StartResuscitationDialog({super.key, required this.emergencyCase});

  @override
  State<StartResuscitationDialog> createState() => _StartResuscitationDialogState();
}

class _StartResuscitationDialogState extends State<StartResuscitationDialog> {
  final _rhythmController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _rhythmController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'startResuscitationDialogTitle')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.emergencyCase.patientName ?? AppStrings.t(ref, 'unknown'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _rhythmController,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'rhythmAtArrestLabel')),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'clinicalNotesOptional'), alignLabelWithHint: true),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(AppStrings.t(ref, 'cancel'))),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop({
                'rhythmAtArrest': _rhythmController.text.trim(),
                'notes': _notesController.text.trim(),
              }),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: AppTheme.white),
              child: Text(AppStrings.t(ref, 'startResuscitationAction')),
            ),
          ],
        );
      },
    );
  }
}

/// Records the outcome (ROSC/deceased/etc.) of an in-progress resuscitation.
/// Returns a field-map via Navigator.pop, or null on cancel.
class RecordResuscitationOutcomeDialog extends StatefulWidget {
  final ResuscitationModel resuscitation;
  const RecordResuscitationOutcomeDialog({super.key, required this.resuscitation});

  @override
  State<RecordResuscitationOutcomeDialog> createState() => _RecordResuscitationOutcomeDialogState();
}

class _RecordResuscitationOutcomeDialogState extends State<RecordResuscitationOutcomeDialog> {
  String? _outcome;
  late final TextEditingController _medications;
  late final TextEditingController _defibCount;
  late final TextEditingController _duration;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final r = widget.resuscitation;
    _outcome = r.outcome;
    _medications = TextEditingController(text: r.medicationsGiven ?? '');
    _defibCount = TextEditingController(text: r.defibrillationCount?.toString() ?? '');
    _duration = TextEditingController(text: r.totalCprDurationMins?.toString() ?? '');
    _notes = TextEditingController(text: r.notes ?? '');
  }

  @override
  void dispose() {
    for (final ctrl in [_medications, _defibCount, _duration, _notes]) {
      ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final outcomeOptions = <String, String>{
          'rosc_achieved': AppStrings.t(ref, 'resusOutcomeRosc'),
          'deceased': AppStrings.t(ref, 'resusOutcomeDeceased'),
          'transferred_to_icu': AppStrings.t(ref, 'resusOutcomeTransferredIcu'),
          'ongoing': AppStrings.t(ref, 'resusOutcomeOngoing'),
        };
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'recordResuscitationOutcomeTitle')),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: _outcome,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'outcomeLabel')),
                    items: outcomeOptions.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                    onChanged: (v) => setState(() => _outcome = v),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: 190,
                        child: TextField(
                          controller: _defibCount,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: AppStrings.t(ref, 'defibrillationCountLabel'), isDense: true),
                        ),
                      ),
                      SizedBox(
                        width: 190,
                        child: TextField(
                          controller: _duration,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: AppStrings.t(ref, 'totalCprDurationLabel'), isDense: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _medications,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'medicationsGivenLabel'), alignLabelWithHint: true),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notes,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'clinicalNotesOptional'), alignLabelWithHint: true),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(AppStrings.t(ref, 'cancel'))),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop({
                'outcome': _outcome,
                'medicationsGiven': _medications.text.trim(),
                'defibrillationCount': _defibCount.text.trim(),
                'totalCprDurationMins': _duration.text.trim(),
                'notes': _notes.text.trim(),
                // ROSC time is stamped as "now" by the caller when the
                // outcome is rosc_achieved — see EmergencyDetailScreen.
              }),
              child: Text(AppStrings.t(ref, 'saveChangesAction')),
            ),
          ],
        );
      },
    );
  }
}

/// Escalates an ED case to ICU/HDU/theatre/specialist referral. Returns a
/// field-map via Navigator.pop, or null on cancel.
class EscalateEmergencyDialog extends StatefulWidget {
  final EmergencyCaseModel emergencyCase;
  const EscalateEmergencyDialog({super.key, required this.emergencyCase});

  @override
  State<EscalateEmergencyDialog> createState() => _EscalateEmergencyDialogState();
}

class _EscalateEmergencyDialogState extends State<EscalateEmergencyDialog> {
  String _escalationType = 'icu';
  final _reasonController = TextEditingController();
  bool _touched = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final options = <String, String>{
          'icu': AppStrings.t(ref, 'escalationIcu'),
          'hdu': AppStrings.t(ref, 'escalationHdu'),
          'theatre': AppStrings.t(ref, 'escalationTheatre'),
          'specialist_referral': AppStrings.t(ref, 'escalationSpecialistReferral'),
        };
        final reasonEmpty = _reasonController.text.trim().isEmpty;
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'escalateDialogTitle')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.emergencyCase.patientName ?? AppStrings.t(ref, 'unknown'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _escalationType,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'escalationTypeLabel')),
                    items: options.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                    onChanged: (v) => setState(() => _escalationType = v ?? 'icu'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _reasonController,
                    maxLines: 2,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'escalationReasonLabel'),
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (_touched && reasonEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        AppStrings.t(ref, 'escalationReasonRequired'),
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(AppStrings.t(ref, 'cancel'))),
            ElevatedButton(
              onPressed: () {
                setState(() => _touched = true);
                if (_reasonController.text.trim().isEmpty) return;
                Navigator.of(context).pop({
                  'escalationType': _escalationType,
                  'reason': _reasonController.text.trim(),
                });
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accent, foregroundColor: AppTheme.white),
              child: Text(AppStrings.t(ref, 'escalateAction')),
            ),
          ],
        );
      },
    );
  }
}
