import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/admission_model.dart';
import 'package:mustteach_emr/presentation/widgets/ward_bed_picker.dart';

/// Shared status pill for an admission's `status` field. Was previously a
/// private `_StatusBadge` living inside admissions_screen.dart — promoted
/// to a public widget so the new [AdmissionDetailScreen] header can show the
/// exact same badge as the admissions list/table.
class AdmissionStatusBadge extends ConsumerWidget {
  final String status;
  const AdmissionStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalized = status.toLowerCase();
    final color = normalized == 'admitted'
        ? AppTheme.success
        : normalized == 'discharged'
            ? AppTheme.secondary
            : normalized == 'transferred'
                ? AppTheme.warning
                : AppTheme.inkMuted;
    final bg = normalized == 'admitted'
        ? AppTheme.successMuted
        : normalized == 'discharged'
            ? AppTheme.primaryMuted
            : normalized == 'transferred'
                ? AppTheme.warningMuted
                : AppTheme.surface;
    final label = switch (normalized) {
      'admitted' => AppStrings.t(ref, 'statusAdmitted'),
      'discharged' => AppStrings.t(ref, 'statusDischarged'),
      'transferred' => AppStrings.t(ref, 'statusTransferred'),
      'pending' => AppStrings.t(ref, 'statusPending'),
      _ => status.isNotEmpty
          ? '${status[0].toUpperCase()}${status.substring(1)}'
          : AppStrings.t(ref, 'unknownStatus'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(0)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Ward/bed transfer dialog. Was previously a private `_TransferDialog`
/// inside admissions_screen.dart — promoted to public so both the
/// admissions list row action and the admission detail screen's "Transfer"
/// button can show the exact same dialog.
///
/// Returns `{'wardId': ..., 'bedId': ..., 'reason': ...}` via
/// `Navigator.pop` on confirm, or `null` on cancel. The caller is
/// responsible for actually invoking `admissionProvider.transferPatient`.
class AdmissionTransferDialog extends StatefulWidget {
  final AdmissionModel admission;
  const AdmissionTransferDialog({super.key, required this.admission});

  @override
  State<AdmissionTransferDialog> createState() => _AdmissionTransferDialogState();
}

class _AdmissionTransferDialogState extends State<AdmissionTransferDialog> {
  String? _wardId;
  String? _bedId;
  final _reasonController = TextEditingController();
  bool _touched = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admission = widget.admission;

    return Consumer(
      builder: (context, ref, _) {
        final currentLocation = [
          admission.wardName,
          if (admission.bedNumber != null) '${AppStrings.t(ref, 'bedWord')} ${admission.bedNumber}',
        ].where((s) => s != null && s.isNotEmpty).join(', ');
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'transferPatientDialogTitle')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    admission.patientName ?? AppStrings.t(ref, 'unknown'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  if (currentLocation.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 14),
                      child: Text(
                        '${AppStrings.t(ref, 'currentlyInLabel')} $currentLocation',
                        style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                      ),
                    )
                  else
                    const SizedBox(height: 14),
                  // Same searchable ward + available-beds-only picker used on
                  // the admission form — the admin picks a ward/bed by name,
                  // never by typing an ID.
                  WardBedPicker(
                    onChanged: (wardId, bedId, wardName, bedNumber) {
                      setState(() {
                        _wardId = wardId;
                        _bedId = bedId;
                        _touched = true;
                      });
                    },
                  ),
                  if (_touched && (_wardId == null || _wardId!.isEmpty))
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        AppStrings.t(ref, 'pleaseSelectDestinationWard'),
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _reasonController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'reasonForTransferOptional'),
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.t(ref, 'cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() => _touched = true);
                if (_wardId == null || _wardId!.isEmpty) return;
                Navigator.of(context).pop({
                  'wardId': _wardId,
                  'bedId': _bedId,
                  'reason': _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
                });
              },
              child: Text(AppStrings.t(ref, 'transferAction')),
            ),
          ],
        );
      },
    );
  }
}

/// Discharge dialog capturing destination + condition (both stored on the
/// `admissions` row as free text — see `discharge_destination` /
/// `discharge_condition` columns) instead of the previous plain yes/no
/// confirm that always hardcoded destination to `'home'`.
///
/// Returns `{'destination': ..., 'condition': ...}` via `Navigator.pop` on
/// confirm, or `null` on cancel.
class AdmissionDischargeDialog extends StatefulWidget {
  final AdmissionModel admission;
  const AdmissionDischargeDialog({super.key, required this.admission});

  @override
  State<AdmissionDischargeDialog> createState() => _AdmissionDischargeDialogState();
}

