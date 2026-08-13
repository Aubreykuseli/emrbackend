import 'package:mustteach_emr/data/models/emergency_model.dart';

abstract class EmergencyRepository {
  /// Registers a new ED arrival and records the initial triage assessment
  /// in one call — either against an existing [patientId], or as a
  /// new/unidentified patient (see registerAndTriage in
  /// emergency.controller.js for the exact branching).
  Future<EmergencyCaseModel> registerAndTriage({
    String? patientId,
    bool isUnidentified = false,
    String? tempName,
    String? firstName,
    String? lastName,
    String? dateOfBirth,
    String? sex,
    String? phone,
    String arrivalMode = 'walk-in',
    required String presentingEmergency,
    required String triageCategory,
    int? systolicBP,
    int? diastolicBP,
    int? heartRate,
    int? respiratoryRate,
    double? temperature,
    double? spO2,
    String? consciousnessLevel,
    int? painScore,
    // Display-only — see the matching params on
    // AdmissionRepository.createAdmission for the reasoning. Only used
    // for the existing-patient path (isUnidentified: false, patientId
    // set); the unidentified path already has tempName for display, and
    // the brand-new-patient path is online-only so gets the real name
    // back from the server response directly.
    String? patientDisplayName,
    String? patientHospitalNo,
  });

  Future<EmergencyCaseModel> getCaseById(String emergencyRegistrationId);

  /// Reads the last-known queue from a lightweight local cache when
  /// offline — see EmergencyRepositoryImpl's file header for why this
  /// isn't a full offline outbox like Admissions/Patients.
  Future<EmergencyQueueResult> getQueue({int limit = 50, bool includeClosed = false});

  Future<EmergencyCaseModel> updateTriage(
    String emergencyRegistrationId, {
    String? triageCategory,
    int? systolicBP,
    int? diastolicBP,
    int? heartRate,
    int? respiratoryRate,
    double? temperature,
    double? spO2,
    String? consciousnessLevel,
    int? painScore,
    String? outcome,
  });

  Future<ResuscitationModel> startResuscitation({
    required String patientId,
    String? encounterId,
    String? emergencyRegistrationId,
    String? arrestTime,
    String? rhythmAtArrest,
    String? cprStarted,
    String? notes,
  });

  Future<ResuscitationModel> getResuscitationById(String resuscitationId);

  Future<ResuscitationModel> updateResuscitation(
    String resuscitationId, {
    String? roscTime,
    String? outcome,
    String? medicationsGiven,
    int? defibrillationCount,
    int? totalCprDurationMins,
    String? notes,
  });

  Future<bool> escalate({
    required String emergencyRegistrationId,
    required String escalationType,
    required String reason,
  });
}
