import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/queue/queue_entry_model.dart';
import 'package:mustteach_emr/data/repositories/queue_repository.dart';

class QueueRepositoryImpl implements QueueRepository {
  final ApiClient _apiClient;

  QueueRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<List<QueueEntry>> getQueue({
    required String departmentId,
    String? statusFilter,
  }) async {
    final response = await _apiClient.get(
      Endpoints.queue,
      queryParameters: {
        'dept': departmentId,
        'status': statusFilter ?? QueueStatus.activeFilter,
      },
    );

    final raw = response.data;
    final list = (raw is Map ? raw['data'] : null) as List<dynamic>? ?? [];
    return list
        .asMap()
        .entries
        .map((e) => QueueEntry.fromJson(
              e.value as Map<String, dynamic>,
              position: e.key + 1,
            ))
        .toList();
  }

  @override
  Future<void> checkIn({
    required String appointmentId,
    String? departmentId,
  }) async {
    await _apiClient.post(
      Endpoints.appointmentCheckIn,
      data: {
        'appointmentId': appointmentId,
        if (departmentId != null && departmentId.isNotEmpty)
          'departmentId': departmentId,
      },
    );
  }

  @override
  Future<void> updateStatus({
    required String queueEntryId,
    required String status,
    String? notes,
  }) async {
    await _apiClient.put(
      '${Endpoints.queue}/$queueEntryId/status',
      data: {
        'status': status,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
  }
}
