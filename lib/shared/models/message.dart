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
  final String id;
  
  @JsonKey(name: 'from')
  final dynamic from; // Can be String (ID) or User object when populated
  
  @JsonKey(name: 'conversationId')
  final String conversationId;
  
  final String content;
  
  @JsonKey(name: 'isRead')
  final bool isRead;
  
  @JsonKey(name: 'readAt')
  final DateTime? readAt;
  
  final MessageTimestamp timestamp;

  const Message({
    required this.id,
    required this.from,
    required this.conversationId,
    required this.content,
    required this.isRead,
    this.readAt,
    required this.timestamp,
  });

  factory Message.fromJson(Map<String, dynamic> json) => _$MessageFromJson(json);
  
  Map<String, dynamic> toJson() => _$MessageToJson(this);

  // Helper getters
  String get fromUserId {
    if (from is String) return from;
    if (from is Map<String, dynamic>) return from['_id'] ?? from['id'];
    if (from is User) return from.id;
    return '';
  }

  User? get fromUser {
    if (from is Map<String, dynamic>) {
      return User.fromJson(from);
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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Message && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Message(id: $id, from: $fromUserId, content: ${content.length > 20 ? '${content.substring(0, 20)}...' : content}, isRead: $isRead)';
  }
}