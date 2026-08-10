import 'package:mustteach_emr/data/models/theatre_model.dart';

/// Theatre is deliberately online-only (no offline Drift cache/outbox),
/// unlike PatientRepository/AdmissionRepository's create/update paths.
/// Reasons: (1) theatre scheduling is a shared, contended resource — the
/// same-day-same-theatre availability check in theatre.controller.js
/// needs a live view across every device, exactly like
/// AdmissionRepositoryImpl.getWardBeds/getWardOccupancy already are
/// online-only for the same reason; (2) there is no local schema table
/// for it yet. This mirrors how AdmissionRepositoryImpl treats
/// transferPatient/dischargePatient as online-only state-transition
/// actions rather than outbox-queued writes.
abstract class TheatreRepository {
  Future<TheatreSearchResult> searchBookings({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'scheduled_date',
    String orderDir = 'desc',
    String? status,
    String? urgency,
  });

  Future<TheatreBookingModel> getBookingById(String bookingId);

  Future<TheatreBookingModel> bookTheatre({
    required String patientId,
    String? encounterId,
    String? admissionId,
    required String procedureName,
    String? icdProcedureCode,
    required String theatreNo,
    required String scheduledDate,
    required String scheduledTime,
    int? durationMinutes,
    String urgency,
    String? surgeonId,
    String? anaesthetistId,
    String? scrubNurseId,
  });

  Future<TheatreBookingModel> updateBooking(
    String bookingId, {
    String? theatreNo,
    String? scheduledDate,
    String? scheduledTime,
    int? durationMinutes,
    String? urgency,
    String? surgeonId,
    String? anaesthetistId,
    String? scrubNurseId,
    bool? preOpChecklistDone,
    bool? consentObtained,
    bool? fastingConfirmed,
    bool? allergyChecked,
    bool? siteMarked,
    String? status,
    String? cancellationReason,
  });

  Future<TheatreBookingModel> cancelBooking(String bookingId, {required String reason});
}
