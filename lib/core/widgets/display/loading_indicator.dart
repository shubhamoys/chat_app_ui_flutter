import 'package:flutter/material.dart';

import '../../theme/spacing/app_spacing.dart';

enum LoadingIndicatorType {
  circular,
  linear,
  dots,
  wave,
  pulse,
  fadingCircle,
  rotatingCircle,
  cube,
}

enum LoadingIndicatorSize {
  small,
  medium,
  large,
}

class LoadingIndicator extends StatelessWidget {
  final LoadingIndicatorType type;
  final LoadingIndicatorSize size;
  final Color? color;
  final String? message;
  final TextStyle? messageStyle;
  final double? strokeWidth;
  final EdgeInsetsGeometry? padding;
  final bool centerContent;
  final Duration? duration;

  const LoadingIndicator({
    super.key,
    this.type = LoadingIndicatorType.circular,
    this.size = LoadingIndicatorSize.medium,
    this.color,
    this.message,
    this.messageStyle,
    this.strokeWidth,
    this.padding,
    this.centerContent = true,
    this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final defaultColor = color ?? colorScheme.primary;
    final indicatorSize = _getIndicatorSize();
    final defaultStrokeWidth = strokeWidth ?? _getStrokeWidth();
    final animationDuration = duration ?? const Duration(milliseconds: 1200);

    final defaultMessageStyle = messageStyle ??
        textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface.withOpacity(0.7),
        );

    Widget indicator = _buildIndicator(
      defaultColor,
      indicatorSize,
      defaultStrokeWidth,
      animationDuration,
    );

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        indicator,
        if (message != null) ...[
          const SizedBox(height: AppSpacing.m),
          Text(
            message!,
            style: defaultMessageStyle,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );

    if (padding != null) {
      content = Padding(
        padding: padding!,
        child: content,
      );
    }

    if (centerContent) {
      return Center(child: content);
    }

    return content;
  }

  Widget _buildIndicator(
    Color color,
    double size,
    double strokeWidth,
    Duration duration,
  ) {
    switch (type) {
      case LoadingIndicatorType.circular:
        return SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            color: color,
            strokeWidth: strokeWidth,
          ),
        );

      case LoadingIndicatorType.linear:
        return SizedBox(
          width: size,
          height: strokeWidth,
          child: LinearProgressIndicator(
            color: color,
            backgroundColor: color.withOpacity(0.2),
          ),
        );

      case LoadingIndicatorType.dots:
        return _buildDotsIndicator(color, size);

      case LoadingIndicatorType.wave:
        return _buildWaveIndicator(color, size);

      case LoadingIndicatorType.pulse:
        return _buildPulseIndicator(color, size);

      case LoadingIndicatorType.fadingCircle:
        return SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            color: color,
            strokeWidth: strokeWidth,
          ),
        );

      case LoadingIndicatorType.rotatingCircle:
        return SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            color: color,
            strokeWidth: strokeWidth,
          ),
        );

      case LoadingIndicatorType.cube:
        return SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            color: color,
            strokeWidth: strokeWidth,
          ),
        );
    }
  }

  double _getIndicatorSize() {
    switch (size) {
      case LoadingIndicatorSize.small:
        return 24.0;
      case LoadingIndicatorSize.medium:
        return 36.0;
      case LoadingIndicatorSize.large:
        return 48.0;
    }
  }

  double _getStrokeWidth() {
    switch (size) {
      case LoadingIndicatorSize.small:
        return 2.0;
      case LoadingIndicatorSize.medium:
        return 3.0;
      case LoadingIndicatorSize.large:
        return 4.0;
    }
  }

  Widget _buildDotsIndicator(Color color, double size) {
    return SizedBox(
      width: size * 3,
      height: size * 0.3,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(3, (index) {
          return AnimatedContainer(
            duration: Duration(milliseconds: 600 + (index * 200)),
            curve: Curves.easeInOut,
            width: size * 0.2,
            height: size * 0.2,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildWaveIndicator(Color color, double size) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        color: color,
        strokeWidth: size * 0.1,
      ),
    );
  }

  Widget _buildPulseIndicator(Color color, double size) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        color: color,
        strokeWidth: size * 0.08,
      ),
    );
  }
}

// Specialized loading indicators for different contexts
class PageLoadingIndicator extends StatelessWidget {
  final String? message;
  final Color? color;
  final LoadingIndicatorType type;

