import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/incident_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

/// Report-a-new-incident dialog. Modeled directly on TheatreForm: a
/// scrollable Dialog holding a Form, submitted via
/// AppAlert.runWithLoading. Patient is optional (some incidents — e.g.
/// equipment or facility issues — have no linked patient), matching
/// incidentSchema.patientId being optional on the backend.
class IncidentForm extends ConsumerStatefulWidget {
  const IncidentForm({Key? key}) : super(key: key);

  @override
  ConsumerState<IncidentForm> createState() => _IncidentFormState();
}

class _IncidentFormState extends ConsumerState<IncidentForm> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _immediateActionController = TextEditingController();

  String? _selectedPatientId;
  String _incidentType = 'near_miss';
  String _severity = 'no_harm';
  DateTime _incidentDate = DateTime.now();
  TimeOfDay _incidentTime = TimeOfDay.now();
  bool _submitting = false;

  static const _typeOptions = <String>[
    'medication_error',
    'fall',
    'procedure_complication',
    'equipment',
    'near_miss',
    'patient_safety',
    'infection_control',
    'other',
  ];

  static const _severityOptions = <String>[
    'near_miss',
    'no_harm',
    'minor',
    'moderate',
    'severe',
    'death',
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    _immediateActionController.dispose();
    super.dispose();
  }

  String _typeLabel(WidgetRef ref, String type) {
    switch (type) {
      case 'medication_error':
        return AppStrings.t(ref, 'incidentTypeMedicationError');
      case 'fall':
        return AppStrings.t(ref, 'incidentTypeFall');
      case 'procedure_complication':
        return AppStrings.t(ref, 'incidentTypeProcedureComplication');
      case 'equipment':
        return AppStrings.t(ref, 'incidentTypeEquipment');
      case 'near_miss':
        return AppStrings.t(ref, 'incidentTypeNearMiss');
      case 'patient_safety':
        return AppStrings.t(ref, 'incidentTypePatientSafety');
      case 'infection_control':
        return AppStrings.t(ref, 'incidentTypeInfectionControl');
      default:
        return AppStrings.t(ref, 'incidentTypeOther');
    }
  }

  String _severityLabel(WidgetRef ref, String severity) {
    switch (severity) {
      case 'near_miss':
        return AppStrings.t(ref, 'severityNearMiss');
      case 'no_harm':
        return AppStrings.t(ref, 'severityNoHarm');
      case 'minor':
        return AppStrings.t(ref, 'severityMinor');
      case 'moderate':
        return AppStrings.t(ref, 'severityModerate');
      case 'severe':
        return AppStrings.t(ref, 'severitySevere');
      default:
        return AppStrings.t(ref, 'severityDeath');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    try {
      final combined = DateTime(
        _incidentDate.year,
        _incidentDate.month,
        _incidentDate.day,
        _incidentTime.hour,
        _incidentTime.minute,
      );

      final success = await AppAlert.runWithLoading<bool>(
        context,
        () => ref.read(incidentProvider.notifier).reportIncident(
              patientId: _selectedPatientId,
              incidentDate: combined.toUtc().toIso8601String(),
              incidentType: _incidentType,
              description: _descriptionController.text.trim(),
              immediateAction:
                  _immediateActionController.text.trim().isEmpty ? null : _immediateActionController.text.trim(),
              severity: _severity,
            ),
      );

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop(true);
        AppAlert.success(context, AppStrings.t(ref, 'incidentReportedSuccess'));
        return;
      }

      final error = ref.read(incidentProvider).error;
      AppAlert.error(context, error ?? AppStrings.t(ref, 'failedToReportIncident'), title: AppStrings.t(ref, 'errorLabel'));
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, AppStrings.t(ref, 'failedToReportIncident'), title: AppStrings.t(ref, 'errorLabel'));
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
                Text(AppStrings.t(ref, 'reportIncidentTitle'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      SearchableSelectField<PatientLookup>(
                        label: AppStrings.t(ref, 'patientOptionalLabel'),
                        hint: AppStrings.t(ref, 'searchByNameOrHospitalNo'),
                        prefixIcon: Icons.person_rounded,
                        isRequired: false,
                        fetchOptions: (q) => fetchPatients(api, q),
                        onSelected: (opt) => setState(() => _selectedPatientId = opt?.id),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _incidentType,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'incidentTypeLabel')),
                        items: _typeOptions
                            .map((t) => DropdownMenuItem(value: t, child: Text(_typeLabel(ref, t))))
                            .toList(),
                        onChanged: (v) => setState(() => _incidentType = v ?? _incidentType),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _severity,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'severityLabel')),
                        items: _severityOptions
                            .map((s) => DropdownMenuItem(value: s, child: Text(_severityLabel(ref, s))))
                            .toList(),
                        onChanged: (v) => setState(() => _severity = v ?? _severity),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'descriptionLabel')),
                        validator: (v) => (v == null || v.trim().isEmpty) ? AppStrings.t(ref, 'descriptionRequired') : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _immediateActionController,
                        maxLines: 3,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'immediateActionOptional')),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${AppStrings.t(ref, 'incidentDateLabel')}: ${_incidentDate.toLocal().toString().split(' ').first}',
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final d = await showDatePicker(
                                context: context,
                                initialDate: _incidentDate,
                                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                lastDate: DateTime.now(),
                              );
                              if (d != null) setState(() => _incidentDate = d);
                            },
                            child: Text(AppStrings.t(ref, 'pickDate')),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text('${AppStrings.t(ref, 'incidentTimeLabel')}: ${_incidentTime.format(context)}'),
                          ),
                          TextButton(
                            onPressed: () async {
                              final t = await showTimePicker(context: context, initialTime: _incidentTime);
                              if (t != null) setState(() => _incidentTime = t);
                            },
                            child: Text(AppStrings.t(ref, 'pickTime')),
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
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(AppStrings.t(ref, 'submitReportAction')),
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
