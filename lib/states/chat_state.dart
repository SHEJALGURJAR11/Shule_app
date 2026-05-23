import 'package:equatable/equatable.dart';

import '../model/conversation_model.dart';
import '../model/message_model.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {
  const ChatInitial();
}

class ChatLoading extends ChatState {
  const ChatLoading({this.messages = const []});

  final List<MessageModel> messages;

  @override
  List<Object?> get props => [messages];
}

class ChatLoaded extends ChatState {
  const ChatLoaded({
    required this.conversation,
    required this.messages,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.isConnected = false,
    this.replyTo,
    this.error,
  });

  final ConversationModel conversation;
  final List<MessageModel> messages;
  final bool isLoadingMore;
  final bool hasMore;
  final bool isConnected;
  final MessageModel? replyTo;
  final String? error;

  @override
  List<Object?> get props => [
        conversation,
        messages,
        isLoadingMore,
        hasMore,
        isConnected,
        replyTo,
        error,
      ];

  ChatLoaded copyWith({
    ConversationModel? conversation,
    List<MessageModel>? messages,
    bool? isLoadingMore,
    bool? hasMore,
    bool? isConnected,
    MessageModel? replyTo,
    bool clearReply = false,
    String? error,
    bool clearError = false,
  }) {
    return ChatLoaded(
      conversation: conversation ?? this.conversation,
      messages: messages ?? this.messages,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      isConnected: isConnected ?? this.isConnected,
      replyTo: clearReply ? null : (replyTo ?? this.replyTo),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ChatFailure extends ChatState {
  const ChatFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
