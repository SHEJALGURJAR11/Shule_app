import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/app_config.dart';
import '../constants/app_strings.dart';
import '../model/conversation_model.dart';
import '../model/message_model.dart';
import '../repo/chat_repo.dart';
import '../states/chat_state.dart';
import '../utils/api_exception.dart';
import '../utils/message_dedupe.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._repo) : super(const ChatInitial());

  final ChatRepo _repo;
  int _offset = 0;
  int? _currentUserId;

  Future<void> init(ConversationModel conversation) async {
    emit(const ChatLoading());
    _offset = 0;
    _currentUserId = await _repo.getCurrentUserId();

    try {
      final messages = await _repo.fetchMessages(
        conversationId: conversation.id,
        limit: AppConfig.messagePageSize,
        offset: 0,
      );
      _offset = messages.length;

      emit(ChatLoaded(
        conversation: conversation,
        messages: messages,
        hasMore: messages.length >= AppConfig.messagePageSize,
      ));

      await _setupWebSocket(conversation.id);
    } on ApiException catch (e) {
      emit(ChatFailure(e.message));
    } catch (e) {
      emit(ChatFailure(e.toString()));
    }
  }

  Future<void> _setupWebSocket(int conversationId) async {
    final ws = _repo.webSocketService;
    ws.onMessage = _onWebSocketMessage;
    ws.onConnectionChanged = _onConnectionChanged;
    await _repo.connectWebSocket(conversationId);
  }

  MessageModel _resolveOwnership(MessageModel message) {
    if (message.isMine) return message;
    final senderId = message.sender?.id;
    if (_currentUserId != null &&
        senderId != null &&
        senderId == _currentUserId) {
      return message.copyWith(isMine: true);
    }
    return message;
  }

  void _onWebSocketMessage(MessageModel raw) {
    final current = state;
    if (current is! ChatLoaded) return;

    final message = _resolveOwnership(raw);
    if (MessageDedupe.isDuplicate(message, current.messages)) return;

    emit(current.copyWith(
      messages: MessageDedupe.mergeIncoming(message, current.messages),
      clearError: true,
    ));
  }

  void _onConnectionChanged(bool connected) {
    final current = state;
    if (current is ChatLoaded && current.isConnected != connected) {
      emit(current.copyWith(isConnected: connected, clearError: true));
    }
  }

  Future<void> retryConnection() async {
    if (state is! ChatLoaded) return;
    await _repo.retryWebSocket();
  }

  /// Loads older messages. Returns count of messages prepended (for scroll restore).
  Future<int> loadMore() async {
    final current = state;
    if (current is! ChatLoaded ||
        current.isLoadingMore ||
        !current.hasMore) {
      return 0;
    }

    emit(current.copyWith(isLoadingMore: true));

    try {
      final older = await _repo.fetchMessages(
        conversationId: current.conversation.id,
        limit: AppConfig.messagePageSize,
        offset: _offset,
      );
      _offset += older.length;

      emit(current.copyWith(
        messages: [...older, ...current.messages],
        isLoadingMore: false,
        hasMore: older.length >= AppConfig.messagePageSize,
      ));
      return older.length;
    } on ApiException catch (e) {
      emit(current.copyWith(isLoadingMore: false, error: e.message));
    } catch (_) {
      emit(current.copyWith(isLoadingMore: false));
    }
    return 0;
  }

  Future<void> sendMessage(String content) async {
    final current = state;
    if (current is! ChatLoaded) return;

    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      emit(current.copyWith(error: AppStrings.emptyMessage));
      return;
    }

    final replyTo = current.replyTo;
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final optimistic = MessageModel(
      id: tempId,
      content: trimmed,
      conversationId: current.conversation.id,
      isMine: true,
      isOptimistic: true,
      createdAt: DateTime.now(),
      replyToId: replyTo?.id,
      replyToContent: replyTo?.content,
    );

    emit(current.copyWith(
      messages: [...current.messages, optimistic],
      clearReply: true,
      clearError: true,
    ));

    try {
      final sent = await _repo.sendMessage(
        conversationId: current.conversation.id,
        content: trimmed,
        replyToId: replyTo?.id,
      );

      final updated = state;
      if (updated is ChatLoaded) {
        final confirmed = sent.copyWith(isMine: true, isOptimistic: false);
        final messages = updated.messages.map((m) {
          if (m.id == tempId) return confirmed;
          return m;
        }).toList();

        final deduped = messages
            .where(
              (m) =>
                  m.id == confirmed.id ||
                  !(m.isMine &&
                      m.content.trim() == confirmed.content.trim() &&
                      m.id != confirmed.id &&
                      m.id != tempId),
            )
            .toList();

        emit(updated.copyWith(messages: deduped));
      }
    } on ApiException catch (e) {
      final updated = state;
      if (updated is ChatLoaded) {
        emit(updated.copyWith(
          messages: updated.messages.where((m) => m.id != tempId).toList(),
          error: e.message,
        ));
      }
    }
  }

  void setReplyTo(MessageModel? message) {
    final current = state;
    if (current is ChatLoaded) {
      emit(current.copyWith(replyTo: message, clearReply: message == null));
    }
  }

  Future<void> deleteMessage(int messageId) async {
    final current = state;
    if (current is! ChatLoaded) return;

    final previous = current.messages;
    emit(current.copyWith(
      messages: previous.where((m) => m.id != messageId).toList(),
      clearError: true,
    ));

    try {
      await _repo.deleteMessage(messageId);
    } on ApiException catch (e) {
      emit(current.copyWith(messages: previous, error: e.message));
    } catch (_) {
      emit(current.copyWith(messages: previous, error: 'Delete failed'));
    }
  }

  @override
  Future<void> close() {
    _repo.webSocketService.onMessage = null;
    _repo.webSocketService.onConnectionChanged = null;
    _repo.disconnectWebSocket();
    return super.close();
  }
}
