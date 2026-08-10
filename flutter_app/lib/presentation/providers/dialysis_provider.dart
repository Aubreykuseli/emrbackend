import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/dialysis_model.dart';
import 'package:mustteach_emr/data/repositories/dialysis_repository.dart';
import 'package:mustteach_emr/data/repositories/dialysis_repository_impl.dart';

class DialysisState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final DialysisPatientSearchResult? searchResult;
  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastCkdStage;
  final String? lastAccessType;
  final bool? lastIsActive;

  DialysisState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'created_at',
    this.lastOrderDir = 'desc',
    this.lastCkdStage,
    this.lastAccessType,
    this.lastIsActive,
  });

  DialysisState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool clearError = false,
    DialysisPatientSearchResult? searchResult,
    String? lastQuery,
    bool clearLastQuery = false,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastCkdStage,
    bool clearLastCkdStage = false,
    String? lastAccessType,
    bool clearLastAccessType = false,
    bool? lastIsActive,
    bool clearLastIsActive = false,
  }) {
    return DialysisState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastCkdStage: clearLastCkdStage ? null : lastCkdStage ?? this.lastCkdStage,
      lastAccessType: clearLastAccessType ? null : lastAccessType ?? this.lastAccessType,
      lastIsActive: clearLastIsActive ? null : lastIsActive ?? this.lastIsActive,
    );
  }
}

class DialysisNotifier extends StateNotifier<DialysisState> {
  final DialysisRepository _repository;

  DialysisNotifier(this._repository) : super(DialysisState());

  Future<void> searchDialysisPatients({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? ckdStage,
    String? accessType,
    bool? isActive,
  }) async {
    try {
      state = state.copyWith(
        isLoading: true,
        clearError: true,
        lastQuery: query,
        clearLastQuery: query == null,
        lastPage: page,
        lastLimit: limit,
        lastOrderBy: orderBy,
        lastOrderDir: orderDir,
        lastCkdStage: ckdStage,
        clearLastCkdStage: ckdStage == null,
        lastAccessType: accessType,
        clearLastAccessType: accessType == null,
        lastIsActive: isActive,
        clearLastIsActive: isActive == null,
      );
      final result = await _repository.searchDialysisPatients(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        ckdStage: ckdStage,
        accessType: accessType,
        isActive: isActive,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _readableMessage(e));
    }
  }

  Future<void> refreshCurrent() async {
    await searchDialysisPatients(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      ckdStage: state.lastCkdStage,
      accessType: state.lastAccessType,
      isActive: state.lastIsActive,
    );
  }

  Future<DialysisPatientModel> getDialysisPatientById(String dialysisPatientId) {
    return _repository.getDialysisPatientById(dialysisPatientId);
  }

  Future<DialysisPatientModel?> registerDialysisPatient({
    required String patientId,
    String? ckdStage,
    String? dialysisStartDate,
    String? accessType,
    String? accessSite,
    double? targetWeightKg,
    String? dialysisFrequency,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      final result = await _repository.registerDialysisPatient(
        patientId: patientId,
        ckdStage: ckdStage,
        dialysisStartDate: dialysisStartDate,
        accessType: accessType,
        accessSite: accessSite,
        targetWeightKg: targetWeightKg,
        dialysisFrequency: dialysisFrequency,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return result;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: _readableMessage(e));
      return null;
    }
  }

  Future<bool> updateDialysisPatient(
    String dialysisPatientId, {
    String? ckdStage,
    String? dialysisStartDate,
    String? accessType,
    String? accessSite,
    double? targetWeightKg,
    String? dialysisFrequency,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.updateDialysisPatient(
        dialysisPatientId,
        ckdStage: ckdStage,
        dialysisStartDate: dialysisStartDate,
        accessType: accessType,
        accessSite: accessSite,
        targetWeightKg: targetWeightKg,
        dialysisFrequency: dialysisFrequency,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: _readableMessage(e));
      return false;
    }
  }

  Future<bool> setActive(String dialysisPatientId, bool isActive) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.updateDialysisPatientStatus(dialysisPatientId, isActive: isActive);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: _readableMessage(e));
      return false;
    }
  }
}

final dialysisRepositoryProvider = Provider<DialysisRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DialysisRepositoryImpl(apiClient: apiClient);
});

final dialysisProvider = StateNotifierProvider<DialysisNotifier, DialysisState>((ref) {
  final repository = ref.watch(dialysisRepositoryProvider);
  return DialysisNotifier(repository);
});

String _readableMessage(Object error) {
  if (error is ValidationException) {
    return error.message;
  }
  return error.toString();
}
