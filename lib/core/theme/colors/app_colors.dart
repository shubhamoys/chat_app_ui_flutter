import 'package:flutter/material.dart';

class AppColors {
  // AppColors._();

  // Primary and Accent Colors
  static const Color lightPrimary = Color(0xFF1E3A8A);
  static const Color darkPrimary = Color(0xFF3B82F6);
  static const Color secondary = Color(0xFFFFC107);

  // Legacy support - will be phased out
  @Deprecated('Use lightPrimary or darkPrimary instead')
  static const Color primary = lightPrimary;

// Background and Surface
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF9FAFB);

  static const Color darkBackground = Color(0xFF0D1321);
  static const Color darkSurface = Color(0xFF111827);

// Text Colors
  static const Color lightTextPrimary = Color(0xFF0D1321);
  static const Color lightTextSecondary = Color(0xFF757575);

  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB0BEC5);

  // Error
  static const Color error = Color(0xFFB9104B);

  // Success
  static const Color success = Color(0xFF10B981);
}
