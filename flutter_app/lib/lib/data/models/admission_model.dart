class AdmissionModel {
  final String admissionId;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String? wardId;
  final String? wardName;
  final String? bedId;
  final String? bedNumber;
  final String admissionType;
  final String? admissionDiagnosis;
  final String? admittingClinicianId;
  final DateTime admissionDate;
  final DateTime? expectedDischargeDate;
  final DateTime? actualDischargeDate;
  final String? dischargeDestination;
  final String? dischargeCondition;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  // Offline-sync field (Phase 3) — see PatientModel.version doc comment.
  final int version;

  AdmissionModel({
    required this.admissionId,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    this.wardId,
    this.wardName,
    this.bedId,
    this.bedNumber,
    required this.admissionType,
    this.admissionDiagnosis,
    this.admittingClinicianId,
    required this.admissionDate,
    this.expectedDischargeDate,
    this.actualDischargeDate,
    this.dischargeDestination,
    this.dischargeCondition,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.version = 1,
  });

  factory AdmissionModel.fromJson(Map<String, dynamic> json) {
    return AdmissionModel(
      admissionId: json['admissionId']?.toString() ?? json['id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? json['patient_id']?.toString() ?? '',
      patientName: json['patientName']?.toString() ??
          (json['patients'] != null
              ? '${json['patients']['first_name'] ?? ''} ${json['patients']['last_name'] ?? ''}'.trim()
              : null),
      hospitalNo: json['hospitalNo']?.toString() ?? json['hospital_no']?.toString() ??
          (json['patients']?['hospital_no']?.toString()),
      wardId: json['wardId']?.toString() ?? json['ward_id']?.toString() ?? '',
      wardName: json['wardName']?.toString() ?? json['wards']?['name']?.toString(),
      bedId: json['bedId']?.toString() ?? json['bed_id']?.toString() ?? '',
      bedNumber: json['bedNumber']?.toString() ?? json['beds']?['bed_number']?.toString(),
      admissionType: json['admissionType']?.toString() ?? json['admission_type']?.toString() ?? 'elective',
      admissionDiagnosis: json['admissionDiagnosis']?.toString() ?? json['admission_diagnosis']?.toString(),
      admittingClinicianId: json['admittingClinicianId']?.toString() ?? json['admitting_clinician_id']?.toString(),
      admissionDate: json['admissionDate'] != null
          ? DateTime.tryParse(json['admissionDate'].toString()) ?? DateTime.now()
          : json['admission_date'] != null
              ? DateTime.tryParse(json['admission_date'].toString()) ?? DateTime.now()
              : DateTime.now(),
      expectedDischargeDate: json['expectedDischargeDate'] != null
          ? DateTime.tryParse(json['expectedDischargeDate'].toString())
          : json['expected_discharge_date'] != null
              ? DateTime.tryParse(json['expected_discharge_date'].toString())
              : null,
      actualDischargeDate: json['actualDischargeDate'] != null
          ? DateTime.tryParse(json['actualDischargeDate'].toString())
          : json['actual_discharge_date'] != null
              ? DateTime.tryParse(json['actual_discharge_date'].toString())
              : null,
      dischargeDestination: json['dischargeDestination']?.toString() ?? json['discharge_destination']?.toString(),
      dischargeCondition: json['dischargeCondition']?.toString() ?? json['discharge_condition']?.toString(),
      status: json['status']?.toString() ?? 'admitted',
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

class AdmissionSearchResult {
  final List<AdmissionModel> admissions;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  AdmissionSearchResult({
    required this.admissions,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory AdmissionSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    final page = pagination?['page'] as int? ?? 1;
    final limit = pagination?['limit'] as int? ?? 20;
    final total = pagination?['total'] as int? ?? 0;
    final pages = pagination?['pages'] as int? ?? 1;

    return AdmissionSearchResult(
      admissions: list.map((e) => AdmissionModel.fromJson(e as Map<String, dynamic>)).toList(),
      currentPage: page,
      totalPages: pages,
      total: total,
      limit: limit,
    );
  }
}
