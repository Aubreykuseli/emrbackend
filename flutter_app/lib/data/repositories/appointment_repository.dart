import 'package:mustteach_emr/data/models/appointment_model.dart';

abstract class AppointmentRepository {
  Future<AppointmentSearchResult> searchAppointments({
    String? search,
    int page,
    int limit,
    String orderBy,
    String orderDir,
    String? status,
    String? clinicId,
    String? dateFrom,
    String? dateTo,
  });

  Future<AppointmentModel> getAppointmentById(String appointmentId);

  Future<AppointmentModel> createAppointment({
    required String patientId,
    String? clinicId,
    String? clinicianId,
    required String appointmentDate,
    required String appointmentTime,
    String? reason,
    String? appointmentType,
  });

  Future<AppointmentModel> updateAppointment(
    String appointmentId, {
    String? appointmentDate,
    String? appointmentTime,
    String? reason,
    String? clinicianId,
    String? clinicId,
  });

  Future<void> cancelAppointment(String appointmentId, {String? cancellationReason});

  Future<AppointmentModel> checkInPatient(String appointmentId);

  Future<AppointmentModel> completeAppointment(String appointmentId);

  Future<bool> updateQueueStatus(String queueId, String status, {String? notes});

  Future<List<AppointmentModel>> getClinicQueue(String clinicId);

  Future<AppointmentSearchResult> getPatientAppointments(String patientId, {int page, int limit});
}
