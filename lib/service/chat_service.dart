import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../model/conversation_model.dart';
import '../model/message_model.dart';
import '../utils/api_exception.dart';
import '../utils/json_parser.dart';
import 'api_client.dart';
import 'storage_service.dart';

class ChatService {
  ChatService(this._apiClient, this._storage);

  final ApiClient _apiClient;
  final StorageService _storage;

  Future<List<ConversationModel>> getConversations() async {
    try {
      final response = await _apiClient.dio.get(ApiConstants.conversations);
      final list = JsonParser.extractList(
        response.data,
        keys: ['conversations'],
      );
      return list
          .map((e) => ConversationModel.fromJson(
                JsonParser.asMap(e) ?? {},
              ))
          .where((c) => c.id > 0)
          .toList();
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<List<MessageModel>> getMessages({
    required int conversationId,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final userId = await _storage.getUserId();
      final response = await _apiClient.dio.get(
        ApiConstants.messages,
        queryParameters: {
          'conversation': conversationId,
          'limit': limit,
          'offset': offset,
        },
      );

      final list = JsonParser.extractList(
        response.data,
        keys: ['messages'],
      );

      final messages = list
          .map((e) => MessageModel.fromJson(
                JsonParser.asMap(e) ?? {},
                currentUserId: userId,
              ))
          .where((m) => m.hasDisplayableContent)
          .toList();

      messages.sort(
        (a, b) => (a.createdAt ?? DateTime(0))
            .compareTo(b.createdAt ?? DateTime(0)),
      );
      return messages;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<MessageModel> sendMessage({
    required int conversationId,
    required String content,
    int? replyToId,
  }) async {
    try {
      final userId = await _storage.getUserId();
      final response = await _apiClient.dio.post(
        ApiConstants.messages,
        data: {
          'conversation_id': conversationId,
          'content': content,
          'type': 'text',
          'reply_to': ?replyToId,
        },
      );

      final data = JsonParser.asMap(response.data) ??
          JsonParser.asMap(JsonParser.asMap(response.data)?['data']);

      if (data != null) {
        return MessageModel.fromJson(data, currentUserId: userId)
            .copyWith(isMine: true, isOptimistic: false);
      }

      return MessageModel(
        id: DateTime.now().millisecondsSinceEpoch,
        content: content,
        conversationId: conversationId,
        isMine: true,
        createdAt: DateTime.now(),
        replyToId: replyToId,
      );
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<void> deleteMessage(int messageId) async {
    try {
      await _apiClient.dio.delete(ApiConstants.deleteMessage(messageId));
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  ApiException _mapDioError(DioException e) {
    final status = e.response?.statusCode;
    final data = JsonParser.asMap(e.response?.data);
    final message = JsonParser.parseString(
          data?['message'] ?? data?['detail'] ?? data?['error'],
        ) ??
        e.message ??
        'Request failed';
    return ApiException(message, statusCode: status);
  }
}
