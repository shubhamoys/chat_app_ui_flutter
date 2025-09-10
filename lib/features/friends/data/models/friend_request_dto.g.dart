// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friend_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendFriendRequestDto _$SendFriendRequestDtoFromJson(
        Map<String, dynamic> json) =>
    SendFriendRequestDto(
      toUserId: json['toUserId'] as String,
    );

Map<String, dynamic> _$SendFriendRequestDtoToJson(
        SendFriendRequestDto instance) =>
    <String, dynamic>{
      'toUserId': instance.toUserId,
    };

UpdateFriendRequestDto _$UpdateFriendRequestDtoFromJson(
        Map<String, dynamic> json) =>
    UpdateFriendRequestDto(
      status: $enumDecode(_$FriendRequestActionEnumMap, json['status']),
    );

Map<String, dynamic> _$UpdateFriendRequestDtoToJson(
        UpdateFriendRequestDto instance) =>
    <String, dynamic>{
      'status': _$FriendRequestActionEnumMap[instance.status]!,
    };

const _$FriendRequestActionEnumMap = {
  FriendRequestAction.accepted: 'accepted',
  FriendRequestAction.rejected: 'rejected',
};
