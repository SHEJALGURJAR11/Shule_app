import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../cubit/conversations_cubit.dart';
import '../model/conversation_model.dart';
import '../repo/auth_repo.dart';
import '../routes/app_routes.dart';
import '../states/conversations_state.dart';
import '../utils/injection.dart';
import '../widgets/conversation_tile.dart';
import '../widgets/groups_page_shell.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/main_app_bar.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ConversationsCubit>().loadConversations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GroupsPageShell(
      onProfileTap: () => _showProfileMenu(context),
      body: BlocBuilder<ConversationsCubit, ConversationsState>(
        builder: (context, state) {
          if (state is ConversationsLoading) {
            return const LoadingOverlay();
          }
          if (state is ConversationsFailure) {
            return _ErrorView(
              message: state.message,
              onRetry: () =>
                  context.read<ConversationsCubit>().loadConversations(),
            );
          }
          if (state is ConversationsLoaded) {
            return _ConversationsList(
              conversations: state.displayList,
              searchController: _searchController,
              onSearch: (q) => context.read<ConversationsCubit>().search(q),
              onTap: (c) => _openChat(context, c),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _openChat(BuildContext context, ConversationModel conversation) {
    Navigator.pushNamed(context, AppRoutes.chat, arguments: conversation);
  }

  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.primaryDark),
              title: const Text('Log out'),
              onTap: () async {
                Navigator.pop(ctx);
                await getIt<AuthRepo>().logout();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationsList extends StatelessWidget {
  const _ConversationsList({
    required this.conversations,
    required this.searchController,
    required this.onSearch,
    required this.onTap,
  });

  final List<ConversationModel> conversations;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final ValueChanged<ConversationModel> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                AppStrings.groups,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Text(
                      'Form - 1',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: InfieldSearchBar(
            hint: AppStrings.searchMessages,
            controller: searchController,
            onChanged: onSearch,
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            AppStrings.recent,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: conversations.isEmpty
              ? const Center(
                  child: Text(
                    'No conversations yet',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.primaryDark,
                  onRefresh: () async {
                    await context.read<ConversationsCubit>().loadConversations();
                  },
                  child: ListView.separated(
                    itemCount: conversations.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 72, endIndent: 16),
                    itemBuilder: (_, i) => ConversationTile(
                      conversation: conversations[i],
                      onTap: () => onTap(conversations[i]),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
