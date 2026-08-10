// lib/data/models/icu_model.dart
//
// Backs the ICU/HDU screens. Three models matching
// icu.controller.js's toIcuAdmissionResponse/toObservationResponse/
// toInfusionResponse shapes exactly.
//
// NOTE: online-only, same treatment as Emergency's
// resuscitation/escalate — ICU observations/infusions are fast-moving,
// short-lived critical-care documentation, not something browsed/edited
// offline the way a ward census is. See EmergencyRepositoryImpl's file
// header for the fuller reasoning; the same logic applies here.

class IcuAdmissionModel {
  final String icuAdmissionId;
  final String? patientId;
  final String? admissionId;
  final String? hospitalNo;
  final String? patientName;
  final DateTime? dateOfBirth;
  final String? sex;
  final String? wardName;
  final String? bedNumber;
  final String icuType;
  final String admissionReason;
  final int? apacheScore;
  final int? sofaScore;
  final bool ventilated;
  final String? ventilationMode;
  final double? fio2;
  final double? peep;
  final bool onVasopressors;
  final String? vasopressorDetails;
  final bool onRenalSupport;
  final String? renalSupportDetails;
  final String? sedationScore;
  final bool sepsisAlert;
  final DateTime? admittedAt;
  final DateTime? dischargedAt;
  final String? dischargeDestination;
  final String? admittedByName;
  final String? admittedByEmployeeNo;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  // Offline-sync field (Phase 3) — see AdmissionModel.version's doc
  // comment. Populated from LocalIcuAdmissions.version when read from the
  // local cache; used as PendingMutations.baseVersion on discharge.
  final int version;

  IcuAdmissionModel({
    required this.icuAdmissionId,
    this.patientId,
    this.admissionId,
    this.hospitalNo,
    this.patientName,
    this.dateOfBirth,
    this.sex,
    this.wardName,
    this.bedNumber,
    required this.icuType,
    required this.admissionReason,
    this.apacheScore,
    this.sofaScore,
    this.ventilated = false,
    this.ventilationMode,
    this.fio2,
    this.peep,
    this.onVasopressors = false,
    this.vasopressorDetails,
    this.onRenalSupport = false,
    this.renalSupportDetails,
    this.sedationScore,
    this.sepsisAlert = false,
    this.admittedAt,
    this.dischargedAt,
    this.dischargeDestination,
    this.admittedByName,
    this.admittedByEmployeeNo,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.version = 0,
  });

  factory IcuAdmissionModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
    num? asNum(dynamic v) => v == null ? null : (v is num ? v : num.tryParse(v.toString()));

    return IcuAdmissionModel(
      icuAdmissionId: (json['icuAdmissionId'] ?? json['id']).toString(),
      patientId: json['patientId']?.toString(),
      admissionId: json['admissionId']?.toString(),
      hospitalNo: json['hospitalNo']?.toString(),
      patientName: json['patientName']?.toString(),
      dateOfBirth: parseDate(json['dateOfBirth']),
      sex: json['sex']?.toString(),
      wardName: json['wardName']?.toString(),
      bedNumber: json['bedNumber']?.toString(),
      icuType: json['icuType']?.toString() ?? 'icu',
      admissionReason: json['admissionReason']?.toString() ?? '',
      apacheScore: asNum(json['apacheScore'])?.toInt(),
      sofaScore: asNum(json['sofaScore'])?.toInt(),
      ventilated: json['ventilated'] == true,
      ventilationMode: json['ventilationMode']?.toString(),
      fio2: asNum(json['fio2'])?.toDouble(),
      peep: asNum(json['peep'])?.toDouble(),
      onVasopressors: json['onVasopressors'] == true,
      vasopressorDetails: json['vasopressorDetails']?.toString(),
      onRenalSupport: json['onRenalSupport'] == true,
      renalSupportDetails: json['renalSupportDetails']?.toString(),
      sedationScore: json['sedationScore']?.toString(),
      sepsisAlert: json['sepsisAlert'] == true,
      admittedAt: parseDate(json['admittedAt']),
      dischargedAt: parseDate(json['dischargedAt']),
      dischargeDestination: json['dischargeDestination']?.toString(),
      admittedByName: json['admittedByName']?.toString(),
      admittedByEmployeeNo: json['admittedByEmployeeNo']?.toString(),
      isActive: json['isActive'] != false,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
      version: asNum(json['version'])?.toInt() ?? 0,
    );
  }
}

