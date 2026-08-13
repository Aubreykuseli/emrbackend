import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/emergency_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

/// Dialog for registering a new ED arrival and recording their initial
/// triage assessment in one step. Shown via `showDialog<bool>` from
/// EmergencyScreen — returns `true` if a case was created (so the queue
/// can refresh), or `null`/`false` on cancel.
class EmergencyRegistrationForm extends ConsumerStatefulWidget {
  const EmergencyRegistrationForm({super.key});

  @override
  ConsumerState<EmergencyRegistrationForm> createState() => _EmergencyRegistrationFormState();
}

enum _PatientMode { existing, newPatient, unidentified }

class _EmergencyRegistrationFormState extends ConsumerState<EmergencyRegistrationForm> {
  _PatientMode _mode = _PatientMode.existing;

  String? _selectedPatientId;
  String? _selectedPatientLabel;
  String? _selectedPatientHospitalNo;

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _tempNameController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _sex;

  String _arrivalMode = 'walk-in';
  final _presentingEmergencyController = TextEditingController();
  String? _triageCategory;

  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _respRateController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _spo2Controller = TextEditingController();
  String? _consciousnessLevel;
  final _painScoreController = TextEditingController();

  bool _submitting = false;
  final Map<String, String?> _fieldErrors = {};

  @override
  void dispose() {
    for (final c in [
      _firstNameController,
      _lastNameController,
      _phoneController,
      _tempNameController,
      _presentingEmergencyController,
      _systolicController,
      _diastolicController,
      _heartRateController,
      _respRateController,
      _temperatureController,
      _spo2Controller,
      _painScoreController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _parseInt(String text) => text.trim().isEmpty ? null : int.tryParse(text.trim());
  double? _parseDouble(String text) => text.trim().isEmpty ? null : double.tryParse(text.trim());

  Future<void> _submit() async {
    setState(() {
      _fieldErrors.clear();
    });

    if (_mode == _PatientMode.existing && (_selectedPatientId == null || _selectedPatientId!.isEmpty)) {
      setState(() => _fieldErrors['patient'] = AppStrings.t(ref, 'pleaseSelectPatientOrFillDetails'));
      return;
    }
    if (_mode == _PatientMode.newPatient &&
        (_firstNameController.text.trim().isEmpty || _lastNameController.text.trim().isEmpty)) {
      setState(() => _fieldErrors['patient'] = AppStrings.t(ref, 'pleaseSelectPatientOrFillDetails'));
      return;
    }
    if (_presentingEmergencyController.text.trim().isEmpty) {
      setState(() => _fieldErrors['presentingEmergency'] = AppStrings.t(ref, 'presentingEmergencyRequired'));
      return;
    }
    if (_triageCategory == null) {
      setState(() => _fieldErrors['triageCategory'] = AppStrings.t(ref, 'triageCategoryRequired'));
      return;
    }

    setState(() => _submitting = true);
    final created = await ref.read(emergencyProvider.notifier).registerAndTriage(
          patientId: _mode == _PatientMode.existing ? _selectedPatientId : null,
          isUnidentified: _mode == _PatientMode.unidentified,
          tempName: _mode == _PatientMode.unidentified ? _tempNameController.text.trim() : null,
          firstName: _mode == _PatientMode.newPatient ? _firstNameController.text.trim() : null,
          lastName: _mode == _PatientMode.newPatient ? _lastNameController.text.trim() : null,
          dateOfBirth: _mode == _PatientMode.newPatient ? _dateOfBirth?.toIso8601String() : null,
          sex: _mode == _PatientMode.newPatient ? _sex : null,
          phone: _mode == _PatientMode.newPatient ? _phoneController.text.trim() : null,
          arrivalMode: _arrivalMode,
          presentingEmergency: _presentingEmergencyController.text.trim(),
          triageCategory: _triageCategory!,
          systolicBP: _parseInt(_systolicController.text),
          diastolicBP: _parseInt(_diastolicController.text),
          heartRate: _parseInt(_heartRateController.text),
          respiratoryRate: _parseInt(_respRateController.text),
          temperature: _parseDouble(_temperatureController.text),
          spO2: _parseDouble(_spo2Controller.text),
          consciousnessLevel: _consciousnessLevel,
          painScore: _parseInt(_painScoreController.text),
          patientDisplayName: _mode == _PatientMode.existing ? _selectedPatientLabel : null,
          patientHospitalNo: _mode == _PatientMode.existing ? _selectedPatientHospitalNo : null,
        );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (created != null) {
      AppAlert.success(context, AppStrings.t(ref, 'emergencyRegisteredSuccess'));
      Navigator.of(context).pop(true);
    } else {
      AppAlert.error(
        context,
        ref.read(emergencyProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Widget _modeChip(_PatientMode mode, String label) {
    final selected = _mode == mode;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() {
        _mode = mode;
        _fieldErrors.remove('patient');
      }),
      selectedColor: AppTheme.primaryMuted,
      labelStyle: TextStyle(color: selected ? AppTheme.primary : AppTheme.inkMuted, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0), side: BorderSide(color: selected ? AppTheme.primary : AppTheme.border)),
    );
  }

  Widget _numberField(TextEditingController controller, String label, {bool decimal = false}) {
    return SizedBox(
      width: 150,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        decoration: InputDecoration(labelText: label, isDense: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final api = ref.read(apiClientProvider);
    final screenSize = MediaQuery.of(context).size;

    final triageCategories = <String, String>{
      'immediate': AppStrings.t(ref, 'triageImmediate'),
      'urgent': AppStrings.t(ref, 'triageUrgent'),
      'less_urgent': AppStrings.t(ref, 'triageLessUrgent'),
      'non_urgent': AppStrings.t(ref, 'triageNonUrgent'),
      'deceased': AppStrings.t(ref, 'triageDeceased'),
    };
    final arrivalModes = <String, String>{
      'walk-in': AppStrings.t(ref, 'arrivalWalkIn'),
      'ambulance': AppStrings.t(ref, 'arrivalAmbulance'),
      'police': AppStrings.t(ref, 'arrivalPolice'),
      'referral': AppStrings.t(ref, 'arrivalReferral'),
      'other': AppStrings.t(ref, 'arrivalOther'),
    };
    final sexOptions = <String, String>{
      'male': AppStrings.t(ref, 'sexMale'),
      'female': AppStrings.t(ref, 'sexFemale'),
      'intersex': AppStrings.t(ref, 'sexIntersex'),
      'unknown': AppStrings.t(ref, 'sexUnknown'),
    };
    final consciousnessOptions = <String, String>{
      'alert': AppStrings.t(ref, 'consciousAlert'),
      'confused': AppStrings.t(ref, 'consciousConfused'),
      'unresponsive': AppStrings.t(ref, 'consciousUnresponsive'),
    };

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
                Text(AppStrings.t(ref, 'newEmergencyCase'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),

                Wrap(
                  spacing: 8,
                  children: [
                    _modeChip(_PatientMode.existing, AppStrings.t(ref, 'patientModeExisting')),
                    _modeChip(_PatientMode.newPatient, AppStrings.t(ref, 'patientModeNew')),
                    _modeChip(_PatientMode.unidentified, AppStrings.t(ref, 'patientModeUnidentified')),
                  ],
                ),
                const SizedBox(height: 12),

                if (_mode == _PatientMode.existing) ...[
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
                ] else if (_mode == _PatientMode.newPatient) ...[
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _firstNameController, decoration: InputDecoration(labelText: AppStrings.t(ref, 'firstName')))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: _lastNameController, decoration: InputDecoration(labelText: AppStrings.t(ref, 'lastName')))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final d = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now(),
                            );
                            if (d != null) setState(() => _dateOfBirth = d);
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(labelText: AppStrings.t(ref, 'dateOfBirthLabel')),
                            child: Text(_dateOfBirth == null
                                ? AppStrings.t(ref, 'notSet')
                                : _dateOfBirth!.toLocal().toString().split(' ').first),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _sex,
                          decoration: InputDecoration(labelText: AppStrings.t(ref, 'sexLabel')),
                          items: sexOptions.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                          onChanged: (v) => setState(() => _sex = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: _phoneController, decoration: InputDecoration(labelText: AppStrings.t(ref, 'phoneNumber'))),
                ] else ...[
                  TextField(
                    controller: _tempNameController,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'tempNameLabel')),
                  ),
                ],
                if (_fieldErrors['patient'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_fieldErrors['patient']!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ),

                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _arrivalMode,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'arrivalModeLabel')),
                  items: arrivalModes.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) => setState(() => _arrivalMode = v ?? 'walk-in'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _presentingEmergencyController,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'presentingEmergencyLabel'), alignLabelWithHint: true),
                ),
                if (_fieldErrors['presentingEmergency'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_fieldErrors['presentingEmergency']!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _triageCategory,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'triageCategoryLabel')),
                  items: triageCategories.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) => setState(() {
                    _triageCategory = v;
                    _fieldErrors.remove('triageCategory');
                  }),
                ),
                if (_fieldErrors['triageCategory'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_fieldErrors['triageCategory']!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ),

                const SizedBox(height: 16),
                Text(AppStrings.t(ref, 'vitalsSectionLabel'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _numberField(_systolicController, AppStrings.t(ref, 'systolicBPLabel')),
                    _numberField(_diastolicController, AppStrings.t(ref, 'diastolicBPLabel')),
                    _numberField(_heartRateController, AppStrings.t(ref, 'heartRateLabel')),
                    _numberField(_respRateController, AppStrings.t(ref, 'respiratoryRateLabel')),
                    _numberField(_temperatureController, AppStrings.t(ref, 'temperatureLabel'), decimal: true),
                    _numberField(_spo2Controller, AppStrings.t(ref, 'spo2Label'), decimal: true),
                    _numberField(_painScoreController, AppStrings.t(ref, 'painScoreLabel')),
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<String>(
                        value: _consciousnessLevel,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'consciousnessLevelLabel'), isDense: true),
                        items: consciousnessOptions.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                        onChanged: (v) => setState(() => _consciousnessLevel = v),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                      child: Text(AppStrings.t(ref, 'cancel')),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: AppTheme.white),
                      child: _submitting
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white))
                          : Text(AppStrings.t(ref, 'registerEmergencyPatient')),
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
