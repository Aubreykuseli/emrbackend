// lib/data/repositories/emergency_repository_impl.dart
//
// Offline-first rewrite. registerAndTriage (existing-patient or
// unidentified paths)/getCaseById/getQueue/updateTriage now go through
// LocalEmergencyRegistrations + the pending_mutations outbox, exactly the
// same pattern as AdmissionRepositoryImpl. This requires:
//   1. migrations/2026071601_emergency_offline_sync.sql to have been run
//      against the backend database (adds updated_at/version).
//   2. `dart run build_runner build --delete-conflicting-outputs` to have
//      been run in this Flutter project, so LocalEmergencyRegistrations /
//      LocalEmergencyRegistrationsCompanion actually exist in the
//      generated app_database.g.dart. See README.md's "Emergency offline
//      sync" section for the full setup steps — nothing in this file
//      compiles until that generation step has run.
//
// Deliberately still online-only, same reasoning as
// AdmissionRepositoryImpl's transferPatient/dischargePatient/getWardBeds:
//   - registerAndTriage's "brand-new patient" path (no patientId, not
//     unidentified) — creating a patient record needs a synchronous round
//     trip for a server-issued patientId + hospital_no (DB trigger — see
//     patients.controller.js's registerPatient). Every other create flow
//     in this app (admissions, appointments) already requires the patient
//     to exist first for the same reason; this keeps that same invariant
//     instead of inventing a fragile "create patient, then create
//     emergency registration once the patient syncs" outbox dependency
//     chain. Use the "unidentified" path instead if truly offline.
//   - startResuscitation/getResuscitationById/updateResuscitation — a
//     fast-moving, short-lived record during an active code; not
//     something browsed/edited offline the way a queue is.
//   - escalate — a one-shot disposition action, same spirit as
//     dischargePatient.

import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/local/app_database.dart';
import 'package:mustteach_emr/data/models/emergency_model.dart';
import 'package:mustteach_emr/data/repositories/emergency_repository.dart';

const _uuid = Uuid();