class IcuObservationModel {
  final String observationId;
  final String icuAdmissionId;
  final String? patientId;
  final DateTime? observedAt;
  final double? temperature;
  final int? bpSystolic;
  final int? bpDiastolic;
  final int? meanArterialPressure;
  final int? heartRate;
  final int? respiratoryRate;
  final double? spo2;
  final double? etco2;
  final int? gcsTotal;
  final int? rassScore;
  final String? pupilLeft;
  final String? pupilRight;
  final double? urineOutputMlHr;
  final int? cvp;
  final int? icp;
  final String? notes;

  IcuObservationModel({
    required this.observationId,
    required this.icuAdmissionId,
    this.patientId,
    this.observedAt,
    this.temperature,
    this.bpSystolic,
    this.bpDiastolic,
    this.meanArterialPressure,
    this.heartRate,
    this.respiratoryRate,
    this.spo2,
    this.etco2,
    this.gcsTotal,
    this.rassScore,
    this.pupilLeft,
    this.pupilRight,
    this.urineOutputMlHr,
    this.cvp,
    this.icp,
    this.notes,
  });

  factory IcuObservationModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
    num? asNum(dynamic v) => v == null ? null : (v is num ? v : num.tryParse(v.toString()));

    return IcuObservationModel(
      observationId: (json['observationId'] ?? json['id']).toString(),
      icuAdmissionId: json['icuAdmissionId']?.toString() ?? '',
      patientId: json['patientId']?.toString(),
      observedAt: parseDate(json['observedAt']),
      temperature: asNum(json['temperature'])?.toDouble(),
      bpSystolic: asNum(json['bpSystolic'])?.toInt(),
      bpDiastolic: asNum(json['bpDiastolic'])?.toInt(),
      meanArterialPressure: asNum(json['meanArterialPressure'])?.toInt(),
      heartRate: asNum(json['heartRate'])?.toInt(),
      respiratoryRate: asNum(json['respiratoryRate'])?.toInt(),
      spo2: asNum(json['spo2'])?.toDouble(),
      etco2: asNum(json['etco2'])?.toDouble(),
      gcsTotal: asNum(json['gcsTotal'])?.toInt(),
      rassScore: asNum(json['rassScore'])?.toInt(),
      pupilLeft: json['pupilLeft']?.toString(),
      pupilRight: json['pupilRight']?.toString(),
      urineOutputMlHr: asNum(json['urineOutputMlHr'])?.toDouble(),
      cvp: asNum(json['cvp'])?.toInt(),
      icp: asNum(json['icp'])?.toInt(),
      notes: json['notes']?.toString(),
    );
  }
}

class InfusionModel {
  final String infusionId;
  final String? patientId;
  final String? admissionId;
  final String drugName;
  final String? concentration;
  final double? rateMlHr;
  final double? totalVolumeMl;
  final String? route;
  final DateTime? startedAt;
  final DateTime? stoppedAt;
  final String? reason;
  final String? notes;
  final bool isActive;

  InfusionModel({
    required this.infusionId,
    this.patientId,
    this.admissionId,
    required this.drugName,
    this.concentration,
    this.rateMlHr,
    this.totalVolumeMl,
    this.route,
    this.startedAt,
    this.stoppedAt,
    this.reason,
    this.notes,
    this.isActive = true,
  });

  factory InfusionModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
    num? asNum(dynamic v) => v == null ? null : (v is num ? v : num.tryParse(v.toString()));

    return InfusionModel(
      infusionId: (json['infusionId'] ?? json['id']).toString(),
      patientId: json['patientId']?.toString(),
      admissionId: json['admissionId']?.toString(),
      drugName: json['drugName']?.toString() ?? '',
      concentration: json['concentration']?.toString(),
      rateMlHr: asNum(json['rateMlHr'])?.toDouble(),
      totalVolumeMl: asNum(json['totalVolumeMl'])?.toDouble(),
      route: json['route']?.toString(),
      startedAt: parseDate(json['startedAt']),
      stoppedAt: parseDate(json['stoppedAt']),
      reason: json['reason']?.toString(),
      notes: json['notes']?.toString(),
      isActive: json['isActive'] != false,
    );
  }
}
