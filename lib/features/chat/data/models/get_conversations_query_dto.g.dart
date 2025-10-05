// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_conversations_query_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetConversationsQueryDto _$GetConversationsQueryDtoFromJson(
        Map<String, dynamic> json) =>
    GetConversationsQueryDto(
      conversationId: json['conversationId'] as String?,
      search: json['search'] as String?,
      sort: json['sort'] as String? ?? 'mrc',
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      page: (json['page'] as num?)?.toInt() ?? 1,
      fields: json['fields'] as String?,
      populate: json['populate'] as String?,
    );

Map<String, dynamic> _$GetConversationsQueryDtoToJson(
        GetConversationsQueryDto instance) =>
    <String, dynamic>{
      'conversationId': instance.conversationId,
      'search': instance.search,
      'sort': instance.sort,
      'limit': instance.limit,
      'page': instance.page,
      'fields': instance.fields,
      'populate': instance.populate,
    };
