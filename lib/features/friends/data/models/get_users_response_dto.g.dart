// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_users_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetUsersResponseDto _$GetUsersResponseDtoFromJson(Map<String, dynamic> json) =>
    GetUsersResponseDto(
      totalCount: (json['totalCount'] as num).toInt(),
      currentCount: (json['currentCount'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      users: (json['users'] as List<dynamic>)
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GetUsersResponseDtoToJson(
        GetUsersResponseDto instance) =>
    <String, dynamic>{
      'totalCount': instance.totalCount,
      'currentCount': instance.currentCount,
      'page': instance.page,
      'users': instance.users,
    };
