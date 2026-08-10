import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/dialysis_model.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/dialysis_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart' show fetchPatients;
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

/// Register-or-edit dialog for a dialysis-program patient. Mirrors
/// AdmissionForm's dialog shell (same shape/constraints/button styling) —
/// used for both "New dialysis patient" (no [existing]) and the row-level
/// Edit action (pass [existing]).
class DialysisPatientForm extends ConsumerStatefulWidget {
  final DialysisPatientModel? existing;
  const DialysisPatientForm({super.key, this.existing});

  @override
  ConsumerState<DialysisPatientForm> createState() => _DialysisPatientFormState();
}

class _DialysisPatientFormState extends ConsumerState<DialysisPatientForm> {
  final _formKey = GlobalKey<FormState>();
  final _accessSiteController = TextEditingController();
  final _frequencyController = TextEditingController();
  final _targetWeightController = TextEditingController();

  String? _selectedPatientId;
  String? _selectedPatientLabel;
  String _ckdStage = '5';
  String? _accessType;
  DateTime? _startDate;
  bool _submitting = false;
  String? _error;

  static const _ckdStages = ['1', '2', '3a', '3b', '4', '5', '5d'];
  static const _accessTypes = [
    'avf',
    'avg',
    'tunnelled_line',
    'temporary_catheter',
    'pd_catheter',
  ];

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _selectedPatientId = existing.patientId;
      _selectedPatientLabel = existing.displayName;
      _ckdStage = existing.ckdStage;
      _accessType = existing.accessType;
      _startDate = existing.dialysisStartDate;
      _accessSiteController.text = existing.accessSite ?? '';
      _frequencyController.text = existing.dialysisFrequency ?? '';
      _targetWeightController.text =
          existing.targetWeightKg != null ? existing.targetWeightKg!.toStringAsFixed(1) : '';
    }
  }

  @override
  void dispose() {
    _accessSiteController.dispose();
    _frequencyController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  String _accessTypeLabel(String value) {
    switch (value) {
      case 'avf':
        return AppStrings.t(ref, 'accessTypeAvf');
      case 'avg':
        return AppStrings.t(ref, 'accessTypeAvg');
      case 'tunnelled_line':
        return AppStrings.t(ref, 'accessTypeTunnelledLine');
      case 'temporary_catheter':
        return AppStrings.t(ref, 'accessTypeTemporaryCatheter');
      case 'pd_catheter':
        return AppStrings.t(ref, 'accessTypePdCatheter');
      default:
        return value;
    }
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: DateTime(now.year - 15),
      lastDate: now,
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _error = null;
      _submitting = true;
    });

    final targetWeight = _targetWeightController.text.trim().isEmpty
        ? null
        : double.tryParse(_targetWeightController.text.trim());
    final startDateIso =
        _startDate != null ? _startDate!.toIso8601String().split('T').first : null;

    try {
      if (_isEdit) {
        final ok = await ref.read(dialysisProvider.notifier).updateDialysisPatient(
              widget.existing!.dialysisPatientId,
              ckdStage: _ckdStage,
              dialysisStartDate: startDateIso,
              accessType: _accessType,
              accessSite: _accessSiteController.text.trim().isEmpty
                  ? null
                  : _accessSiteController.text.trim(),
              targetWeightKg: targetWeight,
              dialysisFrequency: _frequencyController.text.trim().isEmpty
                  ? null
                  : _frequencyController.text.trim(),
            );
        if (!mounted) return;
        if (ok) {
          Navigator.of(context).pop(true);
        } else {
          setState(() => _error = ref.read(dialysisProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'));
        }
      } else {
        final created = await ref.read(dialysisProvider.notifier).registerDialysisPatient(
              patientId: _selectedPatientId!,
              ckdStage: _ckdStage,
              dialysisStartDate: startDateIso,
              accessType: _accessType,
              accessSite: _accessSiteController.text.trim().isEmpty
                  ? null
                  : _accessSiteController.text.trim(),
              targetWeightKg: targetWeight,
              dialysisFrequency: _frequencyController.text.trim().isEmpty
                  ? null
                  : _frequencyController.text.trim(),
            );
        if (!mounted) return;
        if (created != null) {
          Navigator.of(context).pop(true);
        } else {
          setState(() => _error = ref.read(dialysisProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'));
        }
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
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
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isEdit
                        ? AppStrings.t(ref, 'editDialysisPatientTitle')
                        : AppStrings.t(ref, 'newDialysisPatient'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  if (_isEdit)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(color: AppTheme.canvas, border: Border.all(color: AppTheme.border)),
                      child: Text(
                        _selectedPatientLabel ?? AppStrings.t(ref, 'unknown'),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                    )
                  else
                    SearchableSelectField<PatientLookup>(
                      label: AppStrings.t(ref, 'patientColumnHeader'),
                      hint: AppStrings.t(ref, 'searchByNameOrHospitalNo'),
                      prefixIcon: Icons.person_rounded,
                      isRequired: true,
                      requiredMessage: AppStrings.t(ref, 'pleaseSelectPatient'),
                      initialId: _selectedPatientId,
                      initialLabel: _selectedPatientLabel,
                      fetchOptions: (q) => fetchPatients(api, q),
                      onSelected: (opt) => setState(() {
                        _selectedPatientId = opt?.id;
                        _selectedPatientLabel = opt?.label;
                        _error = null;
                      }),
                    ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: InputDecorator(
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: AppStrings.t(ref, 'ckdStageLabel'),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _ckdStage,
                              isDense: true,
                              isExpanded: true,
                              onChanged: (value) {
                                if (value != null) setState(() => _ckdStage = value);
                              },
                              items: _ckdStages
                                  .map((s) => DropdownMenuItem(
                                        value: s,
                                        child: Text('${AppStrings.t(ref, 'ckdStagePrefix')} $s'),
                                      ))
                                  .toList(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: _pickStartDate,
                          child: InputDecorator(
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: AppStrings.t(ref, 'dialysisStartDateLabel'),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            child: Text(
                              _startDate != null
                                  ? _startDate!.toIso8601String().split('T').first
                                  : AppStrings.t(ref, 'notApplicableShort'),
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  InputDecorator(
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: AppStrings.t(ref, 'accessTypeLabel'),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String?>(
                        value: _accessType,
                        isDense: true,
                        isExpanded: true,
                        hint: Text(AppStrings.t(ref, 'allAccessTypes')),
                        onChanged: (value) => setState(() => _accessType = value),
                        items: [null, ..._accessTypes]
                            .map(
                              (t) => DropdownMenuItem(
                                value: t,
                                child: Text(t == null ? AppStrings.t(ref, 'notApplicableShort') : _accessTypeLabel(t)),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _accessSiteController,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: AppStrings.t(ref, 'accessSiteLabel'),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _targetWeightController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: AppStrings.t(ref, 'targetWeightKgLabel'),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return null;
                            return double.tryParse(value.trim()) == null
                                ? AppStrings.t(ref, 'anErrorOccurred')
                                : null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _frequencyController,
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: AppStrings.t(ref, 'dialysisFrequencyLabel'),
                            hintText: AppStrings.t(ref, 'dialysisFrequencyHint'),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: AppTheme.error, fontSize: 12.5)),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                        child: Text(AppStrings.t(ref, 'cancel')),
                      ),
                      const SizedBox(width: 6),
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
                            : Text(_isEdit ? AppStrings.t(ref, 'saveWord') : AppStrings.t(ref, 'registerWord')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
