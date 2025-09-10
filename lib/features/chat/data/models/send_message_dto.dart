import 'package:json_annotation/json_annotation.dart';

part 'send_message_dto.g.dart';

@JsonSerializable()
class SendMessageDto {
  @JsonKey(name: 'toUserId')
  final String toUserId;
  
  final String content;

  const SendMessageDto({
    required this.toUserId,
    required this.content,
  });

  factory SendMessageDto.fromJson(Map<String, dynamic> json) => _$SendMessageDtoFromJson(json);
  
  Map<String, dynamic> toJson() => _$SendMessageDtoToJson(this);

  @override
  String toString() {
    return 'SendMessageDto(toUserId: $toUserId, content: ${content.length > 20 ? '${content.substring(0, 20)}...' : content})';
  }
}

// For WebSocket message sending
@JsonSerializable()
class WebSocketSendMessageDto {
  @JsonKey(name: 'toUserId')
  final String toUserId;
  
  final String content;

  const WebSocketSendMessageDto({
    required this.toUserId,
    required this.content,
  });

  factory WebSocketSendMessageDto.fromJson(Map<String, dynamic> json) => 
      _$WebSocketSendMessageDtoFromJson(json);
  
  Map<String, dynamic> toJson() => _$WebSocketSendMessageDtoToJson(this);

  @override
  String toString() {
    return 'WebSocketSendMessageDto(toUserId: $toUserId, content: ${content.length > 20 ? '${content.substring(0, 20)}...' : content})';
  }
}

// For joining/leaving chat rooms via WebSocket
@JsonSerializable()
class JoinChatDto {
  @JsonKey(name: 'chatId')
  final String chatId;

  const JoinChatDto({
    required this.chatId,
  });

  factory JoinChatDto.fromJson(Map<String, dynamic> json) => _$JoinChatDtoFromJson(json);
  
  Map<String, dynamic> toJson() => _$JoinChatDtoToJson(this);

  @override
  String toString() {
    return 'JoinChatDto(chatId: $chatId)';
  }
}

// For typing indicators via WebSocket
@JsonSerializable()
class TypingDto {
  @JsonKey(name: 'chatId')
  final String chatId;

  const TypingDto({
    required this.chatId,
  });

  factory TypingDto.fromJson(Map<String, dynamic> json) => _$TypingDtoFromJson(json);
  
  Map<String, dynamic> toJson() => _$TypingDtoToJson(this);

  @override
  String toString() {
    return 'TypingDto(chatId: $chatId)';
  }
}