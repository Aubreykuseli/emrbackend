// lib/data/repositories/icu_repository_impl.dart
//
// Offline-first, same pattern as AdmissionRepositoryImpl/
// EmergencyRepositoryImpl. Requires:
//   1. migrations/2026072001_icu_offline_sync.sql to have been run against
//      the backend database (adds updated_at/version to icu_admissions/
//      icu_observations/infusion_records).
//   2. `dart run build_runner build --delete-conflicting-outputs` to have
//      been run in this Flutter project, so LocalIcuAdmissions/
//      LocalIcuObservations/LocalInfusions and their Companion classes
//      actually exist in the generated app_database.g.dart. See
//      EMERGENCY_OFFLINE_SYNC.md for the fuller setup walkthrough — the
//      same steps apply here, just for the ICU tables.
//
// admitToICU/recordObservation/startInfusion/stopInfusion/
// dischargeFromICU all write to the local Drift tables + the
// pending_mutations outbox unconditionally (same as
// AdmissionRepositoryImpl.createAdmission) — the actual server round trip
// happens later via SyncService's background push loop, whenever
// connectivity allows. getIcuAdmissionById/getCensus/getObservations/
// getInfusions read from local Drift tables (populated by the periodic
// sync pull), so the ICU screen stays usable offline the same way
// Admissions/Emergency do.
//
// getDashboard stays online-only — it's a computed aggregate (census +
// acuity counts across a whole unit), not an entity with its own
// create/update lifecycle, so there's nothing to sync for it.

import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/local/app_database.dart';
import 'package:mustteach_emr/data/models/icu_model.dart';
import 'package:mustteach_emr/data/repositories/icu_repository.dart';

const _uuid = Uuid();

