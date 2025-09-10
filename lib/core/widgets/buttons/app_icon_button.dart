import 'package:flutter/material.dart';

import 'package:synq/core/theme/spacing/app_spacing.dart';

class AppIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? disabledBackgroundColor;
  final Color? disabledIconColor;
  final Color? splashColor;
  final double? size;
  final double? iconSize;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool isLoading;
  final Widget? loadingWidget;
  final bool enabled;
  final BoxConstraints? constraints;

  const AppIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.backgroundColor,
    this.iconColor,
    this.disabledBackgroundColor,
    this.disabledIconColor,
    this.splashColor,
    this.size,
    this.iconSize = 24.0,
    this.borderRadius = 8.0,
    this.padding,
    this.isLoading = false,
    this.loadingWidget,
    this.enabled = true,
    this.constraints,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Default colors based on theme
    final defaultIconColor = iconColor ?? colorScheme.onSurface;
    final defaultBackgroundColor = backgroundColor ?? Colors.transparent;
    final defaultDisabledIconColor =
        disabledIconColor ?? colorScheme.onSurface.withOpacity(0.38);
    final defaultDisabledBackgroundColor =
        disabledBackgroundColor ?? Colors.transparent;
    final defaultSplashColor =
        splashColor ?? colorScheme.primary.withOpacity(0.12);

    final isButtonEnabled = enabled && !isLoading && onPressed != null;

    final buttonSize = size ?? 48.0;
    final defaultPadding = padding ?? const EdgeInsets.all(AppSpacing.s);

    Widget buttonChild = isLoading
        ? (loadingWidget ??
            SizedBox(
              width: iconSize,
              height: iconSize,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(defaultIconColor),
              ),
            ))
        : IconTheme(
            data: IconThemeData(
              color:
                  isButtonEnabled ? defaultIconColor : defaultDisabledIconColor,
              size: iconSize,
            ),
            child: icon,
          );

    final button = Material(
      color: isButtonEnabled
          ? defaultBackgroundColor
          : defaultDisabledBackgroundColor,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: isButtonEnabled ? onPressed : null,
        borderRadius: BorderRadius.circular(borderRadius),
        splashColor: defaultSplashColor,
        highlightColor: defaultSplashColor.withOpacity(0.2),
        child: Container(
          width: buttonSize,
          height: buttonSize,
          padding: defaultPadding,
          constraints: constraints,
          child: buttonChild,
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(
        message: tooltip!,
        child: button,
      );
    }

    return button;
  }
}
