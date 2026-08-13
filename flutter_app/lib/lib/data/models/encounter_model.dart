class EncounterModel {
  final String encounterId;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String encounterType;
  final String? departmentId;
  final String? departmentName;
  final String? primaryClinicianId;
  final String? clinicianFullName;
  final String? chiefComplaint;
  final String? referralReason;
  final String? referredToDept;
  final String? referredFromFacility;
  final String status;
  final String? outcome;
  final DateTime? endTime;
  final DateTime createdAt;
  final DateTime? updatedAt;
  // Offline-sync field — see PatientModel.version doc comment.
  final int version;

  EncounterModel({
    required this.encounterId,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    required this.encounterType,
    this.departmentId,
    this.departmentName,
    this.primaryClinicianId,
    this.clinicianFullName,
    this.chiefComplaint,
    this.referralReason,
    this.referredToDept,
    this.referredFromFacility,
    required this.status,
    this.outcome,
    this.endTime,
    required this.createdAt,
    this.updatedAt,
    this.version = 1,
  });

  factory EncounterModel.fromJson(Map<String, dynamic> json) {
    return EncounterModel(
      encounterId: json['encounterId']?.toString() ?? json['id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? json['patient_id']?.toString() ?? '',
      patientName: json['patientName']?.toString() ??
          (json['patients'] != null
              ? '${json['patients']['first_name'] ?? ''} ${json['patients']['last_name'] ?? ''}'.trim()
              : null),
      hospitalNo: json['hospitalNo']?.toString() ?? json['hospital_no']?.toString() ??
          (json['patients']?['hospital_no']?.toString()),
      encounterType: json['encounterType']?.toString() ?? json['encounter_type']?.toString() ?? 'outpatient',
      departmentId: json['departmentId']?.toString() ?? json['department_id']?.toString(),
      departmentName: json['departmentName']?.toString() ?? json['departments']?['name']?.toString(),
      primaryClinicianId: json['primaryClinicianId']?.toString() ?? json['primary_clinician_id']?.toString(),
      clinicianFullName: json['clinicianFullName']?.toString() ?? json['profiles']?['full_name']?.toString(),
      chiefComplaint: json['chiefComplaint']?.toString() ?? json['chief_complaint']?.toString(),
      referralReason: json['referralReason']?.toString() ?? json['referral_reason']?.toString(),
      referredToDept: json['referredToDept']?.toString() ?? json['referred_to_dept']?.toString(),
      referredFromFacility: json['referredFromFacility']?.toString() ?? json['referred_from_facility']?.toString(),
      status: json['status']?.toString() ?? 'open',
      outcome: json['outcome']?.toString(),
      endTime: json['endTime'] != null
          ? DateTime.tryParse(json['endTime'].toString())
          : json['end_time'] != null
              ? DateTime.tryParse(json['end_time'].toString())
              : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : json['created_at'] != null
              ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
              : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : json['updated_at'] != null
              ? DateTime.tryParse(json['updated_at'].toString())
              : null,
      version: () {
        final v = json['version'];
        if (v is int) return v;
        if (v is String) return int.tryParse(v) ?? 1;
        return 1;
      }(),
    );
  }
}

class EncounterSearchResult {
  final List<EncounterModel> encounters;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  EncounterSearchResult({
    required this.encounters,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory EncounterSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    final page = pagination?['page'] as int? ?? 1;
    final limit = pagination?['limit'] as int? ?? 20;
    final total = pagination?['total'] as int? ?? 0;
    final pages = pagination?['pages'] as int? ?? 1;

    return EncounterSearchResult(
      encounters: list.map((e) => EncounterModel.fromJson(e as Map<String, dynamic>)).toList(),
      currentPage: page,
      totalPages: pages,
      total: total,
      limit: limit,
    );
  }
}
