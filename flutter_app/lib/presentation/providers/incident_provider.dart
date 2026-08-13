import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/repositories/incident_repository.dart';
import 'package:mustteach_emr/data/repositories/incident_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/data/models/incident_model.dart';

class IncidentState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final IncidentSearchResult? searchResult;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastIncidentType;
  final String? lastSeverity;
  final String? lastStatus;

  IncidentState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'incident_date',
    this.lastOrderDir = 'desc',
    this.lastIncidentType,
    this.lastSeverity,
    this.lastStatus,
  });

  IncidentState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    IncidentSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastIncidentType,
    String? lastSeverity,
    String? lastStatus,
    bool clearLastQuery = false,
    bool clearLastIncidentType = false,
    bool clearLastSeverity = false,
    bool clearLastStatus = false,
  }) {
    return IncidentState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastIncidentType: clearLastIncidentType ? null : lastIncidentType ?? this.lastIncidentType,
      lastSeverity: clearLastSeverity ? null : lastSeverity ?? this.lastSeverity,
      lastStatus: clearLastStatus ? null : lastStatus ?? this.lastStatus,
    );
  }
}

class IncidentNotifier extends StateNotifier<IncidentState> {
  final IncidentRepository _repository;

  IncidentNotifier(this._repository) : super(IncidentState());

  Future<void> searchIncidents({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'incident_date',
    String orderDir = 'desc',
    String? incidentType,
    String? severity,
    String? status,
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
        lastIncidentType: incidentType,
        lastSeverity: severity,
        lastStatus: status,
        clearLastQuery: query == null,
        clearLastIncidentType: incidentType == null,
        clearLastSeverity: severity == null,
        clearLastStatus: status == null,
      );
      final result = await _repository.searchIncidents(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        incidentType: incidentType,
        severity: severity,
        status: status,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshCurrent() async {
    await searchIncidents(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      incidentType: state.lastIncidentType,
      severity: state.lastSeverity,
      status: state.lastStatus,
    );
  }

  Future<IncidentModel> getIncidentById(String incidentId) {
    return _repository.getIncidentById(incidentId);
  }

  Future<bool> reportIncident({
    String? patientId,
    String? encounterId,
    String? incidentDate,
    required String incidentType,
    required String description,
    String? immediateAction,
    String severity = 'no_harm',
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.reportIncident(
        patientId: patientId,
        encounterId: encounterId,
        incidentDate: incidentDate,
        incidentType: incidentType,
        description: description,
        immediateAction: immediateAction,
        severity: severity,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> reviewIncident(
    String incidentId, {
    String? status,
    String? reviewNotes,
    String? rootCause,
    String? correctiveAction,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.reviewIncident(
        incidentId,
        status: status,
        reviewNotes: reviewNotes,
        rootCause: rootCause,
        correctiveAction: correctiveAction,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> closeIncident(
    String incidentId, {
    String? resolutionNotes,
    String? correctiveActions,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.closeIncident(
        incidentId,
        resolutionNotes: resolutionNotes,
        correctiveActions: correctiveActions,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final incidentRepositoryProvider = Provider<IncidentRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return IncidentRepositoryImpl(apiClient: apiClient);
});

final incidentProvider = StateNotifierProvider<IncidentNotifier, IncidentState>((ref) {
  final repo = ref.watch(incidentRepositoryProvider);
  return IncidentNotifier(repo);
});
