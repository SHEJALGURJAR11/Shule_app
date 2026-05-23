import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/app_colors.dart';
import '../cubit/chat_cubit.dart';
import '../model/conversation_model.dart';
import '../states/chat_state.dart';
import '../utils/injection.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/chat_sub_header.dart';
import '../widgets/chat_watermark_background.dart';
import '../widgets/groups_page_shell.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.conversation});

  final ConversationModel conversation;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChatCubit>()..init(conversation),
      child: _ChatView(conversation: conversation),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView({required this.conversation});

  final ConversationModel conversation;

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _scrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isLoadingMore || !_scrollController.hasClients) return;
    if (_scrollController.position.pixels > 80) return;

    final cubit = context.read<ChatCubit>();
    final state = cubit.state;
    if (state is! ChatLoaded || state.isLoadingMore || !state.hasMore) return;

    _isLoadingMore = true;
    final oldOffset = _scrollController.offset;
    final oldMax = _scrollController.position.maxScrollExtent;

    cubit.loadMore().then((added) {
      _isLoadingMore = false;
      if (added <= 0 || !_scrollController.hasClients) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        final newMax = _scrollController.position.maxScrollExtent;
        _scrollController.jumpTo(oldOffset + (newMax - oldMax));
      });
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      buildWhen: (prev, curr) =>
          curr is ChatLoaded || curr is ChatLoading || curr is ChatFailure,
      builder: (context, state) {
        final name = state is ChatLoaded
            ? state.conversation.name
            : widget.conversation.name;

        return GroupsPageShell(
          header: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChatBreadcrumbBar(groupName: name),
              ChatGroupInfoBar(groupName: name),
            ],
          ),
          body: BlocConsumer<ChatCubit, ChatState>(
            listenWhen: (prev, curr) {
              if (curr is! ChatLoaded) return false;
              if (prev is! ChatLoaded) return true;
              if (curr.error != null && curr.error != prev.error) return true;
              return curr.messages.length != prev.messages.length;
            },
            listener: (context, state) {
              if (state is ChatLoaded) {
                if (state.messages.isNotEmpty) _scrollToBottom();
                if (state.error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.error!)),
                  );
                }
              }
            },
            builder: (context, state) {
              if (state is ChatLoading && state.messages.isEmpty) {
                return const LoadingOverlay();
              }
              if (state is ChatFailure) {
                return Center(child: Text(state.message));
              }
              if (state is ChatLoaded) {
                return Column(
                  children: [
                    if (!state.isConnected) _ConnectionBanner(),
                    if (state.isLoadingMore)
                      const LinearProgressIndicator(
                        color: AppColors.primaryDark,
                        minHeight: 2,
                      ),
                    Expanded(
                      child: ChatWatermarkBackground(
                        child: _MessageList(
                          state: state,
                          scrollController: _scrollController,
                        ),
                      ),
                    ),
                    ChatInputBar(
                      replyPreview: state.replyTo?.content,
                      onCancelReply: () =>
                          context.read<ChatCubit>().setReplyTo(null),
                      onSend: (text) =>
                          context.read<ChatCubit>().sendMessage(text),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        );
      },
    );
  }
}

class _ConnectionBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryDark.withValues(alpha: 0.9),
      child: InkWell(
        onTap: () => context.read<ChatCubit>().retryConnection(),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Text(
            'Connection lost. Tap to reconnect',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({
    required this.state,
    required this.scrollController,
  });

  final ChatLoaded state;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages;
    final cubit = context.read<ChatCubit>();

    if (messages.isEmpty) {
      return const Center(
        child: Text(
          'No messages yet.\nStart the conversation!',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        return MessageBubble(
          key: ValueKey(message.id),
          message: message,
          onDelete: message.id > 0 && message.isMine
              ? () => cubit.deleteMessage(message.id)
              : null,
          onReply: !message.isMine
              ? () => cubit.setReplyTo(message)
              : null,
        );
      },
    );
  }
}
