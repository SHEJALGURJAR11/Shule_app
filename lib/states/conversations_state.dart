import 'package:equatable/equatable.dart';

import '../model/conversation_model.dart';

abstract class ConversationsState extends Equatable {
  const ConversationsState();

  @override
  List<Object?> get props => [];
}

class ConversationsInitial extends ConversationsState {
  const ConversationsInitial();
}

class ConversationsLoading extends ConversationsState {
  const ConversationsLoading();
}

class ConversationsLoaded extends ConversationsState {
  const ConversationsLoaded({
    required this.conversations,
    this.filtered,
    this.searchQuery = '',
  });

  final List<ConversationModel> conversations;
  final List<ConversationModel>? filtered;
  final String searchQuery;

  List<ConversationModel> get displayList =>
      filtered ?? conversations;

  @override
  List<Object?> get props => [conversations, filtered, searchQuery];

  ConversationsLoaded copyWith({
    List<ConversationModel>? conversations,
    List<ConversationModel>? filtered,
    String? searchQuery,
  }) {
    return ConversationsLoaded(
      conversations: conversations ?? this.conversations,
      filtered: filtered,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class ConversationsFailure extends ConversationsState {
  const ConversationsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
