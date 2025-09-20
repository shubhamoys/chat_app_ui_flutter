import 'package:json_annotation/json_annotation.dart';

part 'get_friends_query_dto.g.dart';

@JsonSerializable()
class GetFriendsQueryDto {
  final String? sort;
  final int? limit;
  final int? page;
  final String? fields;
  final String? populate;
  final String? search;

  const GetFriendsQueryDto({
    this.sort,
    this.limit,
    this.page,
    this.fields,
    this.populate,
    this.search,
  });

  factory GetFriendsQueryDto.fromJson(Map<String, dynamic> json) =>
      _$GetFriendsQueryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GetFriendsQueryDtoToJson(this);

  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{};

    if (sort != null) params['sort'] = sort;
    if (limit != null) params['limit'] = limit;
    if (page != null) params['page'] = page;
    if (fields != null) params['fields'] = fields;
    if (populate != null) params['populate'] = populate;
    if (search != null) params['search'] = search;

    return params;
  }

  @override
  String toString() {
    return 'GetFriendsQueryDto(sort: $sort, limit: $limit, page: $page, fields: $fields, populate: $populate, search: $search)';
  }
}