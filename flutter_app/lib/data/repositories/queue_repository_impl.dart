// lib/data/repositories/queue_repository_impl.dart
//
// Offline-first rewrite (Phase 3 — replicates PatientRepositoryImpl's
// pattern). See sync_service.dart's QueueEntrySyncAdapter for the caveat
// on checkIn(): the real check-in call is POST /appointments/check-in,
// not /queue/checkin, and its response doesn't carry the queue_entries
// row's `version` — the local row is seeded at version 1 until the next
// pull corrects it. This is a known approximation, not an oversight;
// flagged in PHASE3_FLUTTER_STATUS.md.

import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/local/app_database.dart';
import 'package:mustteach_emr/data/models/queue/queue_entry_model.dart';
import 'package:mustteach_emr/data/repositories/queue_repository.dart';

const _uuid = Uuid();

class QueueRepositoryImpl implements QueueRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;
  final String? Function() _currentUserId;

  QueueRepositoryImpl({
    required ApiClient apiClient,
    required AppDatabase db,
    required String? Function() currentUserId,
  })  : _apiClient = apiClient,
        _db = db,
        _currentUserId = currentUserId;

  @override
  Future<List<QueueEntry>> getQueue({
    required String departmentId,
    String? statusFilter,
  }) async {
    // Cache-first, always (spec section 1) — never read the network
    // directly. SyncService's pull phase is what keeps this warm.
    final statuses = (statusFilter ?? QueueStatus.activeFilter).split(',');
    final rows = await _db.watchQueue(departmentId: departmentId, statuses: statuses).first;
    return rows
        .asMap()
        .entries
        .map((e) => _fromLocal(e.value, position: e.key + 1))
        .toList();
  }

  @override
  Future<void> checkIn({
    required String appointmentId,
    String? departmentId,
  }) async {
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      'appointmentId': appointmentId,
      if (departmentId != null && departmentId.isNotEmpty) 'departmentId': departmentId,
    };

    await _db.transaction(() async {
      await _db.into(_db.localQueueEntries).insert(LocalQueueEntriesCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            appointmentId: Value(appointmentId),
            departmentId: Value(departmentId),
            status: const Value(QueueStatus.waiting),
            checkInTime: Value(now),
            createdAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'queue_entry',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });
  }

  @override
  Future<void> updateStatus({
    required String queueEntryId,
    required String status,
    String? notes,
  }) async {
    final current = await _db.getQueueEntryById(queueEntryId);
    if (current == null) {
      throw StateError(
        'updateStatus called for a queue entry not present in the local cache ($queueEntryId). '
        'Fetch via getQueue first so a baseVersion is available to send.',
      );
    }

    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      'status': status,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };

    await _db.transaction(() async {
      await (_db.update(_db.localQueueEntries)..where((t) => t.id.equals(queueEntryId))).write(
        LocalQueueEntriesCompanion(
          status: Value(status),
          notes: notes != null ? Value(notes) : const Value.absent(),
          calledAt: status == QueueStatus.called ? Value(now) : const Value.absent(),
          consultationStart: status == QueueStatus.inConsultation ? Value(now) : const Value.absent(),
          consultationEnd: status == QueueStatus.completed ? Value(now) : const Value.absent(),
          updatedAt: Value(now),
          hasPendingChanges: const Value(true),
        ),
      );

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'queue_entry',
            entityId: queueEntryId,
            operation: 'update',
            payloadJson: jsonEncode(payload),
            baseVersion: Value(current.version),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });
  }

  QueueEntry _fromLocal(LocalQueueEntry row, {int position = 0}) {
    return QueueEntry(
      id: row.id,
      appointmentId: row.appointmentId,
      patientId: row.patientId,
      status: row.status,
      checkInTime: row.checkInTime?.toIso8601String(),
      calledAt: row.calledAt?.toIso8601String(),
      consultationStart: row.consultationStart?.toIso8601String(),
      consultationEnd: row.consultationEnd?.toIso8601String(),
      queuePosition: row.queuePosition != 0 ? row.queuePosition : position,
      version: row.version,
      // Reconstructed from the denormalized display columns synced down
      // by QueueEntrySyncAdapter — this is what QueueEntry.patientName/
      // hospitalNo actually read (see queue_entry_model.dart), and what
      // was missing before (leaving those getters to fall back to
      // showing the raw patientId).
      patient: (row.patientFirstName != null || row.patientLastName != null || row.patientHospitalNo != null)
          ? {
              'first_name': row.patientFirstName,
              'last_name': row.patientLastName,
              'hospital_no': row.patientHospitalNo,
            }
          : null,
      appointment: (row.appointmentReason != null || row.appointmentType != null)
          ? {
              'reason': row.appointmentReason,
              'appointment_type': row.appointmentType,
            }
          : null,
    );
  }
}
