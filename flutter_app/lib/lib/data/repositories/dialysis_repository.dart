import 'package:mustteach_emr/data/models/dialysis_model.dart';

abstract class DialysisRepository {
  Future<DialysisPatientSearchResult> searchDialysisPatients({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? ckdStage,
    String? accessType,
    bool? isActive,
  });

  Future<DialysisPatientModel> getDialysisPatientById(String dialysisPatientId);

  Future<DialysisPatientModel> registerDialysisPatient({
    required String patientId,
    String? ckdStage,
    String? dialysisStartDate,
    String? accessType,
    String? accessSite,
    double? targetWeightKg,
    String? dialysisFrequency,
  });

  Future<DialysisPatientModel> updateDialysisPatient(
    String dialysisPatientId, {
    String? ckdStage,
    String? dialysisStartDate,
    String? accessType,
    String? accessSite,
    double? targetWeightKg,
    String? dialysisFrequency,
  });

  Future<DialysisPatientModel> updateDialysisPatientStatus(
    String dialysisPatientId, {
    required bool isActive,
  });
}
