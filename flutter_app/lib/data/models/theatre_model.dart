/// Theatre booking model — mirrors the real `theatre_bookings` table
/// (see migrations/must_database.sql) and the shape returned by
/// theatre.controller.js's toBookingSummary(). Field names intentionally
/// match theatreBookingSchema/theatreBookingUpdateSchema on the backend
/// (theatreNo, urgency, anaesthetistId, the five discrete pre-op safety
/// checklist booleans) rather than the older theatre_room_id/
/// procedure_category/priority_level shape that never matched the DB.
class TheatreBookingModel {
  final String bookingId;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String procedureName;
  final String? icdProcedureCode;
  final String theatreNo;
  final DateTime scheduledDate;
  final String? scheduledTime;
  final int? durationMinutes;
  final String urgency;
  final String? surgeonId;
  final String? surgeonName;
  final String? anaesthetistId;
  final String? anaesthetistName;
  final String? scrubNurseId;
  final bool preOpChecklistDone;
  final bool consentObtained;
  final bool fastingConfirmed;
  final bool allergyChecked;
  final bool siteMarked;
  final String status;
  final String? cancellationReason;
  final DateTime createdAt;

  TheatreBookingModel({
    required this.bookingId,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    required this.procedureName,
    this.icdProcedureCode,
    required this.theatreNo,
    required this.scheduledDate,
    this.scheduledTime,
    this.durationMinutes,
    this.urgency = 'elective',
    this.surgeonId,
    this.surgeonName,
    this.anaesthetistId,
    this.anaesthetistName,
    this.scrubNurseId,
    this.preOpChecklistDone = false,
    this.consentObtained = false,
    this.fastingConfirmed = false,
    this.allergyChecked = false,
    this.siteMarked = false,
    this.status = 'booked',
    this.cancellationReason,
    required this.createdAt,
  });

  /// All five pre-op safety checks complete — drives a quick visual
  /// indicator on the table row (see TheatreScreen's checklist icon).
  bool get preOpReady =>
      preOpChecklistDone && consentObtained && fastingConfirmed && allergyChecked && siteMarked;

  factory TheatreBookingModel.fromJson(Map<String, dynamic> json) {
    return TheatreBookingModel(
      bookingId: (json['bookingId'] ?? json['id'] ?? '').toString(),
      patientId: (json['patientId'] ?? json['patient_id'] ?? '').toString(),
      patientName: json['patientName']?.toString(),
      hospitalNo: json['hospitalNo']?.toString(),
      procedureName: (json['procedureName'] ?? json['procedure_name'] ?? '').toString(),
      icdProcedureCode: json['icdProcedureCode']?.toString(),
      theatreNo: (json['theatreNo'] ?? json['theatre_no'] ?? '').toString(),
      scheduledDate: DateTime.tryParse((json['scheduledDate'] ?? json['scheduled_date'] ?? '').toString()) ??
          DateTime.now(),
      scheduledTime: json['scheduledTime']?.toString(),
      durationMinutes: json['durationMinutes'] is int
          ? json['durationMinutes'] as int
          : int.tryParse(json['durationMinutes']?.toString() ?? ''),
      urgency: (json['urgency'] ?? 'elective').toString(),
      surgeonId: json['surgeonId']?.toString(),
      surgeonName: json['surgeonName']?.toString(),
      anaesthetistId: json['anaesthetistId']?.toString(),
      anaesthetistName: json['anaesthetistName']?.toString(),
      scrubNurseId: json['scrubNurseId']?.toString(),
      preOpChecklistDone: json['preOpChecklistDone'] == true,
      consentObtained: json['consentObtained'] == true,
      fastingConfirmed: json['fastingConfirmed'] == true,
      allergyChecked: json['allergyChecked'] == true,
      siteMarked: json['siteMarked'] == true,
      status: (json['status'] ?? 'booked').toString(),
      cancellationReason: json['cancellationReason']?.toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}

class TheatreSearchResult {
  final List<TheatreBookingModel> bookings;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  TheatreSearchResult({
    required this.bookings,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory TheatreSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    return TheatreSearchResult(
      bookings: list.map((e) => TheatreBookingModel.fromJson(e as Map<String, dynamic>)).toList(),
      currentPage: pagination?['currentPage'] as int? ?? 1,
      totalPages: pagination?['totalPages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? 0,
      limit: pagination?['limit'] as int? ?? 20,
    );
  }
}
