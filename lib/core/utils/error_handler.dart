import 'package:dio/dio.dart';

/// Centralized error handling utility for API calls
/// Provides user-friendly error messages for different error scenarios
class ErrorHandler {
  ErrorHandler._();

  /// Convert DioException to user-friendly error message
  static String getDioErrorMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection and try again.';

      case DioExceptionType.sendTimeout:
        return 'Request timeout. The server is taking too long to respond.';

      case DioExceptionType.receiveTimeout:
        return 'Response timeout. The server took too long to respond.';

      case DioExceptionType.badResponse:
        return _handleBadResponse(error);

      case DioExceptionType.cancel:
        return 'Request was cancelled.';

      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network and try again.';

      case DioExceptionType.unknown:
        if (error.message?.contains('SocketException') ?? false) {
          return 'Cannot connect to server. Please check if the server is running.';
        }
        return 'An unexpected error occurred. Please try again.';

      default:
        return 'Something went wrong. Please try again.';
    }
  }

  /// Handle bad response errors (4xx, 5xx)
  static String _handleBadResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

    // Try to extract error message from response
    if (responseData is Map<String, dynamic>) {
      final message = responseData['message'] as String?;
      if (message != null && message.isNotEmpty) {
        return message;
      }
    }

    // Default messages based on status code
    switch (statusCode) {
      case 400:
        return 'Invalid request. Please check your input and try again.';
      case 401:
        return 'Session expired. Please login again.';
      case 403:
        return 'You don\'t have permission to perform this action.';
      case 404:
        return 'The requested resource was not found.';
      case 409:
        return 'Conflict. The resource already exists or cannot be modified.';
      case 422:
        return 'Validation error. Please check your input.';
      case 429:
        return 'Too many requests. Please wait a moment and try again.';
      case 500:
        return 'Server error. Please try again later.';
      case 502:
        return 'Bad gateway. The server is temporarily unavailable.';
      case 503:
        return 'Service unavailable. Please try again later.';
      default:
        return 'An error occurred (Code: $statusCode). Please try again.';
    }
  }

  /// Get user-friendly error message from any exception
  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      return getDioErrorMessage(error);
    }

    if (error is Exception) {
      final message = error.toString();
      // Remove "Exception: " prefix if present
      if (message.startsWith('Exception: ')) {
        return message.substring(11);
      }
      return message;
    }

    return error.toString();
  }

  /// Check if error is due to network/connection issues
  static bool isNetworkError(dynamic error) {
    if (error is! DioException) return false;

    return error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError ||
        (error.type == DioExceptionType.unknown &&
         (error.message?.contains('SocketException') ?? false));
  }

  /// Check if error is due to authentication issues
  static bool isAuthError(dynamic error) {
    if (error is! DioException) return false;

    final statusCode = error.response?.statusCode;
    return statusCode == 401 || statusCode == 403;
  }

  /// Check if error should trigger logout
  static bool shouldLogout(dynamic error) {
    if (error is! DioException) return false;

    // Only logout on 401 (Unauthorized)
    return error.response?.statusCode == 401;
  }
}