import '../model/conversation_model.dart';
import '../service/chat_service.dart';

class ConversationRepo {
  ConversationRepo(this._chatService);

  final ChatService _chatService;

  Future<List<ConversationModel>> fetchConversations() =>
      _chatService.getConversations();
}
