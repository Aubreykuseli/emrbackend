import 'package:intl/intl.dart';

/// ── Shared lookup models ─────────────────────────────────────────────────
///
/// Previously these were each defined independently in multiple places
/// (appointments_screen.dart, department_picker_field.dart,
/// appointment_picker_field.dart) with copies that could silently drift
/// apart. This file is now the single source of truth — every screen and
/// picker widget imports from here.

class DepartmentLookup {
  final String id;
  final String name;
  final String? code;
  final String? type;

  DepartmentLookup({
    required this.id,
    required this.name,
    this.code,
    this.type,
  });

  factory DepartmentLookup.fromJson(Map<String, dynamic> json) {
    return DepartmentLookup(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      code: json['code']?.toString(),
      type: json['type']?.toString(),
    );
  }

  String get subtitle =>
      [code, type].where((s) => s != null && s.isNotEmpty).join(' · ');
}

class ClinicianLookup {
  final String id;
  final String fullName;

  ClinicianLookup({required this.id, required this.fullName});

  factory ClinicianLookup.fromJson(Map<String, dynamic> json) {
    return ClinicianLookup(
      id: (json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? json['full_name'] ?? json['id'] ?? '')
          .toString(),
    );
  }
}

class PatientLookup {
  final String id;
  final String fullName;
  final String hospitalNo;

  PatientLookup({
    required this.id,
    required this.fullName,
    required this.hospitalNo,
  });

  factory PatientLookup.fromJson(Map<String, dynamic> json) {
    final first = (json['first_name'] ?? json['firstName'] ?? '').toString().trim();
    final last = (json['last_name'] ?? json['lastName'] ?? '').toString().trim();
    final joined = '$first $last'.trim();
    return PatientLookup(
      id: (json['id'] ?? json['patientId'] ?? json['patient_id'] ?? '').toString(),
      fullName: joined.isEmpty ? (json['fullName'] ?? '').toString() : joined,
      hospitalNo: (json['hospital_no'] ?? json['hospitalNo'] ?? '').toString(),
    );
  }
}

/// Lightweight appointment summary used by pickers (check-in search,
/// "pick a patient from the queue" dropdown, etc.) — only the fields needed
/// to recognise the right appointment, not the full AppointmentModel.
class AppointmentLookup {
  final String id;
  final String? patientName;
  final String? hospitalNo;
  final String? scheduledAt;
  final String? status;
  final String? departmentId;

  AppointmentLookup({
    required this.id,
    this.patientName,
    this.hospitalNo,
    this.scheduledAt,
    this.status,
    this.departmentId,
  });

  factory AppointmentLookup.fromJson(Map<String, dynamic> json) {
    final patient = json['patient'] as Map<String, dynamic>? ??
        json['patients'] as Map<String, dynamic>?;
    String? name;
    String? hospitalNo;
    if (patient != null) {
      final first =
          patient['first_name']?.toString() ?? patient['firstName']?.toString() ?? '';
      final last =
          patient['last_name']?.toString() ?? patient['lastName']?.toString() ?? '';
      final joined = '$first $last'.trim();
      if (joined.isNotEmpty) name = joined;
      hospitalNo = patient['hospital_no']?.toString() ?? patient['hospitalNo']?.toString();
    }
    name ??= json['patientName']?.toString();
    hospitalNo ??= json['hospitalNo']?.toString();

    return AppointmentLookup(
      id: (json['id'] ?? json['appointmentId'] ?? '').toString(),
      patientName: name,
      hospitalNo: hospitalNo,
      scheduledAt: (json['scheduled_at'] ?? json['scheduledAt'])?.toString(),
      status: json['status']?.toString(),
      departmentId:
          (json['department_id'] ?? json['clinicId'] ?? json['departmentId'])
              ?.toString(),
    );
  }

  String get displayDate {
    if (scheduledAt == null) return '';
    try {
      return DateFormat('dd MMM, HH:mm').format(DateTime.parse(scheduledAt!).toLocal());
    } catch (_) {
      return scheduledAt!;
    }
  }

  /// Combined "Patient Name · Hospital No" label for dropdowns/search results.
  String get label {
    final parts = <String>[
      if (patientName != null && patientName!.isNotEmpty) patientName!,
      if (hospitalNo != null && hospitalNo!.isNotEmpty) hospitalNo!,
    ];
    return parts.isEmpty ? id : parts.join(' · ');
  }

  /// Secondary line — date/time + status — shown under [label].
  String get subLabel {
    final parts = <String>[
      if (displayDate.isNotEmpty) displayDate,
      if (status != null && status!.isNotEmpty) status!,
    ];
    return parts.join(' · ');
  }
}
