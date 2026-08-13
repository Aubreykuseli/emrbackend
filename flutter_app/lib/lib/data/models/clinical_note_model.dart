/// A clinical note, matching the (pre-existing) SOAP-style
/// `clinical_notes` table plus the draft/submit/co-sign workflow columns
/// added on top of it.
///
/// Status lifecycle:
///   draft -> pending_cosign -> cosigned   (author_role == 'student')
///   draft -> final                        (every other author role)
class ClinicalNoteModel {
  final String id;
  final String patientId;
  final String encounterId;
  final String noteType;
  final String? subjective;
  final String? objective;
  final String? assessment;
  final String? plan;
  final String? content;
  final String? presentingComplaint;
  final String? hpc;
  final String? reviewOfSystems;
  final String? examinationFindings;
  final String? differentialDiagnosis;

  final String authorId;
  final String? authorName;
  final String authorRole;
  final String status; // draft | pending_cosign | cosigned | final

  final String? cosignedById;
  final String? cosignedByName;
  final DateTime? signedAt;
  final String? cosignComment;

  final bool isAmended;
  final DateTime? amendedAt;
  final String? amendedByName;
  final String? amendmentReason;

  final DateTime? submittedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Only populated by the cross-patient pending-cosign queue endpoint
  // (GET /clinical-notes/pending-cosign), which joins patient info since
  // that view isn't scoped to a single already-known patient.
  final String? queuePatientName;
  final String? queuePatientHospitalNo;

  final List<ClinicalNoteCommentModel> comments;

  const ClinicalNoteModel({
    required this.id,
    required this.patientId,
    required this.encounterId,
    required this.noteType,
    this.subjective,
    this.objective,
    this.assessment,
    this.plan,
    this.content,
    this.presentingComplaint,
    this.hpc,
    this.reviewOfSystems,
    this.examinationFindings,
    this.differentialDiagnosis,
    required this.authorId,
    this.authorName,
    required this.authorRole,
    this.status = 'draft',
    this.cosignedById,
    this.cosignedByName,
    this.signedAt,
    this.cosignComment,
    this.isAmended = false,
    this.amendedAt,
    this.amendedByName,
    this.amendmentReason,
    this.submittedAt,
    required this.createdAt,
    this.updatedAt,
    this.queuePatientName,
    this.queuePatientHospitalNo,
    this.comments = const [],
  });

  bool get isDraft => status == 'draft';
  bool get isPendingCosign => status == 'pending_cosign';
  bool get isFinalized => status == 'cosigned' || status == 'final';
  bool get requiresCosign => authorRole == 'student';

  /// The best single block of text to show in a preview/list — prefers
  /// the free-text `content` field, falls back to assessment+plan (the
  /// most clinically load-bearing SOAP fields) if content wasn't used.
  String get preview {
    if (content != null && content!.trim().isNotEmpty) return content!.trim();
    final parts = [assessment, plan].where((p) => p != null && p.trim().isNotEmpty);
    if (parts.isNotEmpty) return parts.join(' — ');
    return '';
  }

  factory ClinicalNoteModel.fromJson(Map<String, dynamic> json) {
    final authorJson = json['authored_by'];
    final cosignerJson = json['co_signed_by'];
    final amenderJson = json['amended_by'];

    String? nameOf(dynamic v) => (v is Map) ? v['full_name']?.toString() : null;
    String? idOf(dynamic v) => (v is Map) ? v['id']?.toString() : v?.toString();
    String? roleOf(dynamic v) => (v is Map) ? v['role']?.toString() : null;

    return ClinicalNoteModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      encounterId: json['encounter_id']?.toString() ?? '',
      noteType: json['note_type']?.toString() ?? 'progress_note',
      subjective: json['subjective']?.toString(),
      objective: json['objective']?.toString(),
      assessment: json['assessment']?.toString(),
      plan: json['plan']?.toString(),
      content: json['content']?.toString(),
      presentingComplaint: json['presenting_complaint']?.toString(),
      hpc: json['hpc']?.toString(),
      reviewOfSystems: json['review_of_systems']?.toString(),
      examinationFindings: json['examination_findings']?.toString(),
      differentialDiagnosis: json['differential_diagnosis']?.toString(),
      authorId: idOf(authorJson) ?? json['authored_by']?.toString() ?? '',
      authorName: nameOf(authorJson),
      authorRole: json['author_role']?.toString() ?? roleOf(authorJson) ?? '',
      status: json['status']?.toString() ?? 'draft',
      cosignedById: idOf(cosignerJson),
      cosignedByName: nameOf(cosignerJson),
      signedAt: json['signed_at'] != null ? DateTime.tryParse(json['signed_at'].toString()) : null,
      cosignComment: json['cosign_comment']?.toString(),
      isAmended: json['is_amended'] == true,
      amendedAt: json['amended_at'] != null ? DateTime.tryParse(json['amended_at'].toString()) : null,
      amendedByName: nameOf(amenderJson),
      amendmentReason: json['amendment_reason']?.toString(),
      submittedAt: json['submitted_at'] != null ? DateTime.tryParse(json['submitted_at'].toString()) : null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
      queuePatientName: (json['patient'] is Map)
          ? [json['patient']['first_name'], json['patient']['last_name']]
              .where((p) => p != null && p.toString().isNotEmpty)
              .join(' ')
          : null,
      queuePatientHospitalNo: (json['patient'] is Map) ? json['patient']['hospital_no']?.toString() : null,
      comments: ((json['comments'] as List?) ?? const [])
          .whereType<Map>()
          .map((c) => ClinicalNoteCommentModel.fromJson(Map<String, dynamic>.from(c)))
          .toList(),
    );
  }
}

/// ADDED alongside GET /api/clinical-notes (listNotes) — wraps a page of
/// results plus pagination, same shape as PrescriptionSearchResult.
class ClinicalNoteSearchResult {
  final List<ClinicalNoteModel> notes;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  ClinicalNoteSearchResult({
    required this.notes,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory ClinicalNoteSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    return ClinicalNoteSearchResult(
      notes: list.map((e) => ClinicalNoteModel.fromJson(e as Map<String, dynamic>)).toList(),
      currentPage: pagination?['page'] as int? ?? 1,
      totalPages: pagination?['pages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? 0,
      limit: pagination?['limit'] as int? ?? 20,
    );
  }
}

class ClinicalNoteCommentModel {
  final String id;
  final String body;
  final String? authorName;
  final String? authorRole;
  final DateTime createdAt;

  const ClinicalNoteCommentModel({
    required this.id,
    required this.body,
    this.authorName,
    this.authorRole,
    required this.createdAt,
  });

  factory ClinicalNoteCommentModel.fromJson(Map<String, dynamic> json) {
    final author = json['author'];
    return ClinicalNoteCommentModel(
      id: json['id']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      authorName: (author is Map) ? author['full_name']?.toString() : null,
      authorRole: (author is Map) ? author['role']?.toString() : null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

/// The nine note_type values the backend enum accepts (public.note_type).
const kClinicalNoteTypes = [
  'history_physical',
  'admission_note',
  'progress_note',
  'consultation_note',
  'procedure_note',
  'discharge_summary',
  'nursing_note',
  'handover_note',
  'anesthesia_note',
  'theatre_note',
  'icu_note',
  'emergency_note',
];
