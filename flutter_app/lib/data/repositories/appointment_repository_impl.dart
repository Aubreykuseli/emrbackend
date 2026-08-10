// lib/data/repositories/appointment_repository_impl.dart
//
// Offline-first rewrite (Phase 3 — replicates PatientRepositoryImpl's
// pattern) for the core create/update/read paths only. cancelAppointment,
// checkInPatient, completeAppointment, updateQueueStatus, getClinicQueue
// are left online-only in this pass — same reasoning as
// PHASE3_BACKEND_STATUS.md's "deliberately not done": each is a
// state-transition action that deserves its own dedicated look rather
// than a blind copy-paste of the update() pattern.

import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/local/app_database.dart';
import 'package:mustteach_emr/data/models/appointment_model.dart';
import 'package:mustteach_emr/data/repositories/appointment_repository.dart';

const _uuid = Uuid();

class AppointmentRepositoryImpl implements AppointmentRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;
  final String? Function() _currentUserId;

  AppointmentRepositoryImpl({
    required ApiClient apiClient,
    required AppDatabase db,
    required String? Function() currentUserId,
  })  : _apiClient = apiClient,
        _db = db,
        _currentUserId = currentUserId;

  @override
  Future<AppointmentSearchResult> searchAppointments({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? clinicId,
    String? dateFrom,
    String? dateTo,
  }) async {
    // Cache-first (spec section 1). Date-range/search filtering beyond
    // status/patientId is intentionally not replicated client-side here —
    // see PatientRepositoryImpl.searchPatients for the same simplification
    // and its reasoning.
    final rows = await _db.watchAppointments(status: status).first;
    final start = ((page - 1) * limit).clamp(0, rows.length);
    final end = (start + limit).clamp(0, rows.length);
    final pageRows = rows.sublist(start, end);

    return AppointmentSearchResult(
      appointments: pageRows.map(_fromLocal).toList(),
      currentPage: page,
      totalPages: (rows.length / limit).ceil().clamp(1, 1 << 30),
      total: rows.length,
      limit: limit,
    );
  }

  @override
  Future<AppointmentModel> getAppointmentById(String appointmentId) async {
    final local = await _db.getAppointmentById(appointmentId);
    if (local != null) return _fromLocal(local);

    final response = await _apiClient.get('${Endpoints.appointments}/$appointmentId');
    final data = _unwrap(response.data);
    final model = AppointmentModel.fromJson(data);
    await _cacheFromServer(data);
    return model;
  }

  @override
  Future<AppointmentModel> createAppointment({
    required String patientId,
    String? clinicId,
    String? clinicianId,
    required String appointmentDate,
    required String appointmentTime,
    String? reason,
    String? appointmentType,
  }) async {
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();
    final scheduledAt = DateTime.tryParse('${appointmentDate}T$appointmentTime:00') ?? now;

    final payload = <String, dynamic>{
      'patientId': patientId,
      if (clinicId != null && clinicId.isNotEmpty) 'departmentId': clinicId,
      if (clinicianId != null && clinicianId.isNotEmpty) 'providerId': clinicianId,
      'scheduledAt': scheduledAt.toUtc().toIso8601String(),
      if (reason != null && reason.isNotEmpty) 'reason': reason,
      'appointmentType': appointmentType ?? 'consultation',
    };

    await _db.transaction(() async {
      await _db.into(_db.localAppointments).insert(LocalAppointmentsCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            patientId: patientId,
            departmentId: Value(clinicId),
            providerId: Value(clinicianId),
            scheduledAt: Value(scheduledAt),
            reason: Value(reason),
            appointmentType: Value(appointmentType ?? 'consultation'),
            status: const Value('booked'),
            createdAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'appointment',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    return AppointmentModel(
      appointmentId: localId,
      patientId: patientId,
      clinicId: clinicId,
      clinicianId: clinicianId,
      appointmentDate: scheduledAt,
      appointmentTime: appointmentTime,
      reason: reason,
      appointmentType: appointmentType ?? 'consultation',
      status: 'booked',
      createdAt: now,
      version: 0,
      updatedAt: now,
    );
  }

  @override
  Future<AppointmentModel> updateAppointment(
    String appointmentId, {
    String? appointmentDate,
    String? appointmentTime,
    String? reason,
    String? clinicianId,
    String? clinicId,
  }) async {
    final current = await _db.getAppointmentByAnyId(appointmentId);
    if (current == null) {
      throw StateError(
        'updateAppointment called for an appointment not present in the local cache ($appointmentId). '
        'Fetch via getAppointmentById first so a baseVersion is available to send.',
      );
    }
    // current.id is the row's live id — appointmentId may be a stale
    // pre-reconciliation id resolved above via localOnlyId.
    final resolvedId = current.id;

    DateTime? scheduledAt;
    if (appointmentDate != null || appointmentTime != null) {
      final date = appointmentDate ?? (current.scheduledAt?.toIso8601String().split('T').first ?? '');
      final time = appointmentTime ?? '09:00';
      scheduledAt = DateTime.tryParse('${date}T$time:00');
    }

    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      if (scheduledAt != null) 'scheduledAt': scheduledAt.toUtc().toIso8601String(),
      if (clinicId != null && clinicId.isNotEmpty) 'departmentId': clinicId,
      if (clinicianId != null && clinicianId.isNotEmpty) 'providerId': clinicianId,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    };

    await _db.transaction(() async {
      await (_db.update(_db.localAppointments)..where((t) => t.id.equals(resolvedId))).write(
        LocalAppointmentsCompanion(
          scheduledAt: scheduledAt != null ? Value(scheduledAt) : const Value.absent(),
          departmentId: clinicId != null ? Value(clinicId) : const Value.absent(),
          providerId: clinicianId != null ? Value(clinicianId) : const Value.absent(),
          reason: reason != null ? Value(reason) : const Value.absent(),
          updatedAt: Value(now),
          hasPendingChanges: const Value(true),
        ),
      );

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'appointment',
            entityId: resolvedId,
            operation: 'update',
            payloadJson: jsonEncode(payload),
            baseVersion: Value(current.version),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    final refreshed = await _db.getAppointmentById(resolvedId);
    return _fromLocal(refreshed!);
  }

  @override
  Future<void> cancelAppointment(String appointmentId, {String? cancellationReason}) async {
    // Online-only — see file header.
    await _apiClient.put('${Endpoints.appointments}/$appointmentId/cancel', data: {
      if (cancellationReason != null) 'cancellationReason': cancellationReason,
    });
    await (_db.update(_db.localAppointments)..where((t) => t.id.equals(appointmentId))).write(
      LocalAppointmentsCompanion(
        status: const Value('cancelled'),
        cancellationReason: cancellationReason != null ? Value(cancellationReason) : const Value.absent(),
        cancelledAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<AppointmentModel> checkInPatient(String appointmentId) async {
    // Online-only — see file header. Also see QueueEntrySyncAdapter for
    // why this specific endpoint is special (touches two entities).
    final response = await _apiClient.post(Endpoints.appointmentCheckIn, data: {
      'appointmentId': appointmentId,
    });
    final data = _unwrap(response.data);
    await _cacheFromServer({'appointmentId': appointmentId, 'status': data['status']});
    final local = await _db.getAppointmentById(appointmentId);
    return local != null ? _fromLocal(local) : AppointmentModel.fromJson(data);
  }

  @override
  Future<AppointmentModel> completeAppointment(String appointmentId) async {
    // Online-only — see file header.
    final response = await _apiClient.put('${Endpoints.appointments}/$appointmentId/complete');
    final data = _unwrap(response.data);
    return AppointmentModel.fromJson(data);
  }

  @override
  Future<bool> updateQueueStatus(String queueId, String status, {String? notes}) async {
    // Online-only pass-through — QueueRepositoryImpl.updateStatus is the
    // offline-first path; this method exists on AppointmentRepository for
    // legacy callers and is intentionally not duplicated offline here.
    await _apiClient.put('${Endpoints.queue}/$queueId/status', data: {
      'status': status,
      if (notes != null) 'notes': notes,
    });
    return true;
  }

  @override
  Future<List<AppointmentModel>> getClinicQueue(String clinicId) async {
    // Online-only — see file header.
    final response = await _apiClient.get('${Endpoints.appointments}/clinic-queue/$clinicId');
    final list = (response.data['data'] as List<dynamic>? ?? []);
    return list.map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<AppointmentSearchResult> getPatientAppointments(String patientId, {int page = 1, int limit = 20}) async {
    final rows = await _db.watchAppointments(patientId: patientId).first;
    final start = ((page - 1) * limit).clamp(0, rows.length);
    final end = (start + limit).clamp(0, rows.length);
    return AppointmentSearchResult(
      appointments: rows.sublist(start, end).map(_fromLocal).toList(),
      currentPage: page,
      totalPages: (rows.length / limit).ceil().clamp(1, 1 << 30),
      total: rows.length,
      limit: limit,
    );
  }

  AppointmentModel _fromLocal(LocalAppointment row) {
    final scheduled = row.scheduledAt ?? DateTime.now();
    final fullName = '${row.patientFirstName ?? ''} ${row.patientLastName ?? ''}'.trim();
    return AppointmentModel(
      appointmentId: row.id,
      patientId: row.patientId,
      // Populated from the denormalized display columns synced down by
      // AppointmentSyncAdapter — without these, patientName/hospitalNo/
      // clinicName/clinicianName were all null offline and the
      // appointments screen showed raw UUIDs instead.
      patientName: fullName.isNotEmpty ? fullName : null,
      hospitalNo: row.patientHospitalNo,
      clinicId: row.departmentId,
      clinicName: row.departmentName,
      clinicianId: row.providerId,
      clinicianName: row.providerFullName,
      appointmentDate: scheduled,
      appointmentTime: '${scheduled.hour.toString().padLeft(2, '0')}:${scheduled.minute.toString().padLeft(2, '0')}',
      reason: row.reason,
      appointmentType: row.appointmentType,
      status: row.status,
      cancellationReason: row.cancellationReason,
      cancelledAt: row.cancelledAt,
      createdAt: row.createdAt ?? DateTime.now(),
      version: row.version,
      updatedAt: row.updatedAt,
    );
  }

  Future<void> _cacheFromServer(Map<String, dynamic> data) async {
    final id = (data['appointmentId'] ?? data['id'])?.toString();
    if (id == null) return;
    await _db.upsertAppointmentFromServer(LocalAppointmentsCompanion.insert(
      id: id,
      patientId: data['patientId']?.toString() ?? data['patient_id']?.toString() ?? '',
      status: Value(data['status'] as String? ?? 'booked'),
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
