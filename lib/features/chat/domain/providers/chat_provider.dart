import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';

import '../../../../shared/models/models.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/websocket_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../auth/domain/providers/auth_provider.dart';

part 'chat_provider.g.dart';

enum ChatLoadingState {
  idle,
  loading,
  refreshing,
  loadingMore,
  sending,
  error,
}

class ChatState {
  final List<Conversation> conversations;
  final Map<String, List<Message>> messages;
  final Map<String, bool> typingUsers;
  final ChatLoadingState loadingState;
  final String? error;
  final int unreadCount;
  final int currentPage;
  final int totalCount;
  final bool hasMore;

  const ChatState({
    this.conversations = const [],
    this.messages = const {},
    this.typingUsers = const {},
    this.loadingState = ChatLoadingState.idle,
    this.error,
    this.unreadCount = 0,
    this.currentPage = 1,
    this.totalCount = 0,
    this.hasMore = false,
  });

  ChatState copyWith({
    List<Conversation>? conversations,
    Map<String, List<Message>>? messages,
    Map<String, bool>? typingUsers,
    ChatLoadingState? loadingState,
    String? error,
    int? unreadCount,
    int? currentPage,
    int? totalCount,
    bool? hasMore,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      typingUsers: typingUsers ?? this.typingUsers,
      loadingState: loadingState ?? this.loadingState,
      error: error ?? this.error,
      unreadCount: unreadCount ?? this.unreadCount,
      currentPage: currentPage ?? this.currentPage,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  bool get isEmpty => conversations.isEmpty;

  @override
  String toString() {
    return 'ChatState(conversations: ${conversations.length}, messages: ${messages.length}, loadingState: $loadingState, unreadCount: $unreadCount, page: $currentPage, hasMore: $hasMore)';
  }
}

@Riverpod(keepAlive: true)
class ChatNotifier extends _$ChatNotifier {
  late final ApiService _apiService;
  late final StorageService _storageService;
  late final WebSocketService _webSocketService;
  late final NotificationService _notificationService;

  StreamSubscription? _newMessageSubscription;
  StreamSubscription? _messageSentSubscription;
  StreamSubscription? _conversationUpdatedSubscription;
  StreamSubscription? _userTypingSubscription;
  StreamSubscription? _messageErrorSubscription;

  @override
  ChatState build() {
    _apiService = ApiService.instance;
    _storageService = StorageService.instance;
    _webSocketService = WebSocketService.instance;
    _notificationService = NotificationService.instance;

    // Load cached data synchronously in build - return it as initial state
    final cachedConversations = _storageService.getCachedConversations();
    final unreadCount = _storageService.getUnreadCount();

    // Set up listeners after build completes
    Future.microtask(() {
      _setupWebSocketListeners();
    });

    return ChatState(
      conversations: cachedConversations ?? [],
      unreadCount: unreadCount,
    );
  }

  void _setupWebSocketListeners() {
    // Listen for new messages
    _newMessageSubscription =
        _webSocketService.newMessageStream.listen((message) {
      _handleNewMessage(message);
    });

    // Listen for sent message confirmations
    print('[ChatProvider] Setting up messageSentStream listener');
    _messageSentSubscription =
        _webSocketService.messageSentStream.listen((message) {
      print('[ChatProvider] 📥 messageSentStream received message');
      _handleMessageSent(message);
    });

    // Listen for conversation updates
    _conversationUpdatedSubscription =
        _webSocketService.conversationUpdatedStream.listen((data) {
      _handleConversationUpdated(data);
    });

    // Listen for typing indicators
    _userTypingSubscription = _webSocketService.userTypingStream.listen((data) {
      _handleUserTyping(data);
    });

    // Listen for message errors
    _messageErrorSubscription =
        _webSocketService.messageErrorStream.listen((error) {
      _notificationService.showError('Message failed to send: $error');
      state =
          state.copyWith(loadingState: ChatLoadingState.error, error: error);
    });
  }

  // Initialize conversations - called when screen first loads
  Future<void> initializeConversations() async {
    // Don't reinitialize if already loading
    if (state.loadingState == ChatLoadingState.loading ||
        state.loadingState == ChatLoadingState.refreshing) {
      return;
    }

    // Always load from page 1 on initialization
    await loadConversations(refresh: false, page: 1);
  }

  // Load conversations with pagination
  Future<void> loadConversations({
    bool refresh = false,
    String? search,
    int? page,
  }) async {
    if (refresh) {
      state = state.copyWith(
        loadingState: ChatLoadingState.refreshing,
        currentPage: 1,
      );
    } else if (state.conversations.isEmpty) {
      state = state.copyWith(loadingState: ChatLoadingState.loading);
    }

    try {
      final queryDto = GetConversationsQueryDto(
        search: search,
        populate: 'participants,lastMessage',
        limit: 20,
        page: page ?? (refresh ? 1 : state.currentPage),
        sort: 'mrc', // Most recent conversation
      );

      final response = await _apiService.client.getConversations(
        queryDto.toQueryParameters(),
      );

      if (response.success && response.data != null) {
        final responseDto =
            GetConversationsResponseDto.fromJson(response.data!);

        List<Conversation> updatedConversations;
        // Use responseDto.page to check if this is the first page
        if (refresh || responseDto.page == 1) {
          // Replace conversations on refresh or first page
          updatedConversations = responseDto.conversations;
        } else {
          // Append conversations for pagination
          updatedConversations = [
            ...state.conversations,
            ...responseDto.conversations
          ];
        }

        final hasMore = updatedConversations.length < responseDto.totalCount;

        state = state.copyWith(
          conversations: updatedConversations,
          loadingState: ChatLoadingState.idle,
          currentPage: responseDto.page,
          totalCount: responseDto.totalCount,
          hasMore: hasMore,
          error: null,
        );

        // Cache conversations
        await _storageService.saveConversations(updatedConversations);
      } else {
        state = state.copyWith(
          loadingState: ChatLoadingState.error,
          error: response.message,
        );
      }
    } on DioException catch (e) {
      final errorMessage = ErrorHandler.getDioErrorMessage(e);
      state = state.copyWith(
        loadingState: ChatLoadingState.error,
        error: errorMessage,
      );
    } catch (e) {
      final errorMessage = ErrorHandler.getErrorMessage(e);
      state = state.copyWith(
        loadingState: ChatLoadingState.error,
        error: errorMessage,
      );
    }
  }

  // Refresh conversations (pull-to-refresh)
  Future<void> refreshConversations({String? search}) async {
    await loadConversations(refresh: true, search: search);
  }

  // Load more conversations (pagination)
  Future<void> loadMoreConversations() async {
    if (state.loadingState == ChatLoadingState.loadingMore || !state.hasMore) {
      return;
    }

    state = state.copyWith(loadingState: ChatLoadingState.loadingMore);

    await loadConversations(
      refresh: false,
      page: state.currentPage + 1,
    );
  }

  // Load messages for a conversation
  Future<void> loadMessages(String conversationId,
      {int page = 1, int limit = 50}) async {
    // Only show loading on first page, use loadingMore for pagination
    if (page == 1) {
      state = state.copyWith(loadingState: ChatLoadingState.loading);
    } else {
      state = state.copyWith(loadingState: ChatLoadingState.loadingMore);
    }

    try {
      final response = await _apiService.client.getMessages({
        'conversationId': conversationId,
        'populate': 'from',
        'limit': limit.toString(),
        'page': page.toString(),
        'sort': 'oldest',
      });

      if (response.success && response.data != null) {
        final messagesList =
            response.getDataList<Message>('messages', Message.fromJson);

        if (messagesList != null) {
          final currentMessages =
              Map<String, List<Message>>.from(state.messages);

          if (page == 1) {
            // First page - replace messages
            currentMessages[conversationId] = messagesList;

            // Join conversation for real-time updates (only on first load)
            if (_webSocketService.isConnected) {
              _webSocketService.joinChat(conversationId);
            }

            // Reset unread count for this conversation
            _resetUnreadCountForConversation(conversationId);
          } else {
            // Additional pages - prepend older messages
            final existing = currentMessages[conversationId] ?? [];
            currentMessages[conversationId] = [...messagesList, ...existing];
          }

          state = state.copyWith(
            messages: currentMessages,
            loadingState: ChatLoadingState.idle,
          );

          // Cache messages
          await _storageService.saveMessages(
              conversationId, currentMessages[conversationId]!);
        }
      } else {
        state = state.copyWith(
          loadingState: ChatLoadingState.error,
          error: response.message,
        );
      }
    } catch (e) {
      // Load cached messages as fallback
      final cachedMessages = _storageService.getCachedMessages(conversationId);
      if (cachedMessages != null) {
        final currentMessages = Map<String, List<Message>>.from(state.messages);
        currentMessages[conversationId] = cachedMessages;
        state = state.copyWith(messages: currentMessages);
      }

      state = state.copyWith(
        loadingState: ChatLoadingState.error,
        error: 'Failed to load messages: $e',
      );
    }
  }

  // Send message
  Future<bool> sendMessage(String conversationId, String toUserId, String content) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return false;

    state = state.copyWith(loadingState: ChatLoadingState.sending);

    try {
      // Try WebSocket first
      if (_webSocketService.isConnected) {
        _webSocketService.sendMessage(toUserId, content);

        // WebSocket will emit message_sent event which will update the UI
        // through _handleMessageSent listener

        state = state.copyWith(loadingState: ChatLoadingState.idle);
        return true;
      } else {
        // Fallback to REST API
        final sendMessageDto =
            SendMessageDto(toUserId: toUserId, content: content);
        final response = await _apiService.client.sendMessage(sendMessageDto);

        if (response.success) {
          // Manually add message to state since no WebSocket event
          final messageData = response.data?['messages'];
          if (messageData != null) {
            final message = Message.fromJson(messageData);
            _handleMessageSent(message);
          }

          state = state.copyWith(loadingState: ChatLoadingState.idle);
          await _notificationService.showSuccess('Message sent');
          return true;
        } else {
          await _notificationService.showError(response.message);
          state = state.copyWith(
            loadingState: ChatLoadingState.error,
            error: response.message,
          );
          return false;
        }
      }
    } on DioException catch (e) {
      final errorMessage = ErrorHandler.getDioErrorMessage(e);
      await _notificationService.showError(errorMessage);
      state = state.copyWith(
        loadingState: ChatLoadingState.error,
        error: errorMessage,
      );
      return false;
    } catch (e) {
      final errorMessage = ErrorHandler.getErrorMessage(e);
      await _notificationService.showError(errorMessage);
      state = state.copyWith(
        loadingState: ChatLoadingState.error,
        error: errorMessage,
      );
      return false;
    }
  }

  // Handle new message from WebSocket
  void _handleNewMessage(Message message) {
    print('📨 Received new_message event: id=${message.id}, convId=${message.conversationId}, from=${message.fromUserId}');

    if (message.conversationId == null) {
      print('⚠️ WARNING: Received new_message without conversationId');
      return;
    }

    final currentUser = ref.read(currentUserProvider);
    final isOwnMessage = currentUser != null && message.fromUserId == currentUser.id;

    final currentMessages = Map<String, List<Message>>.from(state.messages);
    final oldMessages = currentMessages[message.conversationId] ?? [];

    // Add new message if not already exists
    if (!oldMessages.any((m) => m.id == message.id)) {
      print('✅ Adding new message from ${message.fromUserName}');

      // Create NEW list to trigger provider update
      final updatedMessages = [...oldMessages, message];
      currentMessages[message.conversationId!] = updatedMessages;

      // Update conversation list with new message
      final updatedConversations = _updateConversationWithNewMessage(
        message,
        isOwnMessage,
      );

      state = state.copyWith(
        messages: currentMessages,
        conversations: updatedConversations,
        unreadCount: isOwnMessage ? state.unreadCount : state.unreadCount + 1,
      );

      print('📊 Total messages after new message: ${updatedMessages.length}');

      // Update cached messages
      _storageService.saveMessages(message.conversationId!, updatedMessages);

      // Update cached conversations
      _storageService.saveConversations(updatedConversations);

      // Update unread count
      _storageService.saveUnreadCount(state.unreadCount);
    } else {
      print('⏭️ Message already exists, skipping duplicate');
    }
  }

  // Handle sent message confirmation
  void _handleMessageSent(Message message) {
    print('📤 Received message_sent event: id=${message.id}, convId=${message.conversationId}, content=${message.content}');

    // Ensure conversationId is present
    if (message.conversationId == null) {
      print('⚠️ WARNING: Received message_sent without conversationId: ${message.id}');
      return;
    }

    final currentMessages = Map<String, List<Message>>.from(state.messages);
    final oldMessages = currentMessages[message.conversationId] ?? [];

    print('📋 Current messages in conversation ${message.conversationId}: ${oldMessages.length}');

    // Check if message already exists (prevent duplicates)
    final existingIndex = oldMessages.indexWhere((m) => m.id == message.id);

    // Create a NEW list to trigger provider update
    final List<Message> updatedMessages;
    if (existingIndex >= 0) {
      print('🔄 Updating existing message at index $existingIndex');
      updatedMessages = List<Message>.from(oldMessages);
      updatedMessages[existingIndex] = message;
    } else {
      print('✅ Adding new message to conversation');
      updatedMessages = [...oldMessages, message]; // Create new list with spread operator
    }

    currentMessages[message.conversationId!] = updatedMessages;

    // Update conversation list with sent message (own message, so no unread increment)
    final updatedConversations = _updateConversationWithNewMessage(message, true);

    state = state.copyWith(
      messages: currentMessages,
      conversations: updatedConversations,
    );

    print('📊 Total messages after update: ${updatedMessages.length}');

    // Update cached messages
    _storageService.saveMessages(message.conversationId!, updatedMessages);

    // Update cached conversations
    _storageService.saveConversations(updatedConversations);
  }

  // Helper method to update conversation when new message arrives
  List<Conversation> _updateConversationWithNewMessage(
    Message message,
    bool isOwnMessage,
  ) {
    final conversationId = message.conversationId;
    if (conversationId == null) return state.conversations;

    final currentConversations = List<Conversation>.from(state.conversations);

    // Find the conversation
    final conversationIndex = currentConversations.indexWhere(
      (conv) => conv.id == conversationId,
    );

    if (conversationIndex == -1) {
      print('⚠️ Conversation not found in list: $conversationId');
      return currentConversations;
    }

    // Get the conversation and update it
    final conversation = currentConversations[conversationIndex];
    final updatedConversation = conversation.copyWith(
      lastMessage: message,
      unreadCount: isOwnMessage
          ? conversation.unreadCount
          : (conversation.unreadCount ?? 0) + 1,
      updatedAt: DateTime.now(),
    );

    // Remove from current position
    currentConversations.removeAt(conversationIndex);

    // Add to top (most recent)
    currentConversations.insert(0, updatedConversation);

    print('📋 Updated conversation and moved to top. Unread: ${updatedConversation.unreadCount}');

    return currentConversations;
  }

  // Helper method to reset unread count when user opens a conversation
  void _resetUnreadCountForConversation(String conversationId) {
    final currentConversations = List<Conversation>.from(state.conversations);

    // Find the conversation
    final conversationIndex = currentConversations.indexWhere(
      (conv) => conv.id == conversationId,
    );

    if (conversationIndex == -1) {
      print('⚠️ Conversation not found for unread reset: $conversationId');
      return;
    }

    final conversation = currentConversations[conversationIndex];
    final previousUnreadCount = conversation.unreadCount ?? 0;

    // Only update if there were unread messages
    if (previousUnreadCount > 0) {
      final updatedConversation = conversation.copyWith(unreadCount: 0);
      currentConversations[conversationIndex] = updatedConversation;

      // Update global unread count
      final newGlobalUnreadCount = (state.unreadCount - previousUnreadCount).clamp(0, double.infinity).toInt();

      state = state.copyWith(
        conversations: currentConversations,
        unreadCount: newGlobalUnreadCount,
      );

      print('🔔 Reset unread count for conversation. Previous: $previousUnreadCount, Global now: $newGlobalUnreadCount');

      // Update cache
      _storageService.saveConversations(currentConversations);
      _storageService.saveUnreadCount(newGlobalUnreadCount);
    }
  }

  // Handle conversation updates
  void _handleConversationUpdated(Map<String, dynamic> data) {
    final conversationId = data['conversationId'] as String?;
    final lastMessageData = data['lastMessage'] as Map<String, dynamic>?;

    if (conversationId != null && lastMessageData != null) {
      final updatedConversations = state.conversations.map((conversation) {
        if (conversation.id == conversationId) {
          return conversation.copyWith(
            lastMessage: lastMessageData,
            updatedAt: DateTime.now(),
          );
        }
        return conversation;
      }).toList();

      state = state.copyWith(conversations: updatedConversations);

      // Update cache
      _storageService.saveConversations(updatedConversations);
    }
  }

  // Handle typing indicators
  void _handleUserTyping(Map<String, dynamic> data) {
    final chatId = data['chatId'] as String?;
    final isTyping = data['isTyping'] as bool? ?? false;
    final username = data['username'] as String?;

    if (chatId != null && username != null) {
      final currentTyping = Map<String, bool>.from(state.typingUsers);
      final typingKey = '${chatId}_$username';

      if (isTyping) {
        currentTyping[typingKey] = true;
      } else {
        currentTyping.remove(typingKey);
      }

      state = state.copyWith(typingUsers: currentTyping);
    }
  }

  // Leave conversation (when user exits chat screen)
  void leaveConversation(String conversationId) {
    if (_webSocketService.isConnected) {
      _webSocketService.leaveChat(conversationId);
    }
  }

  // Typing indicators
  void startTyping(String conversationId) {
    _webSocketService.startTyping(conversationId);
  }

  void stopTyping(String conversationId) {
    _webSocketService.stopTyping(conversationId);
  }

  // Get unread count
  Future<void> updateUnreadCount() async {
    try {
      final response = await _apiService.client.getUnreadCount();

      if (response.success && response.data != null) {
        final count = response.data!['unreadCount'] as int? ?? 0;
        state = state.copyWith(unreadCount: count);
        await _storageService.saveUnreadCount(count);
      }
    } catch (e) {
      // Silently fail - unread count is not critical
      if (ApiService.instance.authToken != null) {
        // Only log if we're authenticated
        state = state.copyWith(error: 'Failed to update unread count');
      }
    }
  }

  // Clear error state
  void clearError() {
    if (state.loadingState == ChatLoadingState.error) {
      state = state.copyWith(
        loadingState: ChatLoadingState.idle,
        error: null,
      );
    }
  }

  void disposeListeners() {
    _newMessageSubscription?.cancel();
    _messageSentSubscription?.cancel();
    _conversationUpdatedSubscription?.cancel();
    _userTypingSubscription?.cancel();
    _messageErrorSubscription?.cancel();
  }
}

// Provider
final chatProvider = chatNotifierProvider;

// Convenience providers
final conversationsProvider = Provider<List<Conversation>>((ref) {
  return ref.watch(chatProvider).conversations;
});

final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(chatProvider).unreadCount;
});

final chatLoadingStateProvider = Provider<ChatLoadingState>((ref) {
  return ref.watch(chatProvider).loadingState;
});

// Messages for specific conversation
final conversationMessagesProvider =
    Provider.family<List<Message>, String>((ref, conversationId) {
  return ref.watch(chatProvider).messages[conversationId] ?? [];
});