class _AdmissionDischargeDialogState extends State<AdmissionDischargeDialog> {
  String _destination = 'home';
  String? _condition;

  @override
  Widget build(BuildContext context) {
    final admission = widget.admission;
    return Consumer(
      builder: (context, ref, _) {
        final destinationOptions = <String, String>{
          'home': AppStrings.t(ref, 'destinationHome'),
          'referred': AppStrings.t(ref, 'destinationReferred'),
          'transferred_facility': AppStrings.t(ref, 'destinationTransferredFacility'),
          'against_medical_advice': AppStrings.t(ref, 'destinationAgainstMedicalAdvice'),
          'deceased': AppStrings.t(ref, 'destinationDeceased'),
        };
        final conditionOptions = <String, String>{
          'stable': AppStrings.t(ref, 'conditionStable'),
          'improved': AppStrings.t(ref, 'conditionImproved'),
          'unchanged': AppStrings.t(ref, 'conditionUnchanged'),
          'deteriorated': AppStrings.t(ref, 'conditionDeteriorated'),
          'deceased': AppStrings.t(ref, 'conditionDeceased'),
        };

        return AlertDialog(
          title: Text(AppStrings.t(ref, 'dischargePatientDialogTitle')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    admission.patientName ?? AppStrings.t(ref, 'unknown'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.t(ref, 'confirmDischargeQuestion'),
                    style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _destination,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'dischargeDestinationLabel'),
                    ),
                    items: destinationOptions.entries
                        .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                        .toList(),
                    onChanged: (v) => setState(() => _destination = v ?? 'home'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _condition,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'dischargeConditionLabel'),
                      hintText: AppStrings.t(ref, 'selectDischargeCondition'),
                    ),
                    items: conditionOptions.entries
                        .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                        .toList(),
                    onChanged: (v) => setState(() => _condition = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.t(ref, 'cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop({
                'destination': _destination,
                'condition': _condition,
              }),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
                foregroundColor: AppTheme.white,
              ),
              child: Text(AppStrings.t(ref, 'dischargeAction')),
            ),
          ],
        );
      },
    );
  }
}

/// Lightweight in-place edit dialog for the two fields the backend actually
/// supports updating outside of transfer/discharge — admission diagnosis and
/// expected discharge date (see `admissionUpdateSchema` /
/// `admissionProvider.updateAdmission`). Kept as a small dialog rather than a
/// full separate screen so editing an admission stays a quick, on-page
/// action, matching how transfer/discharge already work.
///
/// Returns `{'admissionDiagnosis': ..., 'expectedDischargeDate': ...}` via
/// `Navigator.pop` on save, or `null` on cancel.
class AdmissionEditDialog extends StatefulWidget {
  final AdmissionModel admission;
  const AdmissionEditDialog({super.key, required this.admission});

  @override
  State<AdmissionEditDialog> createState() => _AdmissionEditDialogState();
}

class _AdmissionEditDialogState extends State<AdmissionEditDialog> {
  late final TextEditingController _diagnosisController;
  DateTime? _expectedDischargeDate;

  @override
  void initState() {
    super.initState();
    _diagnosisController = TextEditingController(text: widget.admission.admissionDiagnosis ?? '');
    _expectedDischargeDate = widget.admission.expectedDischargeDate;
  }

  @override
  void dispose() {
    _diagnosisController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'editAdmissionDialogTitle')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _diagnosisController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'admissionDiagnosisOptional'),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _expectedDischargeDate == null
                              ? AppStrings.t(ref, 'expectedDischargeNotSet')
                              : '${AppStrings.t(ref, 'expectedDischargeShort')}: '
                                  '${_expectedDischargeDate!.toLocal().toString().split(' ').first}',
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: _expectedDischargeDate ?? DateTime.now(),
                            firstDate: DateTime.now().subtract(const Duration(days: 365)),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (d != null) setState(() => _expectedDischargeDate = d);
                        },
                        child: Text(AppStrings.t(ref, 'pickDate')),
                      ),
                      if (_expectedDischargeDate != null)
                        IconButton(
                          tooltip: AppStrings.t(ref, 'cancel'),
                          icon: const Icon(Icons.close_rounded, size: 16),
                          onPressed: () => setState(() => _expectedDischargeDate = null),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.t(ref, 'cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop({
                'admissionDiagnosis': _diagnosisController.text.trim(),
                'expectedDischargeDate': _expectedDischargeDate?.toIso8601String(),
              }),
              child: Text(AppStrings.t(ref, 'saveChangesAction')),
            ),
          ],
        );
      },
    );
  }
}
