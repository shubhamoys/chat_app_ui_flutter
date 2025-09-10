// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_message_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendMessageDto _$SendMessageDtoFromJson(Map<String, dynamic> json) =>
    SendMessageDto(
      toUserId: json['toUserId'] as String,
      content: json['content'] as String,
    );

Map<String, dynamic> _$SendMessageDtoToJson(SendMessageDto instance) =>
    <String, dynamic>{
      'toUserId': instance.toUserId,
      'content': instance.content,
    };

WebSocketSendMessageDto _$WebSocketSendMessageDtoFromJson(
        Map<String, dynamic> json) =>
    WebSocketSendMessageDto(
      toUserId: json['toUserId'] as String,
      content: json['content'] as String,
    );

Map<String, dynamic> _$WebSocketSendMessageDtoToJson(
        WebSocketSendMessageDto instance) =>
    <String, dynamic>{
      'toUserId': instance.toUserId,
      'content': instance.content,
    };

JoinChatDto _$JoinChatDtoFromJson(Map<String, dynamic> json) => JoinChatDto(
      chatId: json['chatId'] as String,
    );

Map<String, dynamic> _$JoinChatDtoToJson(JoinChatDto instance) =>
    <String, dynamic>{
      'chatId': instance.chatId,
    };

TypingDto _$TypingDtoFromJson(Map<String, dynamic> json) => TypingDto(
      chatId: json['chatId'] as String,
    );

Map<String, dynamic> _$TypingDtoToJson(TypingDto instance) => <String, dynamic>{
      'chatId': instance.chatId,
    };
