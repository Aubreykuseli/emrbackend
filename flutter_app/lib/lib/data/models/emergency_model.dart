// lib/data/models/emergency_model.dart
//
// Backs the Emergency Department / Triage screen. One model
// (EmergencyCaseModel) covers both the ED queue list (a lighter subset of
// fields — see getEmergencyQueue's toQueueItem in emergency.controller.js)
// and the full detail view (getTriageRecord's toRegistrationResponse) — all
// fields are nullable so parsing either shape into the same model just
// leaves the queue-only fields unset rather than needing two models kept
// in sync with each other.
//
// NOTE: this module is online-only for now — there's no local Drift table
// for it (unlike AdmissionModel/PatientModel), so it doesn't participate in
// the offline outbox/sync engine yet. See EmergencyRepositoryImpl's file
// header for why (adding one requires regenerating drift's generated code
// via build_runner, which needs pub.dev network access this environment
// doesn't have). The queue list is still readable offline via a lightweight
// read-only JSON cache (see EmergencyRepositoryImpl._cacheQueue).

class EmergencyCaseModel {
  final String emergencyRegistrationId;
  final String? patientId;
  final bool isUnidentified;
  final String? tempName;
  final String? hospitalNo;
  final String? patientName;
  final String? sex;
  final DateTime? dateOfBirth;
  final DateTime? arrivalTime;
  final String? arrivalMode;
  final String presentingEmergency;
  final String triageCategory;
  final DateTime? triageTime;
  final int? systolicBP;
  final int? diastolicBP;
  final int? heartRate;
  final int? respiratoryRate;
  final double? temperature;
  final double? spO2;
  final String? consciousnessLevel;
  final int? painScore;
  final String? triagedByName;
  final String? triagedByEmployeeNo;
  final String? outcome;
  final DateTime? outcomeTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  // Offline-sync field (Phase 3) — see AdmissionModel.version's doc
  // comment. Populated from LocalEmergencyRegistrations.version when read
  // from the local cache; used as PendingMutations.baseVersion on update.
  final int version;

  EmergencyCaseModel({
    required this.emergencyRegistrationId,
    this.patientId,
    this.isUnidentified = false,
    this.tempName,
    this.hospitalNo,
    this.patientName,
    this.sex,
    this.dateOfBirth,
    this.arrivalTime,
    this.arrivalMode,
    required this.presentingEmergency,
    required this.triageCategory,
    this.triageTime,
    this.systolicBP,
    this.diastolicBP,
    this.heartRate,
    this.respiratoryRate,
    this.temperature,
    this.spO2,
    this.consciousnessLevel,
    this.painScore,
    this.triagedByName,
    this.triagedByEmployeeNo,
    this.outcome,
    this.outcomeTime,
    this.createdAt,
    this.updatedAt,
    this.version = 0,
  });

  bool get isActive => outcome == null;

  factory EmergencyCaseModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
    num? asNum(dynamic v) => v == null ? null : (v is num ? v : num.tryParse(v.toString()));

    return EmergencyCaseModel(
      emergencyRegistrationId: (json['emergencyRegistrationId'] ?? json['id']).toString(),
      patientId: json['patientId']?.toString(),
      isUnidentified: json['isUnidentified'] == true,
      tempName: json['tempName']?.toString(),
      hospitalNo: json['hospitalNo']?.toString(),
      patientName: json['patientName']?.toString(),
      sex: json['sex']?.toString(),
      dateOfBirth: parseDate(json['dateOfBirth']),
      arrivalTime: parseDate(json['arrivalTime']),
      arrivalMode: json['arrivalMode']?.toString(),
      presentingEmergency: json['presentingEmergency']?.toString() ?? '',
      triageCategory: json['triageCategory']?.toString() ?? 'non_urgent',
      triageTime: parseDate(json['triageTime']),
      systolicBP: asNum(json['systolicBP'])?.toInt(),
      diastolicBP: asNum(json['diastolicBP'])?.toInt(),
      heartRate: asNum(json['heartRate'])?.toInt(),
      respiratoryRate: asNum(json['respiratoryRate'])?.toInt(),
      temperature: asNum(json['temperature'])?.toDouble(),
      spO2: asNum(json['spO2'])?.toDouble(),
      consciousnessLevel: json['consciousnessLevel']?.toString(),
      painScore: asNum(json['painScore'])?.toInt(),
      triagedByName: json['triagedByName']?.toString(),
      triagedByEmployeeNo: json['triagedByEmployeeNo']?.toString(),
      outcome: json['outcome']?.toString(),
      outcomeTime: parseDate(json['outcomeTime']),
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
      version: asNum(json['version'])?.toInt() ?? 0,
    );
  }
}

