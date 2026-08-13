import 'package:mustteach_emr/data/models/icu_model.dart';

abstract class IcuRepository {
  /// Starts critical-care documentation for an already-admitted patient —
  /// [admissionId] must be an existing, active general ward admission (see
  /// icu.controller.js's file header for why ICU doesn't manage its own
  /// beds/admission workflow).
  Future<IcuAdmissionModel> admitToICU({
    required String admissionId,
    required String patientId,
    String icuType = 'icu',
    required String admissionReason,
    int? apacheScore,
    int? sofaScore,
    bool ventilated = false,
    String? ventilationMode,
    double? fio2,
    double? peep,
    bool onVasopressors = false,
    String? vasopressorDetails,
    bool onRenalSupport = false,
    String? renalSupportDetails,
    String? sedationScore,
    bool sepsisAlert = false,
  });

  Future<IcuAdmissionModel> getIcuAdmissionById(String icuAdmissionId);

  /// Active ICU/HDU census, grouped by unit type.
  Future<({List<IcuAdmissionModel> icu, List<IcuAdmissionModel> hdu})> getCensus();

  /// Returns the saved observation plus the early-warning level computed
  /// server-side for THIS submission (see icu.controller.js's
  /// computeEarlyWarningFlag) — never persisted, only ever available right
  /// after this call returns.
  Future<({IcuObservationModel observation, String? earlyWarningLevel, int? earlyWarningScore})> recordObservation({
    required String icuAdmissionId,
    double? temperature,
    int? bpSystolic,
    int? bpDiastolic,
    int? meanArterialPressure,
    int? heartRate,
    int? respiratoryRate,
    double? spo2,
    double? etco2,
    int? gcsTotal,
    int? rassScore,
    String? pupilLeft,
    String? pupilRight,
    double? urineOutputMlHr,
    int? cvp,
    int? icp,
    String? notes,
  });

  Future<List<IcuObservationModel>> getObservations(String icuAdmissionId, {int limit = 20});

  Future<InfusionModel> startInfusion({
    required String admissionId,
    required String patientId,
    required String drugName,
    String? concentration,
    double? rateMlHr,
    double? totalVolumeMl,
    String route = 'IV',
    String? reason,
  });

  Future<List<InfusionModel>> getInfusions(String admissionId);

  Future<InfusionModel> stopInfusion(String infusionId, {String? reason});

  Future<IcuAdmissionModel> dischargeFromICU({
    required String icuAdmissionId,
    String? dischargeDestination,
  });

  Future<Map<String, dynamic>> getDashboard(String unitType);
}
