import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:synq/core/theme/spacing/app_spacing.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final String? prefixText;
  final String? suffixText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final VoidCallback? onEditingComplete;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? textStyle;
  final TextStyle? labelStyle;
  final TextStyle? hintStyle;
  final TextStyle? errorStyle;
  final bool isDense;
  final double? height;

  const AppTextField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixText,
    this.suffixText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onEditingComplete,
    this.validator,
    this.focusNode,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderRadius = 8.0,
    this.contentPadding,
    this.textStyle,
    this.labelStyle,
    this.hintStyle,
    this.errorStyle,
    this.isDense = false,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Default colors based on theme
    final defaultFillColor = fillColor ?? colorScheme.surface;
    final defaultBorderColor = borderColor ?? colorScheme.outline;
    final defaultFocusedBorderColor = focusedBorderColor ?? colorScheme.primary;
    final defaultErrorBorderColor = errorBorderColor ?? colorScheme.error;

    // Default text styles
    final defaultTextStyle = textStyle ?? textTheme.bodyLarge;
    final defaultLabelStyle = labelStyle ??
        textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface.withOpacity(0.6),
        );
    final defaultHintStyle = hintStyle ??
        textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurface.withOpacity(0.4),
        );
    final defaultErrorStyle = errorStyle ??
        textTheme.bodySmall?.copyWith(
          color: colorScheme.error,
        );

    // Default content padding
    final defaultContentPadding = contentPadding ??
        const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.m,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label (if provided and not using built-in label)
        if (labelText != null && !_shouldUseBuiltInLabel())
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              labelText!,
              style: defaultLabelStyle,
            ),
          ),

        // Text field container
        SizedBox(
          height: height,
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            obscureText: obscureText,
            enabled: enabled,
            readOnly: readOnly,
            autofocus: autofocus,
            maxLines: obscureText ? 1 : maxLines,
            minLines: minLines,
            maxLength: maxLength,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
            onFieldSubmitted: onSubmitted,
            onTap: onTap,
            onEditingComplete: onEditingComplete,
            validator: validator,
            style: defaultTextStyle,
            decoration: InputDecoration(
              labelText: _shouldUseBuiltInLabel() ? labelText : null,
              hintText: hintText,
              helperText: helperText,
              errorText: errorText,
              prefixText: prefixText,
              suffixText: suffixText,
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              filled: true,
              fillColor: defaultFillColor,
              isDense: isDense,
              contentPadding: defaultContentPadding,

              // Label styling
              labelStyle: defaultLabelStyle,
              floatingLabelStyle: defaultLabelStyle?.copyWith(
                color: defaultFocusedBorderColor,
              ),

              // Hint styling
              hintStyle: defaultHintStyle,

              // Helper text styling
              helperStyle: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),

              // Error styling
              errorStyle: defaultErrorStyle,

              // Border styling
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: defaultBorderColor,
                  width: 1.0,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: defaultBorderColor,
                  width: 1.0,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: defaultFocusedBorderColor,
                  width: 2.0,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: defaultErrorBorderColor,
                  width: 1.0,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: defaultErrorBorderColor,
                  width: 2.0,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: defaultBorderColor.withOpacity(0.3),
                  width: 1.0,
                ),
              ),
            ),
          ),
        ),

        // Helper text (if provided and using external label)
        if (helperText != null && !_shouldUseBuiltInLabel())
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.xs,
              left: AppSpacing.m,
            ),
            child: Text(
              helperText!,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ),

        // Error text (if provided and using external label)
        if (errorText != null && !_shouldUseBuiltInLabel())
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.xs,
              left: AppSpacing.m,
            ),
            child: Text(
              errorText!,
              style: defaultErrorStyle,
            ),
          ),
      ],
    );
  }

  bool _shouldUseBuiltInLabel() {
    // Use built-in label if we don't have helper text or error text
    // This provides better animation and spacing
    return helperText == null && errorText == null;
  }
}

// Convenience constructors for common use cases
extension AppTextFieldConstructors on AppTextField {
  /// Creates a password field with obscure text and toggle visibility
  static Widget password({
    Key? key,
    TextEditingController? controller,
    String? labelText,
    String? hintText = 'Enter password',
    String? errorText,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    String? Function(String?)? validator,
    FocusNode? focusNode,
    bool autofocus = false,
    Color? fillColor,
    Color? borderColor,
    Color? focusedBorderColor,
    double borderRadius = 8.0,
    EdgeInsetsGeometry? contentPadding,
  }) {
    return _PasswordTextField(
      key: key,
      controller: controller,
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      validator: validator,
      focusNode: focusNode,
      autofocus: autofocus,
      fillColor: fillColor,
      borderColor: borderColor,
      focusedBorderColor: focusedBorderColor,
      borderRadius: borderRadius,
      contentPadding: contentPadding,
    );
  }

  /// Creates an email field with proper keyboard type and validation
  static Widget email({
    Key? key,
    TextEditingController? controller,
    String? labelText,
    String? hintText = 'Enter email address',
    String? errorText,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    String? Function(String?)? validator,
    FocusNode? focusNode,
    bool autofocus = false,
    Color? fillColor,
    Color? borderColor,
    Color? focusedBorderColor,
    double borderRadius = 8.0,
    EdgeInsetsGeometry? contentPadding,
  }) {
    return AppTextField(
      key: key,
      controller: controller,
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      validator: validator ?? _defaultEmailValidator,
      focusNode: focusNode,
      autofocus: autofocus,
      fillColor: fillColor,
      borderColor: borderColor,
      focusedBorderColor: focusedBorderColor,
      borderRadius: borderRadius,
      contentPadding: contentPadding,
    );
  }

  /// Creates a multiline text area
  static Widget multiline({
    Key? key,
    TextEditingController? controller,
    String? labelText,
    String? hintText,
    String? errorText,
    int maxLines = 4,
    int? minLines = 2,
    int? maxLength,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
    FocusNode? focusNode,
    Color? fillColor,
    Color? borderColor,
    Color? focusedBorderColor,
    double borderRadius = 8.0,
    EdgeInsetsGeometry? contentPadding,
  }) {
    return AppTextField(
      key: key,
      controller: controller,
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
      onChanged: onChanged,
      validator: validator,
      focusNode: focusNode,
      fillColor: fillColor,
      borderColor: borderColor,
      focusedBorderColor: focusedBorderColor,
      borderRadius: borderRadius,
      contentPadding: contentPadding,
    );
  }

  static String? _defaultEmailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }
}

// Password field with toggle visibility
class _PasswordTextField extends StatefulWidget {
  @override
  final Key? key;
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final bool autofocus;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;

  const _PasswordTextField({
    this.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.focusNode,
    this.autofocus = false,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.borderRadius = 8.0,
    this.contentPadding,
  });

  @override
  State<_PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<_PasswordTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      key: widget.key,
      controller: widget.controller,
      labelText: widget.labelText,
      hintText: widget.hintText,
      errorText: widget.errorText,
      obscureText: _obscureText,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      validator: widget.validator,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      fillColor: widget.fillColor,
      borderColor: widget.borderColor,
      focusedBorderColor: widget.focusedBorderColor,
      borderRadius: widget.borderRadius,
      contentPadding: widget.contentPadding,
      suffixIcon: IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility : Icons.visibility_off,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      ),
    );
  }
}
