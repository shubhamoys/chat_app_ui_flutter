import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/models/models.dart';

class StorageService {
  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._internal();
  
  StorageService._internal();

  SharedPreferences? _prefs;

  // Initialize storage
  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _preferences {
    if (_prefs == null) {
      throw StateError('StorageService not initialized. Call initialize() first.');
    }
    return _prefs!;
  }

  // Storage keys
  static const String _authTokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';
  static const String _themeKey = 'theme_mode';
  static const String _conversationsKey = 'cached_conversations';
  static const String _messagesKey = 'cached_messages_';
  static const String _friendsKey = 'cached_friends';
  static const String _friendRequestsKey = 'cached_friend_requests';
  static const String _unreadCountKey = 'unread_count';

  // Authentication
  Future<void> saveAuthToken(String token) async {
    await _preferences.setString(_authTokenKey, token);
  }

  String? getAuthToken() {
    return _preferences.getString(_authTokenKey);
  }

  Future<void> removeAuthToken() async {
    await _preferences.remove(_authTokenKey);
  }

  // User data
  Future<void> saveUserData(User user) async {
    final userJson = jsonEncode(user.toJson());
    await _preferences.setString(_userDataKey, userJson);
  }

  User? getUserData() {
    final userJson = _preferences.getString(_userDataKey);
    if (userJson == null) return null;
    
    try {
      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      return User.fromJson(userMap);
    } catch (e) {
      print('[Storage] Error parsing user data: $e');
      return null;
    }
  }

  Future<void> removeUserData() async {
    await _preferences.remove(_userDataKey);
  }

  // Theme
  Future<void> saveThemeMode(String themeMode) async {
    await _preferences.setString(_themeKey, themeMode);
  }

  String? getThemeMode() {
    return _preferences.getString(_themeKey);
  }

  // Conversations caching
  Future<void> saveConversations(List<Conversation> conversations) async {
    try {
      final conversationsJson = conversations.map((c) => c.toJson()).toList();
      final jsonString = jsonEncode(conversationsJson);
      await _preferences.setString(_conversationsKey, jsonString);
    } catch (e) {
      print('[Storage] Error saving conversations: $e');
    }
  }

  List<Conversation>? getCachedConversations() {
    try {
      final jsonString = _preferences.getString(_conversationsKey);
      if (jsonString == null) return null;

      final List<dynamic> conversationsList = jsonDecode(jsonString);
      return conversationsList
          .map((json) => Conversation.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('[Storage] Error loading conversations: $e');
      return null;
    }
  }

  Future<void> removeCachedConversations() async {
    await _preferences.remove(_conversationsKey);
  }

  // Messages caching (per conversation)
  Future<void> saveMessages(String conversationId, List<Message> messages) async {
    try {
      final messagesJson = messages.map((m) => m.toJson()).toList();
      final jsonString = jsonEncode(messagesJson);
      await _preferences.setString('$_messagesKey$conversationId', jsonString);
    } catch (e) {
      print('[Storage] Error saving messages for $conversationId: $e');
    }
  }

  List<Message>? getCachedMessages(String conversationId) {
    try {
      final jsonString = _preferences.getString('$_messagesKey$conversationId');
      if (jsonString == null) return null;

      final List<dynamic> messagesList = jsonDecode(jsonString);
      return messagesList
          .map((json) => Message.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('[Storage] Error loading messages for $conversationId: $e');
      return null;
    }
  }

  Future<void> removeCachedMessages(String conversationId) async {
    await _preferences.remove('$_messagesKey$conversationId');
  }

  // Friends caching
  Future<void> saveFriends(List<User> friends) async {
    try {
      final friendsJson = friends.map((f) => f.toJson()).toList();
      final jsonString = jsonEncode(friendsJson);
      await _preferences.setString(_friendsKey, jsonString);
    } catch (e) {
      print('[Storage] Error saving friends: $e');
    }
  }

  List<User>? getCachedFriends() {
    try {
      final jsonString = _preferences.getString(_friendsKey);
      if (jsonString == null) return null;

      final List<dynamic> friendsList = jsonDecode(jsonString);
      return friendsList
          .map((json) => User.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('[Storage] Error loading friends: $e');
      return null;
    }
  }

  Future<void> removeCachedFriends() async {
    await _preferences.remove(_friendsKey);
  }

  // Friend requests caching
  Future<void> saveFriendRequests(List<FriendRequest> requests) async {
    try {
      final requestsJson = requests.map((r) => r.toJson()).toList();
      final jsonString = jsonEncode(requestsJson);
      await _preferences.setString(_friendRequestsKey, jsonString);
    } catch (e) {
      print('[Storage] Error saving friend requests: $e');
    }
  }

  List<FriendRequest>? getCachedFriendRequests() {
    try {
      final jsonString = _preferences.getString(_friendRequestsKey);
      if (jsonString == null) return null;

      final List<dynamic> requestsList = jsonDecode(jsonString);
      return requestsList
          .map((json) => FriendRequest.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('[Storage] Error loading friend requests: $e');
      return null;
    }
  }

  Future<void> removeCachedFriendRequests() async {
    await _preferences.remove(_friendRequestsKey);
  }

  // Unread count
  Future<void> saveUnreadCount(int count) async {
    await _preferences.setInt(_unreadCountKey, count);
  }

  int getUnreadCount() {
    return _preferences.getInt(_unreadCountKey) ?? 0;
  }

  Future<void> removeUnreadCount() async {
    await _preferences.remove(_unreadCountKey);
  }

  // Generic methods for any JSON serializable data
  Future<void> saveJson(String key, Map<String, dynamic> data) async {
    try {
      final jsonString = jsonEncode(data);
      await _preferences.setString(key, jsonString);
    } catch (e) {
      print('[Storage] Error saving data for key $key: $e');
    }
  }

  Map<String, dynamic>? getJson(String key) {
    try {
      final jsonString = _preferences.getString(key);
      if (jsonString == null) return null;
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      print('[Storage] Error loading data for key $key: $e');
      return null;
    }
  }

  Future<void> saveJsonList(String key, List<Map<String, dynamic>> data) async {
    try {
      final jsonString = jsonEncode(data);
      await _preferences.setString(key, jsonString);
    } catch (e) {
      print('[Storage] Error saving list data for key $key: $e');
    }
  }

  List<Map<String, dynamic>>? getJsonList(String key) {
    try {
      final jsonString = _preferences.getString(key);
      if (jsonString == null) return null;
      final List<dynamic> list = jsonDecode(jsonString);
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      print('[Storage] Error loading list data for key $key: $e');
      return null;
    }
  }

  // Utility methods
  Future<void> removeKey(String key) async {
    await _preferences.remove(key);
  }

  Future<void> clearAll() async {
    await _preferences.clear();
  }

  Set<String> getAllKeys() {
    return _preferences.getKeys();
  }

  // Check if key exists
  bool containsKey(String key) {
    return _preferences.containsKey(key);
  }

  // Authentication helpers
  bool get isLoggedIn => getAuthToken() != null;

  Future<void> logout() async {
    await removeAuthToken();
    await removeUserData();
    // Keep theme and other user preferences
    // Remove cached data
    await removeCachedConversations();
    await removeCachedFriends();
    await removeCachedFriendRequests();
    await removeUnreadCount();
    
    // Remove all cached messages
    final keys = getAllKeys();
    final messageKeys = keys.where((key) => key.startsWith(_messagesKey));
    for (final key in messageKeys) {
      await removeKey(key);
    }
  }
}