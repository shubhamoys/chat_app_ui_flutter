import 'package:json_annotation/json_annotation.dart';

part 'get_conversations_query_dto.g.dart';

@JsonSerializable()
class GetConversationsQueryDto {
  final String? conversationId;
  final String? search;
  final String? sort; // 'mrc', 'mru', or 'lastActivity'
  final int? limit;
  final int? page;
  final String? fields;
  final String? populate;

  const GetConversationsQueryDto({
    this.conversationId,
    this.search,
    this.sort = 'mrc',
    this.limit = 20,
    this.page = 1,
    this.fields,
    this.populate,
  });

  factory GetConversationsQueryDto.fromJson(Map<String, dynamic> json) =>
      _$GetConversationsQueryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GetConversationsQueryDtoToJson(this);

  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{};

    if (conversationId != null) params['conversationId'] = conversationId;
    if (search != null) params['search'] = search;
    if (sort != null) params['sort'] = sort;
    if (limit != null) params['limit'] = limit;
    if (page != null) params['page'] = page;
    if (fields != null) params['fields'] = fields;
    if (populate != null) params['populate'] = populate;

    return params;
  }

  GetConversationsQueryDto copyWith({
    String? conversationId,
    String? search,
    String? sort,
    int? limit,
    int? page,
    String? fields,
    String? populate,
  }) {
    return GetConversationsQueryDto(
      conversationId: conversationId ?? this.conversationId,
      search: search ?? this.search,
      sort: sort ?? this.sort,
      limit: limit ?? this.limit,
      page: page ?? this.page,
      fields: fields ?? this.fields,
      populate: populate ?? this.populate,
    );
  }

  @override
  String toString() {
    return 'GetConversationsQueryDto(conversationId: $conversationId, search: $search, sort: $sort, limit: $limit, page: $page, fields: $fields, populate: $populate)';
  }
}
