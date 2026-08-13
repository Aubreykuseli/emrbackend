class NursingAssessmentModel {
  final String id;
  final String patientId;
  final String assessmentType;
  final Map<String, dynamic> data;
  final DateTime assessmentDate;
  final String? assessedByName;

  NursingAssessmentModel({
    required this.id,
    required this.patientId,
    required this.assessmentType,
    required this.data,
    required this.assessmentDate,
    this.assessedByName,
  });

  factory NursingAssessmentModel.fromJson(Map<String, dynamic> json) {
    return NursingAssessmentModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      assessmentType: json['assessment_type']?.toString() ?? 'initial',
      data: json['assessment_data'] is Map ? Map<String, dynamic>.from(json['assessment_data'] as Map) : {},
      assessmentDate: DateTime.tryParse(json['assessment_date']?.toString() ?? '') ?? DateTime.now(),
      assessedByName: json['assessed_by_name']?.toString(),
    );
  }
}

class CarePlanModel {
  final String id;
  final String patientId;
  final String? diagnosis;
  final String interventions;
  final String expectedOutcomes;
  final String status;
  final DateTime? reviewDate;
  final DateTime createdDate;
  final String? createdByName;

  CarePlanModel({
    required this.id,
    required this.patientId,
    this.diagnosis,
    required this.interventions,
    required this.expectedOutcomes,
    required this.status,
    this.reviewDate,
    required this.createdDate,
    this.createdByName,
  });

  factory CarePlanModel.fromJson(Map<String, dynamic> json) {
    return CarePlanModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      diagnosis: json['diagnosis']?.toString(),
      interventions: json['interventions']?.toString() ?? '',
      expectedOutcomes: json['expected_outcomes']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      reviewDate: DateTime.tryParse(json['review_date']?.toString() ?? ''),
      createdDate: DateTime.tryParse(json['created_date']?.toString() ?? '') ?? DateTime.now(),
      createdByName: json['created_by_name']?.toString(),
    );
  }
}

class WoundCareModel {
  final String id;
  final String patientId;
  final String woundLocation;
  final String woundType;
  final String? woundColor;
  final String? drainage;
  final int? painScore;
  final String treatmentProvided;
  final DateTime? nextReviewDate;
  final DateTime assessmentDate;
  final String? assessedByName;

  WoundCareModel({
    required this.id,
    required this.patientId,
    required this.woundLocation,
    required this.woundType,
    this.woundColor,
    this.drainage,
    this.painScore,
    required this.treatmentProvided,
    this.nextReviewDate,
    required this.assessmentDate,
    this.assessedByName,
  });

  factory WoundCareModel.fromJson(Map<String, dynamic> json) {
    return WoundCareModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      woundLocation: json['wound_location']?.toString() ?? '',
      woundType: json['wound_type']?.toString() ?? '',
      woundColor: json['wound_color']?.toString(),
      drainage: json['drainage']?.toString(),
      painScore: json['pain_score'] is int ? json['pain_score'] as int : int.tryParse('${json['pain_score'] ?? ''}'),
      treatmentProvided: json['treatment_provided']?.toString() ?? '',
      nextReviewDate: DateTime.tryParse(json['next_review_date']?.toString() ?? ''),
      assessmentDate: DateTime.tryParse(json['assessment_date']?.toString() ?? '') ?? DateTime.now(),
      assessedByName: json['assessed_by_name']?.toString(),
    );
  }
}

class MedicationAdministrationModel {
  final String id;
  final String patientId;
  final String drugName;
  final String? dose;
  final String route;
  final DateTime administrationTime;
  final String? notes;
  final String status;
  final String? administeredByName;
  final String? verifiedByName;

  MedicationAdministrationModel({
    required this.id,
    required this.patientId,
    required this.drugName,
    this.dose,
    required this.route,
    required this.administrationTime,
    this.notes,
    required this.status,
    this.administeredByName,
    this.verifiedByName,
  });

  factory MedicationAdministrationModel.fromJson(Map<String, dynamic> json) {
    return MedicationAdministrationModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      drugName: json['drug_name']?.toString() ?? '',
      dose: json['dose']?.toString(),
      route: json['route']?.toString() ?? '',
      administrationTime: DateTime.tryParse(json['administration_time']?.toString() ?? '') ?? DateTime.now(),
      notes: json['notes']?.toString(),
      status: json['status']?.toString() ?? 'administered',
      administeredByName: json['administered_by_name']?.toString(),
      verifiedByName: json['verified_by_name']?.toString(),
    );
  }
}

/// ADDED alongside GET /api/nursing/all (listAllNursingRecords) — a
/// normalized shape covering a row from any of the four nursing record
/// types (assessment/care_plan/wound_care/mar), since the standalone
/// Nursing screen shows them together in one unified table rather than
/// one table per type.
class NursingRecordModel {
  final String id;
  final String recordType;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String summary;
  final DateTime? date;
  final String? recordedByName;
  final String? status;

  NursingRecordModel({
    required this.id,
    required this.recordType,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    required this.summary,
    this.date,
    this.recordedByName,
    this.status,
  });

  factory NursingRecordModel.fromJson(Map<String, dynamic> json) {
    return NursingRecordModel(
      id: json['id']?.toString() ?? '',
      recordType: json['recordType']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? '',
      patientName: json['patientName']?.toString(),
      hospitalNo: json['hospitalNo']?.toString(),
      summary: json['summary']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? ''),
      recordedByName: json['recordedByName']?.toString(),
      status: json['status']?.toString(),
    );
  }
}

/// Wraps a page of unified nursing records plus pagination, same shape
/// as PrescriptionSearchResult/ClinicalNoteSearchResult.
class NursingRecordSearchResult {
  final List<NursingRecordModel> records;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  NursingRecordSearchResult({
    required this.records,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory NursingRecordSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    return NursingRecordSearchResult(
      records: list.map((e) => NursingRecordModel.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      currentPage: pagination?['page'] as int? ?? 1,
      totalPages: pagination?['pages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? 0,
      limit: pagination?['limit'] as int? ?? 20,
    );
  }
}
