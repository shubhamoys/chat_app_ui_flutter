import 'package:json_annotation/json_annotation.dart';

part 'api_response.g.dart';

@JsonSerializable()
class ApiResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;
  final ApiError? error;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.error,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) => _$ApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ApiResponseToJson(this);

  // Helper methods to extract typed data
  T? getData<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    if (data == null || !data!.containsKey(key)) return null;
    final value = data![key];
    if (value is Map<String, dynamic>) {
      return fromJson(value);
    }
    return null;
  }

  List<T>? getDataList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    if (data == null || !data!.containsKey(key)) return null;
    final value = data![key];
    if (value is List) {
      return value.whereType<Map<String, dynamic>>().map(fromJson).toList();
    }
    return null;
  }

  // Common getters for pagination
  int? get currentCount => data?['currentCount'] as int?;
  int? get totalCount => data?['totalCount'] as int?;
  int? get page => data?['page'] as int?;

  @override
  String toString() {
    return 'ApiResponse(success: $success, message: $message, hasData: ${data != null}, hasError: ${error != null})';
  }
}

@JsonSerializable()
class ApiError {
  final String code;
  final dynamic details;

  const ApiError({
    required this.code,
    this.details,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) => _$ApiErrorFromJson(json);
  
  Map<String, dynamic> toJson() => _$ApiErrorToJson(this);

  @override
  String toString() {
    return 'ApiError(code: $code, details: $details)';
  }
}