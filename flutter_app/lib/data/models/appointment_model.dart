import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/app_language.dart';

class AppointmentModel {
  final String appointmentId;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String? clinicId;
  final String? clinicName;
  final String? clinicianId;
  final String? clinicianName;
  final DateTime appointmentDate;
  final String appointmentTime;
  final String? reason;
  final String appointmentType;
  final String status;
  final DateTime? checkedInAt;
  final String? cancellationReason;
  final DateTime? cancelledAt;
  final DateTime createdAt;
  // Offline-sync fields (Phase 3) — see PatientModel.version doc comment.
  final int version;
  final DateTime? updatedAt;

  AppointmentModel({
    required this.appointmentId,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    this.clinicId,
    this.clinicName,
    this.clinicianId,
    this.clinicianName,
    required this.appointmentDate,
    required this.appointmentTime,
    this.reason,
    required this.appointmentType,
    required this.status,
    this.checkedInAt,
    this.cancellationReason,
    this.cancelledAt,
    required this.createdAt,
    this.version = 1,
    this.updatedAt,
  });

  String get dateTimeDisplay =>
      '${appointmentDate.year}-${appointmentDate.month.toString().padLeft(2, '0')}-${appointmentDate.day.toString().padLeft(2, '0')} $appointmentTime';

  String statusDisplay([AppLanguage language = AppLanguage.english]) {
    // FIX: backend uses 'booked' for newly created appointments
    switch (status.toLowerCase()) {
      case 'booked':
      case 'scheduled':
        return AppStrings.of(language, 'statusScheduled');
      case 'checked_in':
        return AppStrings.of(language, 'statusCheckedIn');
      case 'in_progress':
      case 'in_consultation':
        return AppStrings.of(language, 'statusInProgress');
      case 'completed':
        return AppStrings.of(language, 'statusCompleted');
      case 'cancelled':
        return AppStrings.of(language, 'statusCancelled');
      case 'no_show':
        return AppStrings.of(language, 'statusNoShow');
      default:
        return status
            .split('_')
            .map((word) => word.isEmpty
                ? word
                : '${word[0].toUpperCase()}${word.substring(1)}')
            .join(' ');
    }
  }

  // FIX: treat 'booked' same as 'scheduled' for UI logic
  bool get isScheduled =>
      status.toLowerCase() == 'scheduled' || status.toLowerCase() == 'booked';
  bool get isCheckedIn => status.toLowerCase() == 'checked_in';
  bool get isCancelled => status.toLowerCase() == 'cancelled';
  bool get isCompleted => status.toLowerCase() == 'completed';

