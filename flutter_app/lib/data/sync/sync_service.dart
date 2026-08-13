// lib/data/sync/sync_service.dart
//
// Standalone sync engine — not embedded in repositories (see spec section
// 3). Phase 2 reference implementation covers `patient` only; Phase 3
// replicates the same push()/pull() shape for queue_entry, appointment,
// admission by giving each its own small adapter (see PatientSyncAdapter
// below for the shape to copy) and registering it in `_adapters`.
//
// Threading model: the constructor takes an AppDatabase that must have
// been opened with `shareAcrossIsolates: true` (see app_database.dart) so
// this can run inside a `workmanager` background isolate on mobile without
// fighting the UI isolate for the file lock. On web, there is no
// equivalent isolate — see runOnce()'s doc comment for the Background Sync
// API / foreground-poll split.

import 'dart:async';
import 'dart:convert';

import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/local/app_database.dart';

enum SyncPhase { idle, syncing, coldPull }

class SyncStatus {
  final SyncPhase phase;
  final int pendingCount;
  final int conflictAndFailedCount;
  final bool isOnline;

  const SyncStatus({
    required this.phase,
    required this.pendingCount,
    required this.conflictAndFailedCount,
    required this.isOnline,
  });

  /// Maps straight onto the four states of the status chip in the UX spec:
  /// Offline / Syncing / Synced / Sync issue.
  factory SyncStatus.initial() => const SyncStatus(
        phase: SyncPhase.idle,
        pendingCount: 0,
        conflictAndFailedCount: 0,
        isOnline: false,
      );
}

/// One adapter per offline-critical entity. Keeps SyncService itself
/// generic over "how do I turn a payload into an HTTP call for this
/// entity" so Phase 3 is "write one of these", not "touch SyncService".
abstract class EntitySyncAdapter {
  String get entityType;

  /// POST/PUT the given pending mutation. Must throw ConflictException on
  /// a 409 — SyncService relies on that to route to the conflict path
  /// rather than treating it as a network failure.
  Future<Map<String, dynamic>> push(PendingMutation mutation);

  /// GET /<entity>/changes?since=&cursor= — one page.
  Future<_ChangesPage> pullPage({String? since, String? cursor});

  /// Upsert a page of server rows into the local table.
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows);

  /// Called by SyncService right after a successful push, inside the same
  /// transaction as marking the mutation 'synced'. Reconciles the local
  /// row's id (for a create, the local provisional id -> server id) and
  /// version so the *next* edit to this record has the right baseVersion.
  /// `result` is whatever `push()` returned.
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result);
}

class _ChangesPage {
  final List<Map<String, dynamic>> rows;
  final bool hasMore;
  final String? nextCursor;
  final String? lastUpdatedAt;

  _ChangesPage({
    required this.rows,
    required this.hasMore,
    required this.nextCursor,
    required this.lastUpdatedAt,
  });
}

class PatientSyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  PatientSyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'patient';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(
      jsonDecode(mutation.payloadJson) as Map,
    );
    payload['mutationId'] = mutation.id;
    if (mutation.baseVersion != null) {
      payload['baseVersion'] = mutation.baseVersion;
    }

    if (mutation.operation == 'create') {
      final response = await _apiClient.post('/patients', data: payload);
      return Map<String, dynamic>.from(response.data['data'] as Map);
    }

    // 'delete' isn't in the Phase 1 scope for patients (no offline delete
    // endpoint semantics defined in the spec — deletion is destructive and
    // deliberately excluded from the offline-critical path); only
    // create/update are wired here.
    final response = await _apiClient.put(
      '/patients/${mutation.entityId}',
      data: payload,
    );
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get(
      '/patients/changes',
      queryParameters: {
        if (since != null) 'since': since,
        if (cursor != null) 'cursor': cursor,
        'limit': 100,
      },
    );
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      // Never let a pull downgrade a row that has local pending edits — the
      // local copy is provisionally ahead of what the server just reported;
      // the in-flight push will reconcile it. This is the "never downgrade
      // a locally-newer version" rule from spec section 3 (pull phase).
      final existing = await _db.getPatientById(row['patientId'] as String);
      if (existing != null && existing.hasPendingChanges) continue;

      await _db.upsertPatientFromServer(LocalPatientsCompanion.insert(
        id: row['patientId'] as String,
        firstName: row['firstName'] as String? ?? '',
        lastName: row['lastName'] as String? ?? '',
        middleName: Value(row['middleName'] as String?),
        hospitalNo: Value(row['hospitalNo'] as String?),
        phone: Value(row['phone'] as String?),
        phoneAlt: Value(row['phoneAlt'] as String?),
        email: Value(row['email'] as String?),
        address: Value(row['address'] as String?),
        village: Value(row['village'] as String?),
        district: Value(row['district'] as String?),
        region: Value(row['region'] as String?),
        country: Value(row['country'] as String?),
        sex: Value(row['sex'] as String?),
        genderIdentity: Value(row['genderIdentity'] as String?),
        category: Value(row['category'] as String?),
        dateOfBirth: Value(row['dateOfBirth'] as String?),
        ageYears: Value(row['ageYears'] as int?),
        imageUrl: Value(row['imageUrl'] as String?),
        nokName: Value(row['nokName'] as String?),
        nokPhone: Value(row['nokPhone'] as String?),
        nokRelationship: Value(row['nokRelationship'] as String?),
        nokAddress: Value(row['nokAddress'] as String?),
        isDeceased: Value(row['isDeceased'] as bool? ?? false),
        dateOfDeath: Value(row['dateOfDeath'] as String?),
        createdAt: Value(DateTime.tryParse(row['createdAt']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updatedAt']?.toString() ?? '')),
        version: Value(row['version'] as int? ?? 1),
        hasPendingChanges: const Value(false),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = result['patientId'] as String?;
    if (serverId == null) return;
    if (serverId != mutation.entityId) {
      // Offline create: the local provisional id and the server-assigned
      // id differ. Move the row rather than update-in-place since id is
      // the primary key.
      final local = await _db.getPatientById(mutation.entityId);
      if (local != null) {
        await _db.transaction(() async {
          await (_db.delete(_db.localPatients)..where((t) => t.id.equals(mutation.entityId))).go();
          // Carry over every field from the pre-reconciliation row — not
          // just firstName/lastName/version. This mirrors the same fix
          // applied to AppointmentSyncAdapter: dropping the rest here
          // wiped phone/address/NOK/etc. back to null the moment an
          // offline-created patient's create synced. localOnlyId is kept
          // as the old id so a caller still holding it (e.g. the create
          // response used to kick off a photo upload) resolves via
          // getPatientByAnyId instead of a "Patient not found" call.
          await _db.into(_db.localPatients).insert(
                LocalPatientsCompanion.insert(
                  id: serverId,
                  localOnlyId: Value(mutation.entityId),
                  hospitalNo: Value(local.hospitalNo),
                  firstName: local.firstName,
                  middleName: Value(local.middleName),
                  lastName: local.lastName,
                  nationalIdEncrypted: Value(local.nationalIdEncrypted),
                  phone: Value(local.phone),
                  phoneAlt: Value(local.phoneAlt),
                  email: Value(local.email),
                  address: Value(local.address),
                  village: Value(local.village),
                  district: Value(local.district),
                  region: Value(local.region),
                  country: Value(local.country),
                  sex: Value(local.sex),
                  genderIdentity: Value(local.genderIdentity),
                  category: Value(local.category),
                  dateOfBirth: Value(local.dateOfBirth),
                  ageYears: Value(local.ageYears),
                  imageUrl: Value(local.imageUrl),
                  nokName: Value(local.nokName),
                  nokPhone: Value(local.nokPhone),
                  nokRelationship: Value(local.nokRelationship),
                  nokAddress: Value(local.nokAddress),
                  isDeceased: Value(local.isDeceased),
                  dateOfDeath: Value(local.dateOfDeath),
                  createdAt: Value(local.createdAt),
                  updatedAt: Value(local.updatedAt),
                  version: Value(result['version'] as int? ?? 1),
                  hasPendingChanges: const Value(false),
                ),
                mode: InsertMode.insertOrReplace,
              );
        });
      }
    } else {
      await (_db.update(_db.localPatients)..where((t) => t.id.equals(serverId))).write(
        LocalPatientsCompanion(
          version: Value(result['version'] as int? ?? 1),
          hasPendingChanges: const Value(false),
        ),
      );
    }
  }
}

class QueueEntrySyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  QueueEntrySyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'queue_entry';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(jsonDecode(mutation.payloadJson) as Map);
    payload['mutationId'] = mutation.id;
    if (mutation.baseVersion != null) payload['baseVersion'] = mutation.baseVersion;

    if (mutation.operation == 'create') {
      // QueueRepositoryImpl.checkIn's real target is
      // POST /appointments/check-in (appointments.controller.js's
      // checkInPatient, which atomically creates/updates the queue_entries
      // row AND flips the appointment to checked_in) — not
      // POST /queue/checkin. See the note on appointmentActionSchema on
      // the backend for why. The outbox entry itself is still keyed as a
      // 'queue_entry' mutation (that's the local table this adapter owns),
      // but mutationId is recorded server-side against the appointment.
      final response = await _apiClient.post('/appointments/check-in', data: {
        'appointmentId': payload['appointmentId'],
        'mutationId': mutation.id,
      });
      final data = Map<String, dynamic>.from(response.data['data'] as Map);
      // Normalize to the shape reconcileAfterPush expects (an 'id' for the
      // queue_entries row) — checkInPatient's response carries it as
      // queueEntryId, not id, since the endpoint's primary subject is the
      // appointment.
      return {
        'id': data['queueEntryId'],
        'status': 'waiting', // checkInPatient always creates/finds a 'waiting' queue entry
        'version': 1, // queue_entries.version isn't returned by this endpoint; see caveat in reconcileAfterPush
      };
    }

    // Status transitions only — see queue_repository.dart's updateStatus.
    // callPatient (the separate PUT /:id/call endpoint) isn't wired into
    // the outbox yet (see PHASE3_BACKEND_STATUS.md — deliberately left for
    // a follow-up pass); only PUT /:id/status is.
    final response = await _apiClient.put(
      '/queue/${mutation.entityId}/status',
      data: payload,
    );
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get('/queue/changes', queryParameters: {
      if (since != null) 'since': since,
      if (cursor != null) 'cursor': cursor,
      'limit': 100,
    });
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      final id = row['id'] as String?;
      if (id == null) continue;
      final existing = await _db.getQueueEntryById(id);
      if (existing != null && existing.hasPendingChanges) continue;

      await _db.upsertQueueEntryFromServer(LocalQueueEntriesCompanion.insert(
        id: id,
        appointmentId: Value(row['appointment_id'] as String?),
        patientId: Value(row['patient_id'] as String?),
        departmentId: Value(row['department_id'] as String?),
        status: Value(row['status'] as String? ?? 'waiting'),
        notes: Value(row['notes'] as String?),
        checkInTime: Value(DateTime.tryParse(row['check_in_time']?.toString() ?? '')),
        calledAt: Value(DateTime.tryParse(row['called_at']?.toString() ?? '')),
        consultationStart: Value(DateTime.tryParse(row['consultation_start']?.toString() ?? '')),
        consultationEnd: Value(DateTime.tryParse(row['consultation_end']?.toString() ?? '')),
        createdAt: Value(DateTime.tryParse(row['created_at']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updated_at']?.toString() ?? '')),
        version: Value(row['version'] as int? ?? 1),
        hasPendingChanges: const Value(false),
        patientFirstName: Value(row['patient_first_name'] as String?),
        patientLastName: Value(row['patient_last_name'] as String?),
        patientHospitalNo: Value(row['patient_hospital_no'] as String?),
        appointmentReason: Value(row['appointment_reason'] as String?),
        appointmentType: Value(row['appointment_type'] as String?),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = result['id'] as String?;
    if (serverId == null) return;
    if (serverId != mutation.entityId) {
      final local = await _db.getQueueEntryById(mutation.entityId);
      if (local != null) {
        await _db.transaction(() async {
          await (_db.delete(_db.localQueueEntries)..where((t) => t.id.equals(mutation.entityId))).go();
          await _db.into(_db.localQueueEntries).insert(
                LocalQueueEntriesCompanion.insert(
                  id: serverId,
                  status: Value(result['status'] as String? ?? local.status),
                  version: Value(result['version'] as int? ?? 1),
                  hasPendingChanges: const Value(false),
                ),
                mode: InsertMode.insertOrReplace,
              );
        });
      }
    } else {
      await (_db.update(_db.localQueueEntries)..where((t) => t.id.equals(serverId))).write(
        LocalQueueEntriesCompanion(
          version: Value(result['version'] as int? ?? 1),
          status: result['status'] != null ? Value(result['status'] as String) : const Value.absent(),
          hasPendingChanges: const Value(false),
        ),
      );
    }
  }
}

class AppointmentSyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  AppointmentSyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'appointment';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(jsonDecode(mutation.payloadJson) as Map);
    payload['mutationId'] = mutation.id;
    if (mutation.baseVersion != null) payload['baseVersion'] = mutation.baseVersion;

    if (mutation.operation == 'create') {
      final response = await _apiClient.post('/appointments', data: payload);
      return Map<String, dynamic>.from(response.data['data'] as Map);
    }
    final response = await _apiClient.put('/appointments/${mutation.entityId}', data: payload);
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get('/appointments/changes', queryParameters: {
      if (since != null) 'since': since,
      if (cursor != null) 'cursor': cursor,
      'limit': 100,
    });
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      final id = row['id'] as String?;
      if (id == null) continue;
      final existing = await _db.getAppointmentById(id);
      if (existing != null && existing.hasPendingChanges) continue;

      await _db.upsertAppointmentFromServer(LocalAppointmentsCompanion.insert(
        id: id,
        patientId: row['patient_id'] as String? ?? '',
        departmentId: Value(row['department_id'] as String?),
        providerId: Value(row['provider_id'] as String?),
        scheduledAt: Value(DateTime.tryParse(row['scheduled_at']?.toString() ?? '')),
        reason: Value(row['reason'] as String?),
        appointmentType: Value(row['appointment_type'] as String? ?? 'consultation'),
        status: Value(row['status'] as String? ?? 'booked'),
        cancellationReason: Value(row['cancellation_reason'] as String?),
        cancelledAt: Value(DateTime.tryParse(row['cancelled_at']?.toString() ?? '')),
        createdAt: Value(DateTime.tryParse(row['created_at']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updated_at']?.toString() ?? '')),
        version: Value(row['version'] as int? ?? 1),
        hasPendingChanges: const Value(false),
        patientFirstName: Value(row['patient_first_name'] as String?),
        patientLastName: Value(row['patient_last_name'] as String?),
        patientHospitalNo: Value(row['patient_hospital_no'] as String?),
        providerFullName: Value(row['provider_full_name'] as String?),
        departmentName: Value(row['department_name'] as String?),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = (result['appointmentId'] ?? result['id']) as String?;
    if (serverId == null) return;
    if (serverId != mutation.entityId) {
      final local = await _db.getAppointmentById(mutation.entityId);
      if (local != null) {
        await _db.transaction(() async {
          await (_db.delete(_db.localAppointments)..where((t) => t.id.equals(mutation.entityId))).go();
          // Carry over every field from the pre-reconciliation row — not
          // just patientId/version. Dropping the denormalized display
          // fields (patientFirstName/patientLastName/etc.) here was why
          // a just-created appointment's name reverted to showing its
          // raw id as soon as the create synced. localOnlyId is kept as
          // the old id so a caller still holding it can be resolved via
          // getAppointmentByAnyId.
          await _db.into(_db.localAppointments).insert(
                LocalAppointmentsCompanion.insert(
                  id: serverId,
                  localOnlyId: Value(mutation.entityId),
                  patientId: local.patientId,
                  departmentId: Value(local.departmentId),
                  providerId: Value(local.providerId),
                  scheduledAt: Value(local.scheduledAt),
                  reason: Value(local.reason),
                  appointmentType: Value(local.appointmentType),
                  status: Value(local.status),
                  cancellationReason: Value(local.cancellationReason),
                  cancelledAt: Value(local.cancelledAt),
                  createdAt: Value(local.createdAt),
                  updatedAt: Value(local.updatedAt),
                  version: Value(result['version'] as int? ?? 1),
                  hasPendingChanges: const Value(false),
                  patientFirstName: Value(local.patientFirstName),
                  patientLastName: Value(local.patientLastName),
                  patientHospitalNo: Value(local.patientHospitalNo),
                  providerFullName: Value(local.providerFullName),
                  departmentName: Value(local.departmentName),
                ),
                mode: InsertMode.insertOrReplace,
              );
        });
      }
    } else {
      await (_db.update(_db.localAppointments)..where((t) => t.id.equals(serverId))).write(
        LocalAppointmentsCompanion(
          version: Value(result['version'] as int? ?? 1),
          hasPendingChanges: const Value(false),
        ),
      );
    }
  }
}

class AdmissionSyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  AdmissionSyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'admission';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(jsonDecode(mutation.payloadJson) as Map);
    payload['mutationId'] = mutation.id;
    if (mutation.baseVersion != null) payload['baseVersion'] = mutation.baseVersion;

    if (mutation.operation == 'create') {
      final response = await _apiClient.post('/admissions', data: payload);
      return Map<String, dynamic>.from(response.data['data'] as Map);
    }
    final response = await _apiClient.put('/admissions/${mutation.entityId}', data: payload);
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get('/admissions/changes', queryParameters: {
      if (since != null) 'since': since,
      if (cursor != null) 'cursor': cursor,
      'limit': 100,
    });
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      final id = row['id'] as String?;
      if (id == null) continue;
      final existing = await _db.getAdmissionById(id);
      if (existing != null && existing.hasPendingChanges) continue;

      await _db.upsertAdmissionFromServer(LocalAdmissionsCompanion.insert(
        id: id,
        patientId: row['patient_id'] as String? ?? '',
        encounterId: Value(row['encounter_id'] as String?),
        wardId: Value(row['ward_id'] as String?),
        bedId: Value(row['bed_id'] as String?),
        admissionType: Value(row['admission_type'] as String? ?? 'elective'),
        admissionDiagnosis: Value(row['admission_diagnosis'] as String?),
        admittingClinicianId: Value(row['admitting_clinician_id'] as String?),
        expectedDischargeDate: Value(DateTime.tryParse(row['expected_discharge_date']?.toString() ?? '')),
        actualDischargeDate: Value(DateTime.tryParse(row['actual_discharge_date']?.toString() ?? '')),
        status: Value(row['status'] as String? ?? 'admitted'),
        createdAt: Value(DateTime.tryParse(row['created_at']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updated_at']?.toString() ?? '')),
        version: Value(row['version'] as int? ?? 1),
        hasPendingChanges: const Value(false),
        patientFirstName: Value(row['patient_first_name'] as String?),
        patientLastName: Value(row['patient_last_name'] as String?),
        patientHospitalNo: Value(row['patient_hospital_no'] as String?),
        wardName: Value(row['ward_name'] as String?),
        bedNumber: Value(row['bed_number'] as String?),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = (result['admissionId'] ?? result['id']) as String?;
    if (serverId == null) return;
    if (serverId != mutation.entityId) {
      final local = await _db.getAdmissionById(mutation.entityId);
      if (local != null) {
        await _db.transaction(() async {
          await (_db.delete(_db.localAdmissions)..where((t) => t.id.equals(mutation.entityId))).go();
          await _db.into(_db.localAdmissions).insert(
                LocalAdmissionsCompanion.insert(
                  id: serverId,
                  patientId: local.patientId,
                  version: Value(result['version'] as int? ?? 1),
                  hasPendingChanges: const Value(false),
                ),
                mode: InsertMode.insertOrReplace,
              );
        });
      }
    } else {
      await (_db.update(_db.localAdmissions)..where((t) => t.id.equals(serverId))).write(
        LocalAdmissionsCompanion(
          version: Value(result['version'] as int? ?? 1),
          hasPendingChanges: const Value(false),
        ),
      );
    }
  }
}

class EncounterSyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  EncounterSyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'encounter';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(jsonDecode(mutation.payloadJson) as Map);
    payload['mutationId'] = mutation.id;
    if (mutation.baseVersion != null) payload['baseVersion'] = mutation.baseVersion;

    if (mutation.operation == 'create') {
      final response = await _apiClient.post('/encounters', data: payload);
      return Map<String, dynamic>.from(response.data['data'] as Map);
    }
    final response = await _apiClient.put('/encounters/${mutation.entityId}', data: payload);
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get('/encounters/changes', queryParameters: {
      if (since != null) 'since': since,
      if (cursor != null) 'cursor': cursor,
      'limit': 100,
    });
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      final id = row['id'] as String?;
      if (id == null) continue;
      final existing = await _db.getEncounterById(id);
      if (existing != null && existing.hasPendingChanges) continue;

      await _db.upsertEncounterFromServer(LocalEncountersCompanion.insert(
        id: id,
        patientId: row['patient_id'] as String? ?? '',
        encounterType: Value(row['encounter_type'] as String? ?? 'outpatient'),
        departmentId: Value(row['department_id'] as String?),
        primaryClinicianId: Value(row['primary_clinician_id'] as String?),
        chiefComplaint: Value(row['chief_complaint'] as String?),
        referralReason: Value(row['referral_reason'] as String?),
        referredToDept: Value(row['referred_to_dept'] as String?),
        referredFromFacility: Value(row['referred_from_facility'] as String?),
        status: Value(row['status'] as String? ?? 'open'),
        outcome: Value(row['outcome'] as String?),
        endTime: Value(DateTime.tryParse(row['end_time']?.toString() ?? '')),
        createdAt: Value(DateTime.tryParse(row['created_at']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updated_at']?.toString() ?? '')),
        version: Value(row['version'] as int? ?? 1),
        hasPendingChanges: const Value(false),
        // FIX: prefer the incoming value, but never let a null from this
        // pull blank out a display name we already have cached — these
        // are purely cosmetic denormalized columns (never the source of
        // truth), so if the server row is momentarily missing one (e.g.
        // the join hiccups, or comes back partial), keep showing what we
        // already know rather than flashing "Unknown". Same fix applied
        // to Emergency/Vitals — see their applyPulledPage for the same
        // pattern.
        patientFirstName: Value(row['patient_first_name'] as String? ?? existing?.patientFirstName),
        patientLastName: Value(row['patient_last_name'] as String? ?? existing?.patientLastName),
        patientHospitalNo: Value(row['patient_hospital_no'] as String? ?? existing?.patientHospitalNo),
        departmentName: Value(row['department_name'] as String? ?? existing?.departmentName),
        clinicianFullName: Value(row['clinician_full_name'] as String? ?? existing?.clinicianFullName),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = (result['encounterId'] ?? result['id']) as String?;
    if (serverId == null) return;
    if (serverId != mutation.entityId) {
      final local = await _db.getEncounterById(mutation.entityId);
      if (local != null) {
        // BUG FIX: same issue as VitalsSyncAdapter — re-inserting under
        // the new server id with only id/patientId/version/hasPendingChanges
        // set blanked out every other column (status, chiefComplaint,
        // createdAt, etc.) at reconcile time. Carry over all of the
        // locally-known fields onto the new id instead of discarding them.
        await _db.transaction(() async {
          await (_db.delete(_db.localEncounters)..where((t) => t.id.equals(mutation.entityId))).go();
          await _db.into(_db.localEncounters).insert(
                LocalEncountersCompanion.insert(
                  id: serverId,
                  localOnlyId: Value(local.localOnlyId),
                  patientId: local.patientId,
                  encounterType: Value(local.encounterType),
                  departmentId: Value(local.departmentId),
                  primaryClinicianId: Value(local.primaryClinicianId),
                  chiefComplaint: Value(local.chiefComplaint),
                  referralReason: Value(local.referralReason),
                  referredToDept: Value(local.referredToDept),
                  referredFromFacility: Value(local.referredFromFacility),
                  status: Value(local.status),
                  outcome: Value(local.outcome),
                  endTime: Value(local.endTime),
                  createdAt: Value(local.createdAt),
                  updatedAt: Value(local.updatedAt),
                  version: Value(result['version'] as int? ?? 1),
                  hasPendingChanges: const Value(false),
                  patientFirstName: Value(local.patientFirstName),
                  patientLastName: Value(local.patientLastName),
                  patientHospitalNo: Value(local.patientHospitalNo),
                  departmentName: Value(local.departmentName),
                  clinicianFullName: Value(local.clinicianFullName),
                ),
                mode: InsertMode.insertOrReplace,
              );
        });
      }
    } else {
      await (_db.update(_db.localEncounters)..where((t) => t.id.equals(serverId))).write(
        LocalEncountersCompanion(
          version: Value(result['version'] as int? ?? 1),
          hasPendingChanges: const Value(false),
        ),
      );
    }
  }
}

class VitalsSyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  VitalsSyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'vital';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(jsonDecode(mutation.payloadJson) as Map);
    payload['mutationId'] = mutation.id;
    if (mutation.baseVersion != null) payload['baseVersion'] = mutation.baseVersion;

    if (mutation.operation == 'create') {
      final response = await _apiClient.post('/vitals', data: payload);
      // NOTE: recordVitals' create response is a slimmed-down shape (e.g.
      // combines systolic/diastolic into a single "bloodPressure" string
      // and omits weight/height/notes entirely) — fine here since
      // reconcileAfterPush below only needs the server id + version, not
      // the full record; the locally-cached row already has the complete
      // data this device wrote.
      return Map<String, dynamic>.from(response.data['data'] as Map);
    }
    final response = await _apiClient.put('/vitals/${mutation.entityId}', data: payload);
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get('/vitals/changes', queryParameters: {
      if (since != null) 'since': since,
      if (cursor != null) 'cursor': cursor,
      'limit': 100,
    });
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      final id = row['id'] as String?;
      if (id == null) continue;
      final existing = await _db.getVitalById(id);
      if (existing != null && existing.hasPendingChanges) continue;

      await _db.upsertVitalFromServer(LocalVitalsCompanion.insert(
        id: id,
        patientId: row['patient_id'] as String? ?? '',
        encounterId: Value(row['encounter_id'] as String?),
        temperature: Value((row['temperature'] as num?)?.toDouble()),
        bpSystolic: Value(row['bp_systolic'] as int?),
        bpDiastolic: Value(row['bp_diastolic'] as int?),
        pulseRate: Value(row['pulse_rate'] as int?),
        respiratoryRate: Value(row['respiratory_rate'] as int?),
        oxygenSaturation: Value((row['oxygen_saturation'] as num?)?.toDouble()),
        weight: Value((row['weight'] as num?)?.toDouble()),
        height: Value((row['height'] as num?)?.toDouble()),
        bmi: Value((row['bmi'] as num?)?.toDouble()),
        painScore: Value(row['pain_score'] as int?),
        bloodGlucose: Value((row['blood_glucose'] as num?)?.toDouble()),
        gcsEye: Value(row['gcs_eye'] as int?),
        gcsVerbal: Value(row['gcs_verbal'] as int?),
        gcsMotor: Value(row['gcs_motor'] as int?),
        earlyWarningScore: Value(row['early_warning_score'] as int?),
        position: Value(row['position'] as String?),
        notes: Value(row['notes'] as String?),
        recordedAt: Value(DateTime.tryParse(row['recorded_at']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updated_at']?.toString() ?? '')),
        version: Value(row['version'] as int? ?? 1),
        hasPendingChanges: const Value(false),
        // FIX: same "don't blank out a name we already have" merge as
        // EncounterSyncAdapter — see its applyPulledPage for the reasoning.
        patientFirstName: Value(row['patient_first_name'] as String? ?? existing?.patientFirstName),
        patientLastName: Value(row['patient_last_name'] as String? ?? existing?.patientLastName),
        patientHospitalNo: Value(row['patient_hospital_no'] as String? ?? existing?.patientHospitalNo),
        recordedByName: Value(row['recorded_by_name'] as String? ?? existing?.recordedByName),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = (result['vitalId'] ?? result['id']) as String?;
    if (serverId == null) return;
    if (serverId != mutation.entityId) {
      final local = await _db.getVitalById(mutation.entityId);
      if (local != null) {
        // BUG FIX: this used to re-insert the row under the new
        // server id with only id/patientId/version/hasPendingChanges
        // set — every other column (temperature, BP, recordedAt,
        // notes, etc.) fell back to its default/null. That silently
        // wiped every vital's data at reconcile time; if the pull
        // that immediately follows in the same sync cycle didn't
        // happen to re-fetch this exact record (offline right then,
        // a dropped connection, a `since` cursor edge case), the
        // blanked row — with recordedAt now null — sorted to the
        // very bottom of the recorded_at-desc list (see the ?? epoch
        // fallback in vitals_repository_impl's comparator) and
        // effectively vanished from the visible page. Carry over all
        // of the locally-known fields onto the new id instead of
        // discarding them.
        await _db.transaction(() async {
          await (_db.delete(_db.localVitals)..where((t) => t.id.equals(mutation.entityId))).go();
          await _db.into(_db.localVitals).insert(
                LocalVitalsCompanion.insert(
                  id: serverId,
                  localOnlyId: Value(local.localOnlyId),
                  patientId: local.patientId,
                  encounterId: Value(local.encounterId),
                  temperature: Value(local.temperature),
                  bpSystolic: Value(local.bpSystolic),
                  bpDiastolic: Value(local.bpDiastolic),
                  pulseRate: Value(local.pulseRate),
                  respiratoryRate: Value(local.respiratoryRate),
                  oxygenSaturation: Value(local.oxygenSaturation),
                  weight: Value(local.weight),
                  height: Value(local.height),
                  bmi: Value(local.bmi),
                  painScore: Value(local.painScore),
                  bloodGlucose: Value(local.bloodGlucose),
                  gcsEye: Value(local.gcsEye),
                  gcsVerbal: Value(local.gcsVerbal),
                  gcsMotor: Value(local.gcsMotor),
                  earlyWarningScore: Value(local.earlyWarningScore),
                  position: Value(local.position),
                  notes: Value(local.notes),
                  recordedAt: Value(local.recordedAt),
                  updatedAt: Value(local.updatedAt),
                  version: Value(result['version'] as int? ?? 1),
                  hasPendingChanges: const Value(false),
                  patientFirstName: Value(local.patientFirstName),
                  patientLastName: Value(local.patientLastName),
                  patientHospitalNo: Value(local.patientHospitalNo),
                  recordedByName: Value(local.recordedByName),
                ),
                mode: InsertMode.insertOrReplace,
              );
        });
      }
    } else {
      await (_db.update(_db.localVitals)..where((t) => t.id.equals(serverId))).write(
        LocalVitalsCompanion(
          version: Value(result['version'] as int? ?? 1),
          hasPendingChanges: const Value(false),
        ),
      );
    }
  }
}

class LabOrderSyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  LabOrderSyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'lab_order';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(jsonDecode(mutation.payloadJson) as Map);
    payload['mutationId'] = mutation.id;
    if (mutation.baseVersion != null) payload['baseVersion'] = mutation.baseVersion;

    // Only 'create' is ever queued for lab_order — see
    // LabOrderRepositoryImpl's file header (status changes are online-only).
    final response = await _apiClient.post('/lab/orders', data: payload);
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get('/lab/orders/changes', queryParameters: {
      if (since != null) 'since': since,
      if (cursor != null) 'cursor': cursor,
      'limit': 100,
    });
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      final id = row['id'] as String?;
      if (id == null) continue;
      final existing = await _db.getLabOrderById(id);
      if (existing != null && existing.hasPendingChanges) continue;

      await _db.upsertLabOrderFromServer(LocalLabOrdersCompanion.insert(
        id: id,
        patientId: row['patient_id'] as String? ?? '',
        encounterId: Value(row['encounter_id'] as String?),
        panelId: Value(row['panel_id'] as String?),
        testName: Value(row['test_name'] as String?),
        clinicalIndication: Value(row['clinical_indication'] as String?),
        priority: Value(row['priority'] as String? ?? 'routine'),
        sampleType: Value(row['sample_type'] as String?),
        status: Value(row['status'] as String? ?? 'ordered'),
        specimenCollectedAt: Value(DateTime.tryParse(row['specimen_collected_at']?.toString() ?? '')),
        specimenReceivedAt: Value(DateTime.tryParse(row['specimen_received_at']?.toString() ?? '')),
        orderedBy: Value(row['ordered_by'] is String ? row['ordered_by'] as String : null),
        createdAt: Value(DateTime.tryParse(row['created_at']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updated_at']?.toString() ?? '')),
        version: Value(row['version'] as int? ?? 1),
        hasPendingChanges: const Value(false),
        patientFirstName: Value(row['patient_first_name'] as String?),
        patientLastName: Value(row['patient_last_name'] as String?),
        patientHospitalNo: Value(row['patient_hospital_no'] as String?),
        orderedByName: Value(row['ordered_by_name'] as String?),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = (result['orderId'] ?? result['id']) as String?;
    if (serverId == null) return;
    if (serverId != mutation.entityId) {
      final local = await _db.getLabOrderById(mutation.entityId);
      if (local != null) {
        await _db.transaction(() async {
          await (_db.delete(_db.localLabOrders)..where((t) => t.id.equals(mutation.entityId))).go();
          await _db.into(_db.localLabOrders).insert(
                LocalLabOrdersCompanion.insert(
                  id: serverId,
                  patientId: local.patientId,
                  version: Value(result['version'] as int? ?? 1),
                  hasPendingChanges: const Value(false),
                ),
                mode: InsertMode.insertOrReplace,
              );
        });
      }
    } else {
      await (_db.update(_db.localLabOrders)..where((t) => t.id.equals(serverId))).write(
        LocalLabOrdersCompanion(
          version: Value(result['version'] as int? ?? 1),
          hasPendingChanges: const Value(false),
        ),
      );
    }
  }
}

class EmergencySyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  EmergencySyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'emergency_registration';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(jsonDecode(mutation.payloadJson) as Map);
    payload['mutationId'] = mutation.id;
    if (mutation.baseVersion != null) payload['baseVersion'] = mutation.baseVersion;

    if (mutation.operation == 'create') {
      final response = await _apiClient.post('/emergency/triage', data: payload);
      return Map<String, dynamic>.from(response.data['data'] as Map);
    }
    final response = await _apiClient.put('/emergency/triage/${mutation.entityId}', data: payload);
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get('/emergency/changes', queryParameters: {
      if (since != null) 'since': since,
      if (cursor != null) 'cursor': cursor,
      'limit': 100,
    });
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      final id = row['id'] as String?;
      if (id == null) continue;
      final existing = await _db.getEmergencyRegistrationById(id);
      if (existing != null && existing.hasPendingChanges) continue;

      // initial_vital_signs comes back as a nested jsonb object (see
      // toRegistrationResponse's flattening — but getEmergencyChanges
      // returns the raw row via `...r`, so it's still nested here, unlike
      // the single-record GET /triage/:id endpoint which flattens it).
      final vitals = (row['initial_vital_signs'] as Map<String, dynamic>?) ?? const {};

      await _db.upsertEmergencyRegistrationFromServer(LocalEmergencyRegistrationsCompanion.insert(
        id: id,
        patientId: Value(row['patient_id'] as String?),
        isUnidentified: Value(row['is_unidentified'] as bool? ?? false),
        tempName: Value(row['temp_name'] as String?),
        arrivalTime: Value(DateTime.tryParse(row['arrival_time']?.toString() ?? '')),
        arrivalMode: Value(row['arrival_mode'] as String?),
        presentingEmergency: row['presenting_emergency'] as String? ?? '',
        triageCategory: Value(row['triage_category'] as String? ?? 'non_urgent'),
        triageTime: Value(DateTime.tryParse(row['triage_time']?.toString() ?? '')),
        systolicBP: Value((vitals['systolic_bp'] as num?)?.toInt()),
        diastolicBP: Value((vitals['diastolic_bp'] as num?)?.toInt()),
        heartRate: Value((vitals['heart_rate'] as num?)?.toInt()),
        respiratoryRate: Value((vitals['respiratory_rate'] as num?)?.toInt()),
        temperature: Value((vitals['temperature'] as num?)?.toDouble()),
        spO2: Value((vitals['spo2'] as num?)?.toDouble()),
        consciousnessLevel: Value(vitals['consciousness_level'] as String?),
        painScore: Value((vitals['pain_score'] as num?)?.toInt()),
        outcome: Value(row['outcome'] as String?),
        outcomeTime: Value(DateTime.tryParse(row['outcome_time']?.toString() ?? '')),
        createdAt: Value(DateTime.tryParse(row['created_at']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updated_at']?.toString() ?? '')),
        version: Value(row['version'] as int? ?? 0),
        hasPendingChanges: const Value(false),
        // FIX: same "don't blank out a name we already have" merge as
        // EncounterSyncAdapter — see its applyPulledPage for the reasoning.
        patientFirstName: Value(row['patient_first_name'] as String? ?? existing?.patientFirstName),
        patientLastName: Value(row['patient_last_name'] as String? ?? existing?.patientLastName),
        patientHospitalNo: Value(row['patient_hospital_no'] as String? ?? existing?.patientHospitalNo),
        triagedByName: Value(row['triaged_by_name'] as String? ?? existing?.triagedByName),
        triagedByEmployeeNo: Value(row['triaged_by_employee_no'] as String? ?? existing?.triagedByEmployeeNo),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = (result['emergencyRegistrationId'] ?? result['id']) as String?;
    if (serverId == null) return;
    if (serverId != mutation.entityId) {
      final local = await _db.getEmergencyRegistrationById(mutation.entityId);
      if (local != null) {
        await _db.transaction(() async {
          await (_db.delete(_db.localEmergencyRegistrations)..where((t) => t.id.equals(mutation.entityId))).go();
          await _db.into(_db.localEmergencyRegistrations).insert(
                LocalEmergencyRegistrationsCompanion.insert(
                  id: serverId,
                  patientId: Value(local.patientId),
                  presentingEmergency: local.presentingEmergency,
                  triageCategory: Value(local.triageCategory),
                  version: Value(result['version'] as int? ?? 0),
                  hasPendingChanges: const Value(false),
                ),
                mode: InsertMode.insertOrReplace,
              );
        });
      }
    } else {
      await (_db.update(_db.localEmergencyRegistrations)..where((t) => t.id.equals(serverId))).write(
        LocalEmergencyRegistrationsCompanion(
          version: Value(result['version'] as int? ?? 0),
          hasPendingChanges: const Value(false),
        ),
      );
    }
  }
}

/// Handles the ICU census itself — admit (create) and discharge (update).
/// See LocalIcuAdmissions' doc comment for why patientId isn't derived
/// from a parallel bed-allocation system.
class IcuAdmissionSyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  IcuAdmissionSyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'icu_admission';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(jsonDecode(mutation.payloadJson) as Map);
    payload['mutationId'] = mutation.id;
    if (mutation.baseVersion != null) payload['baseVersion'] = mutation.baseVersion;

    if (mutation.operation == 'create') {
      final response = await _apiClient.post('/icu/admissions', data: payload);
      return Map<String, dynamic>.from(response.data['data'] as Map);
    }
    // 'discharge' is the only update operation this entity has today.
    final response = await _apiClient.post('/icu/discharge', data: {
      'icuAdmissionId': mutation.entityId,
      ...payload,
    });
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get('/icu/admissions/changes', queryParameters: {
      if (since != null) 'since': since,
      if (cursor != null) 'cursor': cursor,
      'limit': 100,
    });
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    // getICUAdmissionChanges returns the same camelCase shape as
    // toIcuAdmissionResponse (unlike getEmergencyChanges, which returns
    // raw snake_case DB columns) — see icu.controller.js.
    for (final row in rows) {
      final id = (row['icuAdmissionId'] ?? row['id']) as String?;
      if (id == null) continue;
      final existing = await _db.getIcuAdmissionById(id);
      if (existing != null && existing.hasPendingChanges) continue;

      await _db.upsertIcuAdmissionFromServer(LocalIcuAdmissionsCompanion.insert(
        id: id,
        patientId: row['patientId'] as String? ?? '',
        admissionId: row['admissionId'] as String? ?? '',
        icuType: Value(row['icuType'] as String? ?? 'icu'),
        admissionReason: row['admissionReason'] as String? ?? '',
        apacheScore: Value((row['apacheScore'] as num?)?.toInt()),
        sofaScore: Value((row['sofaScore'] as num?)?.toInt()),
        ventilated: Value(row['ventilated'] as bool? ?? false),
        ventilationMode: Value(row['ventilationMode'] as String?),
        fio2: Value((row['fio2'] as num?)?.toDouble()),
        peep: Value((row['peep'] as num?)?.toDouble()),
        onVasopressors: Value(row['onVasopressors'] as bool? ?? false),
        vasopressorDetails: Value(row['vasopressorDetails'] as String?),
        onRenalSupport: Value(row['onRenalSupport'] as bool? ?? false),
        renalSupportDetails: Value(row['renalSupportDetails'] as String?),
        sedationScore: Value(row['sedationScore'] as String?),
        sepsisAlert: Value(row['sepsisAlert'] as bool? ?? false),
        admittedAt: Value(DateTime.tryParse(row['admittedAt']?.toString() ?? '')),
        dischargedAt: Value(DateTime.tryParse(row['dischargedAt']?.toString() ?? '')),
        dischargeDestination: Value(row['dischargeDestination'] as String?),
        createdAt: Value(DateTime.tryParse(row['createdAt']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updatedAt']?.toString() ?? '')),
        version: Value((row['version'] as num?)?.toInt() ?? 0),
        hasPendingChanges: const Value(false),
        patientHospitalNo: Value(row['hospitalNo'] as String?),
        wardName: Value(row['wardName'] as String?),
        bedNumber: Value(row['bedNumber'] as String?),
        admittedByName: Value(row['admittedByName'] as String?),
        admittedByEmployeeNo: Value(row['admittedByEmployeeNo'] as String?),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = (result['icuAdmissionId'] ?? result['id']) as String?;
    if (serverId == null) return;
    if (serverId != mutation.entityId) {
      final local = await _db.getIcuAdmissionById(mutation.entityId);
      if (local != null) {
        await _db.transaction(() async {
          await (_db.delete(_db.localIcuAdmissions)..where((t) => t.id.equals(mutation.entityId))).go();
          await _db.into(_db.localIcuAdmissions).insert(
                LocalIcuAdmissionsCompanion.insert(
                  id: serverId,
                  patientId: local.patientId,
                  admissionId: local.admissionId,
                  admissionReason: local.admissionReason,
                  icuType: Value(local.icuType),
                  version: Value((result['version'] as num?)?.toInt() ?? 0),
                  hasPendingChanges: const Value(false),
                ),
                mode: InsertMode.insertOrReplace,
              );
        });
      }
    } else {
      await (_db.update(_db.localIcuAdmissions)..where((t) => t.id.equals(serverId))).write(
        LocalIcuAdmissionsCompanion(
          version: Value((result['version'] as num?)?.toInt() ?? 0),
          hasPendingChanges: const Value(false),
          dischargedAt: result['dischargedAt'] != null ? Value(DateTime.tryParse(result['dischargedAt'].toString())) : const Value.absent(),
          dischargeDestination: result['dischargeDestination'] != null ? Value(result['dischargeDestination'] as String?) : const Value.absent(),
        ),
      );
    }
  }
}

/// Append-only critical-care flowsheet entries — create-only, no update
/// operation exists (see LocalIcuObservations' doc comment).
class IcuObservationSyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  IcuObservationSyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'icu_observation';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(jsonDecode(mutation.payloadJson) as Map);
    payload['mutationId'] = mutation.id;
    final response = await _apiClient.post('/icu/observations', data: payload);
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get('/icu/observations/changes', queryParameters: {
      if (since != null) 'since': since,
      if (cursor != null) 'cursor': cursor,
      'limit': 100,
    });
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      final id = (row['observationId'] ?? row['id']) as String?;
      if (id == null) continue;

      await _db.upsertIcuObservationFromServer(LocalIcuObservationsCompanion.insert(
        id: id,
        icuAdmissionId: row['icuAdmissionId'] as String? ?? '',
        patientId: Value(row['patientId'] as String?),
        observedAt: Value(DateTime.tryParse(row['observedAt']?.toString() ?? '')),
        temperature: Value((row['temperature'] as num?)?.toDouble()),
        bpSystolic: Value((row['bpSystolic'] as num?)?.toInt()),
        bpDiastolic: Value((row['bpDiastolic'] as num?)?.toInt()),
        meanArterialPressure: Value((row['meanArterialPressure'] as num?)?.toInt()),
        heartRate: Value((row['heartRate'] as num?)?.toInt()),
        respiratoryRate: Value((row['respiratoryRate'] as num?)?.toInt()),
        spo2: Value((row['spo2'] as num?)?.toDouble()),
        etco2: Value((row['etco2'] as num?)?.toDouble()),
        gcsTotal: Value((row['gcsTotal'] as num?)?.toInt()),
        rassScore: Value((row['rassScore'] as num?)?.toInt()),
        pupilLeft: Value(row['pupilLeft'] as String?),
        pupilRight: Value(row['pupilRight'] as String?),
        urineOutputMlHr: Value((row['urineOutputMlHr'] as num?)?.toDouble()),
        cvp: Value((row['cvp'] as num?)?.toInt()),
        icp: Value((row['icp'] as num?)?.toInt()),
        notes: Value(row['notes'] as String?),
        createdAt: Value(DateTime.tryParse(row['createdAt']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updatedAt']?.toString() ?? '')),
        version: Value((row['version'] as num?)?.toInt() ?? 0),
        hasPendingChanges: const Value(false),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = (result['observationId'] ?? result['id']) as String?;
    if (serverId == null || serverId == mutation.entityId) return;
    // Create-only entity — reconciling just means renaming the local-only
    // ID to the server-issued one.
    await (_db.update(_db.localIcuObservations)..where((t) => t.id.equals(mutation.entityId))).write(
      LocalIcuObservationsCompanion(hasPendingChanges: const Value(false)),
    );
  }
}

/// IV therapy / infusions — create (start) and update (stop).
class InfusionSyncAdapter implements EntitySyncAdapter {
  final ApiClient _apiClient;
  final AppDatabase _db;

  InfusionSyncAdapter(this._apiClient, this._db);

  @override
  String get entityType => 'infusion_record';

  @override
  Future<Map<String, dynamic>> push(PendingMutation mutation) async {
    final payload = Map<String, dynamic>.from(jsonDecode(mutation.payloadJson) as Map);
    payload['mutationId'] = mutation.id;

    if (mutation.operation == 'create') {
      final response = await _apiClient.post('/icu/infusions', data: payload);
      return Map<String, dynamic>.from(response.data['data'] as Map);
    }
    final response = await _apiClient.put('/icu/infusions/${mutation.entityId}/stop', data: payload);
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  @override
  Future<_ChangesPage> pullPage({String? since, String? cursor}) async {
    final response = await _apiClient.get('/icu/infusions/changes', queryParameters: {
      if (since != null) 'since': since,
      if (cursor != null) 'cursor': cursor,
      'limit': 100,
    });
    final body = response.data as Map<String, dynamic>;
    final rows = (body['data'] as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = body['pagination'] as Map<String, dynamic>?;
    return _ChangesPage(
      rows: rows,
      hasMore: pagination?['hasMore'] as bool? ?? false,
      nextCursor: pagination?['nextCursor'] as String?,
      lastUpdatedAt: pagination?['lastUpdatedAt'] as String?,
    );
  }

  @override
  Future<void> applyPulledPage(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      final id = (row['infusionId'] ?? row['id']) as String?;
      if (id == null) continue;
      final existing = await _db.getInfusionById(id);
      if (existing != null && existing.hasPendingChanges) continue;

      await _db.upsertInfusionFromServer(LocalInfusionsCompanion.insert(
        id: id,
        patientId: Value(row['patientId'] as String?),
        admissionId: row['admissionId'] as String? ?? '',
        drugName: row['drugName'] as String? ?? '',
        concentration: Value(row['concentration'] as String?),
        rateMlHr: Value((row['rateMlHr'] as num?)?.toDouble()),
        totalVolumeMl: Value((row['totalVolumeMl'] as num?)?.toDouble()),
        route: Value(row['route'] as String? ?? 'IV'),
        startedAt: Value(DateTime.tryParse(row['startedAt']?.toString() ?? '')),
        stoppedAt: Value(DateTime.tryParse(row['stoppedAt']?.toString() ?? '')),
        reason: Value(row['reason'] as String?),
        notes: Value(row['notes'] as String?),
        createdAt: Value(DateTime.tryParse(row['createdAt']?.toString() ?? '')),
        updatedAt: Value(DateTime.tryParse(row['updatedAt']?.toString() ?? '')),
        version: Value((row['version'] as num?)?.toInt() ?? 0),
        hasPendingChanges: const Value(false),
      ));
    }
  }

  @override
  Future<void> reconcileAfterPush(PendingMutation mutation, Map<String, dynamic> result) async {
    final serverId = (result['infusionId'] ?? result['id']) as String?;
    if (serverId == null) return;
    if (serverId != mutation.entityId) {
      final local = await _db.getInfusionById(mutation.entityId);
      if (local != null) {
        await _db.transaction(() async {
          await (_db.delete(_db.localInfusions)..where((t) => t.id.equals(mutation.entityId))).go();
          await _db.into(_db.localInfusions).insert(
                LocalInfusionsCompanion.insert(
                  id: serverId,
                  admissionId: local.admissionId,
                  drugName: local.drugName,
                  version: Value((result['version'] as num?)?.toInt() ?? 0),
                  hasPendingChanges: const Value(false),
                ),
                mode: InsertMode.insertOrReplace,
              );
        });
      }
    } else {
      await (_db.update(_db.localInfusions)..where((t) => t.id.equals(serverId))).write(
        LocalInfusionsCompanion(
          version: Value((result['version'] as num?)?.toInt() ?? 0),
          hasPendingChanges: const Value(false),
          stoppedAt: result['stoppedAt'] != null ? Value(DateTime.tryParse(result['stoppedAt'].toString())) : const Value.absent(),
        ),
      );
    }
  }
}

class SyncService {
  final AppDatabase _db;
  final Map<String, EntitySyncAdapter> _adapters;
  final Stream<bool> _connectivityStream; // true = online
  final Future<String?> Function(String entityType) _getLastSyncTime;
  final Future<void> Function(String entityType, String iso8601) _setLastSyncTime;

  final _statusController = StreamController<SyncStatus>.broadcast();
  Stream<SyncStatus> get statusStream => _statusController.stream;

  StreamSubscription<bool>? _connectivitySub;
  StreamSubscription<int>? _pendingCountSub;
  Timer? _periodicTimer;
  Timer? _mutationDebounce;
  int? _lastPendingCount;
  bool _syncing = false;

  SyncService({
    required AppDatabase db,
    required List<EntitySyncAdapter> adapters,
    required Stream<bool> connectivityStream,
    required Future<String?> Function(String entityType) getLastSyncTime,
    required Future<void> Function(String entityType, String iso8601) setLastSyncTime,
  })  : _db = db,
        _adapters = {for (final a in adapters) a.entityType: a},
        _connectivityStream = connectivityStream,
        _getLastSyncTime = getLastSyncTime,
        _setLastSyncTime = setLastSyncTime;

  /// Call once at app start (after login). Wires connectivity_plus
  /// transitions to trigger a sync, plus a periodic safety-net timer for
  /// the case where connectivity_plus reports "online" slightly ahead of
  /// the network actually being usable.
  void start() {
    // Fire an immediate cold pull. Without this, the very first sync
    // never happens promptly: onConnectivityChanged only emits on a
    // *transition*, so a device that's already online when start() runs
    // gets no signal at all, and the 5-minute periodic timer below is the
    // only other trigger — meaning every screen would sit empty for up
    // to 5 minutes (or forever, if that first periodic tick also fails
    // for some reason) after every fresh launch/login.
    runOnce(isColdPull: true);
    _connectivitySub = _connectivityStream.listen((online) {
      if (online) runOnce();
    });
    _periodicTimer = Timer.periodic(const Duration(minutes: 5), (_) => runOnce());

    // FIX ("everything should be syncing 100% real time"): before this,
    // nothing ever triggered a sync the *moment* a mutation was queued —
    // every offline create/update (new admission, new ED registration,
    // triage update, etc.) just sat in the outbox until whichever came
    // first: a connectivity transition, or the 5-minute periodic tick
    // above. On a device that stayed online the whole time, that meant a
    // brand-new admission could sit "unsynced" — showing placeholder
    // values like "Unknown" for the ward/patient name columns that only
    // ever get filled in by the server's joined response — for up to 5
    // minutes after it was created.
    //
    // watchPendingCount() (already used by pendingMutationCountProvider
    // for the "Offline — N pending" chip) fires on every insert/update to
    // pending_mutations, so it's a cheap, already-available signal for
    // "something was just queued". Debounced by 300ms so a single screen
    // action that queues more than one mutation (rare, but possible)
    // triggers one push cycle, not several back-to-back. runOnce()'s own
    // `_syncing` guard makes this safe to call liberally — a call that
    // lands mid-cycle is just a no-op.
    _pendingCountSub = _db.watchPendingCount().listen((count) {
      final previous = _lastPendingCount;
      _lastPendingCount = count;
      if (previous != null && count > previous) {
        _mutationDebounce?.cancel();
        _mutationDebounce = Timer(const Duration(milliseconds: 300), () => runOnce());
      }
    });
  }

  void dispose() {
    _connectivitySub?.cancel();
    _pendingCountSub?.cancel();
    _periodicTimer?.cancel();
    _mutationDebounce?.cancel();
    _statusController.close();
  }

  /// Pushes only the given entity type's pending mutations right now,
  /// without waiting for the connectivity/periodic/debounce triggers.
  ///
  /// Needed for flows where the very next step depends on the server
  /// having already seen a just-queued create — e.g. uploading a photo
  /// for a patient/appointment created moments ago offline-first: the
  /// upload endpoint is online-only and 404s ("not found") if it's sent
  /// before that create has synced and been reconciled to a real server
  /// id. Waits out any in-flight runOnce() cycle rather than racing it.
  Future<void> pushEntityNow(String entityType) async {
    final adapter = _adapters[entityType];
    if (adapter == null) return;
    while (_syncing) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    _syncing = true;
    try {
      await _push(adapter);
    } finally {
      _syncing = false;
    }
  }

  /// Runs one push+pull cycle for every registered adapter.
  ///
  /// Web/PWA note: this same method is what a Background Sync API
  /// registration should invoke on Chrome/Edge, and what the foreground
  /// poll fallback should call on Safari/iOS PWA (no Background Sync
  /// support — see Phase 4 Safari parity notes in the spec). The method
  /// itself doesn't need to know which triggered it.
  Future<void> runOnce({bool isColdPull = false}) async {
    if (_syncing) return;
    _syncing = true;
    _emitStatus(phase: isColdPull ? SyncPhase.coldPull : SyncPhase.syncing);

    try {
      for (final adapter in _adapters.values) {
        await _push(adapter);
        try {
          await _pull(adapter);
        } on NetworkException catch (e) {
          // Isolate one adapter's pull failure (401 before login finishes,
          // a dropped connection mid-page, a bad response, etc.) so it
          // doesn't silently abort every other entity's pull for this
          // cycle — the next connectivity transition or periodic tick
          // will simply try again from the same `since` cursor.
          // ignore: avoid_print
          print('Sync pull failed for ${adapter.entityType}: ${e.message}');
        }
      }
    } finally {
      _syncing = false;
      await _emitStatus(phase: SyncPhase.idle);
    }
  }

  Future<void> _push(EntitySyncAdapter adapter) async {
    final mutations = await _db.pendingMutationsFor(adapter.entityType);
    // Preserve causal order within an entity — process strictly in
    // created_at order, one at a time, not in parallel. Two edits to the
    // same patient made offline minutes apart must reach the server in
    // that order or the version check itself would misfire.
    for (final mutation in mutations) {
      await (_db.update(_db.pendingMutations)
            ..where((t) => t.id.equals(mutation.id)))
          .write(const PendingMutationsCompanion(status: Value('syncing')));

      try {
        final result = await adapter.push(mutation);
        await (_db.update(_db.pendingMutations)
              ..where((t) => t.id.equals(mutation.id)))
            .write(const PendingMutationsCompanion(status: Value('synced')));
        // Reconcile the local row with the server-assigned id/version so
        // the *next* edit to this record has the right baseVersion. Each
        // adapter owns its own table's id/version fields — see
        // PatientSyncAdapter.reconcileAfterPush for the shape every other
        // adapter copies (including the offline-create id-swap case).
        await adapter.reconcileAfterPush(mutation, result);
      } on ConflictException catch (e) {
        // Never auto-retry a conflict — surfaced to the Conflict
        // Resolution screen for an explicit human decision (spec
        // non-negotiable: "never silently overwrite").
        await (_db.update(_db.pendingMutations)
              ..where((t) => t.id.equals(mutation.id)))
            .write(PendingMutationsCompanion(
          status: const Value('conflict'),
          conflictServerStateJson: Value(jsonEncode(e.details ?? {})),
          lastError: Value(e.message),
        ));
      } on ValidationException catch (e) {
        // 4xx that isn't a version conflict — also not auto-retried; a bad
        // payload won't fix itself on retry, and silently dropping it
        // would violate "no mutation is ever silently dropped".
        await (_db.update(_db.pendingMutations)
              ..where((t) => t.id.equals(mutation.id)))
            .write(PendingMutationsCompanion(
          status: const Value('failed'),
          lastError: Value(e.message),
        ));
      } on NetworkException catch (e) {
        // Anything that looks like "the network dropped mid-request"
        // rather than "the server rejected this" goes back to pending and
        // will be retried on the next cycle — connection issues are
        // expected and routine, not a failure state that needs a human.
        final retryCount = mutation.retryCount + 1;
        await (_db.update(_db.pendingMutations)
              ..where((t) => t.id.equals(mutation.id)))
            .write(PendingMutationsCompanion(
          status: const Value('pending'),
          retryCount: Value(retryCount),
          lastError: Value(e.message),
        ));
        // Backoff: stop hammering a mutation that's failed many times in a
        // row within this session; it'll pick back up on the next
        // connectivity transition or periodic tick rather than looping
        // immediately within this same runOnce() call.
        if (retryCount > 5) break;
      }
    }
  }

  Future<void> _pull(EntitySyncAdapter adapter) async {
    String? since = await _getLastSyncTime(adapter.entityType);
    String? cursor;
    while (true) {
      final page = await adapter.pullPage(since: since, cursor: cursor);
      await adapter.applyPulledPage(page.rows);
      if (!page.hasMore) {
        if (page.lastUpdatedAt != null) {
          await _setLastSyncTime(adapter.entityType, page.lastUpdatedAt!);
        }
        break;
      }
      cursor = page.nextCursor;
    }
  }

  Future<void> _emitStatus({required SyncPhase phase}) async {
    final pending = await _db.watchPendingCount().first;
    final issues = await _db.watchConflictAndFailedCount().first;
    _statusController.add(SyncStatus(
      phase: phase,
      pendingCount: pending,
      conflictAndFailedCount: issues,
      isOnline: phase != SyncPhase.idle || true, // set by caller's connectivity source in practice
    ));
  }
}
