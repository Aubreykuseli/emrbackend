/// Model for a patient enrolled in the dialysis/CKD program.
///
/// Mirrors the shape returned by GET /api/dialysis/patients and
/// GET /api/dialysis/patients/:id (see dialysis.controller.js's
/// `toDialysisPatientResponse`), following the same fromJson pattern as
/// AdmissionModel — accepts both the camelCase API shape and a raw
/// snake_case row as a fallback.
class DialysisPatientModel {
  final String dialysisPatientId;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String? sex;
  final String ckdStage;
  final DateTime? dialysisStartDate;
  final String? accessType;
  final String? accessSite;
  final double? targetWeightKg;
  final String? dialysisFrequency;
  final bool isActive;
  final String? registeredBy;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DialysisPatientModel({
    required this.dialysisPatientId,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    this.sex,
    required this.ckdStage,
    this.dialysisStartDate,
    this.accessType,
    this.accessSite,
    this.targetWeightKg,
    this.dialysisFrequency,
    this.isActive = true,
    this.registeredBy,
    required this.createdAt,
    this.updatedAt,
  });

  factory DialysisPatientModel.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return DialysisPatientModel(
      dialysisPatientId: json['dialysisPatientId']?.toString() ?? json['id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? json['patient_id']?.toString() ?? '',
      patientName: json['patientName']?.toString(),
      hospitalNo: json['hospitalNo']?.toString() ?? json['hospital_no']?.toString(),
      sex: json['sex']?.toString(),
      ckdStage: json['ckdStage']?.toString() ?? json['ckd_stage']?.toString() ?? '5',
      dialysisStartDate: json['dialysisStartDate'] != null
          ? DateTime.tryParse(json['dialysisStartDate'].toString())
          : json['dialysis_start_date'] != null
              ? DateTime.tryParse(json['dialysis_start_date'].toString())
              : null,
      accessType: json['accessType']?.toString() ?? json['access_type']?.toString(),
      accessSite: json['accessSite']?.toString() ?? json['access_site']?.toString(),
      targetWeightKg: parseDouble(json['targetWeightKg'] ?? json['target_weight_kg']),
      dialysisFrequency: json['dialysisFrequency']?.toString() ?? json['dialysis_frequency']?.toString(),
      isActive: (json['isActive'] ?? json['is_active'] ?? true) == true,
      registeredBy: json['registeredBy']?.toString() ?? json['registered_by']?.toString(),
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
    );
  }

  /// Display label for [patientName], falling back the same way the
  /// admissions/patients tables do when the joined patient record is
  /// missing a name.
  String get displayName => (patientName != null && patientName!.trim().isNotEmpty)
      ? patientName!
      : 'Unknown';
}

class DialysisPatientSearchResult {
  final List<DialysisPatientModel> patients;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  DialysisPatientSearchResult({
    required this.patients,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory DialysisPatientSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    final page = pagination?['page'] as int? ?? 1;
    final limit = pagination?['limit'] as int? ?? 20;
    final total = pagination?['total'] as int? ?? 0;
    final pages = pagination?['pages'] as int? ?? 1;

    return DialysisPatientSearchResult(
      patients: list
          .map((e) => DialysisPatientModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentPage: page,
      totalPages: pages,
      total: total,
      limit: limit,
    );
  }
}
