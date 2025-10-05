import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../../../core/widgets/widgets.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../shared/models/models.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/providers/chat_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final User otherUser;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherUser,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  int _currentPage = 1;

  @override
  void initState() {
    super.initState();

    // Load messages when screen opens
    Future.microtask(() {
      ref.read(chatNotifierProvider.notifier).loadMessages(widget.chatId, page: 1);
    });
  }

  @override
  void dispose() {
    // Leave conversation when exiting chat screen
    // Use try-catch to prevent errors if widget is already disposed
    try {
      ref.read(chatNotifierProvider.notifier).leaveConversation(widget.chatId);
    } catch (e) {
      // Widget already disposed, ignore
    }

    _refreshController.dispose();
    _messageController.dispose();
    _messageFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    // Load older messages (next page)
    _currentPage++;
    await ref.read(chatNotifierProvider.notifier).loadMessages(
      widget.chatId,
      page: _currentPage,
    );
    _refreshController.refreshCompleted();
  }

  void _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    // Clear input immediately for better UX
    _messageController.clear();

    // Send message via provider
    await ref.read(chatNotifierProvider.notifier).sendMessage(
      widget.chatId, // conversationId
      widget.otherUser.id, // toUserId
      content,
    );

    // Keep focus on input
    _messageFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Watch chat provider for messages and loading state
    final messages = ref.watch(conversationMessagesProvider(widget.chatId));
    final loadingState = ref.watch(chatLoadingStateProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: ChatAppBar(
        userName: widget.otherUser.name,
        userStatus: _getUserStatus(),
        avatarUrl: widget.otherUser.displayPicture,
        onUserTap: () {
          // TODO: Navigate to user profile
        },
        onMoreTap: () {
          _showMoreOptions(context);
        },
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: _buildMessagesContent(context, messages, loadingState, currentUser),
          ),

          // Message input area
          _buildMessageInput(context, colorScheme),
        ],
      ),
    );
  }

  Widget _buildMessagesContent(
    BuildContext context,
    List<Message> messages,
    ChatLoadingState loadingState,
    User? currentUser,
  ) {
    // Show loading on initial load
    if (loadingState == ChatLoadingState.loading && messages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show empty state if no messages
    if (messages.isEmpty) {
      return _buildEmptyState(context);
    }

    // Show messages list
    return _buildMessagesList(context, messages, currentUser);
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 80,
              color: theme.colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: AppSpacing.l),
            Text(
              'No messages yet',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              'Send a message to start the conversation',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessagesList(BuildContext context, List<Message> messages, User? currentUser) {
    final currentUserId = currentUser?.id ?? '';

    return SmartRefresher(
      controller: _refreshController,
      enablePullDown: true,
      enablePullUp: false,
      onRefresh: _onRefresh,
      header: const WaterDropHeader(),
      child: ListView.builder(
        controller: _scrollController,
        reverse: true, // Start from bottom, scroll up for older messages
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s,
          vertical: AppSpacing.m,
        ),
        itemCount: messages.length,
        itemBuilder: (context, index) {
          // Reverse the index since we're using reverse: true
          final reversedIndex = messages.length - 1 - index;
          final message = messages[reversedIndex];

          // Determine if message is sent by current user
          final isSent = message.fromUserId == currentUserId;

          return ChatBubble(
            message: message,
            type: isSent ? MessageBubbleType.sent : MessageBubbleType.received,
            showAvatar: !isSent,
            showTimestamp: true,
            showStatus: isSent,
            onLongPress: () {
              _showMessageOptions(context, message);
            },
          );
        },
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.1),
            offset: const Offset(0, -1),
            blurRadius: 4,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Message input field
            Expanded(
              child: Container(
                constraints: const BoxConstraints(
                  maxHeight: 120, // Max 5 lines approximately
                ),
                child: TextField(
                  controller: _messageController,
                  focusNode: _messageFocusNode,
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.newline,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.5),
                        ),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(
                        color: colorScheme.primary,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.m,
                      vertical: AppSpacing.m,
                    ),
                    isDense: true,
                  ),
                  onChanged: (value) {
                    // TODO: Send typing indicator
                    // ref.read(chatProvider.notifier).sendTypingIndicator(
                    //   chatId: widget.chatId,
                    //   isTyping: value.isNotEmpty,
                    // );
                  },
                ),
              ),
            ),

            const SizedBox(width: AppSpacing.s),

            // Send button
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _messageController,
              builder: (context, value, child) {
                final hasText = value.text.trim().isNotEmpty;

                return AppIconButton(
                  icon: const Icon(Icons.send),
                  onPressed: hasText ? _sendMessage : null,
                  iconSize: 24,
                  backgroundColor: hasText
                      ? colorScheme.primary
                      : colorScheme.surfaceContainerHighest,
                  iconColor: hasText
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface.withOpacity(0.4),
                  padding: const EdgeInsets.all(AppSpacing.m),
                  borderRadius: 24,
                  tooltip: 'Send message',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getUserStatus() {
    if (widget.otherUser.isOnline == true) {
      return 'Online';
    } else if (widget.otherUser.lastActive != null) {
      return _formatLastSeen(widget.otherUser.lastActive!);
    }
    return '';
  }

  String _formatLastSeen(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    if (difference.inMinutes < 1) {
      return 'Active just now';
    } else if (difference.inMinutes < 60) {
      return 'Active ${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return 'Active ${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return 'Active ${difference.inDays}d ago';
    } else {
      return 'Last seen ${(difference.inDays / 7).floor()}w ago';
    }
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('View Profile'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to user profile
              },
            ),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('Block User'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Show block confirmation
              },
            ),
            ListTile(
              leading: const Icon(Icons.report),
              title: const Text('Report User'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Show report dialog
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Clear Chat', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                // TODO: Show clear chat confirmation
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMessageOptions(BuildContext context, Message message) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy Message'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Copy message to clipboard
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete Message', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                // TODO: Show delete confirmation
              },
            ),
          ],
        ),
      ),
    );
  }
}
