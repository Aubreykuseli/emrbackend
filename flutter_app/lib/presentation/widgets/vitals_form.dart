import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/vitals_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

class VitalsForm extends ConsumerStatefulWidget {
  /// When set (e.g. opened as a quick-action from [PatientDetailScreen] or
  /// [EncounterDetailScreen]), the patient picker is replaced with a
  /// read-only chip showing this patient and [initialEncounterId] is sent
  /// along so the recorded vitals link back to that visit. Leave both null
  /// for the standalone "New vitals" flow from the top-level Vitals screen,
  /// where the user searches for a patient from scratch.
  final String? initialPatientId;
  final String? initialPatientLabel;
  final String? initialPatientHospitalNo;
  final String? initialEncounterId;

  const VitalsForm({
    Key? key,
    this.initialPatientId,
    this.initialPatientLabel,
    this.initialPatientHospitalNo,
    this.initialEncounterId,
  }) : super(key: key);

  @override
  ConsumerState<VitalsForm> createState() => _VitalsFormState();
}

class _VitalsFormState extends ConsumerState<VitalsForm> {
  final _formKey = GlobalKey<FormState>();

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
  final _earlyWarningScoreController = TextEditingController();
  final _positionController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedPatientId;
  String? _selectedPatientLabel;
  String? _selectedPatientHospitalNo;
  bool _submitting = false;
  Map<String, String?> _fieldErrors = {};

  bool get _patientLocked => widget.initialPatientId != null && widget.initialPatientId!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _selectedPatientId = widget.initialPatientId;
    _selectedPatientLabel = widget.initialPatientLabel;
    _selectedPatientHospitalNo = widget.initialPatientHospitalNo;
  }

  @override
  void dispose() {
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
    _earlyWarningScoreController.dispose();
    _positionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double? _d(TextEditingController c) => c.text.trim().isEmpty ? null : double.tryParse(c.text.trim());
  int? _i(TextEditingController c) => c.text.trim().isEmpty ? null : int.tryParse(c.text.trim());

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPatientId == null || _selectedPatientId!.isEmpty) {
      setState(() => _fieldErrors['patient'] = AppStrings.t(ref, 'pleaseSelectPatient'));
      return;
    }

    setState(() => _fieldErrors = {});
    setState(() => _submitting = true);

    try {
      final success = await AppAlert.runWithLoading<bool>(
        context,
        () async {
          final recorded = await ref.read(vitalsProvider.notifier).recordVitals(
                patientId: _selectedPatientId!,
                encounterId: widget.initialEncounterId,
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
                earlyWarningScore: _i(_earlyWarningScoreController),
                position: _positionController.text.trim().isEmpty ? null : _positionController.text.trim(),
                notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
                patientDisplayName: _selectedPatientLabel,
                patientHospitalNo: _selectedPatientHospitalNo,
              );
          if (!recorded) {
            throw Exception(AppStrings.t(ref, 'failedToRecordVitals'));
          }
          return true;
        },
        loadingMessage: AppStrings.t(ref, 'recordingVitalsLoading'),
      );

      if (!mounted) return;
      if (success == true) {
        Navigator.of(context).pop(true);
        AppAlert.success(context, AppStrings.t(ref, 'vitalsRecordedSuccess'));
      }
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.toString().replaceFirst('Exception: ', ''), title: AppStrings.t(ref, 'errorLabel'));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _numberField(
    TextEditingController controller,
    String label, {
    bool decimal = true,
    num? min,
    num? max,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return null;
        final parsed = decimal ? double.tryParse(v.trim()) : int.tryParse(v.trim());
        if (parsed == null) return AppStrings.t(ref, 'invalidNumber');
        if (min != null && max != null && (parsed < min || parsed > max)) {
          return AppStrings
              .t(ref, 'valueMustBeBetweenTemplate')
              .replaceAll('{min}', '$min')
              .replaceAll('{max}', '$max');
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final api = ref.read(apiClientProvider);
    final screenSize = MediaQuery.of(context).size;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: screenSize.height - MediaQuery.of(context).viewInsets.bottom - 48,
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.t(ref, 'newVitals'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (_patientLocked)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryMuted,
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.person_rounded, size: 18, color: AppTheme.primary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedPatientLabel ?? AppStrings.t(ref, 'unknown'),
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.ink),
                                    ),
                                    if (_selectedPatientHospitalNo != null && _selectedPatientHospitalNo!.isNotEmpty)
                                      Text(
                                        _selectedPatientHospitalNo!,
                                        style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        SearchableSelectField<PatientLookup>(
                          label: AppStrings.t(ref, 'patientLabel'),
                          hint: AppStrings.t(ref, 'searchByNameOrHospitalNo'),
                          prefixIcon: Icons.person_rounded,
                          isRequired: true,
                          fetchOptions: (q) => fetchPatients(api, q),
                          onSelected: (opt) => setState(() {
                            _selectedPatientId = opt?.id;
                            _selectedPatientLabel = opt?.label;
                            _selectedPatientHospitalNo = opt?.subtitle;
                            _fieldErrors.remove('patient');
                          }),
                        ),
                      if (_fieldErrors['patient'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(_fieldErrors['patient']!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                        ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _numberField(_bpSystolicController, AppStrings.t(ref, 'systolicBPLabel'), decimal: false, min: 40, max: 250)),
                          const SizedBox(width: 10),
                          Expanded(child: _numberField(_bpDiastolicController, AppStrings.t(ref, 'diastolicBPLabel'), decimal: false, min: 30, max: 150)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _numberField(_pulseController, AppStrings.t(ref, 'heartRateLabel'), decimal: false, min: 30, max: 200)),
                          const SizedBox(width: 10),
                          Expanded(child: _numberField(_respiratoryController, AppStrings.t(ref, 'respiratoryRateLabel'), decimal: false, min: 8, max: 60)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _numberField(_temperatureController, AppStrings.t(ref, 'temperatureLabel'), min: 32, max: 42)),
                          const SizedBox(width: 10),
                          Expanded(child: _numberField(_spo2Controller, AppStrings.t(ref, 'spo2Label'), min: 50, max: 100)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _numberField(_weightController, AppStrings.t(ref, 'weightLabel'), min: 0.5, max: 300)),
                          const SizedBox(width: 10),
                          Expanded(child: _numberField(_heightController, AppStrings.t(ref, 'heightLabel'), min: 30, max: 250)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _numberField(_painScoreController, AppStrings.t(ref, 'painScoreLabel'), decimal: false, min: 0, max: 10)),
                          const SizedBox(width: 10),
                          Expanded(child: _numberField(_bloodGlucoseController, AppStrings.t(ref, 'bloodGlucoseLabel'), min: 1, max: 50)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _numberField(_earlyWarningScoreController, AppStrings.t(ref, 'earlyWarningScoreLabel'), decimal: false),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _positionController,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'positionOptionalLabel'),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'notesOptionalLabel'),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: Text(AppStrings.t(ref, 'cancelAction')),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _submitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primary,
                                foregroundColor: AppTheme.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: Text(AppStrings.t(ref, 'createAction')),
                            ),
                          ),
                        ],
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
