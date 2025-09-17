import 'package:json_annotation/json_annotation.dart';
import '../../../../shared/models/user.dart';

part 'get_users_response_dto.g.dart';

@JsonSerializable()
class GetUsersResponseDto {
  final int totalCount;
  final int currentCount;
  final int page;
  final List<User> users;

  const GetUsersResponseDto({
    required this.totalCount,
    required this.currentCount,
    required this.page,
    required this.users,
  });

  factory GetUsersResponseDto.fromJson(Map<String, dynamic> json) =>
      _$GetUsersResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GetUsersResponseDtoToJson(this);

  @override
  String toString() {
    return 'GetUsersResponseDto(totalCount: $totalCount, currentCount: $currentCount, page: $page, usersCount: ${users.length})';
  }
}