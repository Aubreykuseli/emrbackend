import 'package:mustteach_emr/data/models/queue/queue_entry_model.dart';

/// All queue-related API calls in one place. Previously these calls
/// (load queue, check in, update status) were duplicated independently in
/// both appointments_screen.dart and queue_screen.dart, each hitting the
/// API slightly differently. Both the screen and any future widget should
/// go through this repository instead of calling ApiClient directly.
abstract class QueueRepository {
  /// GET /api/queue?dept=<id>&status=<csv>
  ///
  /// [statusFilter] is a comma-separated list of queue_status values
  /// (see [QueueStatus]). Defaults to [QueueStatus.activeFilter] when null,
  /// matching what both screens previously did independently.
  Future<List<QueueEntry>> getQueue({
    required String departmentId,
    String? statusFilter,
  });

  /// POST /api/queue/checkin
  /// Body: { appointmentId, departmentId? }
  Future<void> checkIn({
    required String appointmentId,
    String? departmentId,
  });

  /// PUT /api/queue/:id/status
  /// Body: { status, notes? }
  ///
  /// [queueEntryId] must be the queue_entry's own id — never the
  /// appointment id. Passing the appointment id here will 404, since the
  /// two are different UUIDs in different tables.
  Future<void> updateStatus({
    required String queueEntryId,
    required String status,
    String? notes,
  });
}
