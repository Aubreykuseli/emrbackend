import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/models/nursing_model.dart';
import 'package:mustteach_emr/data/repositories/nursing_repository.dart';
import 'package:mustteach_emr/data/repositories/nursing_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';

class NursingState {
  final String? selectedPatientId;
  final String? selectedPatientLabel;

  final bool isLoading;
  final bool isSaving;
  final String? error;

  final List<NursingAssessmentModel> assessments;
  final CarePlanModel? activeCarePlan;
  final List<WoundCareModel> woundCareHistory;
  final List<MedicationAdministrationModel> marRecords;

  NursingState({
    this.selectedPatientId,
    this.selectedPatientLabel,
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.assessments = const [],
    this.activeCarePlan,
    this.woundCareHistory = const [],
    this.marRecords = const [],
  });

  NursingState copyWith({
    String? selectedPatientId,
    String? selectedPatientLabel,
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool clearError = false,
    List<NursingAssessmentModel>? assessments,
    CarePlanModel? activeCarePlan,
    bool clearActiveCarePlan = false,
    List<WoundCareModel>? woundCareHistory,
    List<MedicationAdministrationModel>? marRecords,
  }) {
    return NursingState(
      selectedPatientId: selectedPatientId ?? this.selectedPatientId,
      selectedPatientLabel: selectedPatientLabel ?? this.selectedPatientLabel,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      assessments: assessments ?? this.assessments,
      activeCarePlan: clearActiveCarePlan ? null : activeCarePlan ?? this.activeCarePlan,
      woundCareHistory: woundCareHistory ?? this.woundCareHistory,
      marRecords: marRecords ?? this.marRecords,
    );
  }
}

class NursingNotifier extends StateNotifier<NursingState> {
  final NursingRepository _repository;

  NursingNotifier(this._repository) : super(NursingState());

  void selectPatient(String patientId, String patientLabel) {
    state = NursingState(selectedPatientId: patientId, selectedPatientLabel: patientLabel);
    loadAllForPatient();
  }

  void clearPatient() {
    state = NursingState();
  }

