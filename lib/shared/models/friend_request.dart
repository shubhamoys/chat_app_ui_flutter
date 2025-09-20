import 'package:json_annotation/json_annotation.dart';
import 'user.dart';

part 'friend_request.g.dart';

enum FriendRequestStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('accepted')
  accepted,
  @JsonValue('rejected')
  rejected,
}

@JsonSerializable()
class FriendRequest {
  @JsonKey(name: '_id')
  final String id;

  @JsonKey(name: 'from')
  final dynamic from; // Can be String (ID) or User object when populated

  @JsonKey(name: 'to')
  final dynamic to; // Can be String (ID) or User object when populated

  final FriendRequestStatus status;

  @JsonKey(name: 'createdAt')
  final DateTime? createdAt;

  @JsonKey(name: 'updatedAt')
  final DateTime? updatedAt;

  const FriendRequest({
    required this.id,
    required this.from,
    required this.to,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory FriendRequest.fromJson(Map<String, dynamic> json) {
    // Handle nested timestamp structure from backend
    DateTime? createdAt;
    DateTime? updatedAt;

    if (json['timestamp'] != null && json['timestamp'] is Map<String, dynamic>) {
      final timestamp = json['timestamp'] as Map<String, dynamic>;
      if (timestamp['createdAt'] != null) {
        createdAt = DateTime.fromMillisecondsSinceEpoch(timestamp['createdAt'] as int);
      }
      if (timestamp['updatedAt'] != null) {
        updatedAt = DateTime.fromMillisecondsSinceEpoch(timestamp['updatedAt'] as int);
      }
    } else {
      // Fallback to root level timestamps if they exist
      if (json['createdAt'] != null) {
        createdAt = json['createdAt'] is int
            ? DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int)
            : DateTime.parse(json['createdAt'] as String);
      }
      if (json['updatedAt'] != null) {
        updatedAt = json['updatedAt'] is int
            ? DateTime.fromMillisecondsSinceEpoch(json['updatedAt'] as int)
            : DateTime.parse(json['updatedAt'] as String);
      }
    }

    return FriendRequest(
      id: json['_id'] as String,
      from: json['from'],
      to: json['to'],
      status: FriendRequestStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => FriendRequestStatus.pending,
      ),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
  
  Map<String, dynamic> toJson() => _$FriendRequestToJson(this);

  // Helper getters
  String get fromUserId {
    if (from is String) return from;
    if (from is Map<String, dynamic>) return from['_id'] ?? from['id'];
    if (from is User) return from.id;
    return '';
  }

  String get toUserId {
    if (to is String) return to;
    if (to is Map<String, dynamic>) return to['_id'] ?? to['id'];
    if (to is User) return to.id;
    return '';
  }

  User? get fromUser {
    if (from is Map<String, dynamic>) {
      return User.fromJson(from);
    }
    if (from is User) return from;
    return null;
  }

  User? get toUser {
    if (to is Map<String, dynamic>) {
      return User.fromJson(to);
    }
    if (to is User) return to;
    return null;
  }

  String get fromUserName {
    final user = fromUser;
    if (user != null) return user.name;
    return 'Unknown User';
  }

  String get toUserName {
    final user = toUser;
    if (user != null) return user.name;
    return 'Unknown User';
  }

  String get fromUsername {
    final user = fromUser;
    if (user != null) return user.username;
    return 'unknown';
  }

  String get toUsername {
    final user = toUser;
    if (user != null) return user.username;
    return 'unknown';
  }

  bool get isPending => status == FriendRequestStatus.pending;
  bool get isAccepted => status == FriendRequestStatus.accepted;
  bool get isRejected => status == FriendRequestStatus.rejected;

  // Check if this is a received request for the given user
  bool isReceivedBy(String userId) => toUserId == userId;
  
  // Check if this is a sent request from the given user
  bool isSentBy(String userId) => fromUserId == userId;

  // Get the other user (not the current user)
  User? getOtherUser(String currentUserId) {
    if (fromUserId == currentUserId) return toUser;
    if (toUserId == currentUserId) return fromUser;
    return null;
  }

  // Get the other user's name
  String getOtherUserName(String currentUserId) {
    if (fromUserId == currentUserId) return toUserName;
    if (toUserId == currentUserId) return fromUserName;
    return 'Unknown User';
  }

  // Get display message for request
  String getDisplayMessage(String currentUserId) {
    if (isSentBy(currentUserId)) {
      switch (status) {
        case FriendRequestStatus.pending:
          return 'Friend request sent to ${getOtherUserName(currentUserId)}';
        case FriendRequestStatus.accepted:
          return '${getOtherUserName(currentUserId)} accepted your friend request';
        case FriendRequestStatus.rejected:
          return '${getOtherUserName(currentUserId)} declined your friend request';
      }
    } else {
      switch (status) {
        case FriendRequestStatus.pending:
          return '${getOtherUserName(currentUserId)} wants to be your friend';
        case FriendRequestStatus.accepted:
          return 'You accepted ${getOtherUserName(currentUserId)}\'s friend request';
        case FriendRequestStatus.rejected:
          return 'You declined ${getOtherUserName(currentUserId)}\'s friend request';
      }
    }
  }

  FriendRequest copyWith({
    String? id,
    dynamic from,
    dynamic to,
    FriendRequestStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FriendRequest(
      id: id ?? this.id,
      from: from ?? this.from,
      to: to ?? this.to,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FriendRequest && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'FriendRequest(id: $id, from: $fromUserId, to: $toUserId, status: $status)';
  }
}