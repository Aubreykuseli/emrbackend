import 'package:intl/intl.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/app_language.dart';

/// All queue_status enum values accepted by the backend
/// (see api/src/controllers/queue.controller.js — VALID_QUEUE_STATUSES).
class QueueStatus {
  static const waiting = 'waiting';
  static const called = 'called';
  static const inConsultation = 'in_consultation';
  static const completed = 'completed';
  static const skipped = 'skipped';
  static const fastTracked = 'fast_tracked';

  /// Default "active" set used whenever no explicit status filter is applied —
  /// matches the backend's own default queue view (excludes completed/skipped).
  static const activeFilter = 'waiting,called,in_consultation,fast_tracked';

  static const all = [waiting, called, inConsultation, completed, skipped, fastTracked];

  /// Terminal states — once here, no further transitions are offered.
  static const terminal = [completed, skipped];

  /// Client-side UX convention (not backend-enforced) reflecting the real
  /// clinical workflow: waiting -> called -> in_consultation -> completed,
  /// with skip/fast-track as side branches off waiting/called, and
  /// completed/skipped treated as terminal states.
  static const Map<String, List<String>> validTransitions = {
    waiting: [called, fastTracked, skipped],
    called: [inConsultation, fastTracked, skipped],
    inConsultation: [completed, skipped],
    fastTracked: [inConsultation, completed, skipped],
    completed: [],
    skipped: [],
  };

  static bool isTerminal(String status) => terminal.contains(status);

  static List<String> nextStatusesFor(String status) =>
      validTransitions[status] ?? [];
}

/// Human-readable label for a queue_status value. Single source of truth —
/// previously duplicated (with drifting copies) in both appointments_screen.dart
/// and queue_screen.dart.
String formatQueueStatus(String status, [AppLanguage language = AppLanguage.english]) {
  switch (status.toLowerCase()) {
    case QueueStatus.waiting:
      return AppStrings.of(language, 'queueStatusWaiting');
    case QueueStatus.called:
      return AppStrings.of(language, 'queueStatusCalled');
    case QueueStatus.inConsultation:
    case 'in_progress': // tolerate legacy/alt spelling from older API responses
      return AppStrings.of(language, 'queueStatusInProgress');
    case QueueStatus.completed:
      return AppStrings.of(language, 'queueStatusCompleted');
    case QueueStatus.skipped:
      return AppStrings.of(language, 'queueStatusSkipped');
    case QueueStatus.fastTracked:
      return AppStrings.of(language, 'queueStatusFastTracked');
    default:
      return status
          .split('_')
          .map((word) =>
              word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
          .join(' ');
  }
}

/// A single entry in a department's live patient queue, as returned by
/// `GET /api/queue` (queue_entries table, joined with patients/appointments).
///
/// IMPORTANT: `id` is the queue_entry's own UUID — always use this (never
/// `appointmentId`) when calling queue status-update endpoints.
class QueueEntry {
  final String id;
  final String? appointmentId;
  final String? patientId;
  final String status;
  final String? checkInTime;
  final String? calledAt;
  final String? consultationStart;
  final String? consultationEnd;
  final int queuePosition;
  final int? waitTimeMinutes;
  final Map<String, dynamic>? patient;
  final Map<String, dynamic>? appointment;
  // Offline-sync field (Phase 3) — see PatientModel.version doc comment.
  final int version;

  QueueEntry({
    required this.id,
    this.appointmentId,
    this.patientId,
    required this.status,
    this.checkInTime,
    this.calledAt,
    this.consultationStart,
    this.consultationEnd,
    required this.queuePosition,
    this.waitTimeMinutes,
    this.patient,
    this.appointment,
    this.version = 1,
  });

  factory QueueEntry.fromJson(Map<String, dynamic> json, {int position = 0}) {
    return QueueEntry(
      id: (json['id'] ?? '').toString(),
      appointmentId: json['appointment_id']?.toString(),
      patientId: json['patient_id']?.toString(),
      status: (json['status'] ?? QueueStatus.waiting).toString(),
      checkInTime: json['check_in_time']?.toString(),
      calledAt: json['called_at']?.toString(),
      consultationStart: json['consultation_start']?.toString(),
      consultationEnd: json['consultation_end']?.toString(),
      queuePosition: json['queue_position'] as int? ?? position,
      waitTimeMinutes: json['wait_time_minutes'] as int?,
      patient: json['patients'] as Map<String, dynamic>?,
      appointment: json['appointments'] as Map<String, dynamic>?,
      version: () {
        final v = json['version'];
        if (v is int) return v;
        if (v is String) return int.tryParse(v) ?? 1;
        return 1;
      }(),
    );
  }

  String get patientName {
    if (patient != null) {
      final first = patient!['first_name']?.toString() ?? '';
      final last = patient!['last_name']?.toString() ?? '';
      final full = '$first $last'.trim();
      if (full.isNotEmpty) return full;
    }
    return patientId ?? '—';
  }

  String get hospitalNo => patient?['hospital_no']?.toString() ?? '—';

  String statusDisplay([AppLanguage language = AppLanguage.english]) => formatQueueStatus(status, language);

  String get checkInTimeDisplay => _formatTime(checkInTime);

  String get calledAtDisplay => _formatTime(calledAt);

  static String _formatTime(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    try {
      return DateFormat('HH:mm').format(DateTime.parse(iso).toLocal());
    } catch (_) {
      return iso;
    }
  }

  /// Whether this entry can still be searched for / matched against the
  /// patient search box on the unified Appointments & Queue screen.
  bool matchesSearch(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return patientName.toLowerCase().contains(q) ||
        hospitalNo.toLowerCase().contains(q);
  }
}
