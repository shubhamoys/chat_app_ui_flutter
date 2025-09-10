import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:synq/core/theme/spacing/app_spacing.dart';

class AppOTPInput extends StatefulWidget {
  /// Number of OTP digits (default: 6)
  final int length;

  /// Callback when OTP is completed
  final ValueChanged<String>? onCompleted;

  /// Callback when OTP value changes
  final ValueChanged<String>? onChanged;

  /// Width of each OTP field (default: 40)
  final double fieldWidth;

  /// Height of each OTP field
  final double? fieldHeight;

  /// Spacing between OTP fields
  final double fieldSpacing;

  /// Border radius for OTP fields
  final double borderRadius;

  /// Custom text style for OTP digits
  final TextStyle? textStyle;

  /// Custom decoration for OTP fields
  final InputDecoration? decoration;

  /// Auto focus on first field
  final bool autofocus;

  /// Enable/disable the OTP input
  final bool enabled;

  /// Custom fill color for fields
  final Color? fillColor;

  /// Custom border color
  final Color? borderColor;

  /// Custom focused border color
  final Color? focusedBorderColor;

  /// Keyboard type (default: number)
  final TextInputType keyboardType;

  const AppOTPInput({
    super.key,
    this.length = 6,
    this.onCompleted,
    this.onChanged,
    this.fieldWidth = 40.0,
    this.fieldHeight,
    this.fieldSpacing = AppSpacing.s,
    this.borderRadius = AppSpacing.s,
    this.textStyle,
    this.decoration,
    this.autofocus = true,
    this.enabled = true,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.keyboardType = TextInputType.number,
  }) : assert(length > 0 && length <= 10, 'Length must be between 1 and 10');

  @override
  State<AppOTPInput> createState() => _AppOTPInputState();
}

class _AppOTPInputState extends State<AppOTPInput> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers =
        List.generate(widget.length, (index) => TextEditingController());
    _focusNodes = List.generate(widget.length, (index) => FocusNode());

    // Auto focus on first field
    if (widget.autofocus && widget.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_focusNodes.isNotEmpty) {
          _focusNodes[0].requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value, int index) {
    // Move focus to next field if value is entered
    if (value.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    // Move focus to previous field if value is deleted
    else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    // Notify about change
    final currentOTP = _getCurrentOTP();
    widget.onChanged?.call(currentOTP);

    // Check if OTP is complete and notify
    if (index == widget.length - 1 && value.isNotEmpty) {
      final allFilled =
          _controllers.every((controller) => controller.text.isNotEmpty);
      if (allFilled) {
        widget.onCompleted?.call(currentOTP);
        // Remove focus from last field
        _focusNodes[index].unfocus();
      }
    }
  }

  String _getCurrentOTP() {
    return _controllers.map((controller) => controller.text).join();
  }

  void _onFieldTap(int index) {
    // Position cursor at end of text
    _controllers[index].selection = TextSelection.fromPosition(
      TextPosition(offset: _controllers[index].text.length),
    );
  }

  Widget _buildOTPField(int index) {
    final theme = Theme.of(context);

    // Default colors
    final defaultFillColor = widget.fillColor ?? theme.colorScheme.surface;
    final defaultBorderColor = widget.borderColor ?? theme.colorScheme.outline;
    final defaultFocusedBorderColor =
        widget.focusedBorderColor ?? theme.colorScheme.primary;

    // Default text style
    final defaultTextStyle = widget.textStyle ??
        theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        );

    // Default decoration or custom
    final decoration = widget.decoration ??
        InputDecoration(
          counterText: '',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            borderSide: BorderSide(color: defaultBorderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            borderSide: BorderSide(color: defaultBorderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            borderSide: BorderSide(
              color: defaultFocusedBorderColor,
              width: 2.0,
            ),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            borderSide: BorderSide(
              color: defaultBorderColor.withOpacity(0.3),
            ),
          ),
          filled: true,
          fillColor: widget.enabled
              ? defaultFillColor
              : defaultFillColor.withOpacity(0.5),
          contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
        );

    return SizedBox(
      width: widget.fieldWidth,
      height: widget.fieldHeight,
      child: TextFormField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        enabled: widget.enabled,
        textAlign: TextAlign.center,
        keyboardType: widget.keyboardType,
        maxLength: 1,
        style: defaultTextStyle,
        inputFormatters: widget.keyboardType == TextInputType.number
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        decoration: decoration,
        onChanged: (value) => _onChanged(value, index),
        onTap: () => _onFieldTap(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.length,
        (index) => Container(
          margin: EdgeInsets.symmetric(horizontal: widget.fieldSpacing / 2),
          child: _buildOTPField(index),
        ),
      ),
    );
  }
}

// Convenience methods for common use cases
extension AppOTPInputExtensions on AppOTPInput {
  /// Create a 4-digit OTP input (common for SMS verification)
  static Widget fourDigit({
    Key? key,
    ValueChanged<String>? onCompleted,
    ValueChanged<String>? onChanged,
    double fieldWidth = 50.0,
    double fieldSpacing = AppSpacing.s,
    bool autofocus = true,
    bool enabled = true,
    TextStyle? textStyle,
  }) {
    return AppOTPInput(
      key: key,
      length: 4,
      onCompleted: onCompleted,
      onChanged: onChanged,
      fieldWidth: fieldWidth,
      fieldSpacing: fieldSpacing,
      autofocus: autofocus,
      enabled: enabled,
      textStyle: textStyle,
    );
  }

  /// Create a 6-digit OTP input (common for email verification)
  static Widget sixDigit({
    Key? key,
    ValueChanged<String>? onCompleted,
    ValueChanged<String>? onChanged,
    double fieldWidth = 40.0,
    double fieldSpacing = AppSpacing.s,
    bool autofocus = true,
    bool enabled = true,
    TextStyle? textStyle,
  }) {
    return AppOTPInput(
      key: key,
      length: 6,
      onCompleted: onCompleted,
      onChanged: onChanged,
      fieldWidth: fieldWidth,
      fieldSpacing: fieldSpacing,
      autofocus: autofocus,
      enabled: enabled,
      textStyle: textStyle,
    );
  }

  /// Create an alphanumeric OTP input (for custom verification codes)
  static Widget alphanumeric({
    Key? key,
    int length = 6,
    ValueChanged<String>? onCompleted,
    ValueChanged<String>? onChanged,
    double fieldWidth = 40.0,
    double fieldSpacing = AppSpacing.s,
    bool autofocus = true,
    bool enabled = true,
    TextStyle? textStyle,
  }) {
    return AppOTPInput(
      key: key,
      length: length,
      onCompleted: onCompleted,
      onChanged: onChanged,
      fieldWidth: fieldWidth,
      fieldSpacing: fieldSpacing,
      keyboardType: TextInputType.text,
      autofocus: autofocus,
      enabled: enabled,
      textStyle: textStyle,
    );
  }
}
