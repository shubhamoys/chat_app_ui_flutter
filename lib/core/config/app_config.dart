import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static late String _backendBaseUrl;
  static late String _webSocketBaseUrl;
  static late String _environment;

  static String get backendBaseUrl => _backendBaseUrl;
  static String get webSocketBaseUrl => _webSocketBaseUrl;
  static String get environment => _environment;

  static bool get isDevelopment => _environment.toLowerCase() == 'development';
  static bool get isProduction => _environment.toLowerCase() == 'production';

  /// Initialize configuration from .env file
  static Future<void> initialize() async {
    // Load environment variables from .env file
    await dotenv.load(fileName: '.env');

    // Read backend base URL from .env (according to API documentation)
    _backendBaseUrl = dotenv.env['BACKEND_BASE_URL'] ?? 'http://localhost:4000';

    // Read WebSocket base URL from .env (according to API documentation)
    _webSocketBaseUrl =
        dotenv.env['WEBSOCKET_BASE_URL'] ?? 'http://localhost:4000/chat';

    // Read environment from .env
    _environment = dotenv.env['ENVIRONMENT'] ?? 'development';

    // Ensure URLs have proper format and remove trailing slashes
    _backendBaseUrl = _normalizeUrl(_backendBaseUrl);
    _webSocketBaseUrl = _normalizeUrl(_webSocketBaseUrl);
  }

  /// Normalize URL format
  static String _normalizeUrl(String url) {
    // Ensure URL has proper scheme
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }

    // Remove trailing slash if present
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }

    return url;
  }

  /// Get full API URL with path
  static String getApiUrl(String path) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$_backendBaseUrl$cleanPath';
  }

  /// Get WebSocket URL with path
  static String getWebSocketUrl([String? path]) {
    if (path == null || path.isEmpty) {
      return _webSocketBaseUrl;
    }
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$_webSocketBaseUrl$cleanPath';
  }
}
