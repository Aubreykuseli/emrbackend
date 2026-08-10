import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/repositories/lab_order_repository.dart';
import 'package:mustteach_emr/data/repositories/lab_order_repository_impl.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/lab_order_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';

class LabOrderState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final LabOrderSearchResult? searchResult;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastStatus;
  final String? lastPriority;

  LabOrderState({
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
    this.lastPriority,
  });

  LabOrderState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    LabOrderSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastStatus,
    String? lastPriority,
    bool clearLastQuery = false,
    bool clearLastStatus = false,
    bool clearLastPriority = false,
  }) {
    return LabOrderState(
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
      lastPriority: clearLastPriority ? null : lastPriority ?? this.lastPriority,
    );
  }
}

class LabOrderNotifier extends StateNotifier<LabOrderState> {
  final LabOrderRepository _repository;

  LabOrderNotifier(this._repository) : super(LabOrderState());

  Future<void> searchLabOrders({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? priority,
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
        clearLastQuery: query == null,
        clearLastStatus: status == null,
        clearLastPriority: priority == null,
      );
      final result = await _repository.searchLabOrders(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        status: status,
        priority: priority,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshCurrent() async {
    await searchLabOrders(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      status: state.lastStatus,
      priority: state.lastPriority,
    );
  }

  Future<LabOrderModel> getLabOrderById(String orderId) async {
    return await _repository.getLabOrderById(orderId);
  }

  Future<bool> createLabOrder({
    required String patientId,
    String? encounterId,
    String? panelId,
    required String testName,
    String? clinicalIndication,
    String priority = 'routine',
    String? sampleType,
    String? patientDisplayName,
    String? patientHospitalNo,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.createLabOrder(
        patientId: patientId,
        encounterId: encounterId,
        panelId: panelId,
        testName: testName,
        clinicalIndication: clinicalIndication,
        priority: priority,
        sampleType: sampleType,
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

  Future<bool> updateLabOrderStatus(String orderId, String status) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.updateLabOrderStatus(orderId, status);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<List<LabResultModel>> getOrderResults(String orderId) {
    return _repository.getOrderResults(orderId);
  }

  Future<bool> createLabResult({
    required String orderId,
    required String patientId,
    required String testName,
    String? resultValue,
    double? resultNumeric,
    String? unit,
    String? referenceRange,
    String? interpretation,
    bool isAbnormal = false,
    bool isCritical = false,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.createLabResult(
        orderId: orderId,
        patientId: patientId,
        testName: testName,
        resultValue: resultValue,
        resultNumeric: resultNumeric,
        unit: unit,
        referenceRange: referenceRange,
        interpretation: interpretation,
        isAbnormal: isAbnormal,
        isCritical: isCritical,
      );
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> verifyLabResult(String resultId) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.verifyLabResult(resultId);
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final labOrderRepositoryProvider = Provider<LabOrderRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return LabOrderRepositoryImpl(
    apiClient: apiClient,
    db: db,
    currentUserId: () => ref.read(authProvider).user?.id,
  );
});

final labOrderProvider = StateNotifierProvider<LabOrderNotifier, LabOrderState>((ref) {
  final repo = ref.watch(labOrderRepositoryProvider);
  return LabOrderNotifier(repo);
});

/// State/notifier for the standalone "all lab results" list — kept separate
/// from [LabOrderState] since it's its own searchable/filterable/sortable
/// resource (patient/order/status/abnormal/critical), not a sub-view of
/// orders, even though it shares the same repository.
class LabResultState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final LabResultSearchResult? searchResult;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastResultStatus;
  final bool? lastIsAbnormal;
  final bool? lastIsCritical;

  LabResultState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'created_at',
    this.lastOrderDir = 'desc',
    this.lastResultStatus,
    this.lastIsAbnormal,
    this.lastIsCritical,
  });

  LabResultState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    LabResultSearchResult? searchResult,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastResultStatus,
    bool? lastIsAbnormal,
    bool? lastIsCritical,
    bool clearLastQuery = false,
    bool clearLastResultStatus = false,
    bool clearLastIsAbnormal = false,
    bool clearLastIsCritical = false,
  }) {
    return LabResultState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastResultStatus: clearLastResultStatus ? null : lastResultStatus ?? this.lastResultStatus,
      lastIsAbnormal: clearLastIsAbnormal ? null : lastIsAbnormal ?? this.lastIsAbnormal,
      lastIsCritical: clearLastIsCritical ? null : lastIsCritical ?? this.lastIsCritical,
    );
  }
}

class LabResultNotifier extends StateNotifier<LabResultState> {
  final LabOrderRepository _repository;

  LabResultNotifier(this._repository) : super(LabResultState());

  Future<void> searchLabResults({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? resultStatus,
    bool? isAbnormal,
    bool? isCritical,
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
        lastResultStatus: resultStatus,
        lastIsAbnormal: isAbnormal,
        lastIsCritical: isCritical,
        clearLastQuery: query == null,
        clearLastResultStatus: resultStatus == null,
        clearLastIsAbnormal: isAbnormal == null,
        clearLastIsCritical: isCritical == null,
      );
      final result = await _repository.searchLabResults(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        resultStatus: resultStatus,
        isAbnormal: isAbnormal,
        isCritical: isCritical,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshCurrent() async {
    await searchLabResults(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      resultStatus: state.lastResultStatus,
      isAbnormal: state.lastIsAbnormal,
      isCritical: state.lastIsCritical,
    );
  }

  /// Reuses [LabOrderRepository.verifyLabResult] so the results list can
  /// verify inline without needing the order it belongs to.
  Future<bool> verifyLabResult(String resultId) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.verifyLabResult(resultId);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final labResultProvider = StateNotifierProvider<LabResultNotifier, LabResultState>((ref) {
  final repo = ref.watch(labOrderRepositoryProvider);
  return LabResultNotifier(repo);
});
