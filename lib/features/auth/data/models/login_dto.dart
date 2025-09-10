import 'package:json_annotation/json_annotation.dart';

part 'login_dto.g.dart';

@JsonSerializable()
class LoginDto {
  final String username;
  final String password;

  const LoginDto({
    required this.username,
    required this.password,
  });

  factory LoginDto.fromJson(Map<String, dynamic> json) => _$LoginDtoFromJson(json);
  
  Map<String, dynamic> toJson() => _$LoginDtoToJson(this);

  @override
  String toString() {
    return 'LoginDto(username: $username, password: [HIDDEN])';
  }
}