  String appointmentTypeDisplay([AppLanguage language = AppLanguage.english]) {
    // FIX: handle all backend values including 'new' and 'review'
    switch (appointmentType.toLowerCase()) {
      case 'consultation':
        return AppStrings.of(language, 'typeConsultation');
      case 'new':
        return AppStrings.of(language, 'typeConsultation');
      case 'follow_up':
        return AppStrings.of(language, 'typeFollowUp');
      case 'procedure':
        return AppStrings.of(language, 'typeProcedure');
      case 'emergency':
        return AppStrings.of(language, 'typeEmergency');
      case 'review':
        return AppStrings.of(language, 'typeReview');
      default:
        return appointmentType;
    }
  }

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      appointmentId: json['appointmentId']?.toString() ?? json['id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? json['patient_id']?.toString() ?? '',
      patientName: json['patientName']?.toString() ??
          json['patient_name']?.toString() ??
          (json['patients'] != null
              ? '${json['patients']['first_name'] ?? ''} ${json['patients']['last_name'] ?? ''}'.trim()
              : null),
      hospitalNo: json['hospitalNo']?.toString() ??
          json['hospital_no']?.toString() ??
          (json['patients']?['hospital_no']?.toString()),
      clinicId: json['clinicId']?.toString() ??
          json['clinic_id']?.toString() ??
          json['department_id']?.toString(),
      clinicName: json['clinicName']?.toString() ??
          json['clinic_name']?.toString() ??
          (json['departments']?['name']?.toString()),
      clinicianId: json['clinicianId']?.toString() ??
          json['clinician_id']?.toString() ??
          json['provider_id']?.toString(),
      clinicianName: json['clinicianName']?.toString() ??
          json['clinician_name']?.toString() ??
          (json['profiles']?['full_name']?.toString()),
      appointmentDate: json['appointmentDate'] != null
          ? DateTime.tryParse(json['appointmentDate'].toString()) ?? DateTime.now()
          : json['appointment_date'] != null
              ? DateTime.tryParse(json['appointment_date'].toString()) ?? DateTime.now()
              : json['scheduled_at'] != null
                  ? DateTime.tryParse(json['scheduled_at'].toString()) ?? DateTime.now()
                  : DateTime.now(),
      appointmentTime: json['appointmentTime']?.toString() ??
          json['appointment_time']?.toString() ??
          // FIX: extract time from scheduled_at if individual time field missing
          (json['scheduled_at'] != null
              ? _extractTime(json['scheduled_at'].toString())
              : '09:00'),
      reason: json['reason']?.toString(),
      appointmentType: json['appointmentType']?.toString() ??
          json['appointment_type']?.toString() ??
          'consultation',
      status: json['status']?.toString() ?? 'booked',
      checkedInAt: json['checkedInAt'] != null
          ? DateTime.tryParse(json['checkedInAt'].toString())
          : json['checked_in_at'] != null
              ? DateTime.tryParse(json['checked_in_at'].toString())
              : null,
      cancellationReason: json['cancellationReason']?.toString() ??
          json['cancellation_reason']?.toString(),
      cancelledAt: json['cancelledAt'] != null
          ? DateTime.tryParse(json['cancelledAt'].toString())
          : json['cancelled_at'] != null
              ? DateTime.tryParse(json['cancelled_at'].toString())
              : null,
      createdAt: DateTime.tryParse(
              json['createdAt']?.toString() ??
              json['created_at']?.toString() ??
              '') ??
          DateTime.now(),
      version: () {
        final v = json['version'];
        if (v is int) return v;
        if (v is String) return int.tryParse(v) ?? 1;
        return 1;
      }(),
      updatedAt: DateTime.tryParse(
          json['updatedAt']?.toString() ?? json['updated_at']?.toString() ?? ''),
    );
  }

  static String _extractTime(String isoString) {
    try {
      final dt = DateTime.parse(isoString).toLocal();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '09:00';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'appointmentId': appointmentId,
      'patientId': patientId,
      'patientName': patientName,
      'hospitalNo': hospitalNo,
      'clinicId': clinicId,
      'clinicName': clinicName,
      'clinicianId': clinicianId,
      'clinicianName': clinicianName,
      'appointmentDate': appointmentDate.toIso8601String(),
      'appointmentTime': appointmentTime,
      'reason': reason,
      'appointmentType': appointmentType,
      'status': status,
      'checkedInAt': checkedInAt?.toIso8601String(),
      'cancellationReason': cancellationReason,
      'cancelledAt': cancelledAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class AppointmentSearchResult {
  final List<AppointmentModel> appointments;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  AppointmentSearchResult({
    required this.appointments,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory AppointmentSearchResult.fromJson(Map<String, dynamic> json) {
    final appointments = (json['data'] as List<dynamic>?)
            ?.map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    // FIX: backend returns 'page' and 'pages', not 'currentPage'/'totalPages'
    final pagination = json['pagination'] as Map<String, dynamic>?;
    final page = pagination?['page'] as int? ?? 1;
    final limit = pagination?['limit'] as int? ?? 20;
    final total = pagination?['total'] as int? ?? 0;
    final pages = pagination?['pages'] as int? ?? 1;

    return AppointmentSearchResult(
      appointments: appointments,
      currentPage: page,
      totalPages: pages,
      total: total,
      limit: limit,
    );
  }
}
