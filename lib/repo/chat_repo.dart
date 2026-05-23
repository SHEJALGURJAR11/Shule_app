import '../model/message_model.dart';
import '../service/chat_service.dart';
import '../service/storage_service.dart';
import '../service/websocket_service.dart';

class ChatRepo {
  ChatRepo(this._chatService, this._webSocketService, this._storage);

  final ChatService _chatService;
  final WebSocketService _webSocketService;
  final StorageService _storage;

  Future<List<MessageModel>> fetchMessages({
    required int conversationId,
    int limit = 20,
    int offset = 0,
  }) =>
      _chatService.getMessages(
        conversationId: conversationId,
        limit: limit,
        offset: offset,
      );

  Future<MessageModel> sendMessage({
    required int conversationId,
    required String content,
    int? replyToId,
  }) =>
      _chatService.sendMessage(
        conversationId: conversationId,
        content: content,
        replyToId: replyToId,
      );

  Future<void> deleteMessage(int messageId) =>
      _chatService.deleteMessage(messageId);

  Future<void> connectWebSocket(int conversationId) =>
      _webSocketService.connect(conversationId);

  Future<void> disconnectWebSocket() => _webSocketService.disconnect();

  Future<void> retryWebSocket() => _webSocketService.retryConnection();

  WebSocketService get webSocketService => _webSocketService;

  Future<int?> getCurrentUserId() => _storage.getUserId();
}
