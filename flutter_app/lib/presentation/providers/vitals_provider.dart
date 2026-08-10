import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/repositories/vitals_repository.dart';
import 'package:mustteach_emr/data/repositories/vitals_repository_impl.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/vitals_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';

class VitalsState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final VitalsSearchResult? searchResult;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastPatientId;

  VitalsState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'recorded_at',
    this.lastOrderDir = 'desc',
    this.lastPatientId,
  });

  VitalsState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    VitalsSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastPatientId,
    bool clearLastQuery = false,
    bool clearLastPatientId = false,
  }) {
    return VitalsState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastPatientId: clearLastPatientId ? null : lastPatientId ?? this.lastPatientId,
    );
  }
}

class VitalsNotifier extends StateNotifier<VitalsState> {
  final VitalsRepository _repository;

  VitalsNotifier(this._repository) : super(VitalsState());

  Future<void> searchVitals({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'recorded_at',
    String orderDir = 'desc',
    String? patientId,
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
        lastPatientId: patientId,
        clearLastQuery: query == null,
        clearLastPatientId: patientId == null,
      );
      final result = await _repository.searchVitals(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        patientId: patientId,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshCurrent() async {
    await searchVitals(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      patientId: state.lastPatientId,
    );
  }

  Future<VitalsModel> getVitalById(String vitalId) async {
    return await _repository.getVitalById(vitalId);
  }

  Future<bool> recordVitals({
    required String patientId,
    String? encounterId,
    double? temperature,
    int? bpSystolic,
    int? bpDiastolic,
    int? pulseRate,
    int? respiratoryRate,
    double? oxygenSaturation,
    double? weight,
    double? height,
    int? painScore,
    double? bloodGlucose,
    int? gcsEye,
    int? gcsVerbal,
    int? gcsMotor,
    int? earlyWarningScore,
    String? position,
    String? notes,
    String? patientDisplayName,
    String? patientHospitalNo,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.recordVitals(
        patientId: patientId,
        encounterId: encounterId,
        temperature: temperature,
        bpSystolic: bpSystolic,
        bpDiastolic: bpDiastolic,
        pulseRate: pulseRate,
        respiratoryRate: respiratoryRate,
        oxygenSaturation: oxygenSaturation,
        weight: weight,
        height: height,
        painScore: painScore,
        bloodGlucose: bloodGlucose,
        gcsEye: gcsEye,
        gcsVerbal: gcsVerbal,
        gcsMotor: gcsMotor,
        earlyWarningScore: earlyWarningScore,
        position: position,
        notes: notes,
        patientDisplayName: patientDisplayName,
        patientHospitalNo: patientHospitalNo,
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

  Future<bool> updateVitals(
    String vitalId, {
    double? temperature,
    int? bpSystolic,
    int? bpDiastolic,
    int? pulseRate,
    int? respiratoryRate,
    double? oxygenSaturation,
    double? weight,
    double? height,
    int? painScore,
    double? bloodGlucose,
    String? notes,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.updateVitals(
        vitalId,
        temperature: temperature,
        bpSystolic: bpSystolic,
        bpDiastolic: bpDiastolic,
        pulseRate: pulseRate,
        respiratoryRate: respiratoryRate,
        oxygenSaturation: oxygenSaturation,
        weight: weight,
        height: height,
        painScore: painScore,
        bloodGlucose: bloodGlucose,
        notes: notes,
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

final vitalsRepositoryProvider = Provider<VitalsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return VitalsRepositoryImpl(
    apiClient: apiClient,
    db: db,
    currentUserId: () => ref.read(authProvider).user?.id,
  );
});

final vitalsProvider = StateNotifierProvider<VitalsNotifier, VitalsState>((ref) {
  final repo = ref.watch(vitalsRepositoryProvider);
  return VitalsNotifier(repo);
});
