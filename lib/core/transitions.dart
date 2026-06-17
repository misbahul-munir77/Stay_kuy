import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:animations/animations.dart';

/// Material Motion transition configuration
/// Duration: 300ms, Curve: fastOutSlowIn (Material Design standard)
class TransitionConfig {
  static const Duration duration = Duration(milliseconds: 300);
  static const Curve curve = Curves.fastOutSlowIn;
  
  /// Get duration respecting accessibility settings
  static Duration getDuration(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return Duration.zero;
    }
    return duration;
  }
}

/// Reusable transition builders for Material Motion patterns
class TransitionBuilders {
  /// FadeThrough transition for bottom tab navigation
  /// Use this when switching between tabs to maintain state
  static Widget fadeThroughBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Respect accessibility settings
    if (MediaQuery.of(context).disableAnimations) {
      return child;
    }
    
    return FadeThroughTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }

  /// SharedAxis horizontal transition for drill-in navigation
  /// Use this when pushing pages that drill deeper into content
  static Widget sharedAxisHorizontalBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Respect accessibility settings
    if (MediaQuery.of(context).disableAnimations) {
      return child;
    }
    
    return SharedAxisTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      transitionType: SharedAxisTransitionType.horizontal,
      child: child,
    );
  }

  /// SharedAxis scaled transition for dialogs and modals
  /// Use this for modal presentations and dialogs
  static Widget sharedAxisScaledBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Respect accessibility settings
    if (MediaQuery.of(context).disableAnimations) {
      return child;
    }
    
    return SharedAxisTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      transitionType: SharedAxisTransitionType.scaled,
      child: child,
    );
  }
}

/// Extension methods for easy navigation with transitions
extension NavigationExtensions on BuildContext {
  /// Push a page with SharedAxis horizontal transition (drill-in)
  /// 
  /// Example:
  /// ```dart
  /// context.pushSharedAxis(const DetailPage());
  /// ```
  Future<T?> pushSharedAxis<T>(
    Widget page, {
    bool useIOSStyle = false,
  }) {
    if (useIOSStyle) {
      return Navigator.of(this).push(
        CupertinoPageRoute<T>(
          builder: (context) => page,
        ),
      );
    }

    final duration = TransitionConfig.getDuration(this);
    
    return Navigator.of(this).push<T>(
      PageRouteBuilder<T>(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        transitionsBuilder: TransitionBuilders.sharedAxisHorizontalBuilder,
      ),
    );
  }

  /// Push a page with FadeThrough transition
  /// 
  /// Example:
  /// ```dart
  /// context.pushFadeThrough(const SettingsPage());
  /// ```
  Future<T?> pushFadeThrough<T>(
    Widget page, {
    bool useIOSStyle = false,
  }) {
    if (useIOSStyle) {
      return Navigator.of(this).push(
        CupertinoPageRoute<T>(
          builder: (context) => page,
        ),
      );
    }

    final duration = TransitionConfig.getDuration(this);
    
    return Navigator.of(this).push<T>(
      PageRouteBuilder<T>(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        transitionsBuilder: TransitionBuilders.fadeThroughBuilder,
      ),
    );
  }

  /// Push a modal/dialog with SharedAxis scaled transition
  /// 
  /// Example:
  /// ```dart
  /// context.pushScaled(const FilterModal());
  /// ```
  Future<T?> pushScaled<T>(
    Widget page, {
    bool useIOSStyle = false,
  }) {
    if (useIOSStyle) {
      return Navigator.of(this).push(
        CupertinoPageRoute<T>(
          builder: (context) => page,
          fullscreenDialog: true,
        ),
      );
    }

    final duration = TransitionConfig.getDuration(this);
    
    return Navigator.of(this).push<T>(
      PageRouteBuilder<T>(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        transitionsBuilder: TransitionBuilders.sharedAxisScaledBuilder,
        fullscreenDialog: true,
      ),
    );
  }
}

/// Creates a PageRoute with Material Motion transitions
/// 
/// This can be used with Navigator directly or adapted for GoRouter.
/// 
/// Usage with Navigator:
/// ```dart
/// Navigator.of(context).push(
///   createTransitionRoute(
///     child: const DetailPage(),
///     transitionType: TransitionType.sharedAxisHorizontal,
///   ),
/// );
/// ```
PageRoute<T> createTransitionRoute<T>({
  required Widget child,
  TransitionType transitionType = TransitionType.sharedAxisHorizontal,
  bool useIOSStyle = false,
  bool fullscreenDialog = false,
}) {
  if (useIOSStyle) {
    return CupertinoPageRoute<T>(
      builder: (context) => child,
      fullscreenDialog: fullscreenDialog,
    );
  }

  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => child,
    transitionDuration: TransitionConfig.duration,
    reverseTransitionDuration: TransitionConfig.duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Respect accessibility
      if (MediaQuery.of(context).disableAnimations) {
        return child;
      }

      // Material Motion transitions
      switch (transitionType) {
        case TransitionType.fadeThrough:
          return TransitionBuilders.fadeThroughBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        case TransitionType.sharedAxisHorizontal:
          return TransitionBuilders.sharedAxisHorizontalBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        case TransitionType.sharedAxisScaled:
          return TransitionBuilders.sharedAxisScaledBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
      }
    },
    fullscreenDialog: fullscreenDialog,
  );
}

/// Helper for GoRouter integration
/// 
/// If using go_router package, create a CustomTransitionPage like this:
/// ```dart
/// import 'package:go_router/go_router.dart';
/// 
/// GoRoute(
///   path: '/details/:id',
///   pageBuilder: (context, state) => CustomTransitionPage<void>(
///     key: state.pageKey,
///     child: DetailPage(id: state.pathParameters['id']!),
///     transitionsBuilder: (context, animation, secondaryAnimation, child) {
///       return TransitionBuilders.sharedAxisHorizontalBuilder(
///         context,
///         animation,
///         secondaryAnimation,
///         child,
///       );
///     },
///     transitionDuration: TransitionConfig.duration,
///     reverseTransitionDuration: TransitionConfig.duration,
///   ),
/// ),
/// ```

/// Transition types for CustomTransitionPage
enum TransitionType {
  fadeThrough,
  sharedAxisHorizontal,
  sharedAxisScaled,
}

