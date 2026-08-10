import 'package:mustteach_emr/data/models/admission_model.dart';

abstract class AdmissionRepository {
  Future<AdmissionSearchResult> searchAdmissions({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
  });

  Future<AdmissionModel> getAdmissionById(String admissionId);

  Future<AdmissionModel> createAdmission({
    required String patientId,
    String? encounterId,
    required String wardId,
    String? bedId,
    String? admissionType,
    String? admissionDiagnosis,
    String? expectedDischargeDate,
  });

  Future<AdmissionModel> updateAdmission(
    String admissionId, {
    String? admissionDiagnosis,
    String? expectedDischargeDate,
  });

  Future<void> transferPatient(String admissionId, {required String toWardId, String? toBedId, String? reason});

  Future<void> dischargePatient(String admissionId, {String? dischargeDestination, String? dischargeCondition, String? notes});

  Future<List<Map<String, dynamic>>> getWardBeds(String wardId);

  Future<Map<String, dynamic>> getWardOccupancy(String wardId);

  Future<AdmissionSearchResult> getPatientAdmissions(String patientId, {int page, int limit});
}
