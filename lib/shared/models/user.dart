import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  @JsonKey(name: '_id')
  final String id;
  
  final String username;
  final String? email;
  final String name;
  
  @JsonKey(name: 'displayPicture')
  final String? displayPicture;
  
  @JsonKey(name: 'isEmailVerified')
  final bool? isEmailVerified;
  
  @JsonKey(name: 'isOnline')
  final bool? isOnline;
  
  @JsonKey(name: 'lastActive')
  final DateTime? lastActive;
  
  @JsonKey(name: 'createdAt')
  final DateTime? createdAt;
  
  @JsonKey(name: 'updatedAt')
  final DateTime? updatedAt;

  const User({
    required this.id,
    required this.username,
    this.email,
    required this.name,
    this.displayPicture,
    this.isEmailVerified,
    this.isOnline,
    this.lastActive,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? name,
    String? displayPicture,
    bool? isEmailVerified,
    bool? isOnline,
    DateTime? lastActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      name: name ?? this.name,
      displayPicture: displayPicture ?? this.displayPicture,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isOnline: isOnline ?? this.isOnline,
      lastActive: lastActive ?? this.lastActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'User(id: $id, username: $username, name: $name, isOnline: $isOnline)';
  }
}