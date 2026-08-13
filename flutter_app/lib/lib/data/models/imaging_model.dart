class ImagingRequestModel {
  final String id;
  final String patientId;
  final String? encounterId;
  final String modality;
  final String bodyPart;
  final String? clinicalIndication;
  final String priority;
  final bool isPregnant;
  final bool contrastRequired;
  final bool contrastAllergy;
  final String status;
  final String? requestedByName;
  final DateTime requestedAt;

  // Only populated by the cross-patient list endpoint (GET
  // /imaging/requests), which joins patient info since that view isn't
  // scoped to a single already-known patient — same pattern as
  // ClinicalNoteModel's queuePatientName/queuePatientHospitalNo.
  final String? queuePatientName;
  final String? queuePatientHospitalNo;

  ImagingRequestModel({
    required this.id,
    required this.patientId,
    this.encounterId,
    required this.modality,
    required this.bodyPart,
    this.clinicalIndication,
    required this.priority,
    this.isPregnant = false,
    this.contrastRequired = false,
    this.contrastAllergy = false,
    required this.status,
    this.requestedByName,
    required this.requestedAt,
    this.queuePatientName,
    this.queuePatientHospitalNo,
  });

  factory ImagingRequestModel.fromJson(Map<String, dynamic> json) {
    String? requestedByName;
    final profiles = json['profiles'];
    if (profiles is Map) requestedByName = profiles['full_name']?.toString();

    final patient = json['patient'];
    String? queuePatientName;
    String? queuePatientHospitalNo;
    if (patient is Map) {
      queuePatientName = [patient['first_name'], patient['last_name']]
          .where((p) => p != null && p.toString().isNotEmpty)
          .join(' ');
      queuePatientHospitalNo = patient['hospital_no']?.toString();
    }

    return ImagingRequestModel(
      id: json['id']?.toString() ?? json['requestId']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? json['patientId']?.toString() ?? '',
      encounterId: json['encounter_id']?.toString(),
      modality: json['modality']?.toString() ?? json['modalityType']?.toString() ?? '',
      bodyPart: json['body_part']?.toString() ?? json['bodyPart']?.toString() ?? '',
      clinicalIndication: json['clinical_indication']?.toString(),
      priority: json['priority']?.toString() ?? 'routine',
      isPregnant: json['is_pregnant'] == true,
      contrastRequired: json['contrast_required'] == true,
      contrastAllergy: json['contrast_allergy'] == true,
      status: json['status']?.toString() ?? 'requested',
      requestedByName: requestedByName,
      requestedAt: DateTime.tryParse((json['requested_at'] ?? json['requestedAt'])?.toString() ?? '') ?? DateTime.now(),
      queuePatientName: (queuePatientName?.isEmpty ?? true) ? null : queuePatientName,
      queuePatientHospitalNo: queuePatientHospitalNo,
    );
  }
}

/// ADDED alongside GET /api/imaging/requests (listImagingRequests) —
/// wraps a page of results plus pagination, same shape as
/// PrescriptionSearchResult/ClinicalNoteSearchResult.
class ImagingRequestSearchResult {
  final List<ImagingRequestModel> requests;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  ImagingRequestSearchResult({
    required this.requests,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory ImagingRequestSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    return ImagingRequestSearchResult(
      requests: list.map((e) => ImagingRequestModel.fromJson(e as Map<String, dynamic>)).toList(),
      currentPage: pagination?['page'] as int? ?? 1,
      totalPages: pagination?['pages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? 0,
      limit: pagination?['limit'] as int? ?? 20,
    );
  }
}

class ImagingSafetyRisk {
  final String type;
  final String message;

  ImagingSafetyRisk({required this.type, required this.message});

  factory ImagingSafetyRisk.fromJson(Map<String, dynamic> json) {
    return ImagingSafetyRisk(
      type: json['type']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
    );
  }
}

class ImagingResultModel {
  final String id;
  final String requestId;
  final String patientId;
  final String? findings;
  final String? impressions;
  final String? recommendations;
  final bool isAbnormal;
  final bool isCritical;
  final String status;
  final String? reportedByName;
  final DateTime? signedAt;

  ImagingResultModel({
    required this.id,
    required this.requestId,
    required this.patientId,
    this.findings,
    this.impressions,
    this.recommendations,
    this.isAbnormal = false,
    this.isCritical = false,
    required this.status,
    this.reportedByName,
    this.signedAt,
  });

  factory ImagingResultModel.fromJson(Map<String, dynamic> json) {
    String? reportedByName;
    final profiles = json['profiles'];
    if (profiles is Map) reportedByName = profiles['full_name']?.toString();

    return ImagingResultModel(
      id: json['id']?.toString() ?? json['resultId']?.toString() ?? '',
      requestId: json['request_id']?.toString() ?? json['requestId']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? json['patientId']?.toString() ?? '',
      findings: json['findings']?.toString(),
      impressions: json['impressions']?.toString(),
      recommendations: json['recommendations']?.toString(),
      isAbnormal: json['is_abnormal'] == true || json['isAbnormal'] == true,
      isCritical: json['is_critical'] == true || json['isCritical'] == true,
      status: json['status']?.toString() ?? 'reported',
      reportedByName: reportedByName,
      signedAt: DateTime.tryParse((json['signed_at'] ?? json['signedAt'])?.toString() ?? ''),
    );
  }
}
