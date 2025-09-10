import 'package:flutter/material.dart';

import 'package:synq/core/theme/spacing/app_spacing.dart';

class AppButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String text;
  final Color? fillColor;
  final Color? textColor;
  final Color? borderColor;
  final Color? disabledColor;
  final Color? disabledTextColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;
  final bool isLoading;
  final Widget? loadingWidget;
  final TextStyle? textStyle;
  final Widget? icon;
  final double? iconSpacing;
  final MainAxisSize mainAxisSize;
  final bool enabled;
  final bool isOutlined;
  final double borderWidth;

  const AppButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.fillColor,
    this.textColor,
    this.borderColor,
    this.disabledColor,
    this.disabledTextColor,
    this.borderRadius = AppSpacing.s,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.l,
      vertical: AppSpacing.m,
    ),
    this.width,
    this.height,
    this.isLoading = false,
    this.loadingWidget,
    this.textStyle,
    this.icon,
    this.iconSpacing,
    this.mainAxisSize = MainAxisSize.min,
    this.enabled = true,
    this.isOutlined = false,
    this.borderWidth = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Default colors based on theme and button type
    final Color defaultFillColor;
    final Color defaultTextColor;
    final Color defaultBorderColor;

    if (isOutlined) {
      defaultFillColor = Colors.transparent;
      defaultTextColor = textColor ?? colorScheme.primary;
      defaultBorderColor = borderColor ?? colorScheme.primary;
    } else {
      defaultFillColor = fillColor ?? colorScheme.primary;
      defaultTextColor = textColor ?? colorScheme.onPrimary;
      defaultBorderColor = borderColor ?? Colors.transparent;
    }

    final defaultDisabledColor =
        disabledColor ?? colorScheme.surfaceContainerHighest;
    final defaultDisabledTextColor =
        disabledTextColor ?? colorScheme.onSurface.withOpacity(0.38);

    // Default text style
    final defaultTextStyle = textStyle ??
        textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        );

    final isButtonEnabled = enabled && !isLoading && onPressed != null;

    return SizedBox(
      width: width,
      height: height,
      child: isOutlined
          ? _buildOutlinedButton(
              context,
              isButtonEnabled,
              defaultFillColor,
              defaultTextColor,
              defaultBorderColor,
              defaultDisabledColor,
              defaultDisabledTextColor,
              defaultTextStyle,
            )
          : _buildFilledButton(
              context,
              isButtonEnabled,
              defaultFillColor,
              defaultTextColor,
              defaultDisabledColor,
              defaultDisabledTextColor,
              defaultTextStyle,
            ),
    );
  }

  Widget _buildFilledButton(
    BuildContext context,
    bool isButtonEnabled,
    Color fillColor,
    Color textColor,
    Color disabledColor,
    Color disabledTextColor,
    TextStyle? textStyle,
  ) {
    return ElevatedButton(
      onPressed: isButtonEnabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: isButtonEnabled ? fillColor : disabledColor,
        foregroundColor: isButtonEnabled ? textColor : disabledTextColor,
        disabledBackgroundColor: disabledColor,
        disabledForegroundColor: disabledTextColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: padding,
        elevation: isButtonEnabled ? 2 : 0,
        shadowColor: fillColor.withOpacity(0.3),
      ),
      child: _buildButtonContent(textStyle, textColor),
    );
  }

  Widget _buildOutlinedButton(
    BuildContext context,
    bool isButtonEnabled,
    Color fillColor,
    Color textColor,
    Color borderColor,
    Color disabledColor,
    Color disabledTextColor,
    TextStyle? textStyle,
  ) {
    final theme = Theme.of(context);

    return OutlinedButton(
      onPressed: isButtonEnabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: isButtonEnabled ? textColor : disabledTextColor,
        backgroundColor: fillColor,
        side: BorderSide(
          color: isButtonEnabled
              ? borderColor
              : theme.colorScheme.outline.withOpacity(0.38),
          width: borderWidth,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: padding,
      ).copyWith(
        overlayColor: WidgetStateProperty.all(textColor.withOpacity(0.08)),
      ),
      child: _buildButtonContent(textStyle, textColor),
    );
  }

  Widget _buildButtonContent(TextStyle? textStyle, Color textColor) {
    if (isLoading) {
      return loadingWidget ??
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          );
    }

    // Ensure text color is applied to the style
    final finalTextStyle =
        textStyle?.copyWith(color: textColor) ?? TextStyle(color: textColor);

    if (icon != null) {
      return Row(
        mainAxisSize: mainAxisSize,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon!,
          if (iconSpacing != null) SizedBox(width: iconSpacing!),
          if (iconSpacing == null) const SizedBox(width: AppSpacing.s),
          Text(
            text,
            style: finalTextStyle,
          ),
        ],
      );
    }

    return Text(
      text,
      style: finalTextStyle,
    );
  }
}
