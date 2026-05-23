class ApiConstants {
  ApiConstants._();

  static const String baseUrl =
      'https://dev-api.supersourcing.com/shuledirect-service';
  static const String wsBaseUrl =
      'wss://dev-api.supersourcing.com/shuledirect-service/ws';

  static const String login = '/candidates/login/';
  static const String conversations = '/chat/conversations/';
  static const String messages = '/chat/messages/';

  static String wsChatUrl(int conversationId, String token) {
    final encoded = Uri.encodeQueryComponent(token);
    return '$wsBaseUrl/chat/$conversationId/?token=$encoded';
  }

  static String deleteMessage(int messageId) => '/chat/messages/$messageId/';
}
