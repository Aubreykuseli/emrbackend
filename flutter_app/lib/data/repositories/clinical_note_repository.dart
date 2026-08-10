import 'package:mustteach_emr/data/models/clinical_note_model.dart';

/// Direct-API repository, same design choice as AllergyRepository — no
/// offline-sync/Drift machinery. A student writing a note bedside is a
/// realistic offline scenario worth revisiting later, but the co-sign
/// workflow (two different people, two different sessions, a status
/// that must not silently fork) is exactly the kind of multi-actor state
/// machine that's hard to get right under an offline-merge model. Ship
/// online-first; convert the seam if offline authoring turns out to be
/// a hard requirement.
abstract class ClinicalNoteRepository {
  /// pendingMyCosign=true, or status filters, are passed via [status]/[pendingMyCosign].
  Future<List<ClinicalNoteModel>> getPatientNotes(
    String patientId, {
    String? status,
    bool pendingMyCosign = false,
    int page = 1,
    int limit = 50,
  });

  Future<List<ClinicalNoteModel>> getEncounterNotes(String encounterId, {int page = 1, int limit = 50});

  Future<ClinicalNoteModel> getNote(String noteId);

  /// Cross-patient queue — everything awaiting the requester's co-sign,
  /// across every patient/student. Backs the standalone Clinical Notes
  /// screen (reached from the sidebar, no patient pre-selected).
  Future<List<ClinicalNoteModel>> getPendingCosignQueue();

  /// ADDED: paginated, searchable, sortable list of notes across every
  /// patient — what the Clinical Notes screen's main table now pulls
  /// from by default, instead of requiring a patient to be selected.
  Future<ClinicalNoteSearchResult> searchNotes({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? noteType,
  });

  Future<ClinicalNoteModel> createDraft({
    required String patientId,
    required String encounterId,
    required String noteType,
    String? content,
    String? assessment,
    String? plan,
    String? subjective,
    String? objective,
  });

  Future<ClinicalNoteModel> updateDraft(
    String noteId, {
    String? content,
    String? assessment,
    String? plan,
    String? subjective,
    String? objective,
  });

  Future<ClinicalNoteModel> submit(String noteId);

  Future<ClinicalNoteModel> cosign(String noteId, {String? comment});

  Future<ClinicalNoteCommentModel> addComment(String noteId, String body);
}
