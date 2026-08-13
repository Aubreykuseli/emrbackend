import 'package:mustteach_emr/data/models/vitals_model.dart';

abstract class VitalsRepository {
  Future<VitalsSearchResult> searchVitals({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'recorded_at',
    String orderDir = 'desc',
    String? patientId,
    String? encounterId,
  });

  Future<VitalsModel> getVitalById(String vitalId);

  Future<VitalsModel> recordVitals({
    required String patientId,
    String? encounterId,
    double? temperature,
    int? bpSystolic,
    int? bpDiastolic,
    int? pulseRate,
    int? respiratoryRate,
    double? oxygenSaturation,
    double? weight,
    double? height,
    int? painScore,
    double? bloodGlucose,
    int? gcsEye,
    int? gcsVerbal,
    int? gcsMotor,
    int? earlyWarningScore,
    String? position,
    String? notes,
    // Display-only values the caller already has (patient just picked from
    // a searchable dropdown) — see EncounterRepository's matching comment.
    String? patientDisplayName,
    String? patientHospitalNo,
  });

  Future<VitalsModel> updateVitals(
    String vitalId, {
    double? temperature,
    int? bpSystolic,
    int? bpDiastolic,
    int? pulseRate,
    int? respiratoryRate,
    double? oxygenSaturation,
    double? weight,
    double? height,
    int? painScore,
    double? bloodGlucose,
    String? notes,
  });

  Future<VitalsSearchResult> getPatientVitals(String patientId, {int page, int limit});
}
