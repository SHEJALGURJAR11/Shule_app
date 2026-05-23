import 'package:flutter_bloc/flutter_bloc.dart';

import '../repo/conversation_repo.dart';
import '../states/conversations_state.dart';
import '../utils/api_exception.dart';

class ConversationsCubit extends Cubit<ConversationsState> {
  ConversationsCubit(this._repo) : super(const ConversationsInitial());

  final ConversationRepo _repo;

  Future<void> loadConversations() async {
    emit(const ConversationsLoading());
    try {
      final list = await _repo.fetchConversations();
      emit(ConversationsLoaded(conversations: list));
    } on ApiException catch (e) {
      emit(ConversationsFailure(e.message));
    } catch (e) {
      emit(ConversationsFailure(e.toString()));
    }
  }

  void search(String query) {
    final current = state;
    if (current is! ConversationsLoaded) return;

    if (query.trim().isEmpty) {
      emit(current.copyWith(filtered: null, searchQuery: ''));
      return;
    }

    final q = query.toLowerCase();
    final filtered = current.conversations.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.subtitle.toLowerCase().contains(q);
    }).toList();

    emit(current.copyWith(filtered: filtered, searchQuery: query));
  }
}
