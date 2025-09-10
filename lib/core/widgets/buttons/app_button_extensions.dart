import 'package:flutter/material.dart';

import 'package:synq/core/theme/spacing/app_spacing.dart';
import 'app_button.dart';

// Convenience constructors for different button types
class AppButtonExtensions {
  /// Creates a filled button (default)
  static Widget filled({
    required VoidCallback? onPressed,
    required String text,
    Color? fillColor,
    Color? textColor,
    Widget? icon,
    bool isLoading = false,
    bool enabled = true,
    double borderRadius = 8.0,
    EdgeInsetsGeometry? padding,
    double? width,
    double? height,
  }) {
    return AppButton(
      onPressed: onPressed,
      text: text,
      fillColor: fillColor,
      textColor: textColor,
      icon: icon,
      isLoading: isLoading,
      enabled: enabled,
      borderRadius: borderRadius,
      padding: padding ??
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
            vertical: AppSpacing.m,
          ),
      width: width,
      height: height,
      isOutlined: false,
    );
  }

  /// Creates an outlined button
  static Widget outlined({
    required VoidCallback? onPressed,
    required String text,
    Color? borderColor,
    Color? textColor,
    Widget? icon,
    bool isLoading = false,
    bool enabled = true,
    double borderRadius = 8.0,
    double borderWidth = 1.5,
    EdgeInsetsGeometry? padding,
    double? width,
    double? height,
  }) {
    return AppButton(
      onPressed: onPressed,
      text: text,
      borderColor: borderColor,
      textColor: textColor,
      icon: icon,
      isLoading: isLoading,
      enabled: enabled,
      borderRadius: borderRadius,
      borderWidth: borderWidth,
      padding: padding ??
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
            vertical: AppSpacing.m,
          ),
      width: width,
      height: height,
      isOutlined: true,
    );
  }

  /// Creates a large button for main actions
  static Widget large({
    required VoidCallback? onPressed,
    required String text,
    Color? fillColor,
    Color? textColor,
    Widget? icon,
    bool isLoading = false,
    bool enabled = true,
    bool isOutlined = false,
  }) {
    if (isOutlined) {
      return AppButtonExtensions.outlined(
        onPressed: onPressed,
        text: text,
        borderColor: fillColor,
        textColor: textColor ?? fillColor,
        icon: icon,
        isLoading: isLoading,
        enabled: enabled,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.l,
        ),
        height: 56.0,
        borderRadius: 12.0,
      );
    }

    return AppButtonExtensions.filled(
      onPressed: onPressed,
      text: text,
      fillColor: fillColor,
      textColor: textColor,
      icon: icon,
      isLoading: isLoading,
      enabled: enabled,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.l,
      ),
      height: 56.0,
      borderRadius: 12.0,
    );
  }

  /// Creates a small button for compact spaces
  static Widget small({
    required VoidCallback? onPressed,
    required String text,
    Color? fillColor,
    Color? textColor,
    Widget? icon,
    bool isLoading = false,
    bool enabled = true,
    bool isOutlined = false,
  }) {
    if (isOutlined) {
      return AppButtonExtensions.outlined(
        onPressed: onPressed,
        text: text,
        borderColor: fillColor,
        textColor: textColor ?? fillColor,
        icon: icon,
        isLoading: isLoading,
        enabled: enabled,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        height: 36.0,
        borderRadius: 6.0,
      );
    }

    return AppButtonExtensions.filled(
      onPressed: onPressed,
      text: text,
      fillColor: fillColor,
      textColor: textColor,
      icon: icon,
      isLoading: isLoading,
      enabled: enabled,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
      height: 36.0,
      borderRadius: 6.0,
    );
  }

  /// Creates a destructive button for dangerous actions
  static Widget destructive(
    BuildContext context, {
    required VoidCallback? onPressed,
    required String text,
    Widget? icon,
    bool isLoading = false,
    bool enabled = true,
    bool isOutlined = false,
  }) {
    final errorColor = Theme.of(context).colorScheme.error;
    final onErrorColor = Theme.of(context).colorScheme.onError;

    if (isOutlined) {
      return AppButtonExtensions.outlined(
        onPressed: onPressed,
        text: text,
        borderColor: errorColor,
        textColor: errorColor,
        icon: icon,
        isLoading: isLoading,
        enabled: enabled,
      );
    }

    return AppButtonExtensions.filled(
      onPressed: onPressed,
      text: text,
      fillColor: errorColor,
      textColor: onErrorColor,
      icon: icon,
      isLoading: isLoading,
      enabled: enabled,
    );
  }
}
