import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/repositories/prescription_repository.dart';
import 'package:mustteach_emr/data/repositories/prescription_repository_impl.dart';
import 'package:mustteach_emr/data/models/prescription_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/connectivity_provider.dart';

class PrescriptionState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final PrescriptionSearchResult? searchResult;
  final int pendingSyncCount;

  final String? lastQuery;
  final int lastPage;
  final int lastLimit;
  final String lastOrderBy;
  final String lastOrderDir;
  final String? lastStatus;

  PrescriptionState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.searchResult,
    this.pendingSyncCount = 0,
    this.lastQuery,
    this.lastPage = 1,
    this.lastLimit = 20,
    this.lastOrderBy = 'created_at',
    this.lastOrderDir = 'desc',
    this.lastStatus,
  });

  PrescriptionState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    PrescriptionSearchResult? searchResult,
    int? pendingSyncCount,
    bool clearError = false,
    String? lastQuery,
    int? lastPage,
    int? lastLimit,
    String? lastOrderBy,
    String? lastOrderDir,
    String? lastStatus,
    bool clearLastQuery = false,
    bool clearLastStatus = false,
  }) {
    return PrescriptionState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
      searchResult: searchResult ?? this.searchResult,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
      lastQuery: clearLastQuery ? null : lastQuery ?? this.lastQuery,
      lastPage: lastPage ?? this.lastPage,
      lastLimit: lastLimit ?? this.lastLimit,
      lastOrderBy: lastOrderBy ?? this.lastOrderBy,
      lastOrderDir: lastOrderDir ?? this.lastOrderDir,
      lastStatus: clearLastStatus ? null : lastStatus ?? this.lastStatus,
    );
  }
}

class PrescriptionNotifier extends StateNotifier<PrescriptionState> {
  final PrescriptionRepository _repository;

  PrescriptionNotifier(this._repository) : super(PrescriptionState());

  Future<void> searchPrescriptions({
    String? query,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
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
        lastStatus: status,
        clearLastQuery: query == null,
        clearLastStatus: status == null,
      );
      final result = await _repository.searchPrescriptions(
        search: query,
        page: page,
        limit: limit,
        orderBy: orderBy,
        orderDir: orderDir,
        status: status,
      );
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshCurrent() async {
    await searchPrescriptions(
      query: state.lastQuery,
      page: state.lastPage,
      limit: state.lastLimit,
      orderBy: state.lastOrderBy,
      orderDir: state.lastOrderDir,
      status: state.lastStatus,
    );
    await refreshPendingCount();
  }

  Future<void> refreshPendingCount() async {
    final count = await _repository.pendingSyncCount();
    state = state.copyWith(pendingSyncCount: count);
  }

  /// Attempts to push every queued offline-created prescription now.
  /// Safe to call opportunistically (e.g. on reconnect) — it's a no-op
  /// when the outbox is empty.
  Future<void> syncNow() async {
    if (state.pendingSyncCount == 0) return;
    await _repository.flushPending();
    await refreshCurrent();
  }

  Future<PrescriptionSearchResult> getPatientPrescriptions(String patientId) {
    return _repository.getPatientPrescriptions(patientId);
  }

  /// Returns the created (or optimistically-queued) prescription on
  /// success, or null on failure — check state.error. Check
  /// result.status == 'pending_sync' to tell queued-offline apart from a
  /// real server create.
  Future<PrescriptionModel?> createPrescription({
    required String patientId,
    String? encounterId,
    String? drugId,
    required String drugName,
    String? formulation,
    String? strength,
    required String dose,
    required String route,
    required String frequency,
    String? duration,
    String? indication,
    String? specialInstructions,
    int? quantity,
    int? refillsAllowed,
    String? patientDisplayName,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      final created = await _repository.createPrescription(
        patientId: patientId,
        encounterId: encounterId,
        drugId: drugId,
        drugName: drugName,
        formulation: formulation,
        strength: strength,
        dose: dose,
        route: route,
        frequency: frequency,
        duration: duration,
        indication: indication,
        specialInstructions: specialInstructions,
        quantity: quantity,
        refillsAllowed: refillsAllowed,
        patientDisplayName: patientDisplayName,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return created;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return null;
    }
  }

  /// Returns the dispense result on success (so the UI can show the
  /// resulting status), or null on failure — check state.error.
  Future<DispenseResult?> dispensePrescription(
    String prescriptionId, {
    required int quantityDispensed,
    String? batchNo,
    String? expiryDate,
    bool? counsellingGiven,
  }) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      final result = await _repository.dispensePrescription(
        prescriptionId,
        quantityDispensed: quantityDispensed,
        batchNo: batchNo,
        expiryDate: expiryDate,
        counsellingGiven: counsellingGiven,
      );
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return result;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return null;
    }
  }

  Future<bool> cancelPrescription(String prescriptionId, {String? reason}) async {
    try {
      state = state.copyWith(isSaving: true, clearError: true);
      await _repository.cancelPrescription(prescriptionId, reason: reason);
      state = state.copyWith(isSaving: false);
      await refreshCurrent();
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return false;
    }
  }
}

final prescriptionRepositoryProvider = Provider<PrescriptionRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return PrescriptionRepositoryImpl(apiClient: apiClient);
});

final prescriptionProvider = StateNotifierProvider<PrescriptionNotifier, PrescriptionState>((ref) {
  final repo = ref.watch(prescriptionRepositoryProvider);
  final notifier = PrescriptionNotifier(repo);

  // ADDED (offline support build-out): auto-flush the offline outbox the
  // moment connectivity comes back, rather than only whenever the user
  // next happens to open the Prescriptions screen or tap "Sync now".
  ref.listen(isOnlineProvider, (previous, next) {
    final wasOffline = previous?.value == false;
    final isNowOnline = next.value == true;
    if (wasOffline && isNowOnline) {
      notifier.syncNow();
    }
  });

  return notifier;
});
