import 'package:json_annotation/json_annotation.dart';

part 'friend_request_dto.g.dart';

@JsonSerializable()
class SendFriendRequestDto {
  @JsonKey(name: 'toUserId')
  final String toUserId;

  const SendFriendRequestDto({
    required this.toUserId,
  });

  factory SendFriendRequestDto.fromJson(Map<String, dynamic> json) => 
      _$SendFriendRequestDtoFromJson(json);
  
  Map<String, dynamic> toJson() => _$SendFriendRequestDtoToJson(this);

  @override
  String toString() {
    return 'SendFriendRequestDto(toUserId: $toUserId)';
  }
}

enum FriendRequestAction {
  @JsonValue('accepted')
  accepted,
  @JsonValue('rejected')
  rejected,
}

@JsonSerializable()
class UpdateFriendRequestDto {
  final FriendRequestAction status;

  const UpdateFriendRequestDto({
    required this.status,
  });

  factory UpdateFriendRequestDto.fromJson(Map<String, dynamic> json) => 
      _$UpdateFriendRequestDtoFromJson(json);
  
  Map<String, dynamic> toJson() => _$UpdateFriendRequestDtoToJson(this);

  @override
  String toString() {
    return 'UpdateFriendRequestDto(status: $status)';
  }
}

// For friend request query parameters
class FriendRequestQueryParams {
  final String? type; // 'sent' | 'received'
  final String? status; // 'pending' | 'accepted' | 'rejected'
  final String? sort; // 'newest' | 'oldest'
  final int? limit;
  final int? page;
  final String? populate; // 'from' | 'to' | 'from,to'

  const FriendRequestQueryParams({
    this.type,
    this.status,
    this.sort,
    this.limit,
    this.page,
    this.populate,
  });

  Map<String, String> toQueryParameters() {
    final params = <String, String>{};
    
    if (type != null) params['type'] = type!;
    if (status != null) params['status'] = status!;
    if (sort != null) params['sort'] = sort!;
    if (limit != null) params['limit'] = limit.toString();
    if (page != null) params['page'] = page.toString();
    if (populate != null) params['populate'] = populate!;
    
    return params;
  }

  @override
  String toString() {
    return 'FriendRequestQueryParams(type: $type, status: $status, sort: $sort, limit: $limit, page: $page, populate: $populate)';
  }
}