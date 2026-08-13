import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/message_model.dart';

abstract class MessageRepository {
  Future<List<DirectoryUser>> getDirectory({String? search, String? role});

  Future<List<ConversationSummary>> listConversations();

  Future<int> getUnreadCount();

  /// Returns the conversation id (existing or newly created).
  Future<String> createConversation({
    required String type,
    required List<String> participantIds,
    String? title,
  });

  Future<void> addParticipants(String conversationId, List<String> participantIds);

  Future<void> leaveConversation(String conversationId);

  Future<MessagePage> listMessages(String conversationId, {int page = 1, int limit = 30});

  Future<MessageModel> sendMessage(String conversationId, String body);

  Future<void> markConversationRead(String conversationId);

  Future<void> deleteMessage(String messageId);

  /// Returns the new conversation id.
  Future<Map<String, dynamic>> createBroadcast({
    required BroadcastAudience audience,
    required String title,
    required String body,
  });

  Future<Map<String, dynamic>> getBroadcastStats(String conversationId);
}

class MessageRepositoryImpl implements MessageRepository {
  final ApiClient _apiClient;

  MessageRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<List<DirectoryUser>> getDirectory({String? search, String? role}) async {
    final response = await _apiClient.get(
      Endpoints.messagesDirectory,
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (role != null && role.isNotEmpty) 'role': role,
      },
    );
    final result = response.data as Map<String, dynamic>;
    final list = (result['data'] as List<dynamic>?) ?? [];
    return list.map((item) => DirectoryUser.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<ConversationSummary>> listConversations() async {
    final response = await _apiClient.get(Endpoints.messagesConversations);
    final result = response.data as Map<String, dynamic>;
    final list = (result['data'] as List<dynamic>?) ?? [];
    return list.map((item) => ConversationSummary.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await _apiClient.get(Endpoints.messagesUnreadCount);
    final result = response.data as Map<String, dynamic>;
    final data = result['data'] as Map<String, dynamic>?;
    return (data?['unreadCount'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<String> createConversation({
    required String type,
    required List<String> participantIds,
    String? title,
  }) async {
    final response = await _apiClient.post(
      Endpoints.messagesConversations,
      data: {
        'type': type,
        'participantIds': participantIds,
        if (title != null) 'title': title,
      },
    );
    final result = response.data as Map<String, dynamic>;
    final data = result['data'] as Map<String, dynamic>;
    return data['id'].toString();
  }

  @override
  Future<void> addParticipants(String conversationId, List<String> participantIds) async {
    await _apiClient.post(
      '${Endpoints.messagesConversations}/$conversationId/participants',
      data: {'participantIds': participantIds},
    );
  }

  @override
  Future<void> leaveConversation(String conversationId) async {
    await _apiClient.delete('${Endpoints.messagesConversations}/$conversationId/leave');
  }

  @override
  Future<MessagePage> listMessages(String conversationId, {int page = 1, int limit = 30}) async {
    final response = await _apiClient.get(
      '${Endpoints.messagesConversations}/$conversationId/messages',
      queryParameters: {'page': page, 'limit': limit},
    );
    final result = response.data as Map<String, dynamic>;
    final list = (result['data'] as List<dynamic>?) ?? [];
    final conversationJson = result['conversation'] as Map<String, dynamic>? ?? {'id': conversationId};
    final pagination = result['pagination'] as Map<String, dynamic>?;

    return MessagePage(
      messages: list.map((item) => MessageModel.fromJson(item as Map<String, dynamic>)).toList(),
      conversation: ConversationDetail.fromJson(conversationJson),
      currentPage: pagination?['page'] as int? ?? page,
      totalPages: pagination?['pages'] as int? ?? 1,
    );
  }

  @override
  Future<MessageModel> sendMessage(String conversationId, String body) async {
    final response = await _apiClient.post(
      '${Endpoints.messagesConversations}/$conversationId/messages',
      data: {'body': body},
    );
    final result = response.data as Map<String, dynamic>;
    return MessageModel.fromJson(result['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> markConversationRead(String conversationId) async {
    await _apiClient.put('${Endpoints.messagesConversations}/$conversationId/read');
  }

  @override
  Future<void> deleteMessage(String messageId) async {
    await _apiClient.delete('${Endpoints.messagesMessages}/$messageId');
  }

  @override
  Future<Map<String, dynamic>> createBroadcast({
    required BroadcastAudience audience,
    required String title,
    required String body,
  }) async {
    final response = await _apiClient.post(
      Endpoints.messagesBroadcast,
      data: {
        'audience': audience.toJson(),
        'title': title,
        'body': body,
      },
    );
    final result = response.data as Map<String, dynamic>;
    return result['data'] as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> getBroadcastStats(String conversationId) async {
    final response = await _apiClient.get('${Endpoints.messagesBroadcast}/$conversationId/stats');
    final result = response.data as Map<String, dynamic>;
    return result['data'] as Map<String, dynamic>;
  }
}
