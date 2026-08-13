import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/imaging_model.dart';
import 'package:mustteach_emr/data/repositories/imaging_repository.dart';
import 'package:mustteach_emr/data/repositories/imaging_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';

/// Result of a create/update-request call that can be blocked by the
/// server-side imaging safety gate (see imaging.controller.js's
/// enforceImagingSafetyGate). `needsAcknowledgment` is a real, distinct
/// outcome from a generic failure — the UI must show the specific risks
/// and let the clinician either back out or explicitly override with a
/// reason, not just surface a toast.
enum ImagingSaveOutcome { success, needsAcknowledgment, failure }

class ImagingSaveResult {
  final ImagingSaveOutcome outcome;
  final List<ImagingSafetyRisk> risks;
  final String? errorMessage;

  ImagingSaveResult.success()
      : outcome = ImagingSaveOutcome.success,
        risks = const [],
        errorMessage = null;

  ImagingSaveResult.needsAcknowledgment(this.risks)
      : outcome = ImagingSaveOutcome.needsAcknowledgment,
        errorMessage = null;

  ImagingSaveResult.failure(this.errorMessage)
      : outcome = ImagingSaveOutcome.failure,
        risks = const [];
}

/// REBUILT: this used to be keyed around a single persistently-selected
/// patient (selectPatient/clearPatient/loadRequests), matching the old
/// screen which required picking a patient before showing anything.
/// The Imaging screen now shows every patient's requests by default
/// (searchResult below, backed by GET /api/imaging/requests), so
/// create/report/sign actions take the patient explicitly instead of
/// reading it off a screen-level selection.
class ImagingState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final ImagingRequestSearchResult? searchResult;
  // requestId -> result (only populated once fetched, e.g. when a row is expanded)
  final Map<String, ImagingResultModel?> resultsByRequestId;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastStatus;
  final String? lastPriority;
  final String? lastModality;

  ImagingState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.resultsByRequestId = const {},
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'requested_at',
    this.lastOrderDir = 'desc',
    this.lastStatus,
    this.lastPriority,
    this.lastModality,
  });

  ImagingState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool clearError = false,
    ImagingRequestSearchResult? searchResult,
    Map<String, ImagingResultModel?>? resultsByRequestId,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastStatus,
    String? lastPriority,
    String? lastModality,
    bool clearLastQuery = false,
    bool clearLastStatus = false,
    bool clearLastPriority = false,
    bool clearLastModality = false,
  }) {
    return ImagingState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      resultsByRequestId: resultsByRequestId ?? this.resultsByRequestId,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastStatus: clearLastStatus ? null : lastStatus ?? this.lastStatus,
      lastPriority: clearLastPriority ? null : lastPriority ?? this.lastPriority,
      lastModality: clearLastModality ? null : lastModality ?? this.lastModality,
    );
  }
}

class ImagingNotifier extends StateNotifier<ImagingState> {
  final ImagingRepository _repository;

  ImagingNotifier(this._repository) : super(ImagingState());

  Future<void> search({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'requested_at',
    String orderDir = 'desc',
    String? status,
    String? priority,
    String? modality,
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
        lastPriority: priority,
        lastModality: modality,
        clearLastQuery: query == null,
        clearLastStatus: status == null,
        clearLastPriority: priority == null,
        clearLastModality: modality == null,
      );
      final result = await _repository.searchRequests(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        status: status,
        priority: priority,
        modality: modality,
      );
      state = state.copyWith(isLoading: false, searchResult: result, resultsByRequestId: {});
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
        priority: state.lastPriority,
        modality: state.lastModality,
      );

  Future<void> loadResultFor(String requestId) async {
    try {
      final result = await _repository.getResultForRequest(requestId);
      state = state.copyWith(
        resultsByRequestId: {...state.resultsByRequestId, requestId: result},
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// See ImagingSaveResult's doc comment — this is not swallowed into a
  /// generic error the way most create/update flows in this app are,
  /// because "needs acknowledgment" is an outcome the UI must actively
  /// handle (show the specific risks, let the clinician override with a
  /// reason), not just display as a failure toast.
  Future<ImagingSaveResult> createRequest({
    required String patientId,
    required String modalityType,
    required String bodyPart,
    String? clinicalIndication,
    String priority = 'routine',
    bool? isPregnant,
    bool contrastRequired = false,
    bool contrastAllergy = false,
    bool acknowledgeRisk = false,
    String? riskAcknowledgmentReason,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.createRequest(
        patientId: patientId,
        modalityType: modalityType,
        bodyPart: bodyPart,
        clinicalIndication: clinicalIndication,
        priority: priority,
        isPregnant: isPregnant,
        contrastRequired: contrastRequired,
        contrastAllergy: contrastAllergy,
        acknowledgeRisk: acknowledgeRisk,
        riskAcknowledgmentReason: riskAcknowledgmentReason,
      );
      state = state.copyWith(isSaving: false);
      await refresh();
      return ImagingSaveResult.success();
    } on ConflictException catch (e) {
      state = state.copyWith(isSaving: false);
      if (e.code == 'IMAGING_SAFETY_ACKNOWLEDGMENT_REQUIRED' && e.details?['risks'] is List) {
        final risks = (e.details!['risks'] as List)
            .map((r) => ImagingSafetyRisk.fromJson(Map<String, dynamic>.from(r as Map)))
            .toList();
        return ImagingSaveResult.needsAcknowledgment(risks);
      }
      state = state.copyWith(error: e.message);
      return ImagingSaveResult.failure(e.message);
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return ImagingSaveResult.failure(e.toString());
    }
  }

  Future<bool> createResult({
    required String requestId,
    required String patientId,
    String? findings,
    String? impressions,
    String? recommendations,
    bool isAbnormal = false,
    bool isCritical = false,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.createResult(
        requestId: requestId,
        patientId: patientId,
        findings: findings,
        impressions: impressions,
        recommendations: recommendations,
        isAbnormal: isAbnormal,
        isCritical: isCritical,
      );
      state = state.copyWith(isSaving: false);
      await refresh();
      await loadResultFor(requestId);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> signResult(String resultId, String requestId) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.signResult(resultId);
      state = state.copyWith(isSaving: false);
      await loadResultFor(requestId);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final imagingRepositoryProvider = Provider<ImagingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ImagingRepositoryImpl(apiClient: apiClient);
});

final imagingProvider = StateNotifierProvider<ImagingNotifier, ImagingState>((ref) {
  final repo = ref.watch(imagingRepositoryProvider);
  return ImagingNotifier(repo);
});
