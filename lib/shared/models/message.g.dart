// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageTimestamp _$MessageTimestampFromJson(Map<String, dynamic> json) =>
    MessageTimestamp(
      createdAt: (json['createdAt'] as num).toInt(),
      updatedAt: (json['updatedAt'] as num).toInt(),
    );

Map<String, dynamic> _$MessageTimestampToJson(MessageTimestamp instance) =>
    <String, dynamic>{
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

Message _$MessageFromJson(Map<String, dynamic> json) => Message(
      id: json['_id'] as String?,
      from: json['from'],
      conversationId: json['conversationId'] as String?,
      content: json['content'] as String,
      isRead: json['isRead'] as bool?,
      readAt: json['readAt'] == null
          ? null
          : DateTime.parse(json['readAt'] as String),
      timestamp:
          MessageTimestamp.fromJson(json['timestamp'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MessageToJson(Message instance) => <String, dynamic>{
      '_id': instance.id,
      'from': instance.from,
      'conversationId': instance.conversationId,
      'content': instance.content,
      'isRead': instance.isRead,
      'readAt': instance.readAt?.toIso8601String(),
      'timestamp': instance.timestamp,
    };
