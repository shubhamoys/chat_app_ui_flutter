import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../constants/api_routes.dart';
import '../../shared/models/models.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  // Auth endpoints
  @POST(ApiRoutes.register)
  Future<ApiResponse> register(@Body() RegisterDto registerDto);

  @POST(ApiRoutes.verifyEmail)
  Future<ApiResponse> verifyEmail(@Body() VerifyEmailDto verifyEmailDto);

  @POST(ApiRoutes.login)
  Future<ApiResponse> login(@Body() LoginDto loginDto);

  @POST(ApiRoutes.logout)
  Future<ApiResponse> logout();

  // User endpoints
  @GET(ApiRoutes.profile)
  Future<ApiResponse> getProfile();

  @PUT(ApiRoutes.updateProfile)
  Future<ApiResponse> updateProfile(@Body() UpdateProfileDto updateProfileDto);

  @GET(ApiRoutes.searchUsers)
  Future<ApiResponse> searchUsers(@Queries() Map<String, dynamic> queries);

  // Friend endpoints
  @GET(ApiRoutes.getFriends)
  Future<ApiResponse> getFriends(@Queries() Map<String, dynamic> queries);

  @POST(ApiRoutes.sendFriendRequest)
  Future<ApiResponse> sendFriendRequest(@Body() SendFriendRequestDto sendFriendRequestDto);

  @GET(ApiRoutes.getFriendRequests)
  Future<ApiResponse> getFriendRequests(@Queries() Map<String, dynamic> queries);

  @PUT('${ApiRoutes.acceptFriendRequest}/{requestId}')
  Future<ApiResponse> updateFriendRequest(
    @Path('requestId') String requestId,
    @Body() UpdateFriendRequestDto updateFriendRequestDto,
  );

  // Conversation endpoints
  @GET(ApiRoutes.getConversations)
  Future<ApiResponse> getConversations(@Queries() Map<String, dynamic> queries);

  @GET('${ApiRoutes.getConversation}')
  Future<ApiResponse> getConversation(
    @Path('id') String conversationId,
    @Queries() Map<String, dynamic> queries,
  );

  // Message endpoints
  @GET(ApiRoutes.getMessages)
  Future<ApiResponse> getMessages(@Queries() Map<String, dynamic> queries);

  @POST(ApiRoutes.sendMessage)
  Future<ApiResponse> sendMessage(@Body() SendMessageDto sendMessageDto);

  @GET('${ApiRoutes.getMessageHistory}')
  Future<ApiResponse> getMessageHistory(@Queries() Map<String, dynamic> queries);

  @GET('/messages/unread-count')
  Future<ApiResponse> getUnreadCount();
}

class ApiService {
  late final Dio _dio;
  late final ApiClient _apiClient;
  String? _authToken;

  static ApiService? _instance;
  static ApiService get instance => _instance ??= ApiService._internal();

  ApiService._internal() {
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.backendBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptors
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) {
        if (AppConfig.isDevelopment) {
          print('[API] $obj');
        }
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Add auth token if available
        if (_authToken != null) {
          options.headers['Authorization'] = 'Bearer $_authToken';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        // Handle common errors
        _handleDioError(error);
        handler.next(error);
      },
    ));

    _apiClient = ApiClient(_dio);
  }

  void _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        print('[API Error] Timeout: ${error.message}');
        break;
      case DioExceptionType.badResponse:
        print('[API Error] ${error.response?.statusCode}: ${error.response?.data}');
        break;
      case DioExceptionType.cancel:
        print('[API Error] Request cancelled');
        break;
      case DioExceptionType.unknown:
        print('[API Error] Network error: ${error.message}');
        break;
      default:
        print('[API Error] Unknown: ${error.message}');
    }
  }

  // Auth token management
  void setAuthToken(String token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
  }

  String? get authToken => _authToken;

  // Load token from storage on app start
  Future<void> loadAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null) {
        _authToken = token;
      }
    } catch (e) {
      print('[API Service] Error loading auth token: $e');
    }
  }

  // Save token to storage
  Future<void> saveAuthToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      _authToken = token;
    } catch (e) {
      print('[API Service] Error saving auth token: $e');
    }
  }

  // Remove token from storage
  Future<void> removeAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      _authToken = null;
    } catch (e) {
      print('[API Service] Error removing auth token: $e');
    }
  }

  // API client getter
  ApiClient get client => _apiClient;

  // Convenience methods with error handling
  Future<T?> safeApiCall<T>(Future<T> Function() apiCall) async {
    try {
      return await apiCall();
    } on DioException catch (e) {
      print('[API Service] API call failed: ${e.message}');
      return null;
    } catch (e) {
      print('[API Service] Unexpected error: $e');
      return null;
    }
  }

  // Helper method to check if user is authenticated
  bool get isAuthenticated => _authToken != null;
}