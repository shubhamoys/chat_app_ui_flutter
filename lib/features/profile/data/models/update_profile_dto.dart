import 'package:json_annotation/json_annotation.dart';

part 'update_profile_dto.g.dart';

@JsonSerializable()
class UpdateProfileDto {
  final String? name;
  
  @JsonKey(name: 'displayPicture')
  final String? displayPicture;

  const UpdateProfileDto({
    this.name,
    this.displayPicture,
  });

  factory UpdateProfileDto.fromJson(Map<String, dynamic> json) => 
      _$UpdateProfileDtoFromJson(json);
  
  Map<String, dynamic> toJson() => _$UpdateProfileDtoToJson(this);

  // Helper method to check if any field is provided
  bool get hasChanges => name != null || displayPicture != null;

  @override
  String toString() {
    return 'UpdateProfileDto(name: $name, displayPicture: $displayPicture)';
  }
}

// For user search query parameters
class UserSearchQueryParams {
  final String? userId;
  final String? userIds; // Comma-separated user IDs
  final String? username;
  final String? search;
  final String? excludeUserId;
  final int? limit;
  final int? page;
  final String? fields;
  final String? sort;

  const UserSearchQueryParams({
    this.userId,
    this.userIds,
    this.username,
    this.search,
    this.excludeUserId,
    this.limit,
    this.page,
    this.fields,
    this.sort,
  });

  Map<String, String> toQueryParameters() {
    final params = <String, String>{};
    
    if (userId != null) params['userId'] = userId!;
    if (userIds != null) params['userIds'] = userIds!;
    if (username != null) params['username'] = username!;
    if (search != null) params['search'] = search!;
    if (excludeUserId != null) params['excludeUserId'] = excludeUserId!;
    if (limit != null) params['limit'] = limit.toString();
    if (page != null) params['page'] = page.toString();
    if (fields != null) params['fields'] = fields!;
    if (sort != null) params['sort'] = sort!;
    
    return params;
  }

  @override
  String toString() {
    return 'UserSearchQueryParams(userId: $userId, username: $username, search: $search, limit: $limit, page: $page)';
  }
}