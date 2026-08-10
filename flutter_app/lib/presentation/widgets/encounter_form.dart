import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/encounter_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';
import 'package:mustteach_emr/presentation/widgets/department_picker_field.dart';

class EncounterForm extends ConsumerStatefulWidget {
  const EncounterForm({Key? key}) : super(key: key);

  @override
  ConsumerState<EncounterForm> createState() => _EncounterFormState();
}

class _EncounterFormState extends ConsumerState<EncounterForm> {
  final _formKey = GlobalKey<FormState>();
  final _chiefComplaintController = TextEditingController();
  final _referralReasonController = TextEditingController();
  final _referredFromFacilityController = TextEditingController();

  String? _selectedPatientId;
  String? _selectedPatientLabel;
  String? _selectedPatientHospitalNo;
  String _encounterType = 'outpatient';
  String? _departmentId;
  String? _departmentDisplayName;
  bool _submitting = false;
  Map<String, String?> _fieldErrors = {};

  static const _encounterTypes = <String>[
    'outpatient',
    'inpatient',
    'emergency',
    'dialysis',
    'icu',
    'theatre',
    'antenatal',
    'postnatal',
  ];

  @override
  void dispose() {
    _chiefComplaintController.dispose();
    _referralReasonController.dispose();
    _referredFromFacilityController.dispose();
    super.dispose();
  }

  String _typeLabel(String value) {
    switch (value) {
      case 'outpatient':
        return AppStrings.t(ref, 'encounterTypeOutpatient');
      case 'inpatient':
        return AppStrings.t(ref, 'encounterTypeInpatient');
      case 'emergency':
        return AppStrings.t(ref, 'encounterTypeEmergency');
      case 'dialysis':
        return AppStrings.t(ref, 'encounterTypeDialysis');
      case 'icu':
        return AppStrings.t(ref, 'encounterTypeIcu');
      case 'theatre':
        return AppStrings.t(ref, 'encounterTypeTheatre');
      case 'antenatal':
        return AppStrings.t(ref, 'encounterTypeAntenatal');
      case 'postnatal':
        return AppStrings.t(ref, 'encounterTypePostnatal');
      default:
        return value;
    }
  }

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
          final created = await ref.read(encounterProvider.notifier).createEncounter(
                patientId: _selectedPatientId!,
                encounterType: _encounterType,
                departmentId: _departmentId,
                chiefComplaint: _chiefComplaintController.text.trim().isEmpty
                    ? null
                    : _chiefComplaintController.text.trim(),
                referralReason: _referralReasonController.text.trim().isEmpty
                    ? null
                    : _referralReasonController.text.trim(),
                referredFromFacility: _referredFromFacilityController.text.trim().isEmpty
                    ? null
                    : _referredFromFacilityController.text.trim(),
                patientDisplayName: _selectedPatientLabel,
                patientHospitalNo: _selectedPatientHospitalNo,
                departmentDisplayName: _departmentDisplayName,
              );
          if (!created) {
            throw Exception(AppStrings.t(ref, 'failedToCreateEncounter'));
          }
          return true;
        },
        loadingMessage: AppStrings.t(ref, 'creatingEncounterLoading'),
      );

      if (!mounted) return;
      if (success == true) {
        Navigator.of(context).pop(true);
        AppAlert.success(context, AppStrings.t(ref, 'encounterCreatedSuccess'));
      }
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.toString().replaceFirst('Exception: ', ''), title: AppStrings.t(ref, 'errorLabel'));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
          maxHeight: screenSize.height - MediaQuery.of(context).viewInsets.bottom - 48,
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.t(ref, 'newEncounter'), style: Theme.of(context).textTheme.titleMedium),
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
                          _fieldErrors.remove('patient');
                        }),
                      ),
                      if (_fieldErrors['patient'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(_fieldErrors['patient']!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                        ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _encounterType,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'encounterTypeLabel'),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        ),
                        items: _encounterTypes
                            .map((t) => DropdownMenuItem(value: t, child: Text(_typeLabel(t))))
                            .toList(),
                        onChanged: (v) => setState(() => _encounterType = v ?? 'outpatient'),
                      ),
                      const SizedBox(height: 10),
                      DepartmentPickerField(
                        label: AppStrings.t(ref, 'departmentOptionalLabel'),
                        onSelected: (dept) => setState(() {
                          _departmentId = dept?.id;
                          _departmentDisplayName = dept?.name;
                        }),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _chiefComplaintController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'chiefComplaintOptional'),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _referralReasonController,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'referralReasonOptional'),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _referredFromFacilityController,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'referredFromFacilityOptional'),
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
