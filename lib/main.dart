import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/router/app_router.dart';
import 'core/services/storage_service.dart';
import 'core/services/api_client.dart';
import 'core/services/notification_service.dart';
import 'features/auth/domain/providers/auth_provider.dart';

void main() async {
  // Ensure Flutter widgets are initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize app configuration from .env file
  await AppConfig.initialize();
  
  // Initialize storage service
  await StorageService.instance.initialize();
  
  // Pre-load theme preference to prevent flicker
  await _preloadThemePreference();
  
  runApp(const ProviderScope(child: MainApp()));
}

/// Pre-loads the theme preference to prevent flicker on app start
Future<void> _preloadThemePreference() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('themeMode') ?? 'system';
    // Store in memory cache for immediate access by ThemeNotifier
    ThemeNotifier.setInitialTheme(theme);
  } catch (e) {
    // If anything fails, the app will fall back to system theme
  }
}

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key});

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  StreamSubscription<void>? _sessionExpiredSubscription;

  @override
  void initState() {
    super.initState();
    _setupSessionExpiryListener();
  }

  void _setupSessionExpiryListener() {
    // Listen for session expiry events from API service
    _sessionExpiredSubscription = ApiService.instance.sessionExpiredStream.listen((_) async {
      print('[App] 🔒 Session expired detected - logging out');

      // Show notification
      NotificationService.instance.showError('Your session has expired. Please login again.');

      // Logout user (clears token and storage)
      await ref.read(authNotifierProvider.notifier).logout();

      // Navigate to login (router redirect only fires on navigation)
      ref.read(appRouterProvider).go('/login');
    });
  }

  @override
  void dispose() {
    _sessionExpiredSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'Synq',

      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,

      // Router configuration
      routerConfig: ref.watch(appRouterProvider),

      // Debug banner
      debugShowCheckedModeBanner: false,
    );
  }
}
