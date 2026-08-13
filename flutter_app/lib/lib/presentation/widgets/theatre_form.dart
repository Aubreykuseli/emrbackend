import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/providers/theatre_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

class TheatreForm extends ConsumerStatefulWidget {
  const TheatreForm({Key? key}) : super(key: key);

  @override
  ConsumerState<TheatreForm> createState() => _TheatreFormState();
}

class _TheatreFormState extends ConsumerState<TheatreForm> {
  final _formKey = GlobalKey<FormState>();
  final _procedureController = TextEditingController();
  final _icdCodeController = TextEditingController();
  final _theatreNoController = TextEditingController();
  final _durationController = TextEditingController();

  String? _selectedPatientId;
  String? _selectedPatientLabel;
  String? _selectedSurgeonId;
  String? _selectedAnaesthetistId;
  DateTime _scheduledDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _scheduledTime = const TimeOfDay(hour: 8, minute: 0);
  String _urgency = 'elective';
  bool _submitting = false;
  Map<String, String?> _fieldErrors = {};

  @override
  void dispose() {
    _procedureController.dispose();
    _icdCodeController.dispose();
    _theatreNoController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPatientId == null || _selectedPatientId!.isEmpty) {
      setState(() => _fieldErrors['patient'] = AppStrings.t(ref, 'pleaseSelectPatient'));
      return;
    }
    if (_theatreNoController.text.trim().isEmpty) {
      setState(() => _fieldErrors['theatreNo'] = AppStrings.t(ref, 'theatreNoRequired'));
      return;
    }

    setState(() => _fieldErrors = {});
    setState(() => _submitting = true);

    try {
      final scheduledDateStr =
          '${_scheduledDate.year.toString().padLeft(4, '0')}-${_scheduledDate.month.toString().padLeft(2, '0')}-${_scheduledDate.day.toString().padLeft(2, '0')}';
      final scheduledTimeStr =
          '${_scheduledTime.hour.toString().padLeft(2, '0')}:${_scheduledTime.minute.toString().padLeft(2, '0')}';

      final success = await AppAlert.runWithLoading<bool>(
        context,
        () => ref.read(theatreProvider.notifier).bookTheatre(
              patientId: _selectedPatientId!,
              procedureName: _procedureController.text.trim(),
              icdProcedureCode: _icdCodeController.text.trim().isEmpty ? null : _icdCodeController.text.trim(),
              theatreNo: _theatreNoController.text.trim(),
              scheduledDate: scheduledDateStr,
              scheduledTime: scheduledTimeStr,
              durationMinutes: int.tryParse(_durationController.text.trim()),
              urgency: _urgency,
              surgeonId: _selectedSurgeonId,
              anaesthetistId: _selectedAnaesthetistId,
            ),
      );

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop(true);
        AppAlert.success(context, AppStrings.t(ref, 'theatreBookingCreated'));
        return;
      }

      final error = ref.read(theatreProvider).error;
      AppAlert.error(context, error ?? AppStrings.t(ref, 'failedToCreateTheatreBooking'), title: AppStrings.t(ref, 'errorLabel'));
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, AppStrings.t(ref, 'failedToCreateTheatreBooking'), title: AppStrings.t(ref, 'errorLabel'));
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
                Text(AppStrings.t(ref, 'newTheatreBooking'), style: Theme.of(context).textTheme.titleMedium),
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
                        controller: _procedureController,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'procedureNameLabel')),
                        validator: (v) => (v == null || v.trim().isEmpty) ? AppStrings.t(ref, 'procedureNameRequired') : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _icdCodeController,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'icdProcedureCodeOptional')),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _theatreNoController,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'theatreNoLabel'), errorText: _fieldErrors['theatreNo']),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'durationMinutesOptional')),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _urgency,
                        decoration: InputDecoration(labelText: AppStrings.t(ref, 'urgencyLabel')),
                        items: [
                          DropdownMenuItem(value: 'elective', child: Text(AppStrings.t(ref, 'urgencyElective'))),
                          DropdownMenuItem(value: 'urgent', child: Text(AppStrings.t(ref, 'urgencyUrgent'))),
                          DropdownMenuItem(value: 'emergency', child: Text(AppStrings.t(ref, 'urgencyEmergency'))),
                        ],
                        onChanged: (v) => setState(() => _urgency = v ?? 'elective'),
                      ),
                      const SizedBox(height: 10),
                      SearchableSelectField<ClinicianLookup>(
                        label: AppStrings.t(ref, 'surgeonOptionalLabel'),
                        hint: AppStrings.t(ref, 'searchByName'),
                        prefixIcon: Icons.medical_services_outlined,
                        isRequired: false,
                        fetchOptions: (q) => fetchStaffByRole(api, q, 'surgeon'),
                        onSelected: (opt) => setState(() => _selectedSurgeonId = opt?.id),
                      ),
                      const SizedBox(height: 10),
                      SearchableSelectField<ClinicianLookup>(
                        label: AppStrings.t(ref, 'anaesthetistOptionalLabel'),
                        hint: AppStrings.t(ref, 'searchByName'),
                        prefixIcon: Icons.healing_outlined,
                        isRequired: false,
                        fetchOptions: (q) => fetchStaffByRole(api, q, 'anesthetist'),
                        onSelected: (opt) => setState(() => _selectedAnaesthetistId = opt?.id),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${AppStrings.t(ref, 'scheduledDateLabel')}: ${_scheduledDate.toLocal().toString().split(' ').first}',
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final d = await showDatePicker(
                                context: context,
                                initialDate: _scheduledDate,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                              );
                              if (d != null) setState(() => _scheduledDate = d);
                            },
                            child: Text(AppStrings.t(ref, 'pickDate')),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text('${AppStrings.t(ref, 'scheduledTimeLabel')}: ${_scheduledTime.format(context)}'),
                          ),
                          TextButton(
                            onPressed: () async {
                              final t = await showTimePicker(context: context, initialTime: _scheduledTime);
                              if (t != null) setState(() => _scheduledTime = t);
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
                          : Text(AppStrings.t(ref, 'bookAction')),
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