/// Grouped result of GET /emergency/queue — mirrors
/// getEmergencyQueue's `{data: {immediate:[...], urgent:[...], ...}, totals}`
/// response shape exactly.
class EmergencyQueueResult {
  final List<EmergencyCaseModel> immediate;
  final List<EmergencyCaseModel> urgent;
  final List<EmergencyCaseModel> lessUrgent;
  final List<EmergencyCaseModel> nonUrgent;
  final List<EmergencyCaseModel> deceased;
  final Map<String, int> totals;

  EmergencyQueueResult({
    required this.immediate,
    required this.urgent,
    required this.lessUrgent,
    required this.nonUrgent,
    required this.deceased,
    required this.totals,
  });

  List<EmergencyCaseModel> get all => [...immediate, ...urgent, ...lessUrgent, ...nonUrgent, ...deceased];

  factory EmergencyQueueResult.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    List<EmergencyCaseModel> parseList(String key) {
      final list = data[key] as List<dynamic>? ?? [];
      return list.map((e) => EmergencyCaseModel.fromJson(e as Map<String, dynamic>)).toList();
    }

    final totalsJson = (json['totals'] as Map<String, dynamic>?) ?? {};
    return EmergencyQueueResult(
      immediate: parseList('immediate'),
      urgent: parseList('urgent'),
      lessUrgent: parseList('less_urgent'),
      nonUrgent: parseList('non_urgent'),
      deceased: parseList('deceased'),
      totals: totalsJson.map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0)),
    );
  }

  factory EmergencyQueueResult.empty() => EmergencyQueueResult(
        immediate: [],
        urgent: [],
        lessUrgent: [],
        nonUrgent: [],
        deceased: [],
        totals: const {},
      );
}

class ResuscitationModel {
  final String resuscitationId;
  final String patientId;
  final String? encounterId;
  final String? hospitalNo;
  final String? patientName;
  final DateTime? arrestTime;
  final String? rhythmAtArrest;
  final DateTime? cprStarted;
  final DateTime? roscTime;
  final String? outcome;
  final String? medicationsGiven;
  final int? defibrillationCount;
  final int? totalCprDurationMins;
  final String? notes;
  final String? ledByName;
  final String? ledByEmployeeNo;
  final DateTime? recordedAt;

  ResuscitationModel({
    required this.resuscitationId,
    required this.patientId,
    this.encounterId,
    this.hospitalNo,
    this.patientName,
    this.arrestTime,
    this.rhythmAtArrest,
    this.cprStarted,
    this.roscTime,
    this.outcome,
    this.medicationsGiven,
    this.defibrillationCount,
    this.totalCprDurationMins,
    this.notes,
    this.ledByName,
    this.ledByEmployeeNo,
    this.recordedAt,
  });

  factory ResuscitationModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
    return ResuscitationModel(
      resuscitationId: (json['resuscitationId'] ?? json['id']).toString(),
      patientId: json['patientId']?.toString() ?? '',
      encounterId: json['encounterId']?.toString(),
      hospitalNo: json['hospitalNo']?.toString(),
      patientName: json['patientName']?.toString(),
      arrestTime: parseDate(json['arrestTime']),
      rhythmAtArrest: json['rhythmAtArrest']?.toString(),
      cprStarted: parseDate(json['cprStarted']),
      roscTime: parseDate(json['roscTime']),
      outcome: json['outcome']?.toString(),
      medicationsGiven: json['medicationsGiven']?.toString(),
      defibrillationCount: (json['defibrillationCount'] as num?)?.toInt(),
      totalCprDurationMins: (json['totalCprDurationMins'] as num?)?.toInt(),
      notes: json['notes']?.toString(),
      ledByName: json['ledByName']?.toString(),
      ledByEmployeeNo: json['ledByEmployeeNo']?.toString(),
      recordedAt: parseDate(json['recordedAt']),
    );
  }
}
