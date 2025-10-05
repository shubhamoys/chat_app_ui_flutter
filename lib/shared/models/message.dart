import 'package:json_annotation/json_annotation.dart';
import 'user.dart';

part 'message.g.dart';

@JsonSerializable()
class MessageTimestamp {
  @JsonKey(name: 'createdAt')
  final int createdAt;
  
  @JsonKey(name: 'updatedAt')
  final int updatedAt;

  const MessageTimestamp({
    required this.createdAt,
    required this.updatedAt,
  });

  factory MessageTimestamp.fromJson(Map<String, dynamic> json) => 
      _$MessageTimestampFromJson(json);
  
  Map<String, dynamic> toJson() => _$MessageTimestampToJson(this);

  DateTime get createdAtDateTime => 
      DateTime.fromMillisecondsSinceEpoch(createdAt);
  
  DateTime get updatedAtDateTime => 
      DateTime.fromMillisecondsSinceEpoch(updatedAt);
}

@JsonSerializable()
class Message {
  @JsonKey(name: '_id')
  final String? id; // Nullable - some responses may not include ID

  @JsonKey(name: 'from')
  final dynamic from; // Can be String (ID), User object when populated, or null

  @JsonKey(name: 'conversationId')
  final String? conversationId; // Nullable - not always included in API response

  final String content;

  @JsonKey(name: 'isRead')
  final bool? isRead; // Nullable - not always included in API response

  @JsonKey(name: 'readAt')
  final DateTime? readAt;

  final MessageTimestamp timestamp;

  const Message({
    this.id, // Optional
    this.from, // Optional - can be null in some responses
    this.conversationId,
    required this.content,
    this.isRead,
    this.readAt,
    required this.timestamp,
  });

  factory Message.fromJson(Map<String, dynamic> json) => _$MessageFromJson(json);
  
  Map<String, dynamic> toJson() => _$MessageToJson(this);

  // Helper getters
  String get fromUserId {
    if (from == null) return '';
    if (from is String) return from;
    if (from is Map<String, dynamic>) return from['_id'] ?? from['id'] ?? '';
    if (from is User) return from.id;
    return '';
  }

  User? get fromUser {
    if (from == null) return null;
    if (from is Map<String, dynamic>) {
      try {
        return User.fromJson(from);
      } catch (e) {
        return null;
      }
    }
    if (from is User) return from;
    return null;
  }

  String get fromUserName {
    final user = fromUser;
    if (user != null) return user.name;
    return 'Unknown User';
  }

  String get fromUsername {
    final user = fromUser;
    if (user != null) return user.username;
    return 'unknown';
  }

  DateTime get createdAt => timestamp.createdAtDateTime;
  DateTime get updatedAt => timestamp.updatedAtDateTime;

  Message copyWith({
    String? id,
    dynamic from,
    String? conversationId,
    String? content,
    bool? isRead,
    DateTime? readAt,
    MessageTimestamp? timestamp,
  }) {
    return Message(
      id: id ?? this.id,
      from: from ?? this.from,
      conversationId: conversationId ?? this.conversationId,
      content: content ?? this.content,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  // Helper to set conversation ID if not present
  Message withConversationId(String conversationId) {
    return copyWith(conversationId: conversationId);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Message) return false;
    // Compare by ID if both have it, otherwise compare by content and timestamp
    if (id != null && other.id != null) return other.id == id;
    return other.content == content && other.timestamp.createdAt == timestamp.createdAt;
  }

  @override
  int get hashCode => id?.hashCode ?? Object.hash(content, timestamp.createdAt);

  @override
  String toString() {
    return 'Message(id: $id, from: $fromUserId, content: ${content.length > 20 ? '${content.substring(0, 20)}...' : content}, isRead: $isRead)';
  }
}