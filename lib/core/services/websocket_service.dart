import 'dart:async';
import 'dart:convert';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../config/app_config.dart';
import '../constants/api_routes.dart';
import '../../shared/models/models.dart';

enum WebSocketStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}

class WebSocketService {
  static WebSocketService? _instance;
  static WebSocketService get instance =>
      _instance ??= WebSocketService._internal();

  WebSocketService._internal();

  IO.Socket? _socket;
  WebSocketStatus _status = WebSocketStatus.disconnected;
  String? _authToken;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  static const Duration _reconnectDelay = Duration(seconds: 3);

  // Stream controllers for different events
  final StreamController<WebSocketStatus> _statusController =
      StreamController<WebSocketStatus>.broadcast();
  final StreamController<Message> _newMessageController =
      StreamController<Message>.broadcast();
  final StreamController<Message> _messageSentController =
      StreamController<Message>.broadcast();
  final StreamController<String> _messageErrorController =
      StreamController<String>.broadcast();
  final StreamController<Map<String, dynamic>> _conversationUpdatedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _userTypingController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _friendStatusChangeController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _connectedController =
      StreamController<Map<String, dynamic>>.broadcast();

  // Public streams
  Stream<WebSocketStatus> get statusStream => _statusController.stream;
  Stream<Message> get newMessageStream => _newMessageController.stream;
  Stream<Message> get messageSentStream => _messageSentController.stream;
  Stream<String> get messageErrorStream => _messageErrorController.stream;
  Stream<Map<String, dynamic>> get conversationUpdatedStream =>
      _conversationUpdatedController.stream;
  Stream<Map<String, dynamic>> get userTypingStream =>
      _userTypingController.stream;
  Stream<Map<String, dynamic>> get friendStatusChangeStream =>
      _friendStatusChangeController.stream;
  Stream<Map<String, dynamic>> get connectedStream =>
      _connectedController.stream;

  // Getters
  WebSocketStatus get status => _status;
  bool get isConnected => _status == WebSocketStatus.connected;
  bool get isConnecting => _status == WebSocketStatus.connecting;

  // Connect to WebSocket
  Future<void> connect(String authToken) async {
    if (_socket != null && _socket!.connected) {
      return; // Already connected
    }

    _authToken = authToken;
    _setStatus(WebSocketStatus.connecting);
    _reconnectAttempts = 0;

    try {
      _socket = IO.io(
          AppConfig.webSocketBaseUrl,
          IO.OptionBuilder()
              .setTransports(['websocket'])
              .enableAutoConnect()
              .setExtraHeaders({
                'Authorization': 'Bearer $authToken',
              })
              .setAuth({
                'token': authToken,
              })
              .build());

      _setupEventListeners();

      print('[WebSocket] Connecting to ${AppConfig.webSocketBaseUrl}');
    } catch (e) {
      print('[WebSocket] Connection error: $e');
      _setStatus(WebSocketStatus.error);
      _scheduleReconnect();
    }
  }

