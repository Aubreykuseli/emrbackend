/// Incident model — mirrors the `incidents` table shape returned by
/// incidents.controller.js (see reportIncident/listIncidents/getIncident's
/// .select() calls). Unlike TheatreBookingModel, the backend here returns
/// raw snake_case column names directly (no toBookingSummary()-style
/// camelCase mapper), so fromJson reads snake_case as the primary source
/// with a camelCase fallback for forward-compatibility. incidentType and
/// severity intentionally match incidents.controller.js's own
/// validTypes/validSeverities lists (see incidentSchema in
/// validators.js, which was fixed to match this same domain during the
/// incidents screen build-out) rather than a generic incident taxonomy.
class IncidentModel {
  final String incidentId;
  final String? patientId;
  final String? patientName;
  final String? hospitalNo;
  final String? encounterId;
  final DateTime incidentDate;
  final String incidentType;
  final String description;
  final String? immediateAction;
  final String severity;
  final String status;
  final String? reportedBy;
  final String? reportedByName;
  final DateTime? reportedAt;
  final String? reviewedBy;
  final String? reviewNotes;
  final String? rootCause;
  final String? correctiveAction;
  final DateTime? closedAt;

  IncidentModel({
    required this.incidentId,
    this.patientId,
    this.patientName,
    this.hospitalNo,
    this.encounterId,
    required this.incidentDate,
    required this.incidentType,
    required this.description,
    this.immediateAction,
    this.severity = 'no_harm',
    this.status = 'reported',
    this.reportedBy,
    this.reportedByName,
    this.reportedAt,
    this.reviewedBy,
    this.reviewNotes,
    this.rootCause,
    this.correctiveAction,
    this.closedAt,
  });

  factory IncidentModel.fromJson(Map<String, dynamic> json) {
    final patient = json['patients'] as Map<String, dynamic>?;
    final reporterProfile = json['profiles'] as Map<String, dynamic>?;

    String? patientName;
    if (patient != null) {
      final first = (patient['first_name'] ?? '').toString();
      final last = (patient['last_name'] ?? '').toString();
      final full = [first, last].where((s) => s.isNotEmpty).join(' ');
      patientName = full.isEmpty ? null : full;
    }

    return IncidentModel(
      incidentId: (json['id'] ?? json['incidentId'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'])?.toString(),
      patientName: patientName,
      hospitalNo: patient?['hospital_no']?.toString(),
      encounterId: (json['encounter_id'] ?? json['encounterId'])?.toString(),
      incidentDate: DateTime.tryParse((json['incident_date'] ?? json['incidentDate'] ?? '').toString()) ??
          DateTime.now(),
      incidentType: (json['incident_type'] ?? json['incidentType'] ?? 'other').toString(),
      description: (json['description'] ?? '').toString(),
      immediateAction: (json['immediate_action'] ?? json['immediateAction'])?.toString(),
      severity: (json['severity'] ?? 'no_harm').toString(),
      status: (json['status'] ?? 'reported').toString(),
      reportedBy: (json['reported_by'] ?? json['reportedBy'])?.toString(),
      reportedByName: reporterProfile?['full_name']?.toString(),
      reportedAt: DateTime.tryParse((json['reported_at'] ?? json['reportedAt'] ?? '').toString()),
      reviewedBy: (json['reviewed_by'] ?? json['reviewedBy'])?.toString(),
      reviewNotes: (json['review_notes'] ?? json['reviewNotes'])?.toString(),
      rootCause: (json['root_cause'] ?? json['rootCause'])?.toString(),
      correctiveAction: (json['corrective_action'] ?? json['correctiveAction'])?.toString(),
      closedAt: DateTime.tryParse((json['closed_at'] ?? json['closedAt'] ?? '').toString()),
    );
  }
}

class IncidentSearchResult {
  final List<IncidentModel> incidents;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  IncidentSearchResult({
    required this.incidents,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory IncidentSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    return IncidentSearchResult(
      incidents: list.map((e) => IncidentModel.fromJson(e as Map<String, dynamic>)).toList(),
      // Backend sends both currentPage/totalPages and page/pages (see
      // incidents.controller.js listIncidents) — read either shape so
      // this keeps working if one of the two is ever dropped.
      currentPage: (pagination?['currentPage'] ?? pagination?['page']) as int? ?? 1,
      totalPages: (pagination?['totalPages'] ?? pagination?['pages']) as int? ?? 1,
      total: pagination?['total'] as int? ?? 0,
      limit: pagination?['limit'] as int? ?? 20,
    );
  }
}
