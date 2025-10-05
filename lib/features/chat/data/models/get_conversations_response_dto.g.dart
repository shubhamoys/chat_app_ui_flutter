// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_conversations_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetConversationsResponseDto _$GetConversationsResponseDtoFromJson(
        Map<String, dynamic> json) =>
    GetConversationsResponseDto(
      totalCount: (json['totalCount'] as num).toInt(),
      currentCount: (json['currentCount'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      conversations: (json['conversations'] as List<dynamic>)
          .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GetConversationsResponseDtoToJson(
        GetConversationsResponseDto instance) =>
    <String, dynamic>{
      'totalCount': instance.totalCount,
      'currentCount': instance.currentCount,
      'page': instance.page,
      'conversations': instance.conversations,
    };
