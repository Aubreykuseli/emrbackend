import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/models/emergency_model.dart';
import 'package:mustteach_emr/data/repositories/emergency_repository.dart';
import 'package:mustteach_emr/data/repositories/emergency_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';

class EmergencyState {
  final EmergencyQueueResult queue;
  final bool isLoading;
  final String? error;
  final bool isFromCache;

  EmergencyState({
    EmergencyQueueResult? queue,
    this.isLoading = false,
    this.error,
    this.isFromCache = false,
  }) : queue = queue ?? EmergencyQueueResult.empty();

  EmergencyState copyWith({
    EmergencyQueueResult? queue,
    bool? isLoading,
    String? error,
    bool? isFromCache,
  }) {
    return EmergencyState(
      queue: queue ?? this.queue,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}

class EmergencyNotifier extends StateNotifier<EmergencyState> {
  final EmergencyRepository _repository;
  EmergencyNotifier(this._repository) : super(EmergencyState());

  Future<void> loadQueue({bool includeClosed = false}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final queue = await _repository.getQueue(includeClosed: includeClosed);
      state = state.copyWith(queue: queue, isLoading: false, isFromCache: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<EmergencyCaseModel?> registerAndTriage({
    String? patientId,
    bool isUnidentified = false,
    String? tempName,
    String? firstName,
    String? lastName,
    String? dateOfBirth,
    String? sex,
    String? phone,
    String arrivalMode = 'walk-in',
    required String presentingEmergency,
    required String triageCategory,
    int? systolicBP,
    int? diastolicBP,
    int? heartRate,
    int? respiratoryRate,
    double? temperature,
    double? spO2,
    String? consciousnessLevel,
    int? painScore,
    String? patientDisplayName,
    String? patientHospitalNo,
  }) async {
    try {
      final created = await _repository.registerAndTriage(
        patientId: patientId,
        isUnidentified: isUnidentified,
        tempName: tempName,
        firstName: firstName,
        lastName: lastName,
        dateOfBirth: dateOfBirth,
        sex: sex,
        phone: phone,
        arrivalMode: arrivalMode,
        presentingEmergency: presentingEmergency,
        triageCategory: triageCategory,
        systolicBP: systolicBP,
        diastolicBP: diastolicBP,
        heartRate: heartRate,
        respiratoryRate: respiratoryRate,
        temperature: temperature,
        spO2: spO2,
        consciousnessLevel: consciousnessLevel,
        painScore: painScore,
        patientDisplayName: patientDisplayName,
        patientHospitalNo: patientHospitalNo,
      );
      await loadQueue();
      return created;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<EmergencyCaseModel?> getCaseById(String id) async {
    try {
      return await _repository.getCaseById(id);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<EmergencyCaseModel?> updateTriage(
    String id, {
    String? triageCategory,
    int? systolicBP,
    int? diastolicBP,
    int? heartRate,
    int? respiratoryRate,
    double? temperature,
    double? spO2,
    String? consciousnessLevel,
    int? painScore,
    String? outcome,
  }) async {
    try {
      final updated = await _repository.updateTriage(
        id,
        triageCategory: triageCategory,
        systolicBP: systolicBP,
        diastolicBP: diastolicBP,
        heartRate: heartRate,
        respiratoryRate: respiratoryRate,
        temperature: temperature,
        spO2: spO2,
        consciousnessLevel: consciousnessLevel,
        painScore: painScore,
        outcome: outcome,
      );
      await loadQueue();
      return updated;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<ResuscitationModel?> startResuscitation({
    required String patientId,
    String? encounterId,
    String? emergencyRegistrationId,
    String? arrestTime,
    String? rhythmAtArrest,
    String? cprStarted,
    String? notes,
  }) async {
    try {
      final created = await _repository.startResuscitation(
        patientId: patientId,
        encounterId: encounterId,
        emergencyRegistrationId: emergencyRegistrationId,
        arrestTime: arrestTime,
        rhythmAtArrest: rhythmAtArrest,
        cprStarted: cprStarted,
        notes: notes,
      );
      if (emergencyRegistrationId != null) await loadQueue();
      return created;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<ResuscitationModel?> getResuscitationById(String id) async {
    try {
      return await _repository.getResuscitationById(id);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<ResuscitationModel?> updateResuscitation(
    String id, {
    String? roscTime,
    String? outcome,
    String? medicationsGiven,
    int? defibrillationCount,
    int? totalCprDurationMins,
    String? notes,
  }) async {
    try {
      return await _repository.updateResuscitation(
        id,
        roscTime: roscTime,
        outcome: outcome,
        medicationsGiven: medicationsGiven,
        defibrillationCount: defibrillationCount,
        totalCprDurationMins: totalCprDurationMins,
        notes: notes,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<bool> escalate({
    required String emergencyRegistrationId,
    required String escalationType,
    required String reason,
  }) async {
    try {
      final ok = await _repository.escalate(
        emergencyRegistrationId: emergencyRegistrationId,
        escalationType: escalationType,
        reason: reason,
      );
      if (ok) await loadQueue();
      return ok;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

final emergencyRepositoryProvider = Provider<EmergencyRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return EmergencyRepositoryImpl(
    apiClient: apiClient,
    db: db,
    currentUserId: () => ref.read(authProvider).user?.id,
  );
});

final emergencyProvider = StateNotifierProvider<EmergencyNotifier, EmergencyState>((ref) {
  final repo = ref.watch(emergencyRepositoryProvider);
  return EmergencyNotifier(repo);
});
