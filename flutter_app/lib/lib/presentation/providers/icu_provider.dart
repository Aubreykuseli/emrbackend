import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/models/icu_model.dart';
import 'package:mustteach_emr/data/repositories/icu_repository.dart';
import 'package:mustteach_emr/data/repositories/icu_repository_impl.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';

class IcuState {
  final List<IcuAdmissionModel> icu;
  final List<IcuAdmissionModel> hdu;
  final bool isLoading;
  final String? error;

  IcuState({this.icu = const [], this.hdu = const [], this.isLoading = false, this.error});

  IcuState copyWith({List<IcuAdmissionModel>? icu, List<IcuAdmissionModel>? hdu, bool? isLoading, String? error}) {
    return IcuState(
      icu: icu ?? this.icu,
      hdu: hdu ?? this.hdu,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class IcuNotifier extends StateNotifier<IcuState> {
  final IcuRepository _repository;
  IcuNotifier(this._repository) : super(IcuState());

  Future<void> loadCensus() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _repository.getCensus();
      state = state.copyWith(icu: result.icu, hdu: result.hdu, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<IcuAdmissionModel?> admitToICU({
    required String admissionId,
    required String patientId,
    String icuType = 'icu',
    required String admissionReason,
    int? apacheScore,
    int? sofaScore,
    bool ventilated = false,
    String? ventilationMode,
    double? fio2,
    double? peep,
    bool onVasopressors = false,
    String? vasopressorDetails,
    bool onRenalSupport = false,
    String? renalSupportDetails,
    String? sedationScore,
    bool sepsisAlert = false,
  }) async {
    try {
      final created = await _repository.admitToICU(
        admissionId: admissionId,
        patientId: patientId,
        icuType: icuType,
        admissionReason: admissionReason,
        apacheScore: apacheScore,
        sofaScore: sofaScore,
        ventilated: ventilated,
        ventilationMode: ventilationMode,
        fio2: fio2,
        peep: peep,
        onVasopressors: onVasopressors,
        vasopressorDetails: vasopressorDetails,
        onRenalSupport: onRenalSupport,
        renalSupportDetails: renalSupportDetails,
        sedationScore: sedationScore,
        sepsisAlert: sepsisAlert,
      );
      await loadCensus();
      return created;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<IcuAdmissionModel?> getIcuAdmissionById(String id) async {
    try {
      return await _repository.getIcuAdmissionById(id);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<({IcuObservationModel observation, String? earlyWarningLevel, int? earlyWarningScore})?> recordObservation({
    required String icuAdmissionId,
    double? temperature,
    int? bpSystolic,
    int? bpDiastolic,
    int? meanArterialPressure,
    int? heartRate,
    int? respiratoryRate,
    double? spo2,
    double? etco2,
    int? gcsTotal,
    int? rassScore,
    String? pupilLeft,
    String? pupilRight,
    double? urineOutputMlHr,
    int? cvp,
    int? icp,
    String? notes,
  }) async {
    try {
      return await _repository.recordObservation(
        icuAdmissionId: icuAdmissionId,
        temperature: temperature,
        bpSystolic: bpSystolic,
        bpDiastolic: bpDiastolic,
        meanArterialPressure: meanArterialPressure,
        heartRate: heartRate,
        respiratoryRate: respiratoryRate,
        spo2: spo2,
        etco2: etco2,
        gcsTotal: gcsTotal,
        rassScore: rassScore,
        pupilLeft: pupilLeft,
        pupilRight: pupilRight,
        urineOutputMlHr: urineOutputMlHr,
        cvp: cvp,
        icp: icp,
        notes: notes,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<List<IcuObservationModel>> getObservations(String icuAdmissionId, {int limit = 20}) async {
    try {
      return await _repository.getObservations(icuAdmissionId, limit: limit);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return [];
    }
  }

  Future<InfusionModel?> startInfusion({
    required String admissionId,
    required String patientId,
    required String drugName,
    String? concentration,
    double? rateMlHr,
    double? totalVolumeMl,
    String route = 'IV',
    String? reason,
  }) async {
    try {
      return await _repository.startInfusion(
        admissionId: admissionId,
        patientId: patientId,
        drugName: drugName,
        concentration: concentration,
        rateMlHr: rateMlHr,
        totalVolumeMl: totalVolumeMl,
        route: route,
        reason: reason,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<List<InfusionModel>> getInfusions(String admissionId) async {
    try {
      return await _repository.getInfusions(admissionId);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return [];
    }
  }

  Future<InfusionModel?> stopInfusion(String infusionId, {String? reason}) async {
    try {
      return await _repository.stopInfusion(infusionId, reason: reason);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<IcuAdmissionModel?> dischargeFromICU({
    required String icuAdmissionId,
    String? dischargeDestination,
  }) async {
    try {
      final result = await _repository.dischargeFromICU(
        icuAdmissionId: icuAdmissionId,
        dischargeDestination: dischargeDestination,
      );
      await loadCensus();
      return result;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<Map<String, dynamic>?> getDashboard(String unitType) async {
    try {
      return await _repository.getDashboard(unitType);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }
}

final icuRepositoryProvider = Provider<IcuRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return IcuRepositoryImpl(
    apiClient: apiClient,
    db: db,
    currentUserId: () => ref.read(authProvider).user?.id,
  );
});

final icuProvider = StateNotifierProvider<IcuNotifier, IcuState>((ref) {
  final repo = ref.watch(icuRepositoryProvider);
  return IcuNotifier(repo);
});
