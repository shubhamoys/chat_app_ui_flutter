import 'package:json_annotation/json_annotation.dart';
import 'user.dart';
import 'message.dart';

part 'conversation.g.dart';

@JsonSerializable()
class Conversation {
  @JsonKey(name: '_id')
  final String id;
  
  final List<dynamic> participants; // Can be List<String> (IDs) or List<User> when populated
  
  @JsonKey(name: 'lastMessage')
  final dynamic lastMessage; // Can be String (ID) or Message object when populated
  
  @JsonKey(name: 'unreadCount')
  final int? unreadCount;
  
  @JsonKey(name: 'createdAt')
  final DateTime? createdAt;
  
  @JsonKey(name: 'updatedAt')
  final DateTime? updatedAt;

  const Conversation({
    required this.id,
    required this.participants,
    this.lastMessage,
    this.unreadCount,
    this.createdAt,
    this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => 
      _$ConversationFromJson(json);
  
  Map<String, dynamic> toJson() => _$ConversationToJson(this);

  // Helper getters
  List<String> get participantIds {
    return participants.map<String>((participant) {
      if (participant is String) return participant;
      if (participant is Map<String, dynamic>) return participant['_id'] ?? participant['id'] ?? '';
      if (participant is User) return participant.id;
      return '';
    }).where((id) => id.isNotEmpty).toList();
  }

  List<User> get participantUsers {
    return participants.where((participant) => participant is! String).map((participant) {
      if (participant is Map<String, dynamic>) {
        return User.fromJson(participant);
      }
      if (participant is User) return participant;
      return null;
    }).whereType<User>().toList();
  }

  String? get lastMessageId {
    if (lastMessage is String) return lastMessage;
    if (lastMessage is Map<String, dynamic>) return lastMessage['_id'] ?? lastMessage['id'];
    if (lastMessage is Message) return lastMessage.id;
    return null;
  }

  Message? get lastMessageObject {
    if (lastMessage is Map<String, dynamic>) {
      final msg = Message.fromJson(lastMessage);
      // Set conversationId if not present in the message
      return msg.conversationId == null ? msg.withConversationId(id) : msg;
    }
    if (lastMessage is Message) {
      final msg = lastMessage as Message;
      // Set conversationId if not present in the message
      return msg.conversationId == null ? msg.withConversationId(id) : msg;
    }
    return null;
  }

  String get lastMessageContent {
    final msg = lastMessageObject;
    if (msg != null) return msg.content;
    return 'No messages yet';
  }

  // Get last message with sender prefix (e.g., "You: message" or "Name: message")
  String getLastMessagePreview(String currentUserId) {
    final msg = lastMessageObject;
    if (msg == null) return 'No messages yet';

    // Check if message is from current user
    final isSentByCurrentUser = msg.fromUserId == currentUserId;

    if (isSentByCurrentUser) {
      return 'You: ${msg.content}';
    } else {
      // Message from other user - show their name
      final otherUser = getOtherParticipant(currentUserId);
      final senderName = otherUser?.name ?? 'Unknown';
      return '$senderName: ${msg.content}';
    }
  }

  DateTime? get lastMessageTime {
    final msg = lastMessageObject;
    if (msg != null) return msg.createdAt;
    return updatedAt ?? createdAt;
  }

  // Get the other participant (for 1-on-1 chats)
  User? getOtherParticipant(String currentUserId) {
    final users = participantUsers;
    try {
      return users.firstWhere((user) => user.id != currentUserId);
    } catch (e) {
      return null;
    }
  }

  // Get conversation title (for display)
  String getTitle(String currentUserId) {
    final otherUser = getOtherParticipant(currentUserId);
    if (otherUser != null) {
      return otherUser.name;
    }
    
    // Fallback for group chats or when participants aren't populated
    final otherParticipants = participantIds.where((id) => id != currentUserId).toList();
    if (otherParticipants.isNotEmpty) {
      return 'Chat'; // Could be enhanced with group names
    }
    
    return 'Unknown Chat';
  }

  // Get conversation avatar URL
  String? getAvatarUrl(String currentUserId) {
    final otherUser = getOtherParticipant(currentUserId);
    return otherUser?.displayPicture;
  }

  // Check if the other participant is online
  bool isOtherParticipantOnline(String currentUserId) {
    final otherUser = getOtherParticipant(currentUserId);
    return otherUser?.isOnline ?? false;
  }

  Conversation copyWith({
    String? id,
    List<dynamic>? participants,
    dynamic lastMessage,
    int? unreadCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Conversation(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Conversation && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Conversation(id: $id, participants: ${participantIds.length}, unreadCount: $unreadCount)';
  }
}