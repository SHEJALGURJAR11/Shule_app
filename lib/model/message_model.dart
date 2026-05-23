import '../utils/json_parser.dart';

enum MessageType { text, system, other }

class MessageSender {
  MessageSender({this.id, this.name, this.avatarUrl});

  final int? id;
  final String? name;
  final String? avatarUrl;

  factory MessageSender.fromJson(Map<String, dynamic>? json) {
    if (json == null) return MessageSender();
    return MessageSender(
      id: JsonParser.parseInt(json['id'] ?? json['user_id']),
      name: JsonParser.parseString(
        json['name'] ??
            json['username'] ??
            json['full_name'] ??
            '${json['first_name'] ?? ''} ${json['last_name'] ?? ''}'.trim(),
      ),
      avatarUrl: JsonParser.parseString(json['avatar'] ?? json['profile_image']),
    );
  }
}

class MessageModel {
  MessageModel({
    required this.id,
    required this.content,
    required this.conversationId,
    this.sender,
    this.createdAt,
    this.type = MessageType.text,
    this.isMine = false,
    this.replyToId,
    this.replyToContent,
    this.isOptimistic = false,
  });

  final int id;
  final String content;
  final int conversationId;
  final MessageSender? sender;
  final DateTime? createdAt;
  final MessageType type;
  final bool isMine;
  final int? replyToId;
  final String? replyToContent;
  final bool isOptimistic;

  bool get isSystem => type == MessageType.system;

  /// True when the bubble should be shown in the list.
  bool get hasDisplayableContent =>
      isSystem || content.trim().isNotEmpty;

  factory MessageModel.fromJson(
    Map<String, dynamic> json, {
    int? currentUserId,
  }) {
    final typeStr =
        JsonParser.parseString(json['type'] ?? json['message_type']) ?? 'text';
    final sender = MessageSender.fromJson(
      JsonParser.asMap(json['sender']) ?? JsonParser.asMap(json['user']),
    );
    final senderId = JsonParser.parseInt(
      json['sender_id'] ?? json['user_id'] ?? sender.id,
    );

    final reply = JsonParser.asMap(json['reply_to']) ??
        JsonParser.asMap(json['reply_message']);

    var content = _parseContent(json);
    final type = _parseType(typeStr, json);

    if (content.isEmpty && type == MessageType.other) {
      content = _fallbackForType(typeStr);
    }

    return MessageModel(
      id: JsonParser.parseInt(json['id'] ?? json['message_id']) ?? 0,
      content: content,
      conversationId:
          JsonParser.parseInt(json['conversation_id'] ?? json['conversation']) ??
              0,
      sender: sender.id != null || sender.name != null ? sender : null,
      createdAt: _parseDate(json['created_at'] ?? json['timestamp']),
      type: type,
      isMine: json['is_mine'] == true ||
          (currentUserId != null &&
              senderId != null &&
              senderId == currentUserId),
      replyToId: _parseReplyToId(json['reply_to'], reply),
      replyToContent: _parseContent(reply ?? {}),
    );
  }

  /// Reads text from common API / WebSocket field names.
  static String _parseContent(Map<String, dynamic> json) {
    if (json.isEmpty) return '';

    final directKeys = [
      'content',
      'text',
      'body',
      'message',
      'message_text',
      'caption',
      'description',
      'title',
    ];

    for (final key in directKeys) {
      final value = json[key];
      if (value is Map) {
        final nested = _parseContent(JsonParser.asMap(value) ?? {});
        if (nested.isNotEmpty) return nested;
      } else {
        final s = JsonParser.parseString(value);
        if (s != null && s.trim().isNotEmpty) return s.trim();
      }
    }

    final nested = JsonParser.asMap(json['message']);
    if (nested != null && !identical(nested, json)) {
      final inner = _parseContent(nested);
      if (inner.isNotEmpty) return inner;
    }

    final data = JsonParser.asMap(json['data']);
    if (data != null) {
      final inner = _parseContent(data);
      if (inner.isNotEmpty) return inner;
    }

    return '';
  }

  static int? _parseReplyToId(dynamic replyTo, Map<String, dynamic>? reply) {
    if (reply != null) return JsonParser.parseInt(reply['id']);
    if (replyTo is int) return replyTo;
    if (replyTo is Map) {
      return JsonParser.parseInt(replyTo['id']);
    }
    return JsonParser.parseInt(replyTo);
  }

  static String _fallbackForType(String type) {
    switch (type.toLowerCase()) {
      case 'image':
        return '[Image]';
      case 'file':
      case 'attachment':
        return '[Attachment]';
      default:
        return '';
    }
  }

  static MessageType _parseType(String type, Map<String, dynamic> json) {
    final lower = type.toLowerCase();
    if (lower == 'system' ||
        lower == 'notification' ||
        lower.contains('system') ||
        json['is_system'] == true) {
      return MessageType.system;
    }
    if (lower == 'text') return MessageType.text;
    return MessageType.other;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  MessageModel copyWith({
    int? id,
    String? content,
    bool? isOptimistic,
    bool? isMine,
    MessageType? type,
  }) {
    return MessageModel(
      id: id ?? this.id,
      content: content ?? this.content,
      conversationId: conversationId,
      sender: sender,
      createdAt: createdAt,
      type: type ?? this.type,
      isMine: isMine ?? this.isMine,
      replyToId: replyToId,
      replyToContent: replyToContent,
      isOptimistic: isOptimistic ?? this.isOptimistic,
    );
  }
}
