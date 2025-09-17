import 'package:json_annotation/json_annotation.dart';

part 'get_users_query_dto.g.dart';

@JsonSerializable()
class GetUsersQueryDto {
  final String? userId;
  final String? userIds;
  final String? excludeUserId;
  final String? username;
  final String? name;
  final String? email;
  final bool? isEmailVerified;
  final String? search;
  final String? sort;
  final int? limit;
  final int? page;
  final String? fields;
  final String? populate;

  const GetUsersQueryDto({
    this.userId,
    this.userIds,
    this.excludeUserId,
    this.username,
    this.name,
    this.email,
    this.isEmailVerified,
    this.search,
    this.sort,
    this.limit,
    this.page,
    this.fields,
    this.populate,
  });

  factory GetUsersQueryDto.fromJson(Map<String, dynamic> json) =>
      _$GetUsersQueryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GetUsersQueryDtoToJson(this);

  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{};

    if (userId != null) params['userId'] = userId;
    if (userIds != null) params['userIds'] = userIds;
    if (excludeUserId != null) params['excludeUserId'] = excludeUserId;
    if (username != null) params['username'] = username;
    if (name != null) params['name'] = name;
    if (email != null) params['email'] = email;
    if (isEmailVerified != null) params['isEmailVerified'] = isEmailVerified;
    if (search != null) params['search'] = search;
    if (sort != null) params['sort'] = sort;
    if (limit != null) params['limit'] = limit;
    if (page != null) params['page'] = page;
    if (fields != null) params['fields'] = fields;
    if (populate != null) params['populate'] = populate;

    return params;
  }

  @override
  String toString() {
    return 'GetUsersQueryDto(search: $search, excludeUserId: $excludeUserId, limit: $limit, page: $page)';
  }
}