class EmergencyRepositoryImpl implements EmergencyRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;
  final String? Function() _currentUserId;

  EmergencyRepositoryImpl({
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

  @override
  Future<EmergencyCaseModel> registerAndTriage({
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
    final isNewPatientMode = !isUnidentified &&
        (patientId == null || patientId.isEmpty) &&
        firstName != null &&
        firstName.isNotEmpty &&
        lastName != null &&
        lastName.isNotEmpty;

    final vitalsPayload = <String, dynamic>{
      if (systolicBP != null) 'systolicBP': systolicBP,
      if (diastolicBP != null) 'diastolicBP': diastolicBP,
      if (heartRate != null) 'heartRate': heartRate,
      if (respiratoryRate != null) 'respiratoryRate': respiratoryRate,
      if (temperature != null) 'temperature': temperature,
      if (spO2 != null) 'spO2': spO2,
      if (consciousnessLevel != null && consciousnessLevel.isNotEmpty) 'consciousnessLevel': consciousnessLevel,
      if (painScore != null) 'painScore': painScore,
    };

    if (isNewPatientMode) {
      // Online-only — see file header.
      final payload = <String, dynamic>{
        'isUnidentified': false,
        'firstName': firstName,
        'lastName': lastName,
        if (dateOfBirth != null && dateOfBirth.isNotEmpty) 'dateOfBirth': dateOfBirth,
        if (sex != null && sex.isNotEmpty) 'sex': sex,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        'arrivalMode': arrivalMode,
        'presentingEmergency': presentingEmergency,
        'triageCategory': triageCategory,
        ...vitalsPayload,
      };
      final response = await _apiClient.post(Endpoints.emergencyTriage, data: payload);
      final data = _unwrap(response.data);
      final model = EmergencyCaseModel.fromJson(data);
      // Cache immediately so the (now local-first) queue watch shows this
      // case right away instead of waiting for the next periodic pull.
      await _cacheFromServer(data);
      return model;
    }

    // Existing patient or unidentified — fully offline-first.
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();

    // FIX (same "Unknown" flash as AdmissionRepositoryImpl.createAdmission):
    // for the existing-patient path, patientDisplayName is already known —
    // the registration form's patient search field just returned it — so
    // there's no reason to leave patientFirstName/patientLastName blank
    // and show "Unknown" until the next sync pull fills them in.
    final nameParts = (patientDisplayName ?? '').trim().split(RegExp(r'\s+'));
    final patientFirstName = nameParts.isNotEmpty && nameParts.first.isNotEmpty ? nameParts.first : null;
    final patientLastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : null;

    final payload = <String, dynamic>{
      if (patientId != null && patientId.isNotEmpty) 'patientId': patientId,
      'isUnidentified': isUnidentified,
      if (tempName != null && tempName.isNotEmpty) 'tempName': tempName,
      'arrivalMode': arrivalMode,
      'presentingEmergency': presentingEmergency,
      'triageCategory': triageCategory,
      ...vitalsPayload,
    };

    await _db.transaction(() async {
      await _db.into(_db.localEmergencyRegistrations).insert(LocalEmergencyRegistrationsCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            patientId: Value(patientId),
            isUnidentified: Value(isUnidentified),
            tempName: Value(tempName),
            arrivalTime: Value(now),
            arrivalMode: Value(arrivalMode),
            presentingEmergency: presentingEmergency,
            triageCategory: Value(triageCategory),
            triageTime: Value(now),
            systolicBP: Value(systolicBP),
            diastolicBP: Value(diastolicBP),
            heartRate: Value(heartRate),
            respiratoryRate: Value(respiratoryRate),
            temperature: Value(temperature),
            spO2: Value(spO2),
            consciousnessLevel: Value(consciousnessLevel),
            painScore: Value(painScore),
            createdAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
            patientFirstName: Value(patientFirstName),
            patientLastName: Value(patientLastName),
            patientHospitalNo: Value(patientHospitalNo),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'emergency_registration',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    return EmergencyCaseModel(
      emergencyRegistrationId: localId,
      patientId: patientId,
      isUnidentified: isUnidentified,
      tempName: tempName,
      hospitalNo: patientHospitalNo,
      patientName: patientDisplayName ?? tempName,
      arrivalTime: now,
      arrivalMode: arrivalMode,
      presentingEmergency: presentingEmergency,
      triageCategory: triageCategory,
      triageTime: now,
      systolicBP: systolicBP,
      diastolicBP: diastolicBP,
      heartRate: heartRate,
      respiratoryRate: respiratoryRate,
      temperature: temperature,
      spO2: spO2,
      consciousnessLevel: consciousnessLevel,
      painScore: painScore,
      createdAt: now,
      updatedAt: now,
      version: 0,
    );
  }

  @override
  Future<EmergencyCaseModel> getCaseById(String emergencyRegistrationId) async {
    final local = await _db.getEmergencyRegistrationById(emergencyRegistrationId);
    if (local != null) return _fromLocal(local);

    final response = await _apiClient.get('${Endpoints.emergencyTriage}/$emergencyRegistrationId');
    final data = _unwrap(response.data);
    final model = EmergencyCaseModel.fromJson(data);
    await _cacheFromServer(data);
    return model;
  }

  @override
  Future<EmergencyQueueResult> getQueue({int limit = 50, bool includeClosed = false}) async {
    final rows = await _db.watchEmergencyRegistrations(includeClosed: includeClosed).first;
    final models = rows.map(_fromLocal).toList();

    List<EmergencyCaseModel> bucket(String category) =>
        models.where((m) => m.triageCategory == category).take(limit).toList();

    final immediate = bucket('immediate');
    final urgent = bucket('urgent');
    final lessUrgent = bucket('less_urgent');
    final nonUrgent = bucket('non_urgent');
    final deceased = bucket('deceased');

    return EmergencyQueueResult(
      immediate: immediate,
      urgent: urgent,
      lessUrgent: lessUrgent,
      nonUrgent: nonUrgent,
      deceased: deceased,
      totals: {
        'immediate': immediate.length,
        'urgent': urgent.length,
        'less_urgent': lessUrgent.length,
        'non_urgent': nonUrgent.length,
        'deceased': deceased.length,
      },
    );
  }

  @override
  Future<EmergencyCaseModel> updateTriage(
    String emergencyRegistrationId, {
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
    final current = await _db.getEmergencyRegistrationById(emergencyRegistrationId);
    if (current == null) {
      throw StateError(
        'updateTriage called for an emergency registration not present in the local cache '
        '($emergencyRegistrationId). Fetch via getCaseById first so a baseVersion is available to send.',
      );
    }

    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      if (triageCategory != null) 'triageCategory': triageCategory,
      if (systolicBP != null) 'systolicBP': systolicBP,
      if (diastolicBP != null) 'diastolicBP': diastolicBP,
      if (heartRate != null) 'heartRate': heartRate,
      if (respiratoryRate != null) 'respiratoryRate': respiratoryRate,
      if (temperature != null) 'temperature': temperature,
      if (spO2 != null) 'spO2': spO2,
      if (consciousnessLevel != null) 'consciousnessLevel': consciousnessLevel,
      if (painScore != null) 'painScore': painScore,
      if (outcome != null) 'outcome': outcome,
    };

    await _db.transaction(() async {
      // Unlike the backend's jsonb merge, each vital here is its own
      // column — leaving a field as Value.absent() below already means
      // "don't touch it", so no manual current+patch merge is needed the
      // way updateTriageScore's buildVitalsPatch does server-side.
      await (_db.update(_db.localEmergencyRegistrations)..where((t) => t.id.equals(emergencyRegistrationId))).write(
        LocalEmergencyRegistrationsCompanion(
          triageCategory: triageCategory != null ? Value(triageCategory) : const Value.absent(),
          systolicBP: systolicBP != null ? Value(systolicBP) : const Value.absent(),
          diastolicBP: diastolicBP != null ? Value(diastolicBP) : const Value.absent(),
          heartRate: heartRate != null ? Value(heartRate) : const Value.absent(),
          respiratoryRate: respiratoryRate != null ? Value(respiratoryRate) : const Value.absent(),
          temperature: temperature != null ? Value(temperature) : const Value.absent(),
          spO2: spO2 != null ? Value(spO2) : const Value.absent(),
          consciousnessLevel: consciousnessLevel != null ? Value(consciousnessLevel) : const Value.absent(),
          painScore: painScore != null ? Value(painScore) : const Value.absent(),
          outcome: outcome != null ? Value(outcome) : const Value.absent(),
          outcomeTime: outcome != null ? Value(now) : const Value.absent(),
          updatedAt: Value(now),
          hasPendingChanges: const Value(true),
        ),
      );

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'emergency_registration',
            entityId: emergencyRegistrationId,
            operation: 'update',
            payloadJson: jsonEncode(payload),
            baseVersion: Value(current.version),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    final refreshed = await _db.getEmergencyRegistrationById(emergencyRegistrationId);
    return _fromLocal(refreshed!);
  }

  @override
  Future<ResuscitationModel> startResuscitation({
    required String patientId,
    String? encounterId,
    String? emergencyRegistrationId,
    String? arrestTime,
    String? rhythmAtArrest,
    String? cprStarted,
    String? notes,
  }) async {
    // Online-only — see file header.
    final payload = <String, dynamic>{
      'patientId': patientId,
      if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
      if (emergencyRegistrationId != null && emergencyRegistrationId.isNotEmpty) 'emergencyRegistrationId': emergencyRegistrationId,
      if (arrestTime != null) 'arrestTime': arrestTime,
      if (rhythmAtArrest != null && rhythmAtArrest.isNotEmpty) 'rhythmAtArrest': rhythmAtArrest,
      if (cprStarted != null) 'cprStarted': cprStarted,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };
    final response = await _apiClient.post(Endpoints.emergencyResuscitate, data: payload);
    final data = _unwrap(response.data);

    // startResuscitation flags the parent ED case's outcome server-side
    // (see emergency.controller.js) — refresh the local copy so that shows
    // up immediately instead of waiting for the next sync pull.
    if (emergencyRegistrationId != null) {
      await _refreshLocalFromServer(emergencyRegistrationId);
    }
    return ResuscitationModel.fromJson(data);
  }

  @override
  Future<ResuscitationModel> getResuscitationById(String resuscitationId) async {
    // Online-only — see file header.
    final response = await _apiClient.get('${Endpoints.emergencyResuscitate}/$resuscitationId');
    final data = _unwrap(response.data);
    return ResuscitationModel.fromJson(data);
  }

  @override
  Future<ResuscitationModel> updateResuscitation(
    String resuscitationId, {
    String? roscTime,
    String? outcome,
    String? medicationsGiven,
    int? defibrillationCount,
    int? totalCprDurationMins,
    String? notes,
  }) async {
    // Online-only — see file header.
    final payload = <String, dynamic>{
      if (roscTime != null) 'roscTime': roscTime,
      if (outcome != null) 'outcome': outcome,
      if (medicationsGiven != null) 'medicationsGiven': medicationsGiven,
      if (defibrillationCount != null) 'defibrillationCount': defibrillationCount,
      if (totalCprDurationMins != null) 'totalCprDurationMins': totalCprDurationMins,
      if (notes != null) 'notes': notes,
    };
    final response = await _apiClient.put('${Endpoints.emergencyResuscitate}/$resuscitationId', data: payload);
    final data = _unwrap(response.data);
    return ResuscitationModel.fromJson(data);
  }

  @override
  Future<bool> escalate({
    required String emergencyRegistrationId,
    required String escalationType,
    required String reason,
  }) async {
    // Online-only — see file header.
    final response = await _apiClient.post(Endpoints.emergencyEscalate, data: {
      'emergencyRegistrationId': emergencyRegistrationId,
      'escalationType': escalationType,
      'reason': reason,
    });
    final json = response.data as Map<String, dynamic>;
    final ok = json['success'] == true;
    if (ok) await _refreshLocalFromServer(emergencyRegistrationId);
    return ok;
  }

  /// Re-fetches this ED case from the server and refreshes every local
  /// display field — used after resuscitation-start/escalate (both
  /// online-only actions that change server-side outcome/version) so the
  /// local cache doesn't lag behind a change this device itself just made.
  Future<void> _refreshLocalFromServer(String emergencyRegistrationId) async {
    try {
      final response = await _apiClient.get('${Endpoints.emergencyTriage}/$emergencyRegistrationId');
      final data = _unwrap(response.data);
      await _cacheFromServer(data);
    } catch (_) {
      // Best-effort — the action itself already succeeded server-side.
    }
  }

  EmergencyCaseModel _fromLocal(LocalEmergencyRegistration row) {
    final fullName = '${row.patientFirstName ?? ''} ${row.patientLastName ?? ''}'.trim();
    return EmergencyCaseModel(
      emergencyRegistrationId: row.id,
      patientId: row.patientId,
      isUnidentified: row.isUnidentified,
      tempName: row.tempName,
      hospitalNo: row.patientHospitalNo,
      patientName: fullName.isNotEmpty ? fullName : row.tempName,
      arrivalTime: row.arrivalTime,
      arrivalMode: row.arrivalMode,
      presentingEmergency: row.presentingEmergency,
      triageCategory: row.triageCategory,
      triageTime: row.triageTime,
      systolicBP: row.systolicBP,
      diastolicBP: row.diastolicBP,
      heartRate: row.heartRate,
      respiratoryRate: row.respiratoryRate,
      temperature: row.temperature,
      spO2: row.spO2,
      consciousnessLevel: row.consciousnessLevel,
      painScore: row.painScore,
      triagedByName: row.triagedByName,
      triagedByEmployeeNo: row.triagedByEmployeeNo,
      outcome: row.outcome,
      outcomeTime: row.outcomeTime,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      version: row.version,
    );
  }

  Future<void> _cacheFromServer(Map<String, dynamic> data) async {
    final id = (data['emergencyRegistrationId'] ?? data['id'])?.toString();
    if (id == null) return;
    await _db.upsertEmergencyRegistrationFromServer(LocalEmergencyRegistrationsCompanion.insert(
      id: id,
      patientId: Value(data['patientId']?.toString()),
      isUnidentified: Value(data['isUnidentified'] as bool? ?? false),
      tempName: Value(data['tempName'] as String?),
      arrivalTime: Value(DateTime.tryParse(data['arrivalTime']?.toString() ?? '')),
      arrivalMode: Value(data['arrivalMode'] as String?),
      presentingEmergency: data['presentingEmergency'] as String? ?? '',
      triageCategory: Value(data['triageCategory'] as String? ?? 'non_urgent'),
      triageTime: Value(DateTime.tryParse(data['triageTime']?.toString() ?? '')),
      systolicBP: Value((data['systolicBP'] as num?)?.toInt()),
      diastolicBP: Value((data['diastolicBP'] as num?)?.toInt()),
      heartRate: Value((data['heartRate'] as num?)?.toInt()),
      respiratoryRate: Value((data['respiratoryRate'] as num?)?.toInt()),
      temperature: Value((data['temperature'] as num?)?.toDouble()),
      spO2: Value((data['spO2'] as num?)?.toDouble()),
      consciousnessLevel: Value(data['consciousnessLevel'] as String?),
      painScore: Value((data['painScore'] as num?)?.toInt()),
      outcome: Value(data['outcome'] as String?),
      outcomeTime: Value(DateTime.tryParse(data['outcomeTime']?.toString() ?? '')),
      createdAt: Value(DateTime.tryParse(data['createdAt']?.toString() ?? '')),
      updatedAt: Value(DateTime.tryParse(data['updatedAt']?.toString() ?? '')),
      version: Value((data['version'] as num?)?.toInt() ?? 0),
      hasPendingChanges: const Value(false),
      patientHospitalNo: Value(data['hospitalNo'] as String?),
      triagedByName: Value(data['triagedByName'] as String?),
      triagedByEmployeeNo: Value(data['triagedByEmployeeNo'] as String?),
    ));
  }
}
