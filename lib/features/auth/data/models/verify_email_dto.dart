import 'package:json_annotation/json_annotation.dart';

part 'verify_email_dto.g.dart';

@JsonSerializable()
class VerifyEmailDto {
  final String email;
  final String otp;

  const VerifyEmailDto({
    required this.email,
    required this.otp,
  });

  factory VerifyEmailDto.fromJson(Map<String, dynamic> json) => _$VerifyEmailDtoFromJson(json);
  
  Map<String, dynamic> toJson() => _$VerifyEmailDtoToJson(this);

  @override
  String toString() {
    return 'VerifyEmailDto(email: $email, otp: $otp)';
  }
}