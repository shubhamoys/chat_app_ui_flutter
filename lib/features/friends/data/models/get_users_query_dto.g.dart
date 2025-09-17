// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_users_query_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetUsersQueryDto _$GetUsersQueryDtoFromJson(Map<String, dynamic> json) =>
    GetUsersQueryDto(
      userId: json['userId'] as String?,
      userIds: json['userIds'] as String?,
      excludeUserId: json['excludeUserId'] as String?,
      username: json['username'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      isEmailVerified: json['isEmailVerified'] as bool?,
      search: json['search'] as String?,
      sort: json['sort'] as String?,
      limit: (json['limit'] as num?)?.toInt(),
      page: (json['page'] as num?)?.toInt(),
      fields: json['fields'] as String?,
      populate: json['populate'] as String?,
    );

Map<String, dynamic> _$GetUsersQueryDtoToJson(GetUsersQueryDto instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'userIds': instance.userIds,
      'excludeUserId': instance.excludeUserId,
      'username': instance.username,
      'name': instance.name,
      'email': instance.email,
      'isEmailVerified': instance.isEmailVerified,
      'search': instance.search,
      'sort': instance.sort,
      'limit': instance.limit,
      'page': instance.page,
      'fields': instance.fields,
      'populate': instance.populate,
    };
