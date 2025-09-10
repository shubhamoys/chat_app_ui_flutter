import 'dart:async';
import 'package:flutter/material.dart';

import 'package:synq/core/theme/spacing/app_spacing.dart';
import 'app_text_field.dart';

class AppSearchField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool showClearButton;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClear;
  final VoidCallback? onTap;
  final Duration debounceDuration;
  final bool autofocus;
  final bool enabled;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final FocusNode? focusNode;
  final bool isLoading;
  final Widget? loadingWidget;

  const AppSearchField({
    super.key,
    this.controller,
    this.hintText = 'Search...',
    this.labelText,
    this.prefixIcon,
    this.suffixIcon,
    this.showClearButton = true,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClear,
    this.onTap,
    this.debounceDuration = const Duration(milliseconds: 500),
    this.autofocus = false,
    this.enabled = true,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.borderRadius = 24.0, // More rounded for search fields
    this.contentPadding,
    this.textStyle,
    this.hintStyle,
    this.focusNode,
    this.isLoading = false,
    this.loadingWidget,
  });

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late TextEditingController _controller;
  Timer? _debounceTimer;
  bool _showClear = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
    _showClear = _controller.text.isNotEmpty;
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    if (widget.controller == null) {
      _controller.dispose();
    } else {
      _controller.removeListener(_onTextChanged);
    }
    super.dispose();
  }

  void _onTextChanged() {
    final text = _controller.text;

    // Update clear button visibility
    setState(() {
      _showClear = text.isNotEmpty;
    });

    // Cancel previous timer
    _debounceTimer?.cancel();

    // Set up new timer for debounced search
    if (widget.onSearchChanged != null) {
      _debounceTimer = Timer(widget.debounceDuration, () {
        widget.onSearchChanged!(text);
      });
    }
  }

  void _onClear() {
    _controller.clear();
    setState(() {
      _showClear = false;
    });

    // Cancel any pending search
    _debounceTimer?.cancel();

    // Trigger immediate search with empty string
    widget.onSearchChanged?.call('');
    widget.onClear?.call();

    // Keep focus on the field
    widget.focusNode?.requestFocus();
  }

  Widget _buildSuffixIcon() {
    if (widget.isLoading) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.s),
        child: widget.loadingWidget ??
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
      );
    }

    if (widget.showClearButton && _showClear) {
      return IconButton(
        icon: Icon(
          Icons.clear,
          size: 20,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        ),
        onPressed: _onClear,
        splashRadius: 16,
      );
    }

    return widget.suffixIcon ?? const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Default search icon
    final defaultPrefixIcon = widget.prefixIcon ??
        Icon(
          Icons.search,
          color: theme.colorScheme.onSurface.withOpacity(0.6),
        );

    return AppTextField(
      controller: _controller,
      labelText: widget.labelText,
      hintText: widget.hintText,
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: AppSpacing.m),
        child: defaultPrefixIcon,
      ),
      suffixIcon: _buildSuffixIcon(),
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.search,
      onSubmitted: widget.onSearchSubmitted,
      onTap: widget.onTap,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      fillColor: widget.fillColor,
      borderColor: widget.borderColor,
      focusedBorderColor: widget.focusedBorderColor,
      borderRadius: widget.borderRadius,
      contentPadding: widget.contentPadding ??
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
            vertical: AppSpacing.s,
          ),
      textStyle: widget.textStyle,
      hintStyle: widget.hintStyle,
      focusNode: widget.focusNode,
    );
  }
}

// Specialized search fields for different use cases
class UserSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClear;
  final bool autofocus;
  final bool isLoading;
  final FocusNode? focusNode;

  const UserSearchField({
    super.key,
    this.controller,
    this.hintText = 'Search users...',
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClear,
    this.autofocus = false,
    this.isLoading = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return AppSearchField(
      controller: controller,
      hintText: hintText,
      onSearchChanged: onSearchChanged,
      onSearchSubmitted: onSearchSubmitted,
      onClear: onClear,
      autofocus: autofocus,
      isLoading: isLoading,
      focusNode: focusNode,
      prefixIcon: Icon(
        Icons.person_search,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class ConversationSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClear;
  final bool autofocus;
  final bool isLoading;
  final FocusNode? focusNode;

  const ConversationSearchField({
    super.key,
    this.controller,
    this.hintText = 'Search conversations...',
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClear,
    this.autofocus = false,
    this.isLoading = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return AppSearchField(
      controller: controller,
      hintText: hintText,
      onSearchChanged: onSearchChanged,
      onSearchSubmitted: onSearchSubmitted,
      onClear: onClear,
      autofocus: autofocus,
      isLoading: isLoading,
      focusNode: focusNode,
      prefixIcon: Icon(
        Icons.chat_bubble_outline,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class MessageSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClear;
  final bool autofocus;
  final bool isLoading;
  final FocusNode? focusNode;

  const MessageSearchField({
    super.key,
    this.controller,
    this.hintText = 'Search messages...',
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClear,
    this.autofocus = false,
    this.isLoading = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return AppSearchField(
      controller: controller,
      hintText: hintText,
      onSearchChanged: onSearchChanged,
      onSearchSubmitted: onSearchSubmitted,
      onClear: onClear,
      autofocus: autofocus,
      isLoading: isLoading,
      focusNode: focusNode,
      prefixIcon: Icon(
        Icons.search,
        color: Theme.of(context).colorScheme.primary,
      ),
      borderRadius: 8.0, // Less rounded for message search
    );
  }
}
