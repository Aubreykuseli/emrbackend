import 'package:mustteach_emr/data/models/nursing_model.dart';

abstract class NursingRepository {
  /// ADDED: unified, searchable, paginated feed across all four record
  /// types and every patient — what the Nursing screen's main table
  /// pulls from by default, instead of requiring a patient to be
  /// selected first.
  Future<NursingRecordSearchResult> searchAll({
    String? search,
    int page = 1,
    int limit = 20,
    String orderDir = 'desc',
    String? recordType,
  });

  Future<List<NursingAssessmentModel>> getAssessments(String patientId, {int limit = 10});

  Future<NursingAssessmentModel> createAssessment({
    required String patientId,
    required String assessmentType,
    String? consciousnessLevel,
    String? mobilityStatus,
    String? nutritionalStatus,
    String? skinIntegrity,
    int? painLevel,
    String? notes,
  });

  /// Null if there's no active care plan yet — that's an expected state,
  /// not an error.
  Future<CarePlanModel?> getActiveCarePlan(String patientId);

  Future<CarePlanModel> createCarePlan({
    required String patientId,
    String? encounterId,
    String? diagnosis,
    required String interventions,
    required String expectedOutcomes,
    String status = 'active',
    String? reviewDate,
  });

  Future<CarePlanModel> updateCarePlan(
    String carePlanId, {
    String? interventions,
    String? expectedOutcomes,
    String? status,
  });

  Future<List<WoundCareModel>> getWoundCareHistory(String patientId, {int limit = 10});

  Future<WoundCareModel> recordWoundCare({
    required String patientId,
    String? encounterId,
    required String woundLocation,
    required String woundType,
    double? length,
    double? width,
    double? depth,
    String? woundColor,
    String? drainage,
    int? painScore,
    required String treatmentProvided,
    String? nextReviewDate,
  });

  Future<List<MedicationAdministrationModel>> getMedicationAdministrationRecords(
    String patientId, {
    int limit = 20,
  });

  Future<MedicationAdministrationModel> recordMedicationAdministration({
    required String patientId,
    String? prescriptionId,
    required String drugName,
    required String dose,
    required String route,
    required String timeAdministered,
    String? notes,
  });

  Future<MedicationAdministrationModel> verifyMedicationAdministration(String marId);
}
