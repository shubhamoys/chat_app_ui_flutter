class ApiRoutes {
  // Base paths
  static const String auth = '/auth';
  static const String users = '/users';
  static const String conversations = '/conversations';
  static const String messages = '/messages';
  static const String friends = '/friends';

  // Authentication endpoints (user-based routes according to API doc)
  static const String login = '$users/login';
  static const String register = '$users/register';
  static const String verifyEmail = '$users/verify-email';
  static const String refreshToken = '$auth/refresh-token';  // Keep as fallback
  static const String logout = '$auth/logout';  // Keep as fallback

  // User endpoints (according to API doc)
  static const String profile = '$users';  // GET /users for getting user data
  static const String updateProfile = '$users';  // PUT /users for updating profile
  static const String searchUsers = '$users';  // GET /users with query params for search

  // Friend endpoints (according to API doc)
  static const String getFriends = '$friends';  // GET /friends
  static const String sendFriendRequest = '/friend-requests';  // POST /friend-requests
  static const String getFriendRequests = '/friend-requests';  // GET /friend-requests
  static const String acceptFriendRequest = '/friend-requests';  // PUT /friend-requests/:requestId
  static const String rejectFriendRequest = '/friend-requests';  // PUT /friend-requests/:requestId
  static const String removeFriend = '$friends/remove';  // Keep as fallback

  // Conversation endpoints
  static const String getConversations = conversations;
  static const String getConversation = '$conversations/{id}';
  static const String createConversation = conversations;
  static const String deleteConversation = '$conversations/{id}';

  // Message endpoints (according to API doc)
  static const String getMessages = '$messages';  // GET /messages with conversationId query param
  static const String sendMessage = '$messages';  // POST /messages
  static const String markAsRead = '$messages/{messageId}/read';  // Keep as fallback
  static const String getMessageHistory = '$messages';  // GET /messages with pagination
  static const String unreadCount = '$messages/unread-count';  // GET /messages/unread-count

  // WebSocket events (matching backend API documentation)
  static const String wsConnect = 'connect';
  static const String wsDisconnect = 'disconnect';
  static const String wsJoinRoom = 'join_chat'; // Backend uses 'join_chat' not 'join_room'
  static const String wsLeaveRoom = 'leave_chat'; // Backend uses 'leave_chat' not 'leave_room'
  static const String wsNewMessage = 'new_message';
  static const String wsMessageReceived = 'message_sent'; // Backend emits 'message_sent' for delivery confirmation
  static const String wsTyping = 'typing_start'; // Backend uses 'typing_start' not 'typing'
  static const String wsStopTyping = 'typing_stop';
  static const String wsUserOnline = 'user_online';
  static const String wsUserOffline = 'user_offline';
  static const String wsFriendRequest = 'friend_request';
  static const String wsFriendRequestAccepted = 'friend_request_accepted';

  // Helper methods to replace path parameters
  static String getConversationById(String id) {
    return getConversation.replaceAll('{id}', id);
  }

  static String deleteConversationById(String id) {
    return deleteConversation.replaceAll('{id}', id);
  }

  static String getMessagesByConversationId(String conversationId) {
    return getMessages.replaceAll('{conversationId}', conversationId);
  }

  static String sendMessageToConversation(String conversationId) {
    return sendMessage.replaceAll('{conversationId}', conversationId);
  }

  static String markMessageAsRead(String messageId) {
    return markAsRead.replaceAll('{messageId}', messageId);
  }
}
