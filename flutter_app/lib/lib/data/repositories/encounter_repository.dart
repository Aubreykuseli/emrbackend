import 'package:mustteach_emr/data/models/encounter_model.dart';

abstract class EncounterRepository {
  Future<EncounterSearchResult> searchEncounters({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? encounterType,
  });

  Future<EncounterModel> getEncounterById(String encounterId);

  Future<EncounterModel> createEncounter({
    required String patientId,
    required String encounterType,
    String? departmentId,
    String? chiefComplaint,
    String? referralReason,
    String? referredToDept,
    String? referredFromFacility,
    // Display-only values the *caller* already has on hand (the patient
    // was just picked from a searchable dropdown that already knows their
    // name/hospital no; the department was just picked from a dropdown
    // that already knows its name). Passing them through lets the local
    // cache row be written with real values immediately instead of
    // showing "Unknown"/"—" until the next sync pull fills the
    // denormalized columns in — same pattern as AdmissionRepository.
    String? patientDisplayName,
    String? patientHospitalNo,
    String? departmentDisplayName,
  });

  Future<EncounterModel> updateEncounter(
    String encounterId, {
    String? chiefComplaint,
    String? referralReason,
    String? referredToDept,
    String? referredFromFacility,
  });

  Future<void> closeEncounter(String encounterId, {String? outcome});

  Future<EncounterSearchResult> getPatientEncounters(String patientId, {int page, int limit});
}
