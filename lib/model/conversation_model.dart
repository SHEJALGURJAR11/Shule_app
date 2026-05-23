import '../utils/json_parser.dart';

class ConversationModel {
  ConversationModel({
    required this.id,
    required this.name,
    this.lastMessage,
    this.lastMessageSender,
    this.updatedAt,
    this.isCreatedByMe = false,
    this.avatarUrl,
    this.unreadCount = 0,
  });

  final int id;
  final String name;
  final String? lastMessage;
  final String? lastMessageSender;
  final DateTime? updatedAt;
  final bool isCreatedByMe;
  final String? avatarUrl;
  final int unreadCount;

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final lastMsg = JsonParser.asMap(json['last_message']) ??
        JsonParser.asMap(json['latest_message']);

    String? content;
    String? senderName;
    DateTime? updatedAt;

    if (lastMsg != null) {
      content = JsonParser.parseString(lastMsg['content'] ?? lastMsg['text']);
      final sender = JsonParser.asMap(lastMsg['sender']) ??
          JsonParser.asMap(lastMsg['user']);
      senderName = JsonParser.parseString(
        sender?['name'] ??
            sender?['username'] ??
            sender?['full_name'] ??
            lastMsg['sender_name'],
      );
      updatedAt = _parseDate(lastMsg['created_at'] ?? lastMsg['timestamp']);
    }

    content ??= JsonParser.parseString(
      json['last_message_content'] ?? json['subtitle'] ?? json['description'],
    );
    senderName ??= JsonParser.parseString(json['last_sender_name']);
    updatedAt ??= _parseDate(
      json['updated_at'] ?? json['last_activity'] ?? json['created_at'],
    );

    final createdBy = JsonParser.parseInt(json['created_by'] ?? json['owner_id']);
    final currentUser = JsonParser.parseInt(json['current_user_id']);

    return ConversationModel(
      id: JsonParser.parseInt(json['id'] ?? json['conversation_id']) ?? 0,
      name: JsonParser.parseString(
            json['name'] ?? json['title'] ?? json['group_name'],
          ) ??
          'Unnamed Group',
      lastMessage: content,
      lastMessageSender: senderName,
      updatedAt: updatedAt,
      isCreatedByMe: json['is_created_by_me'] == true ||
          json['created_by_me'] == true ||
          (createdBy != null && createdBy == currentUser),
      avatarUrl: JsonParser.parseString(json['avatar'] ?? json['image']),
      unreadCount: JsonParser.parseInt(json['unread_count']) ?? 0,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  String get subtitle {
    if (isCreatedByMe) return 'Group created by you';
    if (lastMessageSender != null && lastMessage != null) {
      return '$lastMessageSender: $lastMessage';
    }
    return lastMessage ?? '';
  }

  String get initial =>
      name.isNotEmpty ? name.trim()[0].toUpperCase() : '?';
}
