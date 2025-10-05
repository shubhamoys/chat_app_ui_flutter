import 'package:json_annotation/json_annotation.dart';
import '../../../../shared/models/conversation.dart';

part 'get_conversations_response_dto.g.dart';

@JsonSerializable()
class GetConversationsResponseDto {
  final int totalCount;
  final int currentCount;
  final int page;
  final List<Conversation> conversations;

  const GetConversationsResponseDto({
    required this.totalCount,
    required this.currentCount,
    required this.page,
    required this.conversations,
  });

  factory GetConversationsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$GetConversationsResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GetConversationsResponseDtoToJson(this);

  @override
  String toString() {
    return 'GetConversationsResponseDto(totalCount: $totalCount, currentCount: $currentCount, page: $page, conversationsCount: ${conversations.length})';
  }
}
