import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/router/app_router.dart';
import 'core/services/storage_service.dart';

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

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
