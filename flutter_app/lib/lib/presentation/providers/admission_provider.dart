import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/repositories/admission_repository.dart';
import 'package:mustteach_emr/data/repositories/admission_repository_impl.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/admission_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';

class AdmissionState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final AdmissionSearchResult? searchResult;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;

  AdmissionState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'created_at',
    this.lastOrderDir = 'desc',
  });

  AdmissionState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    AdmissionSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    bool clearLastQuery = false,
  }) {
    return AdmissionState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
    );
  }
}

class AdmissionNotifier extends StateNotifier<AdmissionState> {
  final AdmissionRepository _repository;

  AdmissionNotifier(this._repository) : super(AdmissionState());

  Future<void> searchAdmissions({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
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
        clearLastQuery: query == null,
      );
      final result = await _repository.searchAdmissions(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshCurrent() async {
    await searchAdmissions(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
    );
  }

  Future<AdmissionModel> getAdmissionById(String admissionId) async {
    return await _repository.getAdmissionById(admissionId);
  }

  Future<bool> createAdmission({
    required String patientId,
    String? encounterId,
    required String wardId,
    String? bedId,
    String? admissionType,
    String? admissionDiagnosis,
    String? expectedDischargeDate,
    String? patientDisplayName,
    String? patientHospitalNo,
    String? wardDisplayName,
    String? bedDisplayNumber,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.createAdmission(
        patientId: patientId,
        encounterId: encounterId,
        wardId: wardId,
        bedId: bedId,
        admissionType: admissionType,
        admissionDiagnosis: admissionDiagnosis,
        expectedDischargeDate: expectedDischargeDate,
        patientDisplayName: patientDisplayName,
        patientHospitalNo: patientHospitalNo,
        wardDisplayName: wardDisplayName,
        bedDisplayNumber: bedDisplayNumber,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } on ValidationException catch (ve) {
      // Let the UI handle field-level validation errors
      state = state.copyWith(isSaving: false, error: ve.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> updateAdmission(String admissionId, {String? admissionDiagnosis, String? expectedDischargeDate}) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.updateAdmission(admissionId, admissionDiagnosis: admissionDiagnosis, expectedDischargeDate: expectedDischargeDate);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> transferPatient(String admissionId, {required String toWardId, String? toBedId, String? reason}) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.transferPatient(admissionId, toWardId: toWardId, toBedId: toBedId, reason: reason);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> dischargePatient(String admissionId, {String? dischargeDestination, String? dischargeCondition, String? notes}) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.dischargePatient(admissionId, dischargeDestination: dischargeDestination, dischargeCondition: dischargeCondition, notes: notes);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final admissionRepositoryProvider = Provider<AdmissionRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return AdmissionRepositoryImpl(
    apiClient: apiClient,
    db: db,
    currentUserId: () => ref.read(authProvider).user?.id,
  );
});

final admissionProvider = StateNotifierProvider<AdmissionNotifier, AdmissionState>((ref) {
  final repo = ref.watch(admissionRepositoryProvider);
  return AdmissionNotifier(repo);
});