  Future<void> loadAllForPatient() async {
    final patientId = state.selectedPatientId;
    if (patientId == null) return;
    try {
      state = state.copyWith(isLoading: true, clearError: true);
      final results = await Future.wait([
        _repository.getAssessments(patientId),
        _repository.getActiveCarePlan(patientId),
        _repository.getWoundCareHistory(patientId),
        _repository.getMedicationAdministrationRecords(patientId),
      ]);
      state = state.copyWith(
        isLoading: false,
        assessments: results[0] as List<NursingAssessmentModel>,
        activeCarePlan: results[1] as CarePlanModel?,
        clearActiveCarePlan: results[1] == null,
        woundCareHistory: results[2] as List<WoundCareModel>,
        marRecords: results[3] as List<MedicationAdministrationModel>,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> createAssessment({
    required String assessmentType,
    String? consciousnessLevel,
    String? mobilityStatus,
    String? nutritionalStatus,
    String? skinIntegrity,
    int? painLevel,
    String? notes,
  }) async {
    final patientId = state.selectedPatientId;
    if (patientId == null) return false;
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.createAssessment(
        patientId: patientId,
        assessmentType: assessmentType,
        consciousnessLevel: consciousnessLevel,
        mobilityStatus: mobilityStatus,
        nutritionalStatus: nutritionalStatus,
        skinIntegrity: skinIntegrity,
        painLevel: painLevel,
        notes: notes,
      );
      state = state.copyWith(isSaving: false);
      await loadAllForPatient();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> createCarePlan({
    String? diagnosis,
    required String interventions,
    required String expectedOutcomes,
    String? reviewDate,
  }) async {
    final patientId = state.selectedPatientId;
    if (patientId == null) return false;
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.createCarePlan(
        patientId: patientId,
        diagnosis: diagnosis,
        interventions: interventions,
        expectedOutcomes: expectedOutcomes,
        reviewDate: reviewDate,
      );
      state = state.copyWith(isSaving: false);
      await loadAllForPatient();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> updateCarePlanStatus(String carePlanId, String status) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.updateCarePlan(carePlanId, status: status);
      state = state.copyWith(isSaving: false);
      await loadAllForPatient();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> recordWoundCare({
    required String woundLocation,
    required String woundType,
    double? length,
    double? width,
    double? depth,
    String? woundColor,
    String? drainage,
    int? painScore,
    required String treatmentProvided,
    String? nextReviewDate,
  }) async {
    final patientId = state.selectedPatientId;
    if (patientId == null) return false;
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.recordWoundCare(
        patientId: patientId,
        woundLocation: woundLocation,
        woundType: woundType,
        length: length,
        width: width,
        depth: depth,
        woundColor: woundColor,
        drainage: drainage,
        painScore: painScore,
        treatmentProvided: treatmentProvided,
        nextReviewDate: nextReviewDate,
      );
      state = state.copyWith(isSaving: false);
      await loadAllForPatient();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> recordMedicationAdministration({
    String? prescriptionId,
    required String drugName,
    required String dose,
    required String route,
    required String timeAdministered,
    String? notes,
  }) async {
    final patientId = state.selectedPatientId;
    if (patientId == null) return false;
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.recordMedicationAdministration(
        patientId: patientId,
        prescriptionId: prescriptionId,
        drugName: drugName,
        dose: dose,
        route: route,
        timeAdministered: timeAdministered,
        notes: notes,
      );
      state = state.copyWith(isSaving: false);
      await loadAllForPatient();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> verifyMedicationAdministration(String marId) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.verifyMedicationAdministration(marId);
      state = state.copyWith(isSaving: false);
      await loadAllForPatient();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final nursingRepositoryProvider = Provider<NursingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return NursingRepositoryImpl(apiClient: apiClient);
});

final nursingProvider = StateNotifierProvider<NursingNotifier, NursingState>((ref) {
  final repo = ref.watch(nursingRepositoryProvider);
  return NursingNotifier(repo);
});

/// ADDED alongside GET /api/nursing/all (searchAll) — the state backing
/// the standalone Nursing screen's unified table, which now shows every
/// patient's nursing records (across all four record types) by default
/// instead of requiring a patient to be selected first. Kept separate
/// from NursingState/NursingNotifier above, which still back the
/// per-patient create-record dialogs. Same shape as
/// ClinicalNoteSearchState/PrescriptionState.
class NursingSearchState {
  final bool isLoading;
  final String? error;
  final NursingRecordSearchResult? searchResult;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderDir;
  final String? lastRecordType;

  NursingSearchState({
    this.isLoading = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderDir = 'desc',
    this.lastRecordType,
  });

  NursingSearchState copyWith({
    bool? isLoading,
    String? error,
    NursingRecordSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderDir,
    String? lastRecordType,
    bool clearLastQuery = false,
    bool clearLastRecordType = false,
  }) {
    return NursingSearchState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastRecordType: clearLastRecordType ? null : lastRecordType ?? this.lastRecordType,
    );
  }
}

class NursingSearchNotifier extends StateNotifier<NursingSearchState> {
  final NursingRepository _repository;

  NursingSearchNotifier(this._repository) : super(NursingSearchState());

  Future<void> search({
    String? query,
    int page = 1,
    int limit = 20,
    String orderDir = 'desc',
    String? recordType,
  }) async {
    try {
      state = state.copyWith(
        isLoading: true,
        clearError: true,
        lastQuery: query,
        lastPage: page,
        lastLimit: limit,
        lastOrderDir: orderDir,
        lastRecordType: recordType,
        clearLastQuery: query == null,
        clearLastRecordType: recordType == null,
      );
      final result = await _repository.searchAll(
        search: query,
        page: page,
        limit: limit,
        orderDir: orderDir,
        recordType: recordType,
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
        orderDir: state.lastOrderDir,
        recordType: state.lastRecordType,
      );
}

final nursingSearchProvider = StateNotifierProvider<NursingSearchNotifier, NursingSearchState>((ref) {
  final repo = ref.watch(nursingRepositoryProvider);
  return NursingSearchNotifier(repo);
});
