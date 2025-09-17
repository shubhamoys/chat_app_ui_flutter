import 'package:json_annotation/json_annotation.dart';
import '../../../../shared/models/user.dart';

part 'get_friends_response_dto.g.dart';

@JsonSerializable()
class GetFriendsResponseDto {
  final int totalCount;
  final int currentCount;
  final int page;
  final List<User> friends;

  const GetFriendsResponseDto({
    required this.totalCount,
    required this.currentCount,
    required this.page,
    required this.friends,
  });

  factory GetFriendsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$GetFriendsResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GetFriendsResponseDtoToJson(this);

  @override
  String toString() {
    return 'GetFriendsResponseDto(totalCount: $totalCount, currentCount: $currentCount, page: $page, friendsCount: ${friends.length})';
  }
}