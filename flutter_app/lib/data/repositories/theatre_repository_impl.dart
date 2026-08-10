import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/theatre_model.dart';
import 'package:mustteach_emr/data/repositories/theatre_repository.dart';

class TheatreRepositoryImpl implements TheatreRepository {
  final ApiClient _apiClient;

  TheatreRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<TheatreSearchResult> searchBookings({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'scheduled_date',
    String orderDir = 'desc',
    String? status,
    String? urgency,
  }) async {
    final response = await _apiClient.get(
      Endpoints.theatreBookings,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
        'orderBy': orderBy,
        'orderDir': orderDir,
        if (status != null && status.isNotEmpty) 'status': status,
        if (urgency != null && urgency.isNotEmpty) 'urgency': urgency,
      },
    );
    return TheatreSearchResult.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<TheatreBookingModel> getBookingById(String bookingId) async {
    final response = await _apiClient.get('${Endpoints.theatreBookings}/$bookingId');
    return TheatreBookingModel.fromJson(_unwrap(response.data));
  }

  @override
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
    String urgency = 'elective',
    String? surgeonId,
    String? anaesthetistId,
    String? scrubNurseId,
  }) async {
    final response = await _apiClient.post(
      Endpoints.theatreBookings,
      data: {
        'patientId': patientId,
        if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
        if (admissionId != null && admissionId.isNotEmpty) 'admissionId': admissionId,
        'procedureName': procedureName,
        if (icdProcedureCode != null && icdProcedureCode.isNotEmpty) 'icdProcedureCode': icdProcedureCode,
        'theatreNo': theatreNo,
        'scheduledDate': scheduledDate,
        'scheduledTime': scheduledTime,
        if (durationMinutes != null) 'durationMinutes': durationMinutes,
        'urgency': urgency,
        if (surgeonId != null && surgeonId.isNotEmpty) 'surgeonId': surgeonId,
        if (anaesthetistId != null && anaesthetistId.isNotEmpty) 'anaesthetistId': anaesthetistId,
        if (scrubNurseId != null && scrubNurseId.isNotEmpty) 'scrubNurseId': scrubNurseId,
      },
    );
    // bookTheatre's response is the slimmer create-response shape (see
    // theatre.controller.js), not the full joined booking — fetch the
    // freshly created record so the caller gets a complete model
    // (patient name, etc.) exactly like PatientRepositoryImpl does after
    // registerPatient.
    final data = _unwrap(response.data);
    final id = (data['bookingId'] ?? data['id'])?.toString();
    if (id == null) return TheatreBookingModel.fromJson(data);
    return getBookingById(id);
  }

  @override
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
  }) async {
    final response = await _apiClient.put(
      '${Endpoints.theatreBookings}/$bookingId',
      data: {
        if (theatreNo != null) 'theatreNo': theatreNo,
        if (scheduledDate != null) 'scheduledDate': scheduledDate,
        if (scheduledTime != null) 'scheduledTime': scheduledTime,
        if (durationMinutes != null) 'durationMinutes': durationMinutes,
        if (urgency != null) 'urgency': urgency,
        if (surgeonId != null) 'surgeonId': surgeonId,
        if (anaesthetistId != null) 'anaesthetistId': anaesthetistId,
        if (scrubNurseId != null) 'scrubNurseId': scrubNurseId,
        if (preOpChecklistDone != null) 'preOpChecklistDone': preOpChecklistDone,
        if (consentObtained != null) 'consentObtained': consentObtained,
        if (fastingConfirmed != null) 'fastingConfirmed': fastingConfirmed,
        if (allergyChecked != null) 'allergyChecked': allergyChecked,
        if (siteMarked != null) 'siteMarked': siteMarked,
        if (status != null) 'status': status,
        if (cancellationReason != null) 'cancellationReason': cancellationReason,
      },
    );
    return TheatreBookingModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<TheatreBookingModel> cancelBooking(String bookingId, {required String reason}) {
    return updateBooking(bookingId, status: 'cancelled', cancellationReason: reason);
  }

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return responseData['data'] as Map<String, dynamic>;
    }
    return responseData as Map<String, dynamic>;
  }
}
