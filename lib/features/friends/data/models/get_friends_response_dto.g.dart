// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_friends_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetFriendsResponseDto _$GetFriendsResponseDtoFromJson(
        Map<String, dynamic> json) =>
    GetFriendsResponseDto(
      totalCount: (json['totalCount'] as num).toInt(),
      currentCount: (json['currentCount'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      friends: (json['friends'] as List<dynamic>)
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GetFriendsResponseDtoToJson(
        GetFriendsResponseDto instance) =>
    <String, dynamic>{
      'totalCount': instance.totalCount,
      'currentCount': instance.currentCount,
      'page': instance.page,
      'friends': instance.friends,
    };