class IcuRepositoryImpl implements IcuRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;
  final String? Function() _currentUserId;

  IcuRepositoryImpl({
    required ApiClient apiClient,
    required AppDatabase db,
    required String? Function() currentUserId,
  })  : _apiClient = apiClient,
        _db = db,
        _currentUserId = currentUserId;

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return responseData['data'] as Map<String, dynamic>;
    }
    return responseData as Map<String, dynamic>;
  }

  // ---- Admissions ---------------------------------------------------

  @override
  Future<IcuAdmissionModel> admitToICU({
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
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      'admissionId': admissionId,
      'patientId': patientId,
      'icuType': icuType,
      'admissionReason': admissionReason,
      if (apacheScore != null) 'apacheScore': apacheScore,
      if (sofaScore != null) 'sofaScore': sofaScore,
      'ventilated': ventilated,
      if (ventilationMode != null && ventilationMode.isNotEmpty) 'ventilationMode': ventilationMode,
      if (fio2 != null) 'fio2': fio2,
      if (peep != null) 'peep': peep,
      'onVasopressors': onVasopressors,
      if (vasopressorDetails != null && vasopressorDetails.isNotEmpty) 'vasopressorDetails': vasopressorDetails,
      'onRenalSupport': onRenalSupport,
      if (renalSupportDetails != null && renalSupportDetails.isNotEmpty) 'renalSupportDetails': renalSupportDetails,
      if (sedationScore != null && sedationScore.isNotEmpty) 'sedationScore': sedationScore,
      'sepsisAlert': sepsisAlert,
    };

    await _db.transaction(() async {
      await _db.into(_db.localIcuAdmissions).insert(LocalIcuAdmissionsCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            patientId: patientId,
            admissionId: admissionId,
            icuType: Value(icuType),
            admissionReason: admissionReason,
            apacheScore: Value(apacheScore),
            sofaScore: Value(sofaScore),
            ventilated: Value(ventilated),
            ventilationMode: Value(ventilationMode),
            fio2: Value(fio2),
            peep: Value(peep),
            onVasopressors: Value(onVasopressors),
            vasopressorDetails: Value(vasopressorDetails),
            onRenalSupport: Value(onRenalSupport),
            renalSupportDetails: Value(renalSupportDetails),
            sedationScore: Value(sedationScore),
            sepsisAlert: Value(sepsisAlert),
            admittedAt: Value(now),
            createdAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'icu_admission',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    return IcuAdmissionModel(
      icuAdmissionId: localId,
      patientId: patientId,
      admissionId: admissionId,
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
      admittedAt: now,
      createdAt: now,
      updatedAt: now,
      isActive: true,
      version: 0,
    );
  }

  @override
  Future<IcuAdmissionModel> getIcuAdmissionById(String icuAdmissionId) async {
    final local = await _db.getIcuAdmissionById(icuAdmissionId);
    if (local != null) return _admissionFromLocal(local);

    final response = await _apiClient.get('${Endpoints.icuAdmissions}/$icuAdmissionId');
    final data = _unwrap(response.data);
    final model = IcuAdmissionModel.fromJson(data);
    await _cacheAdmissionFromServer(data);
    return model;
  }

  @override
  Future<({List<IcuAdmissionModel> icu, List<IcuAdmissionModel> hdu})> getCensus() async {
    final rows = await _db.watchIcuAdmissions().first;
    final models = rows.map(_admissionFromLocal).toList();
    return (
      icu: models.where((m) => m.icuType == 'icu').toList(),
      hdu: models.where((m) => m.icuType == 'hdu').toList(),
    );
  }

  @override
  Future<IcuAdmissionModel> dischargeFromICU({
    required String icuAdmissionId,
    String? dischargeDestination,
  }) async {
    final current = await _db.getIcuAdmissionById(icuAdmissionId);
    if (current == null) {
      throw StateError(
        'dischargeFromICU called for an ICU admission not present in the local cache '
        '($icuAdmissionId). Fetch via getIcuAdmissionById first so a baseVersion is available to send.',
      );
    }

    final mutationId = _uuid.v4();
    final now = DateTime.now();
    final payload = <String, dynamic>{
      if (dischargeDestination != null && dischargeDestination.isNotEmpty) 'dischargeDestination': dischargeDestination,
    };

    await _db.transaction(() async {
      await (_db.update(_db.localIcuAdmissions)..where((t) => t.id.equals(icuAdmissionId))).write(
        LocalIcuAdmissionsCompanion(
          dischargedAt: Value(now),
          dischargeDestination: dischargeDestination != null ? Value(dischargeDestination) : const Value.absent(),
          updatedAt: Value(now),
          hasPendingChanges: const Value(true),
        ),
      );

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'icu_admission',
            entityId: icuAdmissionId,
            operation: 'discharge',
            payloadJson: jsonEncode(payload),
            baseVersion: Value(current.version),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    final refreshed = await _db.getIcuAdmissionById(icuAdmissionId);
    return _admissionFromLocal(refreshed!);
  }

  // ---- Observations ---------------------------------------------------

  @override
  Future<({IcuObservationModel observation, String? earlyWarningLevel, int? earlyWarningScore})> recordObservation({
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
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final icuAdmission = await _db.getIcuAdmissionById(icuAdmissionId);

    final payload = <String, dynamic>{
      'icuAdmissionId': icuAdmissionId,
      if (temperature != null) 'temperature': temperature,
      if (bpSystolic != null) 'bpSystolic': bpSystolic,
      if (bpDiastolic != null) 'bpDiastolic': bpDiastolic,
      if (meanArterialPressure != null) 'meanArterialPressure': meanArterialPressure,
      if (heartRate != null) 'heartRate': heartRate,
      if (respiratoryRate != null) 'respiratoryRate': respiratoryRate,
      if (spo2 != null) 'spo2': spo2,
      if (etco2 != null) 'etco2': etco2,
      if (gcsTotal != null) 'gcsTotal': gcsTotal,
      if (rassScore != null) 'rassScore': rassScore,
      if (pupilLeft != null && pupilLeft.isNotEmpty) 'pupilLeft': pupilLeft,
      if (pupilRight != null && pupilRight.isNotEmpty) 'pupilRight': pupilRight,
      if (urineOutputMlHr != null) 'urineOutputMlHr': urineOutputMlHr,
      if (cvp != null) 'cvp': cvp,
      if (icp != null) 'icp': icp,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };

    await _db.transaction(() async {
      await _db.into(_db.localIcuObservations).insert(LocalIcuObservationsCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            icuAdmissionId: icuAdmissionId,
            patientId: Value(icuAdmission?.patientId),
            observedAt: Value(now),
            temperature: Value(temperature),
            bpSystolic: Value(bpSystolic),
            bpDiastolic: Value(bpDiastolic),
            meanArterialPressure: Value(meanArterialPressure),
            heartRate: Value(heartRate),
            respiratoryRate: Value(respiratoryRate),
            spo2: Value(spo2),
            etco2: Value(etco2),
            gcsTotal: Value(gcsTotal),
            rassScore: Value(rassScore),
            pupilLeft: Value(pupilLeft),
            pupilRight: Value(pupilRight),
            urineOutputMlHr: Value(urineOutputMlHr),
            cvp: Value(cvp),
            icp: Value(icp),
            notes: Value(notes),
            createdAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'icu_observation',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    // Computed the same way icu.controller.js's computeEarlyWarningFlag
    // does, so the badge shown immediately after an offline-created
    // observation matches what the server will compute once it syncs —
    // this is a client-side mirror, not a persisted value (see
    // LocalIcuObservations' doc comment: no score column exists).
    final ews = _computeEarlyWarningFlag(
      respiratoryRate: respiratoryRate,
      spo2: spo2,
      bpSystolic: bpSystolic,
      heartRate: heartRate,
      gcsTotal: gcsTotal,
    );

    return (
      observation: IcuObservationModel(
        observationId: localId,
        icuAdmissionId: icuAdmissionId,
        patientId: icuAdmission?.patientId,
        observedAt: now,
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
      ),
      earlyWarningLevel: ews.level,
      earlyWarningScore: ews.score,
    );
  }

  ({int score, String level}) _computeEarlyWarningFlag({
    int? respiratoryRate,
    double? spo2,
    int? bpSystolic,
    int? heartRate,
    int? gcsTotal,
  }) {
    var score = 0;
    if (respiratoryRate != null) {
      if (respiratoryRate > 24 || respiratoryRate < 9) {
        score += 3;
      } else if (respiratoryRate > 20) {
        score += 1;
      }
    }
    if (spo2 != null && spo2 < 92) score += 3;
    if (bpSystolic != null && (bpSystolic < 90 || bpSystolic > 200)) score += 3;
    if (heartRate != null) {
      if (heartRate > 130 || heartRate < 40) {
        score += 3;
      } else if (heartRate > 110) {
        score += 1;
      }
    }
    if (gcsTotal != null && gcsTotal < 15) score += 3;
    final level = score >= 5 ? 'critical' : (score >= 3 ? 'escalate' : 'stable');
    return (score: score, level: level);
  }

  @override
  Future<List<IcuObservationModel>> getObservations(String icuAdmissionId, {int limit = 20}) async {
    final rows = await _db.watchIcuObservations(icuAdmissionId).first;
    return rows.take(limit).map(_observationFromLocal).toList();
  }

  // ---- Infusions --------------------------------------------------------

  @override
  Future<InfusionModel> startInfusion({
    required String admissionId,
    required String patientId,
    required String drugName,
    String? concentration,
    double? rateMlHr,
    double? totalVolumeMl,
    String route = 'IV',
    String? reason,
  }) async {
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      'admissionId': admissionId,
      'patientId': patientId,
      'drugName': drugName,
      if (concentration != null && concentration.isNotEmpty) 'concentration': concentration,
      if (rateMlHr != null) 'rateMlHr': rateMlHr,
      if (totalVolumeMl != null) 'totalVolumeMl': totalVolumeMl,
      'route': route,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    };

    await _db.transaction(() async {
      await _db.into(_db.localInfusions).insert(LocalInfusionsCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            patientId: Value(patientId),
            admissionId: admissionId,
            drugName: drugName,
            concentration: Value(concentration),
            rateMlHr: Value(rateMlHr),
            totalVolumeMl: Value(totalVolumeMl),
            route: Value(route),
            startedAt: Value(now),
            reason: Value(reason),
            createdAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'infusion_record',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    return InfusionModel(
      infusionId: localId,
      patientId: patientId,
      admissionId: admissionId,
      drugName: drugName,
      concentration: concentration,
      rateMlHr: rateMlHr,
      totalVolumeMl: totalVolumeMl,
      route: route,
      startedAt: now,
      reason: reason,
      isActive: true,
    );
  }

  @override
  Future<List<InfusionModel>> getInfusions(String admissionId) async {
    final rows = await _db.watchInfusions(admissionId).first;
    return rows.map(_infusionFromLocal).toList();
  }

  @override
  Future<InfusionModel> stopInfusion(String infusionId, {String? reason}) async {
    final current = await _db.getInfusionById(infusionId);
    if (current == null) {
      throw StateError(
        'stopInfusion called for an infusion not present in the local cache '
        '($infusionId). Fetch via getInfusions first so a baseVersion is available to send.',
      );
    }

    final mutationId = _uuid.v4();
    final now = DateTime.now();
    final payload = <String, dynamic>{
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    };

    await _db.transaction(() async {
      await (_db.update(_db.localInfusions)..where((t) => t.id.equals(infusionId))).write(
        LocalInfusionsCompanion(
          stoppedAt: Value(now),
          reason: reason != null ? Value(reason) : const Value.absent(),
          updatedAt: Value(now),
          hasPendingChanges: const Value(true),
        ),
      );

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'infusion_record',
            entityId: infusionId,
            operation: 'stop',
            payloadJson: jsonEncode(payload),
            baseVersion: Value(current.version),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    final refreshed = await _db.getInfusionById(infusionId);
    return _infusionFromLocal(refreshed!);
  }

  // ---- Dashboard (online-only — see file header) -----------------------

  @override
  Future<Map<String, dynamic>> getDashboard(String unitType) async {
    final response = await _apiClient.get('${Endpoints.icuDashboard}/$unitType');
    return _unwrap(response.data);
  }

  // ---- Local <-> model mapping -----------------------------------------

  IcuAdmissionModel _admissionFromLocal(LocalIcuAdmission row) {
    final fullName = '${row.patientFirstName ?? ''} ${row.patientLastName ?? ''}'.trim();
    return IcuAdmissionModel(
      icuAdmissionId: row.id,
      patientId: row.patientId,
      admissionId: row.admissionId,
      hospitalNo: row.patientHospitalNo,
      patientName: fullName.isNotEmpty ? fullName : null,
      wardName: row.wardName,
      bedNumber: row.bedNumber,
      icuType: row.icuType,
      admissionReason: row.admissionReason,
      apacheScore: row.apacheScore,
      sofaScore: row.sofaScore,
      ventilated: row.ventilated,
      ventilationMode: row.ventilationMode,
      fio2: row.fio2,
      peep: row.peep,
      onVasopressors: row.onVasopressors,
      vasopressorDetails: row.vasopressorDetails,
      onRenalSupport: row.onRenalSupport,
      renalSupportDetails: row.renalSupportDetails,
      sedationScore: row.sedationScore,
      sepsisAlert: row.sepsisAlert,
      admittedAt: row.admittedAt,
      dischargedAt: row.dischargedAt,
      dischargeDestination: row.dischargeDestination,
      admittedByName: row.admittedByName,
      admittedByEmployeeNo: row.admittedByEmployeeNo,
      isActive: row.dischargedAt == null,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      version: row.version,
    );
  }

  IcuObservationModel _observationFromLocal(LocalIcuObservation row) {
    return IcuObservationModel(
      observationId: row.id,
      icuAdmissionId: row.icuAdmissionId,
      patientId: row.patientId,
      observedAt: row.observedAt,
      temperature: row.temperature,
      bpSystolic: row.bpSystolic,
      bpDiastolic: row.bpDiastolic,
      meanArterialPressure: row.meanArterialPressure,
      heartRate: row.heartRate,
      respiratoryRate: row.respiratoryRate,
      spo2: row.spo2,
      etco2: row.etco2,
      gcsTotal: row.gcsTotal,
      rassScore: row.rassScore,
      pupilLeft: row.pupilLeft,
      pupilRight: row.pupilRight,
      urineOutputMlHr: row.urineOutputMlHr,
      cvp: row.cvp,
      icp: row.icp,
      notes: row.notes,
    );
  }

  InfusionModel _infusionFromLocal(LocalInfusion row) {
    return InfusionModel(
      infusionId: row.id,
      patientId: row.patientId,
      admissionId: row.admissionId,
      drugName: row.drugName,
      concentration: row.concentration,
      rateMlHr: row.rateMlHr,
      totalVolumeMl: row.totalVolumeMl,
      route: row.route,
      startedAt: row.startedAt,
      stoppedAt: row.stoppedAt,
      reason: row.reason,
      notes: row.notes,
      isActive: row.stoppedAt == null,
    );
  }

  Future<void> _cacheAdmissionFromServer(Map<String, dynamic> data) async {
    final id = (data['icuAdmissionId'] ?? data['id'])?.toString();
    if (id == null) return;
    await _db.upsertIcuAdmissionFromServer(LocalIcuAdmissionsCompanion.insert(
      id: id,
      patientId: data['patientId']?.toString() ?? '',
      admissionId: data['admissionId']?.toString() ?? '',
      icuType: Value(data['icuType'] as String? ?? 'icu'),
      admissionReason: data['admissionReason'] as String? ?? '',
      apacheScore: Value((data['apacheScore'] as num?)?.toInt()),
      sofaScore: Value((data['sofaScore'] as num?)?.toInt()),
      ventilated: Value(data['ventilated'] as bool? ?? false),
      ventilationMode: Value(data['ventilationMode'] as String?),
      fio2: Value((data['fio2'] as num?)?.toDouble()),
      peep: Value((data['peep'] as num?)?.toDouble()),
      onVasopressors: Value(data['onVasopressors'] as bool? ?? false),
      vasopressorDetails: Value(data['vasopressorDetails'] as String?),
      onRenalSupport: Value(data['onRenalSupport'] as bool? ?? false),
      renalSupportDetails: Value(data['renalSupportDetails'] as String?),
      sedationScore: Value(data['sedationScore'] as String?),
      sepsisAlert: Value(data['sepsisAlert'] as bool? ?? false),
      admittedAt: Value(DateTime.tryParse(data['admittedAt']?.toString() ?? '')),
      dischargedAt: Value(DateTime.tryParse(data['dischargedAt']?.toString() ?? '')),
      dischargeDestination: Value(data['dischargeDestination'] as String?),
      createdAt: Value(DateTime.tryParse(data['createdAt']?.toString() ?? '')),
      updatedAt: Value(DateTime.tryParse(data['updatedAt']?.toString() ?? '')),
      version: Value((data['version'] as num?)?.toInt() ?? 0),
      hasPendingChanges: const Value(false),
      patientHospitalNo: Value(data['hospitalNo'] as String?),
      wardName: Value(data['wardName'] as String?),
      bedNumber: Value(data['bedNumber'] as String?),
      admittedByName: Value(data['admittedByName'] as String?),
      admittedByEmployeeNo: Value(data['admittedByEmployeeNo'] as String?),
    ));
  }
}
