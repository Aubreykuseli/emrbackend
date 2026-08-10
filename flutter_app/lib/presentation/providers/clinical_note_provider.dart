import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/models/clinical_note_model.dart';
import 'package:mustteach_emr/data/repositories/clinical_note_repository.dart';
import 'package:mustteach_emr/data/repositories/clinical_note_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';

final clinicalNoteRepositoryProvider = Provider<ClinicalNoteRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ClinicalNoteRepositoryImpl(apiClient: apiClient);
});

class ClinicalNoteListState {
  final List<ClinicalNoteModel> notes;
  final bool isLoading;
  final String? error;

  const ClinicalNoteListState({this.notes = const [], this.isLoading = false, this.error});

  ClinicalNoteListState copyWith({List<ClinicalNoteModel>? notes, bool? isLoading, String? error, bool clearError = false}) {
    return ClinicalNoteListState(
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Keyed per-patient — the list screen for one patient's notes.
class ClinicalNoteListNotifier extends StateNotifier<ClinicalNoteListState> {
  final ClinicalNoteRepository _repository;
  final String patientId;

  ClinicalNoteListNotifier(this._repository, this.patientId) : super(const ClinicalNoteListState());

  Future<void> load({String? status, bool pendingMyCosign = false}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final notes = await _repository.getPatientNotes(patientId, status: status, pendingMyCosign: pendingMyCosign);
      state = state.copyWith(notes: notes, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final clinicalNoteListProvider =
    StateNotifierProvider.family<ClinicalNoteListNotifier, ClinicalNoteListState, String>((ref, patientId) {
  final repository = ref.watch(clinicalNoteRepositoryProvider);
  return ClinicalNoteListNotifier(repository, patientId);
});

/// Cross-patient "pending my co-sign" queue — not keyed by patient, one
/// instance shared by whoever's viewing the standalone Clinical Notes
/// screen.
class PendingCosignQueueNotifier extends StateNotifier<ClinicalNoteListState> {
  final ClinicalNoteRepository _repository;

  PendingCosignQueueNotifier(this._repository) : super(const ClinicalNoteListState());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final notes = await _repository.getPendingCosignQueue();
      state = state.copyWith(notes: notes, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final pendingCosignQueueProvider = StateNotifierProvider<PendingCosignQueueNotifier, ClinicalNoteListState>((ref) {
  final repository = ref.watch(clinicalNoteRepositoryProvider);
  return PendingCosignQueueNotifier(repository);
});

/// ADDED alongside GET /api/clinical-notes (searchNotes) — the state
/// backing the standalone Clinical Notes screen's main table, which now
/// shows every patient's notes by default instead of requiring one to
/// be selected first. Same shape as PrescriptionState/PrescriptionNotifier.
class ClinicalNoteSearchState {
  final bool isLoading;
  final String? error;
  final ClinicalNoteSearchResult? searchResult;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastStatus;
  final String? lastNoteType;

  ClinicalNoteSearchState({
    this.isLoading = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'created_at',
    this.lastOrderDir = 'desc',
    this.lastStatus,
    this.lastNoteType,
  });

  ClinicalNoteSearchState copyWith({
    bool? isLoading,
    String? error,
    ClinicalNoteSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastStatus,
    String? lastNoteType,
    bool clearLastQuery = false,
    bool clearLastStatus = false,
    bool clearLastNoteType = false,
  }) {
    return ClinicalNoteSearchState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastStatus: clearLastStatus ? null : lastStatus ?? this.lastStatus,
      lastNoteType: clearLastNoteType ? null : lastNoteType ?? this.lastNoteType,
    );
  }
}

class ClinicalNoteSearchNotifier extends StateNotifier<ClinicalNoteSearchState> {
  final ClinicalNoteRepository _repository;

  ClinicalNoteSearchNotifier(this._repository) : super(ClinicalNoteSearchState());

  Future<void> search({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? noteType,
  }) async {
    try {
      state = state.copyWith(
        isLoading: true,
        clearError: true,
        lastQuery: query,
        lastPage: page,
        lastLimit: limit,
        lastOrderBy: orderBy,
        lastOrderDir: orderDir,
        lastStatus: status,
        lastNoteType: noteType,
        clearLastQuery: query == null,
        clearLastStatus: status == null,
        clearLastNoteType: noteType == null,
      );
      final result = await _repository.searchNotes(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        status: status,
        noteType: noteType,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() => search(
        query: state.lastQuery,
        page: state.lastPage,
        limit: state.lastLimit,
        orderBy: state.lastOrderBy,
        orderDir: state.lastOrderDir,
        status: state.lastStatus,
        noteType: state.lastNoteType,
      );
}

final clinicalNoteSearchProvider = StateNotifierProvider<ClinicalNoteSearchNotifier, ClinicalNoteSearchState>((ref) {
  final repository = ref.watch(clinicalNoteRepositoryProvider);
  return ClinicalNoteSearchNotifier(repository);
});

class ClinicalNoteDetailState {
  final ClinicalNoteModel? note;
  final bool isLoading;
  final bool isSaving;
  final String? error;

  const ClinicalNoteDetailState({this.note, this.isLoading = false, this.isSaving = false, this.error});

  ClinicalNoteDetailState copyWith({
    ClinicalNoteModel? note,
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool clearError = false,
  }) {
    return ClinicalNoteDetailState(
      note: note ?? this.note,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Keyed per-note — a single note's detail/edit/comment/co-sign state.
class ClinicalNoteDetailNotifier extends StateNotifier<ClinicalNoteDetailState> {
  final ClinicalNoteRepository _repository;
  final String noteId;

  ClinicalNoteDetailNotifier(this._repository, this.noteId) : super(const ClinicalNoteDetailState());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final note = await _repository.getNote(noteId);
      state = state.copyWith(note: note, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> saveDraft({String? content, String? assessment, String? plan, String? subjective, String? objective}) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final note = await _repository.updateDraft(
        noteId,
        content: content,
        assessment: assessment,
        plan: plan,
        subjective: subjective,
        objective: objective,
      );
      state = state.copyWith(note: note, isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> submit() async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final note = await _repository.submit(noteId);
      state = state.copyWith(note: note, isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> cosign({String? comment}) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final note = await _repository.cosign(noteId, comment: comment);
      state = state.copyWith(note: note, isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> addComment(String body) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final comment = await _repository.addComment(noteId, body);
      final current = state.note;
      if (current != null) {
        state = state.copyWith(note: _withComment(current, comment), isSaving: false);
      } else {
        state = state.copyWith(isSaving: false);
      }
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  ClinicalNoteModel _withComment(ClinicalNoteModel note, ClinicalNoteCommentModel comment) {
    return ClinicalNoteModel(
      id: note.id,
      patientId: note.patientId,
      encounterId: note.encounterId,
      noteType: note.noteType,
      subjective: note.subjective,
      objective: note.objective,
      assessment: note.assessment,
      plan: note.plan,
      content: note.content,
      presentingComplaint: note.presentingComplaint,
      hpc: note.hpc,
      reviewOfSystems: note.reviewOfSystems,
      examinationFindings: note.examinationFindings,
      differentialDiagnosis: note.differentialDiagnosis,
      authorId: note.authorId,
      authorName: note.authorName,
      authorRole: note.authorRole,
      status: note.status,
      cosignedById: note.cosignedById,
      cosignedByName: note.cosignedByName,
      signedAt: note.signedAt,
      cosignComment: note.cosignComment,
      isAmended: note.isAmended,
      amendedAt: note.amendedAt,
      amendedByName: note.amendedByName,
      amendmentReason: note.amendmentReason,
      submittedAt: note.submittedAt,
      createdAt: note.createdAt,
      updatedAt: note.updatedAt,
      comments: [...note.comments, comment],
    );
  }
}

final clinicalNoteDetailProvider =
    StateNotifierProvider.family<ClinicalNoteDetailNotifier, ClinicalNoteDetailState, String>((ref, noteId) {
  final repository = ref.watch(clinicalNoteRepositoryProvider);
  return ClinicalNoteDetailNotifier(repository, noteId);
});
