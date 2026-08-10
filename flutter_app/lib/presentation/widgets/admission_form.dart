import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/admission_provider.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';
import 'package:mustteach_emr/presentation/widgets/ward_bed_picker.dart';

class AdmissionForm extends ConsumerStatefulWidget {
  const AdmissionForm({Key? key}) : super(key: key);

  @override
  ConsumerState<AdmissionForm> createState() => _AdmissionFormState();
}

class _AdmissionFormState extends ConsumerState<AdmissionForm> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosisController = TextEditingController();
  String? _wardId;
  String? _bedId;
  String _admissionType = 'elective';
  DateTime? _expectedDischargeDate;
  bool _submitting = false;
  Map<String, String?> _fieldErrors = {};

  String? _selectedPatientId;
  String? _selectedPatientLabel;
  String? _selectedPatientHospitalNo;
  Map<String, dynamic>? _selectedEncounter;
  String? _wardDisplayName;
  String? _bedDisplayNumber;

  @override
  void dispose() {
    _diagnosisController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPatientId == null || _selectedPatientId!.isEmpty) {
      setState(() => _fieldErrors['patient'] = AppStrings.t(ref, 'pleaseSelectPatient'));
      return;
    }
    if (_wardId == null || _wardId!.isEmpty) {
      setState(() => _fieldErrors['ward'] = AppStrings.t(ref, 'pleaseSelectWard'));
      return;
    }

    setState(() => _fieldErrors = {});
    setState(() => _submitting = true);

    try {
      final success = await AppAlert.runWithLoading<bool>(
        context,
        () async {
          final created = await ref.read(admissionProvider.notifier).createAdmission(
            patientId: _selectedPatientId!,
            encounterId: _selectedEncounter?['id']?.toString(),
            wardId: _wardId!,
            bedId: _bedId,
            admissionType: _admissionType,
            admissionDiagnosis: _diagnosisController.text.trim().isEmpty ? null : _diagnosisController.text.trim(),
            expectedDischargeDate: _expectedDischargeDate?.toIso8601String(),
            patientDisplayName: _selectedPatientLabel,
            patientHospitalNo: _selectedPatientHospitalNo,
            wardDisplayName: _wardDisplayName,
            bedDisplayNumber: _bedDisplayNumber,
          );
          if (!created) {
            throw Exception(AppStrings.t(ref, 'failedToCreateAdmission'));
          }
          return true;
        },
        loadingMessage: AppStrings.t(ref, 'creatingAdmissionLoading'),
        successMessage: AppStrings.t(ref, 'admissionCreatedSuccess'),
        showSuccessToast: true,
        showErrorToast: false,
      );

      if (success) {
        Navigator.of(context).pop(true);
      }
    } on ValidationException catch (ve) {
      final errs = ve.errors ?? <String, dynamic>{};
      String? findErr(List<String> keys) {
        for (final k in keys) {
          if (errs[k] != null) return errs[k].toString();
        }
        return null;
      }

      setState(() {
        _fieldErrors['patient'] = findErr(['patientId', 'patient_id']);
        _fieldErrors['ward'] = findErr(['wardId', 'ward_id']);
        _fieldErrors['bed'] = findErr(['bedId', 'bed_id']);
        _fieldErrors['admissionDiagnosis'] = findErr(['admissionDiagnosis', 'admission_diagnosis']);
        _fieldErrors['expectedDischargeDate'] = findErr(['expectedDischargeDate', 'expected_discharge_date']);
      });
    } catch (e) {
      AppAlert.error(context, AppStrings.t(ref, 'failedToCreateAdmission'), title: AppStrings.t(ref, 'errorLabel'));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<List<SelectOption<Map<String, dynamic>>>> _fetchEncountersForPatient(ApiClient api, String patientId, String query) async {
    if (patientId.isEmpty) return [];
    final resp = await api.get('/encounters/patient/$patientId', queryParameters: {
      if (query.trim().isNotEmpty) 'search': query.trim(),
      'limit': 30,
    });
    final raw = resp.data as Map<String, dynamic>?;
    final items = (raw?['data'] as List<dynamic>?) ?? [];
    return items.map((e) {
      final m = e as Map<String, dynamic>;
      final label = (m['reason'] ?? m['id'] ?? '').toString();
      final subtitle = (m['created_at'] ?? m['admission_date'] ?? '')?.toString() ?? '';
      return SelectOption<Map<String, dynamic>>(id: m['id']?.toString() ?? '', label: label, subtitle: subtitle.isEmpty ? null : subtitle, data: m);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final api = ref.read(apiClientProvider);

    final screenSize = MediaQuery.of(context).size;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          // Cap dialog height to the viewport (minus insets/keyboard) so
          // long forms scroll internally instead of overflowing when the
          // screen is short or the keyboard is open.
          maxHeight: screenSize.height - MediaQuery.of(context).viewInsets.bottom - 48,
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.t(ref, 'newAdmission'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  children: [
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
                        _selectedEncounter = null; // clear encounters when patient changes
                        _fieldErrors.remove('patient');
                      }),
                    ),
                    if (_fieldErrors['patient'] != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_fieldErrors['patient']!, style: const TextStyle(color: Colors.red, fontSize: 12))),
                    const SizedBox(height: 10),
                    SearchableSelectField<Map<String, dynamic>>(
                      label: AppStrings.t(ref, 'encounterOptionalLabel'),
                      hint: AppStrings.t(ref, 'searchEncountersForPatient'),
                      prefixIcon: Icons.note_alt_outlined,
                      isRequired: false,
                      fetchOptions: (q) async => _selectedPatientId == null ? <SelectOption<Map<String, dynamic>>>[] : await _fetchEncountersForPatient(api, _selectedPatientId!, q),
                      onSelected: (opt) => setState(() {
                        _selectedEncounter = opt?.data;
                        _fieldErrors.remove('encounter');
                      }),
                    ),
                    if (_fieldErrors['encounter'] != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_fieldErrors['encounter']!, style: const TextStyle(color: Colors.red, fontSize: 12))),
                    const SizedBox(height: 10),
                    WardBedPicker(onChanged: (ward, bed, wardName, bedNumber) {
                      _wardId = ward;
                      _bedId = bed;
                      _wardDisplayName = wardName;
                      _bedDisplayNumber = bedNumber;
                      setState(() => _fieldErrors.remove('ward'));
                    }),
                    if (_fieldErrors['ward'] != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_fieldErrors['ward']!, style: const TextStyle(color: Colors.red, fontSize: 12))),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _admissionType,
                      decoration: InputDecoration(labelText: AppStrings.t(ref, 'admissionTypeLabel')),
                      items: [
                        DropdownMenuItem(value: 'elective', child: Text(AppStrings.t(ref, 'admissionTypeElective'))),
                        DropdownMenuItem(value: 'emergency', child: Text(AppStrings.t(ref, 'admissionTypeEmergency'))),
                        DropdownMenuItem(value: 'transfer', child: Text(AppStrings.t(ref, 'admissionTypeTransfer'))),
                      ],
                      onChanged: (v) => setState(() => _admissionType = v ?? 'elective'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _diagnosisController,
                      decoration: InputDecoration(labelText: AppStrings.t(ref, 'admissionDiagnosisOptional'), errorText: _fieldErrors['admissionDiagnosis']),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: Text(_expectedDischargeDate == null ? AppStrings.t(ref, 'expectedDischargeNotSet') : '${AppStrings.t(ref, 'expectedDischargeShort')}: ${_expectedDischargeDate!.toLocal().toString().split(' ').first}')),
                        TextButton(
                          onPressed: () async {
                            final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                            if (d != null) setState(() => _expectedDischargeDate = d);
                          },
                          child: Text(AppStrings.t(ref, 'pickDate')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(AppStrings.t(ref, 'cancel'))),
                  const SizedBox(width: 8),
                  ElevatedButton(onPressed: _submitting ? null : _submit, child: _submitting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Text(AppStrings.t(ref, 'createAction'))),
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
