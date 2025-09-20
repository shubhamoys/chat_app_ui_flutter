// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_friends_query_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetFriendsQueryDto _$GetFriendsQueryDtoFromJson(Map<String, dynamic> json) =>
    GetFriendsQueryDto(
      sort: json['sort'] as String?,
      limit: (json['limit'] as num?)?.toInt(),
      page: (json['page'] as num?)?.toInt(),
      fields: json['fields'] as String?,
      populate: json['populate'] as String?,
      search: json['search'] as String?,
    );

Map<String, dynamic> _$GetFriendsQueryDtoToJson(GetFriendsQueryDto instance) =>
    <String, dynamic>{
      'sort': instance.sort,
      'limit': instance.limit,
      'page': instance.page,
      'fields': instance.fields,
      'populate': instance.populate,
      'search': instance.search,
    };
