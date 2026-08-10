import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/lab_order_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';
import 'package:mustteach_emr/presentation/screens/laboratory_screen.dart' show priorityLabel;

class LabOrderForm extends ConsumerStatefulWidget {
  const LabOrderForm({Key? key}) : super(key: key);

  @override
  ConsumerState<LabOrderForm> createState() => _LabOrderFormState();
}

class _LabOrderFormState extends ConsumerState<LabOrderForm> {
  final _formKey = GlobalKey<FormState>();
  final _testNameController = TextEditingController();
  final _clinicalIndicationController = TextEditingController();

  String? _selectedPatientId;
  String? _selectedPatientLabel;
  String? _selectedPatientHospitalNo;
  String _priority = 'routine';
  String? _sampleType;
  bool _submitting = false;
  Map<String, String?> _fieldErrors = {};

  static const _priorities = <String>['routine', 'urgent', 'stat'];
  static const _sampleTypes = <String>['blood', 'urine', 'stool', 'sputum', 'csf', 'swab', 'tissue', 'other'];

  @override
  void dispose() {
    _testNameController.dispose();
    _clinicalIndicationController.dispose();
    super.dispose();
  }

  String _sampleTypeLabel(String value) {
    switch (value) {
      case 'blood':
        return AppStrings.t(ref, 'sampleBlood');
      case 'urine':
        return AppStrings.t(ref, 'sampleUrine');
      case 'stool':
        return AppStrings.t(ref, 'sampleStool');
      case 'sputum':
        return AppStrings.t(ref, 'sampleSputum');
      case 'csf':
        return AppStrings.t(ref, 'sampleCsf');
      case 'swab':
        return AppStrings.t(ref, 'sampleSwab');
      case 'tissue':
        return AppStrings.t(ref, 'sampleTissue');
      default:
        return AppStrings.t(ref, 'sampleOther');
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
          final created = await ref.read(labOrderProvider.notifier).createLabOrder(
                patientId: _selectedPatientId!,
                testName: _testNameController.text.trim(),
                clinicalIndication: _clinicalIndicationController.text.trim().isEmpty
                    ? null
                    : _clinicalIndicationController.text.trim(),
                priority: _priority,
                sampleType: _sampleType,
                patientDisplayName: _selectedPatientLabel,
                patientHospitalNo: _selectedPatientHospitalNo,
              );
          if (!created) {
            throw Exception(AppStrings.t(ref, 'failedToCreateLabOrder'));
          }
          return true;
        },
        loadingMessage: AppStrings.t(ref, 'creatingLabOrderLoading'),
      );

      if (!mounted) return;
      if (success == true) {
        Navigator.of(context).pop(true);
        AppAlert.success(context, AppStrings.t(ref, 'labOrderCreatedSuccess'));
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
                Text(AppStrings.t(ref, 'newLabOrder'), style: Theme.of(context).textTheme.titleMedium),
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
                      TextFormField(
                        controller: _testNameController,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'testNameLabel'),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? AppStrings.t(ref, 'testNameLabel')
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _priority,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'priorityLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                              ),
                              items: _priorities
                                  .map((p) => DropdownMenuItem(value: p, child: Text(priorityLabel(ref, p))))
                                  .toList(),
                              onChanged: (v) => setState(() => _priority = v ?? 'routine'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String?>(
                              value: _sampleType,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'sampleTypeOptionalLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                              ),
                              items: [
                                DropdownMenuItem<String?>(value: null, child: Text('—')),
                                ..._sampleTypes.map((s) => DropdownMenuItem<String?>(value: s, child: Text(_sampleTypeLabel(s)))),
                              ],
                              onChanged: (v) => setState(() => _sampleType = v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _clinicalIndicationController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: AppStrings.t(ref, 'clinicalIndicationOptional'),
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
