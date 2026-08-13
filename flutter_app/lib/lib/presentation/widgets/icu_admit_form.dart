import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/admission_model.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/icu_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

/// Admits a patient to ICU/HDU — i.e. starts critical-care documentation
/// for a patient who already has an active ward admission (see
/// icu.controller.js's file header for why ICU doesn't manage its own
/// beds/admission workflow). Shown via `showDialog<bool>` — returns `true`
/// if a critical-care episode was created.
class IcuAdmitForm extends ConsumerStatefulWidget {
  const IcuAdmitForm({super.key});

  @override
  ConsumerState<IcuAdmitForm> createState() => _IcuAdmitFormState();
}

class _IcuAdmitFormState extends ConsumerState<IcuAdmitForm> {
  String? _patientId;
  bool _loadingAdmissions = false;
  List<AdmissionModel> _activeAdmissions = [];
  String? _selectedAdmissionId;

  String _icuType = 'icu';
  final _admissionReasonController = TextEditingController();
  final _apacheController = TextEditingController();
  final _sofaController = TextEditingController();

  bool _ventilated = false;
  final _ventilationModeController = TextEditingController();
  final _fio2Controller = TextEditingController();
  final _peepController = TextEditingController();

  bool _onVasopressors = false;
  final _vasopressorDetailsController = TextEditingController();

  bool _onRenalSupport = false;
  final _renalSupportDetailsController = TextEditingController();

  final _sedationScoreController = TextEditingController();
  bool _sepsisAlert = false;

  bool _submitting = false;
  final Map<String, String?> _fieldErrors = {};

