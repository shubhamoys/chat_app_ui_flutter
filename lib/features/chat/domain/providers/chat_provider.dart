import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';

import '../../data/models/send_message_dto.dart';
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

  const ChatState({
    this.conversations = const [],
    this.messages = const {},
    this.typingUsers = const {},
    this.loadingState = ChatLoadingState.idle,
    this.error,
    this.unreadCount = 0,
  });

  ChatState copyWith({
    List<Conversation>? conversations,
    Map<String, List<Message>>? messages,
    Map<String, bool>? typingUsers,
    ChatLoadingState? loadingState,
    String? error,
    int? unreadCount,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      typingUsers: typingUsers ?? this.typingUsers,
      loadingState: loadingState ?? this.loadingState,
      error: error ?? this.error,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  @override
  String toString() {
    return 'ChatState(conversations: ${conversations.length}, messages: ${messages.length}, loadingState: $loadingState, unreadCount: $unreadCount)';
  }
}

@riverpod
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

    _setupWebSocketListeners();
    _loadCachedData();

    return const ChatState();
  }

  void _setupWebSocketListeners() {
    // Listen for new messages
    _newMessageSubscription = _webSocketService.newMessageStream.listen((message) {
      _handleNewMessage(message);
    });

    // Listen for sent message confirmations
    _messageSentSubscription = _webSocketService.messageSentStream.listen((message) {
      _handleMessageSent(message);
    });

    // Listen for conversation updates
    _conversationUpdatedSubscription = _webSocketService.conversationUpdatedStream.listen((data) {
      _handleConversationUpdated(data);
    });

    // Listen for typing indicators
    _userTypingSubscription = _webSocketService.userTypingStream.listen((data) {
      _handleUserTyping(data);
    });

    // Listen for message errors
    _messageErrorSubscription = _webSocketService.messageErrorStream.listen((error) {
      _notificationService.showError('Message failed to send: $error');
      state = state.copyWith(loadingState: ChatLoadingState.error, error: error);
    });
  }

  void _loadCachedData() {
    // Load cached conversations
    final cachedConversations = _storageService.getCachedConversations();
    if (cachedConversations != null && cachedConversations.isNotEmpty) {
      state = state.copyWith(conversations: cachedConversations);
    }

    // Load cached unread count
    final unreadCount = _storageService.getUnreadCount();
    state = state.copyWith(unreadCount: unreadCount);
  }

  // Load conversations
  Future<void> loadConversations({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(loadingState: ChatLoadingState.refreshing);
    } else {
      state = state.copyWith(loadingState: ChatLoadingState.loading);
    }

    try {
      final response = await _apiService.client.getConversations({
        'populate': 'participants,lastMessage',
        'limit': '50',
        'sort': 'mrc',
      });

      if (response.success && response.data != null) {
        final conversationsList = response.getDataList<Conversation>('conversations', Conversation.fromJson);
        
        if (conversationsList != null) {
          state = state.copyWith(
            conversations: conversationsList,
            loadingState: ChatLoadingState.idle,
          );

          // Cache conversations
          await _storageService.saveConversations(conversationsList);
        }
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

  // Load messages for a conversation
  Future<void> loadMessages(String conversationId, {int page = 1, int limit = 50}) async {
    state = state.copyWith(loadingState: ChatLoadingState.loading);

    try {
      final response = await _apiService.client.getMessages({
        'conversationId': conversationId,
        'populate': 'from',
        'limit': limit.toString(),
        'page': page.toString(),
        'sort': 'oldest',
      });

      if (response.success && response.data != null) {
        final messagesList = response.getDataList<Message>('messages', Message.fromJson);
        
        if (messagesList != null) {
          final currentMessages = Map<String, List<Message>>.from(state.messages);
          
          if (page == 1) {
            // First page - replace messages
            currentMessages[conversationId] = messagesList;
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
          await _storageService.saveMessages(conversationId, currentMessages[conversationId]!);

          // Join conversation for real-time updates
          _webSocketService.joinChat(conversationId);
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
  Future<bool> sendMessage(String toUserId, String content) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return false;

    state = state.copyWith(loadingState: ChatLoadingState.sending);

    try {
      // Try WebSocket first
      if (_webSocketService.isConnected) {
        _webSocketService.sendMessage(toUserId, content);
        
        // Create temporary message for optimistic UI
        final tempMessage = Message(
          id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
          from: currentUser,
          conversationId: '', // Will be updated when confirmed
          content: content,
          isRead: false,
          timestamp: MessageTimestamp(
            createdAt: DateTime.now().millisecondsSinceEpoch,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );

        state = state.copyWith(loadingState: ChatLoadingState.idle);
        return true;
      } else {
        // Fallback to REST API
        final sendMessageDto = SendMessageDto(toUserId: toUserId, content: content);
        final response = await _apiService.client.sendMessage(sendMessageDto);

        if (response.success) {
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
    final currentMessages = Map<String, List<Message>>.from(state.messages);
    final conversationMessages = currentMessages[message.conversationId] ?? [];
    
    // Add new message if not already exists
    if (!conversationMessages.any((m) => m.id == message.id)) {
      currentMessages[message.conversationId] = [...conversationMessages, message];
      
      state = state.copyWith(
        messages: currentMessages,
        unreadCount: state.unreadCount + 1,
      );

      // Update cached messages
      _storageService.saveMessages(message.conversationId, currentMessages[message.conversationId]!);
      
      // Update unread count
      _storageService.saveUnreadCount(state.unreadCount);
    }
  }

  // Handle sent message confirmation
  void _handleMessageSent(Message message) {
    final currentMessages = Map<String, List<Message>>.from(state.messages);
    final conversationMessages = currentMessages[message.conversationId] ?? [];
    
    // Replace temporary message or add if not exists
    final existingIndex = conversationMessages.indexWhere((m) => 
        m.content == message.content && m.fromUserId == message.fromUserId);
    
    if (existingIndex >= 0) {
      conversationMessages[existingIndex] = message;
    } else {
      conversationMessages.add(message);
    }
    
    currentMessages[message.conversationId] = conversationMessages;
    state = state.copyWith(messages: currentMessages);

    // Update cached messages
    _storageService.saveMessages(message.conversationId, conversationMessages);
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
      print('[Chat] Error updating unread count: $e');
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
final conversationMessagesProvider = Provider.family<List<Message>, String>((ref, conversationId) {
  return ref.watch(chatProvider).messages[conversationId] ?? [];
});