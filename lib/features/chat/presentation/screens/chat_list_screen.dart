import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import 'package:synq/features/auth/domain/providers/auth_provider.dart';
import 'package:synq/features/chat/domain/providers/chat_provider.dart';
import 'package:synq/features/chat/presentation/screens/chat_screen.dart';
import 'package:synq/core/widgets/widgets.dart';
import 'package:synq/core/theme/spacing/app_spacing.dart';
import 'package:synq/shared/models/models.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // Initialize conversations when screen first loads
    Future.microtask(() {
      if (!_initialized) {
        _initialized = true;
        ref.read(chatProvider.notifier).initializeConversations();
      }
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    await ref.read(chatProvider.notifier).refreshConversations();
    _refreshController.refreshCompleted();
  }

  void _onLoading() async {
    await ref.read(chatProvider.notifier).loadMoreConversations();
    _refreshController.loadComplete();
  }

  void _navigateToChat(Conversation conversation) {
    final authState = ref.read(authProvider);
    final currentUserId = authState.user?.id ?? '';

    final otherUser = conversation.getOtherParticipant(currentUserId);

    if (otherUser == null) {
      // Show error - can't find other participant
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open chat. User information not available.'),
        ),
      );
      return;
    }

    // Navigate to chat screen
    context.pushSliding(
      ChatScreen(
        chatId: conversation.id,
        otherUser: otherUser,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final chatState = ref.watch(chatProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Implement search conversations functionality
            },
            icon: const Icon(Icons.search),
            tooltip: 'Search Chats',
          ),
          IconButton(
            onPressed: () {
              // TODO: Navigate to friends screen to start new chat
            },
            icon: const Icon(Icons.add_comment),
            tooltip: 'New Chat',
          ),
        ],
      ),
      body: _buildBody(context, user, chatState),
    );
  }

  Widget _buildBody(BuildContext context, User? user, ChatState chatState) {
    // Show loading indicator on initial load
    if (chatState.loadingState == ChatLoadingState.loading &&
        chatState.conversations.isEmpty) {
      return const LoadingIndicator(
        type: LoadingIndicatorType.circular,
        size: LoadingIndicatorSize.large,
        message: 'Loading conversations...',
      );
    }

    // Show error state
    if (chatState.loadingState == ChatLoadingState.error &&
        chatState.conversations.isEmpty) {
      return _buildErrorState(context, chatState.error);
    }

    // Show empty state when no conversations
    if (chatState.isEmpty) {
      return _buildEmptyState(context, user);
    }

    // Show conversations list
    return _buildConversationsList(context, user, chatState);
  }

  Widget _buildErrorState(BuildContext context, String? error) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Failed to load conversations',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.s),
              Text(
                error,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.l),
            AppButton(
              onPressed: () {
                ref.read(chatProvider.notifier).refreshConversations();
              },
              text: 'Try Again',
              icon: const Icon(Icons.refresh, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, User? user) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome message with user name
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.l),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back!',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    user?.name ?? 'User',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  if (user?.email != null && user!.email!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      user.email!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Empty state illustration
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 80,
                    color: theme.colorScheme.primary.withOpacity(0.3),
                  ),
                  const SizedBox(height: AppSpacing.l),
                  Text(
                    'No conversations yet',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    'Start chatting with your friends',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.l),
                  AppButton(
                    onPressed: () {
                      // TODO: Navigate to friends screen
                    },
                    text: 'Find Friends',
                    icon: const Icon(Icons.people, size: 20),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversationsList(
    BuildContext context,
    User? user,
    ChatState chatState,
  ) {
    final currentUserId = user?.id ?? '';

    return SmartRefresher(
      controller: _refreshController,
      enablePullDown: true,
      enablePullUp: chatState.hasMore,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      header: const WaterDropHeader(),
      footer: const ClassicFooter(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        itemCount: chatState.conversations.length,
        itemBuilder: (context, index) {
          final conversation = chatState.conversations[index];
          return _buildConversationCard(context, conversation, currentUserId);
        },
      ),
    );
  }

  Widget _buildConversationCard(
    BuildContext context,
    Conversation conversation,
    String currentUserId,
  ) {
    final otherUser = conversation.getOtherParticipant(currentUserId);

    // If we can't get the other user, show a placeholder
    if (otherUser == null) {
      return Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.s),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(
              Icons.person,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
          title: Text(conversation.getTitle(currentUserId)),
          subtitle: Text(conversation.lastMessageContent),
          onTap: () {
            // Can't navigate without user info
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('User information not available'),
              ),
            );
          },
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      child: ConversationUserCard(
        user: otherUser,
        lastMessage: conversation.getLastMessagePreview(currentUserId),
        lastMessageTime: conversation.lastMessageTime,
        unreadCount: conversation.unreadCount ?? 0,
        showOnlineIndicator: true,
        onTap: () => _navigateToChat(conversation),
      ),
    );
  }
}
