import '../model/message_model.dart';

/// Prevents duplicate messages from WebSocket + optimistic UI overlap.
class MessageDedupe {
  MessageDedupe._();

  static bool isDuplicate(MessageModel incoming, List<MessageModel> existing) {
    if (incoming.id > 0 && existing.any((m) => m.id == incoming.id)) {
      return true;
    }

    final normalized = incoming.content.trim().toLowerCase();
    if (normalized.isEmpty) return false;

    for (final m in existing) {
      if (m.content.trim().toLowerCase() != normalized) continue;

      final sameSide = m.isMine == incoming.isMine;
      if (!sameSide && incoming.isMine) {
        // WebSocket echo of our message shown as incoming — treat as duplicate.
        return true;
      }

      if (sameSide) {
        if (m.isOptimistic || incoming.isOptimistic) return true;
        if (_closeInTime(m.createdAt, incoming.createdAt)) return true;
      }
    }

    return false;
  }

  /// Replaces optimistic temp message with confirmed server message.
  static List<MessageModel> mergeIncoming(
    MessageModel incoming,
    List<MessageModel> messages,
  ) {
    if (!incoming.hasDisplayableContent) return messages;

    if (!incoming.isMine) {
      if (incoming.id > 0) {
        final index = messages.indexWhere((m) => m.id == incoming.id);
        if (index >= 0) {
          if (incoming.content.trim().isEmpty) return messages;
          final updated = List<MessageModel>.from(messages);
          updated[index] = incoming;
          return updated;
        }
      }
      if (isDuplicate(incoming, messages)) return messages;
      return [...messages, incoming];
    }

    final optimisticIndex = messages.indexWhere(
      (m) =>
          m.isOptimistic &&
          m.content.trim().toLowerCase() == incoming.content.trim().toLowerCase(),
    );

    if (optimisticIndex >= 0) {
      final updated = List<MessageModel>.from(messages);
      updated[optimisticIndex] = incoming.copyWith(
        isMine: true,
        isOptimistic: false,
      );
      return updated;
    }

    if (isDuplicate(incoming, messages)) return messages;
    return [...messages, incoming];
  }

  static bool _closeInTime(DateTime? a, DateTime? b) {
    if (a == null || b == null) return true;
    return a.difference(b).inSeconds.abs() < 15;
  }
}
