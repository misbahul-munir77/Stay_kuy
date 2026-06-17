# Material Motion Transitions

This implementation provides smooth, modern page transitions using Material Motion patterns from the `animations` package.

## Features

- ✅ **FadeThrough** for bottom-tab navigation (maintains state)
- ✅ **SharedAxis Horizontal** for drill-in navigation
- ✅ **SharedAxis Scaled** for dialogs and modals
- ✅ **Accessibility Support** - Respects `MediaQuery.disableAnimations`
- ✅ **iOS Fallback** - Optional CupertinoPageRoute support
- ✅ **300ms Duration** with `fastOutSlowIn` curve (Material Design standard)
- ✅ **No Grey Flashes** - Proper fill color handling
- ✅ **Works with Light/Dark Themes**

## Usage

### 1. Bottom Navigation (FadeThrough)

The bottom navigation in `main.dart` already uses `FadeThroughTransition` via `PageTransitionSwitcher`. This prevents rebuild jank and maintains state between tab switches.

### 2. Navigator Extensions

Use the convenient extension methods for navigation:

```dart
import 'core/transitions.dart';

// Drill-in navigation (detail pages)
ElevatedButton(
  onPressed: () {
    context.pushSharedAxis(const DetailPage());
  },
  child: const Text('View Details'),
)

// FadeThrough navigation
ElevatedButton(
  onPressed: () {
    context.pushFadeThrough(const SettingsPage());
  },
  child: const Text('Settings'),
)

// Modal/dialog navigation
ElevatedButton(
  onPressed: () {
    context.pushScaled(const FilterModal());
  },
  child: const Text('Show Filters'),
)

// iOS style fallback
ElevatedButton(
  onPressed: () {
    context.pushSharedAxis(
      const DetailPage(),
      useIOSStyle: true, // Use CupertinoPageRoute
    );
  },
  child: const Text('View Details (iOS)'),
)
```

### 3. Direct PageRoute Creation

```dart
import 'core/transitions.dart';

Navigator.of(context).push(
  createTransitionRoute(
    child: const DetailPage(),
    transitionType: TransitionType.sharedAxisHorizontal,
  ),
);
```

### 4. GoRouter Integration

See `lib/core/router_example.dart` for complete GoRouter setup examples.

```dart
import 'package:go_router/go_router.dart';
import 'core/transitions.dart';

GoRoute(
  path: '/details/:id',
  pageBuilder: (context, state) => CustomTransitionPage<void>(
    key: state.pageKey,
    child: DetailPage(id: state.pathParameters['id']!),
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
```

## Transition Types

### FadeThrough
- **Use for**: Bottom tab navigation, switching between similar content
- **Benefits**: Maintains state, prevents rebuild jank
- **Example**: `TransitionType.fadeThrough`

### SharedAxis Horizontal
- **Use for**: Drill-in navigation, detail pages
- **Benefits**: Clear hierarchy, directional movement
- **Example**: `TransitionType.sharedAxisHorizontal`

### SharedAxis Scaled
- **Use for**: Dialogs, modals, fullscreen dialogs
- **Benefits**: Emphasis, modal presentation
- **Example**: `TransitionType.sharedAxisScaled`

## Accessibility

All transitions automatically respect `MediaQuery.of(context).disableAnimations`. When animations are disabled, pages appear instantly without transitions.

## Theme Support

Transitions work with both light and dark themes. The `fillColor` is set to `Theme.of(context).scaffoldBackgroundColor` to prevent grey flashes.

## Adding New Routes

### With Navigator

1. Use extension methods: `context.pushSharedAxis(page)`
2. Or create route: `createTransitionRoute(child: page, transitionType: ...)`

### With GoRouter

1. Import `core/transitions.dart`
2. Use `CustomTransitionPage` from `go_router` package
3. Set `transitionsBuilder` using `TransitionBuilders.*`
4. Set `transitionDuration` and `reverseTransitionDuration` to `TransitionConfig.duration`

See `lib/core/router_example.dart` for complete examples.

## Files

- `lib/core/transitions.dart` - Main transition implementation
- `lib/core/router_example.dart` - GoRouter examples
- `lib/main.dart` - Bottom navigation using FadeThrough
- `pubspec.yaml` - Contains `animations: ^2.0.11` dependency

## Dependencies

```yaml
dependencies:
  animations: ^2.0.11
  # Optional for GoRouter:
  # go_router: ^13.0.0
```

## Testing

To test with animations disabled:

```dart
MaterialApp(
  builder: (context, child) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    );
  },
  // ... rest of app
)
```

## Notes

- Transitions use 300ms duration with `fastOutSlowIn` curve (Material Design standard)
- Bottom navigation uses `PageTransitionSwitcher` to maintain state
- All pages should be `const` widgets when possible to prevent unnecessary rebuilds
- The `fillColor` in `FadeThroughTransition` prevents grey flashes during transitions

