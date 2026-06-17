// Example: GoRouter setup with Material Motion transitions
// 
// This file demonstrates how to use transitions with GoRouter.
// Uncomment and integrate this into your app if you're using GoRouter for navigation.
//
// Dependencies needed:
//   go_router: ^13.0.0
//
// To use:
// 1. Add go_router to pubspec.yaml: `go_router: ^13.0.0`
// 2. Import this file and go_router
// 3. Replace MaterialApp with MaterialApp.router
// 4. Configure routes as shown below

/*
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/transitions.dart';
import 'home/home_page.dart';
import 'explore/explore_page.dart';
import '../favorite/favorite_page.dart';
import 'history/history_page.dart';
import 'profile/profile_page.dart';

/// Example GoRouter configuration with Material Motion transitions
final GoRouter appRouter = GoRouter(
  initialLocation: '/favorite',
  routes: [
    // Bottom navigation routes - use FadeThrough for smooth tab switching
    GoRoute(
      path: '/home',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const HomePage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return TransitionBuilders.fadeThroughBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        },
        transitionDuration: TransitionConfig.duration,
        reverseTransitionDuration: TransitionConfig.duration,
      ),
    ),
    GoRoute(
      path: '/explore',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const ExplorePage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return TransitionBuilders.fadeThroughBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        },
        transitionDuration: TransitionConfig.duration,
        reverseTransitionDuration: TransitionConfig.duration,
      ),
    ),
    GoRoute(
      path: '/favorite',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const FavoritePage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return TransitionBuilders.fadeThroughBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        },
        transitionDuration: TransitionConfig.duration,
        reverseTransitionDuration: TransitionConfig.duration,
      ),
    ),
    GoRoute(
      path: '/history',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const HistoryPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return TransitionBuilders.fadeThroughBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        },
        transitionDuration: TransitionConfig.duration,
        reverseTransitionDuration: TransitionConfig.duration,
      ),
    ),
    GoRoute(
      path: '/profile',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const ProfilePage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return TransitionBuilders.fadeThroughBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        },
        transitionDuration: TransitionConfig.duration,
        reverseTransitionDuration: TransitionConfig.duration,
      ),
    ),
    
    // Drill-in routes - use SharedAxis horizontal for navigation deeper into content
    GoRoute(
      path: '/profile/edit',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const EditProfilePage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return TransitionBuilders.sharedAxisHorizontalBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        },
        transitionDuration: TransitionConfig.duration,
        reverseTransitionDuration: TransitionConfig.duration,
      ),
    ),
    GoRoute(
      path: '/profile/change-password',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const ChangePasswordPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return TransitionBuilders.sharedAxisHorizontalBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        },
        transitionDuration: TransitionConfig.duration,
        reverseTransitionDuration: TransitionConfig.duration,
      ),
    ),
    GoRoute(
      path: '/profile/location',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const MyLocationPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return TransitionBuilders.sharedAxisHorizontalBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        },
        transitionDuration: TransitionConfig.duration,
        reverseTransitionDuration: TransitionConfig.duration,
      ),
    ),
    
    // Modal/dialog routes - use SharedAxis scaled for modal presentations
    GoRoute(
      path: '/filters',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const FilterModal(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return TransitionBuilders.sharedAxisScaledBuilder(
            context,
            animation,
            secondaryAnimation,
            child,
          );
        },
        transitionDuration: TransitionConfig.duration,
        reverseTransitionDuration: TransitionConfig.duration,
        fullscreenDialog: true,
      ),
    ),
  ],
);

/// Example usage in MaterialApp.router
/// 
/// Replace your MaterialApp with:
/// ```dart
/// class MyApp extends StatelessWidget {
///   const MyApp({super.key});
/// 
///   @override
///   Widget build(BuildContext context) {
///     return MaterialApp.router(
///       debugShowCheckedModeBanner: false,
///       routerConfig: appRouter,
///       theme: ThemeData(
///         // Your theme configuration
///       ),
///     );
///   }
/// }
/// ```
*/

/// Example: Pure Navigator usage (without GoRouter)
/// 
/// This demonstrates how to use the extension methods directly with Navigator.
/// 
/// Usage in your widgets:
/// ```dart
/// import 'core/transitions.dart';
/// 
/// // Drill-in navigation (detail pages)
/// ElevatedButton(
///   onPressed: () {
///     context.pushSharedAxis(const DetailPage());
///   },
///   child: const Text('View Details'),
/// )
/// 
/// // FadeThrough navigation (similar content)
/// ElevatedButton(
///   onPressed: () {
///     context.pushFadeThrough(const SettingsPage());
///   },
///   child: const Text('Settings'),
/// )
/// 
/// // Modal/dialog navigation
/// ElevatedButton(
///   onPressed: () {
///     context.pushScaled(const FilterModal());
///   },
///   child: const Text('Show Filters'),
/// )
/// 
/// // iOS style fallback
/// ElevatedButton(
///   onPressed: () {
///     context.pushSharedAxis(
///       const DetailPage(),
///       useIOSStyle: true, // Use on iOS platform
///     );
///   },
///   child: const Text('View Details (iOS)'),
/// )
/// 
/// // Using createTransitionRoute directly
/// Navigator.of(context).push(
///   createTransitionRoute(
///     child: const DetailPage(),
///     transitionType: TransitionType.sharedAxisHorizontal,
///   ),
/// );
/// ```
