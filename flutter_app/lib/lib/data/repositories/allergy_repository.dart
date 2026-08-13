import 'package:mustteach_emr/data/models/allergy_model.dart';

/// Allergies are low-frequency, point-of-care reads/writes — unlike
/// admissions/emergency this deliberately does NOT go through the
/// offline-sync/Drift machinery. It's a thin, direct-API repository, the
/// same pattern as the searchable-dropdown lookups (fetchPatients etc).
/// If offline allergy recording turns out to be needed later, this is the
/// seam to convert.
abstract class AllergyRepository {
  Future<List<AllergyModel>> getAllergies(String patientId);

  Future<AllergyModel> recordAllergy({
    required String patientId,
    required String allergen,
    String? allergenType,
    String? reaction,
    String? severity,
  });

  Future<void> removeAllergy({required String patientId, required String allergyId});

  /// Safety check before confirming a drug order — returns allergy
  /// matches and known interactions with the patient's current
  /// medications. See AllergyCheckResult for shape.
  Future<AllergyCheckResult> checkDrugAllergy({
    required String patientId,
    String? drugId,
    String? drugName,
  });
}