  void _setupEventListeners() {
    if (_socket == null) return;

    // Connection events
    _socket!.onConnect((_) {
      print('[WebSocket] Connected successfully');
      _setStatus(WebSocketStatus.connected);
      _reconnectAttempts = 0;
      _cancelReconnectTimer();
    });

    _socket!.onConnecting((_) {
      print('[WebSocket] Connecting...');
      _setStatus(WebSocketStatus.connecting);
    });

    _socket!.onDisconnect((reason) {
      print('[WebSocket] Disconnected: $reason');
      _setStatus(WebSocketStatus.disconnected);
      if (reason != 'io client disconnect') {
        _scheduleReconnect();
      }
    });

    _socket!.onError((error) {
      print('[WebSocket] Error: $error');
      _setStatus(WebSocketStatus.error);
      _scheduleReconnect();
    });

    _socket!.onConnectError((error) {
      print('[WebSocket] Connect error: $error');
      _setStatus(WebSocketStatus.error);
      _scheduleReconnect();
    });

    // Server events
    _socket!.on(ApiRoutes.wsConnect, (data) {
      print('[WebSocket] Connected event: $data');
      // Handle null data from server
      final eventData = data != null ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      _connectedController.add(eventData);
    });

    _socket!.on(ApiRoutes.wsNewMessage, (data) {
      try {
        final messageData = Map<String, dynamic>.from(data);
        final message = Message.fromJson(messageData);
        _newMessageController.add(message);
      } catch (e) {
        print('[WebSocket] Error parsing new message: $e');
      }
    });

    _socket!.on(ApiRoutes.wsMessageReceived, (data) {
      print('[WebSocket] 📤 message_sent event received: $data');
      try {
        final messageData = Map<String, dynamic>.from(data);
        print('[WebSocket] 📤 Parsed message data: $messageData');
        final message = Message.fromJson(messageData);
        print('[WebSocket] 📤 Message object created: id=${message.id}, convId=${message.conversationId}');
        _messageSentController.add(message);
        print('[WebSocket] 📤 Added to messageSentController stream');
      } catch (e) {
        print('[WebSocket] ❌ Error parsing sent message: $e');
        print('[WebSocket] ❌ Raw data: $data');
      }
    });

    _socket!.on('message_error', (data) {
      final errorMessage = (data != null && data is Map)
          ? (data['message']?.toString() ?? 'Unknown error')
          : 'Unknown error';
      _messageErrorController.add(errorMessage);
    });

    _socket!.on('conversation_updated', (data) {
      final eventData = data != null ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      _conversationUpdatedController.add(eventData);
    });

    _socket!.on(ApiRoutes.wsTyping, (data) {
      final eventData = data != null ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      _userTypingController.add(eventData);
    });

    _socket!.on(ApiRoutes.wsFriendRequest, (data) {
      final eventData = data != null ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      eventData['type'] = 'friend_request'; // Add event type for handler
      _friendStatusChangeController.add(eventData);
    });

    _socket!.on(ApiRoutes.wsFriendRequestAccepted, (data) {
      final eventData = data != null ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      eventData['type'] = 'friend_request_accepted'; // Add event type for handler
      _friendStatusChangeController.add(eventData);
    });

    _socket!.on(ApiRoutes.wsUserOnline, (data) {
      final eventData = data != null ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      eventData['type'] = 'user_online'; // Add event type for handler
      _friendStatusChangeController.add(eventData);
    });

    _socket!.on(ApiRoutes.wsUserOffline, (data) {
      final eventData = data != null ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      eventData['type'] = 'user_offline'; // Add event type for handler
      _friendStatusChangeController.add(eventData);
    });

    _socket!.on('force_disconnect', (data) {
      print('[WebSocket] Force disconnect: $data');
      disconnect();
    });
  }

  void _setStatus(WebSocketStatus status) {
    if (_status != status) {
      _status = status;
      _statusController.add(status);
    }
  }

  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      print('[WebSocket] Max reconnect attempts reached');
      _setStatus(WebSocketStatus.error);
      return;
    }

    _cancelReconnectTimer();
    _setStatus(WebSocketStatus.reconnecting);

    _reconnectTimer = Timer(_reconnectDelay, () {
      _reconnectAttempts++;
      print('[WebSocket] Reconnect attempt $_reconnectAttempts');

      if (_authToken != null) {
        connect(_authToken!);
      }
    });
  }

  void _cancelReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  // Send message
  void sendMessage(String toUserId, String content) {
    if (!isConnected) {
      print('[WebSocket] Cannot send message: Not connected');
      _messageErrorController.add('Not connected to chat server');
      return;
    }

    final messageDto = WebSocketSendMessageDto(
      toUserId: toUserId,
      content: content,
    );

    print('[WebSocket] 📨 Sending message: toUserId=$toUserId, content=$content');
    print('[WebSocket] 📨 Payload: ${messageDto.toJson()}');
    _socket!.emit('send_message', messageDto.toJson());
    print('[WebSocket] 📨 Message emitted to server');
  }

  // Join conversation
  void joinChat(String chatId) {
    if (!isConnected) {
      print('[WebSocket] Cannot join chat: Not connected');
      return;
    }

    final joinDto = JoinChatDto(chatId: chatId);
    _socket!.emit(ApiRoutes.wsJoinRoom, joinDto.toJson());
  }

  // Leave conversation
  void leaveChat(String chatId) {
    if (!isConnected) {
      print('[WebSocket] Cannot leave chat: Not connected');
      return;
    }

    final joinDto = JoinChatDto(chatId: chatId);
    _socket!.emit(ApiRoutes.wsLeaveRoom, joinDto.toJson());
  }

  // Typing indicators
  void startTyping(String chatId) {
    if (!isConnected) return;

    final typingDto = TypingDto(chatId: chatId);
    _socket!.emit(ApiRoutes.wsTyping, typingDto.toJson());
  }

  void stopTyping(String chatId) {
    if (!isConnected) return;

    final typingDto = TypingDto(chatId: chatId);
    _socket!.emit(ApiRoutes.wsStopTyping, typingDto.toJson());
  }

  // Disconnect
  void disconnect() {
    print('[WebSocket] Disconnecting...');
    _cancelReconnectTimer();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _setStatus(WebSocketStatus.disconnected);
  }

  // Dispose
  void dispose() {
    disconnect();
    _statusController.close();
    _newMessageController.close();
    _messageSentController.close();
    _messageErrorController.close();
    _conversationUpdatedController.close();
    _userTypingController.close();
    _friendStatusChangeController.close();
    _connectedController.close();
  }
}
