import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  bool _loaded = false;

  ThemeNotifier() : super(_getInitialTheme()) {
    _loadThemePreference();
  }

  static ThemeMode _getInitialTheme() {
    // Get the pre-loaded theme preference
    final cachedTheme = _memoryCache;
    if (cachedTheme != null) {
      switch (cachedTheme) {
        case 'light':
          return ThemeMode.light;
        case 'dark':
          return ThemeMode.dark;
        default:
          return ThemeMode.system;
      }
    }
    return ThemeMode.system;
  }

  static String? _memoryCache;

  /// Sets the initial theme before the app starts to prevent flicker
  static void setInitialTheme(String theme) {
    _memoryCache = theme;
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('themeMode') ?? 'system';
    _memoryCache = theme; // Cache for next app start
    
    switch (theme) {
      case 'light':
        state = ThemeMode.light;
        break;
      case 'dark':
        state = ThemeMode.dark;
        break;
      default:
        state = ThemeMode.system;
    }

    _loaded = true;
  }

  Future<void> ensureLoaded() async {
    if (!_loaded) {
      await _loadThemePreference();
    }
  }

  Future<void> setTheme(ThemeMode themeMode) async {
    state = themeMode;
    _memoryCache = themeMode.name; // Update memory cache immediately
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'themeMode', themeMode.name); // Save as 'light', 'dark', or 'system'
  }
  
  void toggleTheme() {
    switch (state) {
      case ThemeMode.light:
        setTheme(ThemeMode.dark);
        break;
      case ThemeMode.dark:
        setTheme(ThemeMode.light);
        break;
      case ThemeMode.system:
        setTheme(ThemeMode.light);
        break;
    }
  }
}

final themeReadyProvider = FutureProvider<void>((ref) async {
  await ref.read(themeProvider.notifier).ensureLoaded();
});