  @override
  void dispose() {
    for (final c in [
      _admissionReasonController,
      _apacheController,
      _sofaController,
      _ventilationModeController,
      _fio2Controller,
      _peepController,
      _vasopressorDetailsController,
      _renalSupportDetailsController,
      _sedationScoreController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadAdmissionsForPatient(String patientId) async {
    setState(() {
      _patientId = patientId;
      _loadingAdmissions = true;
      _activeAdmissions = [];
      _selectedAdmissionId = null;
      _fieldErrors.remove('admission');
    });
    try {
      final api = ref.read(apiClientProvider);
      final response = await api.get('${Endpoints.admissions}/patient/$patientId');
      final json = response.data as Map<String, dynamic>;
      final rows = (json['data'] as List<dynamic>? ?? []);
      final active = rows
          .map((e) => AdmissionModel.fromJson(e as Map<String, dynamic>))
          .where((a) => a.status.toLowerCase() == 'admitted')
          .toList();
      if (!mounted) return;
      setState(() {
        _activeAdmissions = active;
        _selectedAdmissionId = active.isNotEmpty ? active.first.admissionId : null;
        _loadingAdmissions = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingAdmissions = false);
    }
  }

  int? _parseInt(String text) => text.trim().isEmpty ? null : int.tryParse(text.trim());
  double? _parseDouble(String text) => text.trim().isEmpty ? null : double.tryParse(text.trim());

  Future<void> _submit() async {
    setState(() => _fieldErrors.clear());

    if (_patientId == null) {
      setState(() => _fieldErrors['patient'] = AppStrings.t(ref, 'selectPatientFirst'));
      return;
    }
    if (_selectedAdmissionId == null) {
      setState(() => _fieldErrors['admission'] = AppStrings.t(ref, 'patientHasNoActiveAdmissionMessage'));
      return;
    }
    if (_admissionReasonController.text.trim().isEmpty) {
      setState(() => _fieldErrors['admissionReason'] = AppStrings.t(ref, 'presentingEmergencyRequired'));
      return;
    }

    setState(() => _submitting = true);
    final created = await ref.read(icuProvider.notifier).admitToICU(
          admissionId: _selectedAdmissionId!,
          patientId: _patientId!,
          icuType: _icuType,
          admissionReason: _admissionReasonController.text.trim(),
          apacheScore: _parseInt(_apacheController.text),
          sofaScore: _parseInt(_sofaController.text),
          ventilated: _ventilated,
          ventilationMode: _ventilated ? _ventilationModeController.text.trim() : null,
          fio2: _ventilated ? _parseDouble(_fio2Controller.text) : null,
          peep: _ventilated ? _parseDouble(_peepController.text) : null,
          onVasopressors: _onVasopressors,
          vasopressorDetails: _onVasopressors ? _vasopressorDetailsController.text.trim() : null,
          onRenalSupport: _onRenalSupport,
          renalSupportDetails: _onRenalSupport ? _renalSupportDetailsController.text.trim() : null,
          sedationScore: _sedationScoreController.text.trim(),
          sepsisAlert: _sepsisAlert,
        );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (created != null) {
      AppAlert.success(context, AppStrings.t(ref, 'icuAdmittedSuccess'));
      Navigator.of(context).pop(true);
    } else {
      AppAlert.error(
        context,
        ref.read(icuProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = ref.read(apiClientProvider);
    final screenSize = MediaQuery.of(context).size;

    final icuTypes = <String, String>{
      'icu': AppStrings.t(ref, 'icuTypeIcu'),
      'hdu': AppStrings.t(ref, 'icuTypeHdu'),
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
                Text(AppStrings.t(ref, 'admitToIcuDialogTitle'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                SearchableSelectField<PatientLookup>(
                  label: AppStrings.t(ref, 'patientLabel'),
                  hint: AppStrings.t(ref, 'searchByNameOrHospitalNo'),
                  prefixIcon: Icons.person_rounded,
                  isRequired: true,
                  fetchOptions: (q) => fetchPatients(api, q),
                  onSelected: (opt) {
                    if (opt?.id != null) _loadAdmissionsForPatient(opt!.id);
                  },
                ),
                if (_fieldErrors['patient'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_fieldErrors['patient']!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ),
                const SizedBox(height: 14),
                if (_loadingAdmissions)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                  )
                else if (_patientId != null && _activeAdmissions.isEmpty)
                  Text(
                    AppStrings.t(ref, 'patientHasNoActiveAdmissionMessage'),
                    style: const TextStyle(color: AppTheme.error, fontSize: 12.5),
                  )
                else if (_activeAdmissions.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: _selectedAdmissionId,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'selectActiveAdmission')),
                    items: _activeAdmissions
                        .map((a) => DropdownMenuItem(
                              value: a.admissionId,
                              child: Text(
                                '${a.wardName ?? AppStrings.t(ref, 'unknown')} — ${a.admissionDate.toLocal().toString().split(' ').first}',
                              ),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedAdmissionId = v),
                  ),

                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _icuType,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'icuTypeLabel')),
                  items: icuTypes.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) => setState(() => _icuType = v ?? 'icu'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _admissionReasonController,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'admissionReasonLabel'), alignLabelWithHint: true),
                ),
                if (_fieldErrors['admissionReason'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_fieldErrors['admissionReason']!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _apacheController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'apacheScoreLabel')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _sofaController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'sofaScoreLabel')),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _ventilated,
                  onChanged: (v) => setState(() => _ventilated = v),
                  title: Text(AppStrings.t(ref, 'ventilatedLabel')),
                ),
                if (_ventilated) ...[
                  TextField(
                    controller: _ventilationModeController,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'ventilationModeLabel')),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _fio2Controller,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(labelText: AppStrings.t(ref, 'fio2Label')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _peepController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(labelText: AppStrings.t(ref, 'peepLabel')),
                        ),
                      ),
                    ],
                  ),
                ],

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _onVasopressors,
                  onChanged: (v) => setState(() => _onVasopressors = v),
                  title: Text(AppStrings.t(ref, 'onVasopressorsLabel')),
                ),
                if (_onVasopressors)
                  TextField(
                    controller: _vasopressorDetailsController,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'vasopressorDetailsLabel')),
                  ),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _onRenalSupport,
                  onChanged: (v) => setState(() => _onRenalSupport = v),
                  title: Text(AppStrings.t(ref, 'onRenalSupportLabel')),
                ),
                if (_onRenalSupport)
                  TextField(
                    controller: _renalSupportDetailsController,
                    decoration: InputDecoration(labelText: AppStrings.t(ref, 'renalSupportDetailsLabel')),
                  ),

                const SizedBox(height: 10),
                TextField(
                  controller: _sedationScoreController,
                  decoration: InputDecoration(labelText: AppStrings.t(ref, 'sedationScoreLabel')),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _sepsisAlert,
                  onChanged: (v) => setState(() => _sepsisAlert = v),
                  title: Text(AppStrings.t(ref, 'sepsisAlertLabel')),
                  activeColor: AppTheme.error,
                ),

                const SizedBox(height: 12),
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
                          : Text(AppStrings.t(ref, 'admitToIcuAction')),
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
