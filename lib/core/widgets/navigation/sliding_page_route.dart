import 'package:flutter/material.dart';

/// A reusable page route that provides a smooth sliding transition from right to left.
///
/// This creates a consistent navigation experience across the app, matching the
/// iOS-style slide transition pattern used throughout the application.
///
/// Usage:
/// ```dart
/// Navigator.of(context).push(
///   SlidingPageRoute(page: const TargetScreen()),
/// );
/// ```
class SlidingPageRoute<T> extends PageRouteBuilder<T> {
  /// The widget to navigate to
  final Widget page;

  /// The direction of the slide transition
  final SlideDirection direction;

  /// The duration of the transition animation
  @override
  final Duration transitionDuration;

  /// The curve used for the animation
  final Curve curve;

  SlidingPageRoute({
    required this.page,
    this.direction = SlideDirection.rightToLeft,
    this.transitionDuration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
    super.settings,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return _buildTransition(
              animation: animation,
              child: child,
              direction: direction,
              curve: curve,
            );
          },
          transitionDuration: transitionDuration,
        );

  static Widget _buildTransition({
    required Animation<double> animation,
    required Widget child,
    required SlideDirection direction,
    required Curve curve,
  }) {
    final Offset begin;
    const Offset end = Offset.zero;

    switch (direction) {
      case SlideDirection.rightToLeft:
        begin = const Offset(1.0, 0.0);
        break;
      case SlideDirection.leftToRight:
        begin = const Offset(-1.0, 0.0);
        break;
      case SlideDirection.topToBottom:
        begin = const Offset(0.0, -1.0);
        break;
      case SlideDirection.bottomToTop:
        begin = const Offset(0.0, 1.0);
        break;
    }

    var tween = Tween(begin: begin, end: end).chain(
      CurveTween(curve: curve),
    );

    return SlideTransition(
      position: animation.drive(tween),
      child: child,
    );
  }
}

/// The direction of the slide transition
enum SlideDirection {
  /// Slides from right edge to center (most common for forward navigation)
  rightToLeft,

  /// Slides from left edge to center
  leftToRight,

  /// Slides from top edge to center
  topToBottom,

  /// Slides from bottom edge to center
  bottomToTop,
}

/// Extension methods on Navigator for easier usage of sliding transitions
extension SlidingNavigator on NavigatorState {
  /// Push a new route with a sliding transition
  Future<T?> pushSliding<T extends Object?>(
    Widget page, {
    SlideDirection direction = SlideDirection.rightToLeft,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
  }) {
    return push<T>(
      SlidingPageRoute<T>(
        page: page,
        direction: direction,
        transitionDuration: duration,
        curve: curve,
      ),
    );
  }
}

/// Extension methods on BuildContext for convenient navigation
extension SlidingNavigatorContext on BuildContext {
  /// Push a new route with a sliding transition using BuildContext
  Future<T?> pushSliding<T extends Object?>(
    Widget page, {
    SlideDirection direction = SlideDirection.rightToLeft,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
  }) {
    return Navigator.of(this).pushSliding<T>(
      page,
      direction: direction,
      duration: duration,
      curve: curve,
    );
  }
}