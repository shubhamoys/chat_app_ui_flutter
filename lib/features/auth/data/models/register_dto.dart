import 'package:json_annotation/json_annotation.dart';

part 'register_dto.g.dart';

@JsonSerializable()
class RegisterDto {
  final String username;
  final String password;
  final String email;
  final String name;

  const RegisterDto({
    required this.username,
    required this.password,
    required this.email,
    required this.name,
  });

  factory RegisterDto.fromJson(Map<String, dynamic> json) => _$RegisterDtoFromJson(json);
  
  Map<String, dynamic> toJson() => _$RegisterDtoToJson(this);

  @override
  String toString() {
    return 'RegisterDto(username: $username, email: $email, name: $name, password: [HIDDEN])';
  }
}