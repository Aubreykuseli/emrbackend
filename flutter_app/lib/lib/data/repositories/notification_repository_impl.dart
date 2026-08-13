import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/notification_model.dart';

abstract class NotificationRepository {
  Future<NotificationSearchResult> listNotifications({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
  });

  Future<int> getUnreadCount();

  Future<void> markRead(String id);

  Future<void> markAllRead();

  Future<void> deleteNotification(String id);
}

class NotificationRepositoryImpl implements NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<NotificationSearchResult> listNotifications({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
  }) async {
    final response = await _apiClient.get(
      Endpoints.notifications,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (unreadOnly) 'unreadOnly': 'true',
      },
    );

    final result = response.data as Map<String, dynamic>;
    final list = (result['data'] as List<dynamic>?) ?? [];
    final pagination = result['pagination'] as Map<String, dynamic>?;

    return NotificationSearchResult(
      notifications: list
          .map((item) => NotificationModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      currentPage: pagination?['page'] as int? ?? page,
      totalPages: pagination?['pages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? list.length,
    );
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await _apiClient.get(Endpoints.notificationsUnreadCount);
    final result = response.data as Map<String, dynamic>;
    final data = result['data'] as Map<String, dynamic>?;
    return (data?['unreadCount'] as int?) ?? 0;
  }

  @override
  Future<void> markRead(String id) async {
    await _apiClient.put('${Endpoints.notifications}/$id/read');
  }

  @override
  Future<void> markAllRead() async {
    await _apiClient.put(Endpoints.notificationsReadAll);
  }

  @override
  Future<void> deleteNotification(String id) async {
    await _apiClient.delete('${Endpoints.notifications}/$id');
  }
}
