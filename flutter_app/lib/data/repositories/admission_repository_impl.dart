// lib/data/repositories/admission_repository_impl.dart
//
// Offline-first rewrite (Phase 3) for createAdmission/updateAdmission/
// getAdmissionById/search/getPatientAdmissions. transferPatient and
// dischargePatient are left online-only in this pass — same reasoning as
// appointment_repository_impl.dart's file header: each is a
// state-transition action (bed reassignment, ward census) that deserves
// its own dedicated look, not a copy-paste of the update() pattern.

import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/local/app_database.dart';
import 'package:mustteach_emr/data/models/admission_model.dart';
import 'package:mustteach_emr/data/repositories/admission_repository.dart';

const _uuid = Uuid();

class AdmissionRepositoryImpl implements AdmissionRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;
  final String? Function() _currentUserId;

  AdmissionRepositoryImpl({
    required ApiClient apiClient,
    required AppDatabase db,
    required String? Function() currentUserId,
  })  : _apiClient = apiClient,
        _db = db,
        _currentUserId = currentUserId;

  @override
  Future<AdmissionSearchResult> searchAdmissions({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
  }) async {
    final rows = await _db.watchAdmissions().first;
    final start = ((page - 1) * limit).clamp(0, rows.length);
    final end = (start + limit).clamp(0, rows.length);
    return AdmissionSearchResult(
      admissions: rows.sublist(start, end).map(_fromLocal).toList(),
      currentPage: page,
      totalPages: (rows.length / limit).ceil().clamp(1, 1 << 30),
      total: rows.length,
      limit: limit,
    );
  }

  @override
  Future<AdmissionModel> getAdmissionById(String admissionId) async {
    final local = await _db.getAdmissionById(admissionId);
    if (local != null) return _fromLocal(local);

    final response = await _apiClient.get('${Endpoints.admissions}/$admissionId');
    final data = _unwrap(response.data);
    final model = AdmissionModel.fromJson(data);
    await _cacheFromServer(data);
    return model;
  }

  @override
  Future<AdmissionModel> createAdmission({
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
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      'patientId': patientId,
      if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
      'wardId': wardId,
      if (bedId != null && bedId.isNotEmpty) 'bedId': bedId,
      'admissionType': admissionType ?? 'elective',
      if (admissionDiagnosis != null && admissionDiagnosis.isNotEmpty) 'admissionDiagnosis': admissionDiagnosis,
      if (expectedDischargeDate != null && expectedDischargeDate.isNotEmpty) 'expectedDischargeDate': expectedDischargeDate,
    };

    // Admission creation is the highest-stakes offline create in this
    // whole app — a duplicated record could double-occupy a bed (see the
    // matching comment on the backend's createAdmission). The
    // mutationId/applied_mutations idempotency path is what protects
    // against that on retry; nothing extra is needed client-side beyond
    // using the same outbox pattern as everything else.
    // FIX ("admissions showing Unknown and then shows real data"): the
    // ward/patient name columns on LocalAdmissions are denormalized
    // display fields that used to only ever get filled in once the
    // background sync pulled the server's joined record back down — for
    // a brand-new admission that meant the list legitimately showed
    // "Unknown"/"—" for however long that took. The admission form
    // already has the patient's name/hospital no and the ward/bed's
    // display name in memory (they were just picked from searchable
    // dropdowns that fetched them) — writing them into the local row
    // right away means the list never has to show a placeholder for data
    // the app already had.
    final nameParts = (patientDisplayName ?? '').trim().split(RegExp(r'\s+'));
    final patientFirstName = nameParts.isNotEmpty && nameParts.first.isNotEmpty ? nameParts.first : null;
    final patientLastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : null;

    await _db.transaction(() async {
      await _db.into(_db.localAdmissions).insert(LocalAdmissionsCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            patientId: patientId,
            encounterId: Value(encounterId),
            wardId: Value(wardId),
            bedId: Value(bedId),
            admissionType: Value(admissionType ?? 'elective'),
            admissionDiagnosis: Value(admissionDiagnosis),
            expectedDischargeDate: Value(
              expectedDischargeDate != null ? DateTime.tryParse(expectedDischargeDate) : null,
            ),
            status: const Value('admitted'),
            createdAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
            patientFirstName: Value(patientFirstName),
            patientLastName: Value(patientLastName),
            patientHospitalNo: Value(patientHospitalNo),
            wardName: Value(wardDisplayName),
            bedNumber: Value(bedDisplayNumber),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'admission',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    return AdmissionModel(
      admissionId: localId,
      patientId: patientId,
      patientName: patientDisplayName,
      hospitalNo: patientHospitalNo,
      wardId: wardId,
      wardName: wardDisplayName,
      bedId: bedId,
      bedNumber: bedDisplayNumber,
      admissionType: admissionType ?? 'elective',
      admissionDiagnosis: admissionDiagnosis,
      admissionDate: now,
      expectedDischargeDate: expectedDischargeDate != null ? DateTime.tryParse(expectedDischargeDate) : null,
      status: 'admitted',
      createdAt: now,
      version: 0,
      updatedAt: now,
    );
  }

  @override
  Future<AdmissionModel> updateAdmission(
    String admissionId, {
    String? admissionDiagnosis,
    String? expectedDischargeDate,
  }) async {
    final current = await _db.getAdmissionById(admissionId);
    if (current == null) {
      throw StateError(
        'updateAdmission called for an admission not present in the local cache ($admissionId). '
        'Fetch via getAdmissionById first so a baseVersion is available to send.',
      );
    }

    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      if (admissionDiagnosis != null) 'admissionDiagnosis': admissionDiagnosis,
      if (expectedDischargeDate != null) 'expectedDischargeDate': expectedDischargeDate,
    };

    await _db.transaction(() async {
      await (_db.update(_db.localAdmissions)..where((t) => t.id.equals(admissionId))).write(
        LocalAdmissionsCompanion(
          admissionDiagnosis: admissionDiagnosis != null ? Value(admissionDiagnosis) : const Value.absent(),
          expectedDischargeDate: expectedDischargeDate != null
              ? Value(DateTime.tryParse(expectedDischargeDate))
              : const Value.absent(),
          updatedAt: Value(now),
          hasPendingChanges: const Value(true),
        ),
      );

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'admission',
            entityId: admissionId,
            operation: 'update',
            payloadJson: jsonEncode(payload),
            baseVersion: Value(current.version),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    final refreshed = await _db.getAdmissionById(admissionId);
    return _fromLocal(refreshed!);
  }

  @override
  Future<void> transferPatient(String admissionId, {required String toWardId, String? toBedId, String? reason}) async {
    // Online-only — see file header.
    await _apiClient.post('${Endpoints.admissions}/$admissionId/transfer', data: {
      'toWardId': toWardId,
      if (toBedId != null) 'toBedId': toBedId,
      if (reason != null) 'reason': reason,
    });
    // FIX: this used to only patch wardId/bedId locally. Those are the raw
    // foreign keys, not what the UI actually displays — AdmissionModel's
    // wardName/bedNumber come from the *denormalized* wardName/bedNumber
    // columns, which were left stale until the next periodic background
    // sync pull. That meant re-opening the admission detail screen right
    // after a successful transfer still showed the *old* ward/bed. Fetching
    // the full joined record (same endpoint getAdmissionById falls back to)
    // and refreshing every display field fixes that immediately.
    await _refreshLocalFromServer(admissionId);
  }

  @override
  Future<void> dischargePatient(String admissionId, {String? dischargeDestination, String? dischargeCondition, String? notes}) async {
    // Online-only — see file header.
    await _apiClient.post('${Endpoints.admissions}/$admissionId/discharge', data: {
      if (dischargeDestination != null) 'dischargeDestination': dischargeDestination,
      if (dischargeCondition != null) 'dischargeCondition': dischargeCondition,
      if (notes != null) 'notes': notes,
    });
    await (_db.update(_db.localAdmissions)..where((t) => t.id.equals(admissionId))).write(
      LocalAdmissionsCompanion(status: const Value('discharged'), actualDischargeDate: Value(DateTime.now())),
    );
    // discharge_destination/discharge_condition aren't columns on
    // LocalAdmissions (see AppDatabase's table def) — they're only kept
    // server-side and re-fetched live when viewing a discharged admission
    // while online, which is an accepted trade-off rather than an oversight
    // (avoids a drift schema migration for two rarely-needed offline
    // fields). Status/actualDischargeDate above are what the admissions
    // list actually filters/sorts on, so those do need to be correct
    // immediately offline.
  }

  /// Re-fetches this admission from the server (same joined query
  /// getAdmissionById's cache-miss path uses) and refreshes every local
  /// display field from it. Used after transfer/discharge so the local
  /// cache doesn't lag behind a change this device itself just made.
  Future<void> _refreshLocalFromServer(String admissionId) async {
    try {
      final response = await _apiClient.get('${Endpoints.admissions}/$admissionId');
      final data = _unwrap(response.data);
      final model = AdmissionModel.fromJson(data);
      await (_db.update(_db.localAdmissions)..where((t) => t.id.equals(admissionId))).write(
        LocalAdmissionsCompanion(
          wardId: Value(model.wardId),
          wardName: Value(model.wardName),
          bedId: Value(model.bedId),
          bedNumber: Value(model.bedNumber),
          status: Value(model.status),
          updatedAt: Value(model.updatedAt),
          version: Value(model.version),
        ),
      );
    } catch (_) {
      // Best-effort refresh — the transfer/discharge itself already
      // succeeded server-side (the request above didn't throw), so a
      // failure here just means the local cache stays one refresh behind
      // until the next background sync pull, not that the action failed.
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getWardBeds(String wardId) async {
    // Online-only — bed occupancy needs a live view across every device
    // currently admitting/discharging into this ward; caching it locally
    // risks showing a bed as free when another device just took it.
    final response = await _apiClient.get('${Endpoints.admissions}/wards/$wardId/beds');
    return (response.data['data'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  @override
  Future<Map<String, dynamic>> getWardOccupancy(String wardId) async {
    // Online-only — same reasoning as getWardBeds.
    final response = await _apiClient.get('${Endpoints.admissions}/wards/$wardId/occupancy');
    return _unwrap(response.data);
  }

  @override
  Future<AdmissionSearchResult> getPatientAdmissions(String patientId, {int page = 1, int limit = 20}) async {
    final rows = await _db.watchAdmissions(patientId: patientId).first;
    final start = ((page - 1) * limit).clamp(0, rows.length);
    final end = (start + limit).clamp(0, rows.length);
    return AdmissionSearchResult(
      admissions: rows.sublist(start, end).map(_fromLocal).toList(),
      currentPage: page,
      totalPages: (rows.length / limit).ceil().clamp(1, 1 << 30),
      total: rows.length,
      limit: limit,
    );
  }

  AdmissionModel _fromLocal(LocalAdmission row) {
    final fullName = '${row.patientFirstName ?? ''} ${row.patientLastName ?? ''}'.trim();
    return AdmissionModel(
      admissionId: row.id,
      patientId: row.patientId,
      // Populated from the denormalized display columns synced down by
      // AdmissionSyncAdapter — see the matching comment in
      // AppointmentRepositoryImpl._fromLocal.
      patientName: fullName.isNotEmpty ? fullName : null,
      hospitalNo: row.patientHospitalNo,
      wardId: row.wardId,
      wardName: row.wardName,
      bedId: row.bedId,
      bedNumber: row.bedNumber,
      admissionType: row.admissionType,
      admissionDiagnosis: row.admissionDiagnosis,
      admittingClinicianId: row.admittingClinicianId,
      admissionDate: row.createdAt ?? DateTime.now(),
      expectedDischargeDate: row.expectedDischargeDate,
      actualDischargeDate: row.actualDischargeDate,
      status: row.status,
      createdAt: row.createdAt ?? DateTime.now(),
      updatedAt: row.updatedAt,
      version: row.version,
    );
  }

  Future<void> _cacheFromServer(Map<String, dynamic> data) async {
    final id = (data['admissionId'] ?? data['id'])?.toString();
    if (id == null) return;
    await _db.upsertAdmissionFromServer(LocalAdmissionsCompanion.insert(
      id: id,
      patientId: data['patientId']?.toString() ?? data['patient_id']?.toString() ?? '',
      status: Value(data['status'] as String? ?? 'admitted'),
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
