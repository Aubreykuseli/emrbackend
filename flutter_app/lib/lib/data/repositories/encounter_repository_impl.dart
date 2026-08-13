// lib/data/repositories/encounter_repository_impl.dart
//
// Offline-first, same recipe as admission_repository_impl.dart:
// searchEncounters/getEncounterById/createEncounter/updateEncounter read
// and write through the local Drift cache (LocalEncounters), with offline
// writes queued in PendingMutations and picked up by EncounterSyncAdapter
// (see sync_service.dart). closeEncounter is left online-only for now —
// same reasoning as AdmissionRepositoryImpl's transferPatient/
// dischargePatient: a state-transition action, not a copy-paste of the
// update() pattern.

import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/local/app_database.dart';
import 'package:mustteach_emr/data/models/encounter_model.dart';
import 'package:mustteach_emr/data/repositories/encounter_repository.dart';

const _uuid = Uuid();

class EncounterRepositoryImpl implements EncounterRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;
  final String? Function() _currentUserId;

  EncounterRepositoryImpl({
    required ApiClient apiClient,
    required AppDatabase db,
    required String? Function() currentUserId,
  })  : _apiClient = apiClient,
        _db = db,
        _currentUserId = currentUserId;

  @override
  Future<EncounterSearchResult> searchEncounters({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? encounterType,
  }) async {
    var rows = await _db.watchEncounters(status: status).first;

    if (encounterType != null && encounterType.isNotEmpty) {
      rows = rows.where((r) => r.encounterType == encounterType).toList();
    }
    if (search != null && search.trim().length >= 2) {
      final term = search.trim().toLowerCase();
      rows = rows.where((r) {
        final name = '${r.patientFirstName ?? ''} ${r.patientLastName ?? ''}'.toLowerCase();
        final complaint = (r.chiefComplaint ?? '').toLowerCase();
        final hosp = (r.patientHospitalNo ?? '').toLowerCase();
        return name.contains(term) || complaint.contains(term) || hosp.contains(term);
      }).toList();
    }

    final ascending = orderDir == 'asc';
    int cmp(LocalEncounter a, LocalEncounter b) {
      int result;
      switch (orderBy) {
        case 'encounter_type':
          result = a.encounterType.compareTo(b.encounterType);
          break;
        case 'department_name':
          result = (a.departmentName ?? '').compareTo(b.departmentName ?? '');
          break;
        case 'patient_name':
          final an = '${a.patientFirstName ?? ''} ${a.patientLastName ?? ''}';
          final bn = '${b.patientFirstName ?? ''} ${b.patientLastName ?? ''}';
          result = an.compareTo(bn);
          break;
        case 'status':
          result = a.status.compareTo(b.status);
          break;
        default:
          final ac = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bc = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          result = ac.compareTo(bc);
      }
      return ascending ? result : -result;
    }

    rows.sort(cmp);

    final start = ((page - 1) * limit).clamp(0, rows.length);
    final end = (start + limit).clamp(0, rows.length);
    return EncounterSearchResult(
      encounters: rows.sublist(start, end).map(_fromLocal).toList(),
      currentPage: page,
      totalPages: (rows.length / limit).ceil().clamp(1, 1 << 30),
      total: rows.length,
      limit: limit,
    );
  }

  @override
  Future<EncounterModel> getEncounterById(String encounterId) async {
    final local = await _db.getEncounterById(encounterId);
    if (local != null) return _fromLocal(local);

    final response = await _apiClient.get('${Endpoints.encounters}/$encounterId');
    final data = _unwrap(response.data);
    final model = EncounterModel.fromJson(data);
    await _cacheFromServer(data);
    return model;
  }

  @override
  Future<EncounterModel> createEncounter({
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
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      'patientId': patientId,
      'encounterType': encounterType,
      if (departmentId != null && departmentId.isNotEmpty) 'departmentId': departmentId,
      if (chiefComplaint != null && chiefComplaint.isNotEmpty) 'chiefComplaint': chiefComplaint,
      if (referralReason != null && referralReason.isNotEmpty) 'referralReason': referralReason,
      // NOTE: the backend's encounterCreateSchema (validators.js) names
      // this field `referredToDepart` (typo, missing "ment") — not
      // `referredToDept`. The DB column and GET-response field really are
      // `referred_to_dept` (correct spelling); only this POST/PUT request
      // key needs the typo to pass Zod validation. Sending the "correct"
      // spelling here would just get silently stripped by Zod and the
      // referral-to-department would never actually save.
      if (referredToDept != null && referredToDept.isNotEmpty) 'referredToDepart': referredToDept,
      if (referredFromFacility != null && referredFromFacility.isNotEmpty)
        'referredFromFacility': referredFromFacility,
    };

    // FIX ("encounters showing Unknown and then shows real data"): same
    // reasoning as AdmissionRepositoryImpl.createAdmission — the
    // patient/department display columns on LocalEncounters are
    // denormalized fields that would otherwise only get filled in once
    // the background sync pulled the server's joined record back down.
    // The encounter form already has the patient's name/hospital no and
    // the department's display name in memory (just picked from
    // searchable dropdowns that fetched them), so write them into the
    // local row immediately.
    final nameParts = (patientDisplayName ?? '').trim().split(RegExp(r'\s+'));
    final patientFirstName = nameParts.isNotEmpty && nameParts.first.isNotEmpty ? nameParts.first : null;
    final patientLastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : null;

    await _db.transaction(() async {
      await _db.into(_db.localEncounters).insert(LocalEncountersCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            patientId: patientId,
            encounterType: Value(encounterType),
            departmentId: Value(departmentId),
            chiefComplaint: Value(chiefComplaint),
            referralReason: Value(referralReason),
            referredToDept: Value(referredToDept),
            referredFromFacility: Value(referredFromFacility),
            status: const Value('open'),
            createdAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
            patientFirstName: Value(patientFirstName),
            patientLastName: Value(patientLastName),
            patientHospitalNo: Value(patientHospitalNo),
            departmentName: Value(departmentDisplayName),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'encounter',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    return EncounterModel(
      encounterId: localId,
      patientId: patientId,
      patientName: patientDisplayName,
      hospitalNo: patientHospitalNo,
      encounterType: encounterType,
      departmentId: departmentId,
      departmentName: departmentDisplayName,
      chiefComplaint: chiefComplaint,
      referralReason: referralReason,
      referredToDept: referredToDept,
      referredFromFacility: referredFromFacility,
      status: 'open',
      createdAt: now,
      updatedAt: now,
      version: 0,
    );
  }

  @override
  Future<EncounterModel> updateEncounter(
    String encounterId, {
    String? chiefComplaint,
    String? referralReason,
    String? referredToDept,
    String? referredFromFacility,
  }) async {
    final current = await _db.getEncounterById(encounterId);
    if (current == null) {
      throw StateError(
        'updateEncounter called for an encounter not present in the local cache ($encounterId). '
        'Fetch via getEncounterById first so a baseVersion is available to send.',
      );
    }

    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      if (chiefComplaint != null) 'chiefComplaint': chiefComplaint,
      if (referralReason != null) 'referralReason': referralReason,
      // See the matching NOTE in createEncounter above — backend expects
      // `referredToDepart` (typo'd), not `referredToDept`.
      if (referredToDept != null) 'referredToDepart': referredToDept,
      if (referredFromFacility != null) 'referredFromFacility': referredFromFacility,
    };

    await _db.transaction(() async {
      await (_db.update(_db.localEncounters)..where((t) => t.id.equals(encounterId))).write(
        LocalEncountersCompanion(
          chiefComplaint: chiefComplaint != null ? Value(chiefComplaint) : const Value.absent(),
          referralReason: referralReason != null ? Value(referralReason) : const Value.absent(),
          referredToDept: referredToDept != null ? Value(referredToDept) : const Value.absent(),
          referredFromFacility:
              referredFromFacility != null ? Value(referredFromFacility) : const Value.absent(),
          updatedAt: Value(now),
          hasPendingChanges: const Value(true),
        ),
      );

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'encounter',
            entityId: encounterId,
            operation: 'update',
            payloadJson: jsonEncode(payload),
            baseVersion: Value(current.version),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    final refreshed = await _db.getEncounterById(encounterId);
    return _fromLocal(refreshed!);
  }

  @override
  Future<void> closeEncounter(String encounterId, {String? outcome}) async {
    // Online-only — see file header.
    await _apiClient.post('${Endpoints.encounters}/$encounterId/close', data: {
      if (outcome != null) 'outcome': outcome,
    });
    await (_db.update(_db.localEncounters)..where((t) => t.id.equals(encounterId))).write(
      LocalEncountersCompanion(
        status: const Value('completed'),
        outcome: Value(outcome),
        endTime: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<EncounterSearchResult> getPatientEncounters(String patientId, {int page = 1, int limit = 20}) async {
    final rows = await _db.watchEncounters(patientId: patientId).first;
    final start = ((page - 1) * limit).clamp(0, rows.length);
    final end = (start + limit).clamp(0, rows.length);
    return EncounterSearchResult(
      encounters: rows.sublist(start, end).map(_fromLocal).toList(),
      currentPage: page,
      totalPages: (rows.length / limit).ceil().clamp(1, 1 << 30),
      total: rows.length,
      limit: limit,
    );
  }

  EncounterModel _fromLocal(LocalEncounter row) {
    final fullName = '${row.patientFirstName ?? ''} ${row.patientLastName ?? ''}'.trim();
    return EncounterModel(
      encounterId: row.id,
      patientId: row.patientId,
      // Populated from the denormalized display columns synced down by
      // EncounterSyncAdapter — see the matching comment in
      // AdmissionRepositoryImpl._fromLocal.
      patientName: fullName.isNotEmpty ? fullName : null,
      hospitalNo: row.patientHospitalNo,
      encounterType: row.encounterType,
      departmentId: row.departmentId,
      departmentName: row.departmentName,
      primaryClinicianId: row.primaryClinicianId,
      clinicianFullName: row.clinicianFullName,
      chiefComplaint: row.chiefComplaint,
      referralReason: row.referralReason,
      referredToDept: row.referredToDept,
      referredFromFacility: row.referredFromFacility,
      status: row.status,
      outcome: row.outcome,
      endTime: row.endTime,
      createdAt: row.createdAt ?? DateTime.now(),
      updatedAt: row.updatedAt,
      version: row.version,
    );
  }

  Future<void> _cacheFromServer(Map<String, dynamic> data) async {
    final id = (data['encounterId'] ?? data['id'])?.toString();
    if (id == null) return;
    await _db.upsertEncounterFromServer(LocalEncountersCompanion.insert(
      id: id,
      patientId: data['patientId']?.toString() ?? data['patient_id']?.toString() ?? '',
      status: Value(data['status'] as String? ?? 'open'),
      version: Value(data['version'] as int? ?? 1),
      hasPendingChanges: const Value(false),
    ));
  }

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return responseData['data'] as Map<String, dynamic>;
    }
    return responseData as Map<String, dynamic>;
  }
}
