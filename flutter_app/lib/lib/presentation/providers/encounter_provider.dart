import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/repositories/encounter_repository.dart';
import 'package:mustteach_emr/data/repositories/encounter_repository_impl.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/encounter_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';

class EncounterState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final EncounterSearchResult? searchResult;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastStatus;
  final String? lastEncounterType;

  EncounterState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'created_at',
    this.lastOrderDir = 'desc',
    this.lastStatus,
    this.lastEncounterType,
  });

  EncounterState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    EncounterSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastStatus,
    String? lastEncounterType,
    bool clearLastQuery = false,
    bool clearLastStatus = false,
    bool clearLastEncounterType = false,
  }) {
    return EncounterState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastStatus: clearLastStatus ? null : lastStatus ?? this.lastStatus,
      lastEncounterType: clearLastEncounterType ? null : lastEncounterType ?? this.lastEncounterType,
    );
  }
}

class EncounterNotifier extends StateNotifier<EncounterState> {
  final EncounterRepository _repository;

  EncounterNotifier(this._repository) : super(EncounterState());

  Future<void> searchEncounters({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? encounterType,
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
        lastEncounterType: encounterType,
        clearLastQuery: query == null,
        clearLastStatus: status == null,
        clearLastEncounterType: encounterType == null,
      );
      final result = await _repository.searchEncounters(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        status: status,
        encounterType: encounterType,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshCurrent() async {
    await searchEncounters(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      status: state.lastStatus,
      encounterType: state.lastEncounterType,
    );
  }

  Future<EncounterModel> getEncounterById(String encounterId) async {
    return await _repository.getEncounterById(encounterId);
  }

  Future<bool> createEncounter({
    required String patientId,
    required String encounterType,
    String? departmentId,
    String? chiefComplaint,
    String? referralReason,
    String? referredToDept,
    String? referredFromFacility,
    String? patientDisplayName,
    String? patientHospitalNo,
    String? departmentDisplayName,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.createEncounter(
        patientId: patientId,
        encounterType: encounterType,
        departmentId: departmentId,
        chiefComplaint: chiefComplaint,
        referralReason: referralReason,
        referredToDept: referredToDept,
        referredFromFacility: referredFromFacility,
        patientDisplayName: patientDisplayName,
        patientHospitalNo: patientHospitalNo,
        departmentDisplayName: departmentDisplayName,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } on ValidationException catch (ve) {
      state = state.copyWith(isSaving: false, error: ve.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> updateEncounter(
    String encounterId, {
    String? chiefComplaint,
    String? referralReason,
    String? referredToDept,
    String? referredFromFacility,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.updateEncounter(
        encounterId,
        chiefComplaint: chiefComplaint,
        referralReason: referralReason,
        referredToDept: referredToDept,
        referredFromFacility: referredFromFacility,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> closeEncounter(String encounterId, {String? outcome}) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.closeEncounter(encounterId, outcome: outcome);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final encounterRepositoryProvider = Provider<EncounterRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return EncounterRepositoryImpl(
    apiClient: apiClient,
    db: db,
    currentUserId: () => ref.read(authProvider).user?.id,
  );
});

final encounterProvider = StateNotifierProvider<EncounterNotifier, EncounterState>((ref) {
  final repo = ref.watch(encounterRepositoryProvider);
  return EncounterNotifier(repo);
});
