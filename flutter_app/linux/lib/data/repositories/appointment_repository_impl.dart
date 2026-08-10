import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/data/models/appointment_model.dart';
import 'package:mustteach_emr/data/repositories/appointment_repository.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final ApiClient _apiClient;

  AppointmentRepositoryImpl({required ApiClient apiClient})
    : _apiClient = apiClient;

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
    String? mappedType;
    if (appointmentType != null && appointmentType.isNotEmpty) {
      mappedType = _mapAppointmentType(appointmentType);
    }

    String scheduledAt = _buildScheduledAt(appointmentDate, appointmentTime);

    final response = await _apiClient.post(
      Endpoints.appointments,
      data: {
        'patientId': patientId,
        if (clinicId != null && clinicId.isNotEmpty) 'departmentId': clinicId,
        if (clinicianId != null && clinicianId.isNotEmpty) 'providerId': clinicianId,
        'scheduledAt': scheduledAt,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
        if (mappedType != null && mappedType.isNotEmpty)
          'appointmentType': mappedType,
      },
    );

    final data = _unwrap(response.data);
    return AppointmentModel.fromJson(data);
  }

  @override
  Future<void> cancelAppointment(
    String appointmentId, {
    String? cancellationReason,
  }) async {
    await _apiClient.post(
      '${Endpoints.appointments}/$appointmentId/cancel',
      data: {
        if (cancellationReason != null && cancellationReason.isNotEmpty)
          'cancellationReason': cancellationReason,
      },
    );
  }

  @override
  Future<AppointmentModel> getAppointmentById(String appointmentId) async {
    final response = await _apiClient.get(
      '${Endpoints.appointments}/$appointmentId',
    );
    final data = _unwrap(response.data);
    return AppointmentModel.fromJson(data);
  }

  @override
  Future<List<AppointmentModel>> getClinicQueue(String clinicId) async {
    final response = await _apiClient.get(
      '${Endpoints.appointments}/clinic/$clinicId/queue',
    );
    final result = response.data;
    final list =
        (result is Map ? (result['data'] as List<dynamic>?) : null) ??
        (response.data is List ? response.data as List<dynamic> : []);
    return list
        .map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>))
        .toList();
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
    final payload = <String, dynamic>{};
    if (appointmentDate != null &&
        appointmentDate.isNotEmpty &&
        appointmentTime != null &&
        appointmentTime.isNotEmpty) {
      payload['scheduledAt'] = _buildScheduledAt(
        appointmentDate,
        appointmentTime,
      );
    } else if (appointmentDate != null && appointmentDate.isNotEmpty) {
      payload['scheduledAt'] = _buildScheduledAt(appointmentDate, '00:00');
    }
    if (clinicianId != null && clinicianId.isNotEmpty) {
      payload['providerId'] = clinicianId;
    }
    if (clinicId != null && clinicId.isNotEmpty) {
      payload['departmentId'] = clinicId;
    }
    if (reason != null && reason.isNotEmpty) payload['reason'] = reason;

    final response = await _apiClient.put(
      '${Endpoints.appointments}/$appointmentId',
      data: payload,
    );
    final data = _unwrap(response.data);
    return AppointmentModel.fromJson(data);
  }

  @override
  Future<AppointmentModel> checkInPatient(String appointmentId) async {
    await _apiClient.post(
      Endpoints.appointmentCheckIn,
      data: {'appointmentId': appointmentId},
    );

    final appointmentResponse = await _apiClient.get(
      '${Endpoints.appointments}/$appointmentId',
    );
    final appointmentData = _unwrap(appointmentResponse.data);
    return AppointmentModel.fromJson(appointmentData);
  }

  @override
  Future<AppointmentModel> completeAppointment(String appointmentId) async {
    final response = await _apiClient.post(
      '${Endpoints.appointments}/complete',
      data: {'appointmentId': appointmentId},
    );
    final data = _unwrap(response.data);
    return AppointmentModel.fromJson(data);
  }

  @override
  Future<bool> updateQueueStatus(String queueId, String status, {String? notes}) async {
    final response = await _apiClient.put(
      '${Endpoints.queue}/$queueId/status',
      data: {
        'status': status,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  @override
  Future<AppointmentSearchResult> searchAppointments({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'appointment_date',
    String orderDir = 'asc',
    String? status,
    String? clinicId,
    String? dateFrom,
    String? dateTo,
  }) async {
    final response = await _apiClient.get(
      Endpoints.appointments,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
        'orderBy': orderBy,
        'orderDir': orderDir,
        if (status != null && status.isNotEmpty) 'status': status,
        if (clinicId != null && clinicId.isNotEmpty) 'clinicId': clinicId,
        if (dateFrom != null && dateFrom.isNotEmpty) 'dateFrom': dateFrom,
        if (dateTo != null && dateTo.isNotEmpty) 'dateTo': dateTo,
      },
    );

    // FIX: harden response parsing — never assume exact Map type
    final raw = response.data;
    final result = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final list = (result['data'] as List<dynamic>?) ?? [];
    // FIX: backend returns keys 'page' and 'pages', not 'currentPage'/'totalPages'
    final pagination = result['pagination'] as Map<String, dynamic>?;

    return AppointmentSearchResult(
      appointments: list
          .map(
            (item) => AppointmentModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      currentPage: pagination?['page'] as int? ?? page,
      totalPages: pagination?['pages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? list.length,
      limit: pagination?['limit'] as int? ?? limit,
    );
  }

  @override
  Future<AppointmentSearchResult> getPatientAppointments(
    String patientId, {
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _apiClient.get(
      '${Endpoints.appointments}/patient/$patientId',
      queryParameters: {'page': page, 'limit': limit},
    );
    final raw = response.data;
    final result = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final list = (result['data'] as List<dynamic>?) ?? [];
    final pagination = result['pagination'] as Map<String, dynamic>?;

    return AppointmentSearchResult(
      appointments: list
          .map(
            (item) => AppointmentModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      currentPage: pagination?['page'] as int? ?? page,
      totalPages: pagination?['pages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? list.length,
      limit: pagination?['limit'] as int? ?? limit,
    );
  }

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> &&
        responseData.containsKey('data') &&
        responseData['data'] != null) {
      final d = responseData['data'];
      if (d is Map<String, dynamic>) return d;
    }
    if (responseData is Map<String, dynamic>) return responseData;
    return <String, dynamic>{};
  }

  String _buildScheduledAt(String date, String time) {
    try {
      final dParts = date.split('-').map((s) => int.parse(s)).toList();
      final tParts = time.split(':').map((s) => int.parse(s)).toList();
      final dt = DateTime(
        dParts[0],
        dParts[1],
        dParts[2],
        tParts[0],
        tParts[1],
      );
      return dt.toUtc().toIso8601String();
    } catch (e) {
      final cleanedTime = time.contains(':') ? time : '$time:00';
      final s = '${date}T${cleanedTime}:00';
      return s.endsWith('Z') ? s : '${s}Z';
    }
  }

  // FIX: keep Flutter UI values (consultation, follow_up, procedure, emergency)
  // but map them to what the backend schema accepts
  String _mapAppointmentType(String input) {
    switch (input.toLowerCase()) {
      case 'consultation':
        return 'consultation'; // backend now accepts 'consultation' too
      case 'new':
        return 'new';
      case 'follow_up':
      case 'follow-up':
      case 'followup':
        return 'follow_up';
      case 'procedure':
        return 'procedure';
      case 'emergency':
        return 'review'; // backend maps emergency -> review
      case 'review':
        return 'review';
      default:
        return 'consultation';
    }
  }
}