  const PageLoadingIndicator({
    super.key,
    this.message = 'Loading...',
    this.color,
    this.type = LoadingIndicatorType.circular,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LoadingIndicator(
        type: type,
        size: LoadingIndicatorSize.large,
        color: color,
        message: message,
        padding: const EdgeInsets.all(AppSpacing.xl),
      ),
    );
  }
}

class InlineLoadingIndicator extends StatelessWidget {
  final String? message;
  final Color? color;
  final LoadingIndicatorType type;
  final LoadingIndicatorSize size;

  const InlineLoadingIndicator({
    super.key,
    this.message,
    this.color,
    this.type = LoadingIndicatorType.circular,
    this.size = LoadingIndicatorSize.small,
  });

  @override
  Widget build(BuildContext context) {
    return LoadingIndicator(
      type: type,
      size: size,
      color: color,
      message: message,
      centerContent: false,
      padding: const EdgeInsets.all(AppSpacing.s),
    );
  }
}

class ButtonLoadingIndicator extends StatelessWidget {
  final Color? color;
  final LoadingIndicatorSize size;

  const ButtonLoadingIndicator({
    super.key,
    this.color,
    this.size = LoadingIndicatorSize.small,
  });

  @override
  Widget build(BuildContext context) {
    return LoadingIndicator(
      type: LoadingIndicatorType.circular,
      size: size,
      color: color ?? Theme.of(context).colorScheme.onPrimary,
      centerContent: false,
    );
  }
}

class ListLoadingIndicator extends StatelessWidget {
  final String? message;
  final Color? color;
  final LoadingIndicatorType type;

  const ListLoadingIndicator({
    super.key,
    this.message = 'Loading more...',
    this.color,
    this.type = LoadingIndicatorType.circular,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: LoadingIndicator(
        type: type,
        size: LoadingIndicatorSize.medium,
        color: color,
        message: message,
      ),
    );
  }
}

class RefreshLoadingIndicator extends StatelessWidget {
  final Color? color;

  const RefreshLoadingIndicator({
    super.key,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return LoadingIndicator(
      type: LoadingIndicatorType.linear,
      size: LoadingIndicatorSize.medium,
      color: color,
      centerContent: false,
    );
  }
}

class OverlayLoadingIndicator extends StatelessWidget {
  final String? message;
  final Color? backgroundColor;
  final Color? indicatorColor;
  final LoadingIndicatorType type;

  const OverlayLoadingIndicator({
    super.key,
    this.message = 'Please wait...',
    this.backgroundColor,
    this.indicatorColor,
    this.type = LoadingIndicatorType.circular,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultBackgroundColor =
        backgroundColor ?? theme.colorScheme.surface.withOpacity(0.8);

    return Container(
      color: defaultBackgroundColor,
      child: LoadingIndicator(
        type: type,
        size: LoadingIndicatorSize.large,
        color: indicatorColor,
        message: message,
        padding: const EdgeInsets.all(AppSpacing.xl),
      ),
    );
  }
}

class ChatLoadingIndicator extends StatelessWidget {
  final Color? color;

  const ChatLoadingIndicator({
    super.key,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
      child: Row(
        children: [
          LoadingIndicator(
            type: LoadingIndicatorType.circular,
            size: LoadingIndicatorSize.small,
            color: color ?? Theme.of(context).colorScheme.primary,
            centerContent: false,
          ),
          const SizedBox(width: AppSpacing.s),
          Text(
            'Typing...',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
          ),
        ],
      ),
    );
  }
}

// Loading state wrapper widget
class LoadingStateWrapper extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final Widget? loadingWidget;
  final String? loadingMessage;
  final LoadingIndicatorType loadingType;

  const LoadingStateWrapper({
    super.key,
    required this.isLoading,
    required this.child,
    this.loadingWidget,
    this.loadingMessage,
    this.loadingType = LoadingIndicatorType.circular,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return loadingWidget ??
          LoadingIndicator(
            type: loadingType,
            size: LoadingIndicatorSize.large,
            message: loadingMessage,
          );
    }

    return child;
  }
}

// Loading overlay that can be shown on top of existing content
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? message;
  final Color? overlayColor;
  final Color? indicatorColor;
  final LoadingIndicatorType type;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
    this.overlayColor,
    this.indicatorColor,
    this.type = LoadingIndicatorType.circular,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: OverlayLoadingIndicator(
              message: message,
              backgroundColor: overlayColor,
              indicatorColor: indicatorColor,
              type: type,
            ),
          ),
      ],
    );
  }
}
