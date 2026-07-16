import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:animations/animations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'home/home_page.dart';
import 'explore/explore_page.dart';
import 'favorite/favorite_page.dart';
import 'favorite/favorite_service.dart';
import 'history/history_page.dart';
import 'profile/profile_page.dart';
import 'notification/notification_service.dart';
import 'core/transitions.dart';
import 'login/splash_screen.dart';
import 'core/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService.init();

  await runZonedGuarded(() async {
    await Firebase.initializeApp();

    FlutterError.onError = (FlutterErrorDetails details) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };

    await NotificationService.initialize();
    await NotificationService.seedIfEmpty();
    runApp(const MyApp());
  }, (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color primaryBlue = Color(0xFF00C5F7); // Bright cyan #00C5F7

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FavoriteService(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSwatch().copyWith(
            primary: primaryBlue,
            secondary: primaryBlue,
          ),
          primaryColor: primaryBlue,
          scaffoldBackgroundColor: Colors.white,
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              minimumSize: const Size(double.infinity, 56),
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

class MainNavigator extends StatefulWidget {
  final int initialIndex;
  const MainNavigator({super.key, this.initialIndex = 0});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  late int _currentIndex; // Current selected tab index
  late double _previousNavIndex;

  // Pages are kept as const to maintain state between tab switches
  // PageTransitionSwitcher with FadeThroughTransition prevents rebuild jank
  final List<Widget> _pages = [
    const HomePage(),
    const ExplorePage(),
    const FavoritePage(),
    const HistoryPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _previousNavIndex = _currentIndex.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    // Get duration respecting accessibility settings
    final duration = TransitionConfig.getDuration(context);
    
    return Scaffold(
      extendBody: true,
      body: PageTransitionSwitcher(
        duration: duration,
        transitionBuilder: (
          Widget child,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          // Use FadeThroughTransition for smooth tab switching
          // This maintains state and prevents rebuild jank
          // Respects accessibility settings automatically
          if (MediaQuery.of(context).disableAnimations) {
            return child;
          }
          
          return FadeThroughTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            fillColor: Theme.of(context).scaffoldBackgroundColor,
            child: child,
          );
        },
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: _buildCustomBottomNavBar(),
    );
  }

  Widget _buildCustomBottomNavBar() {
    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = screenWidth / 5;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    // Konfigurasi mudah untuk ikon + label setiap item
    final navItems = [
      {'icon': Icons.home_outlined, 'label': 'Home'},
      {'icon': Icons.explore_outlined, 'label': 'Explore'},
      {'icon': Icons.favorite_outline, 'label': 'Favorite'},
      {'icon': Icons.calendar_today_outlined, 'label': 'History'},
      {'icon': Icons.person_outline, 'label': 'Profile'},
    ];

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: _previousNavIndex,
        end: _currentIndex.toDouble(),
      ),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      onEnd: () => _previousNavIndex = _currentIndex.toDouble(),
      builder: (context, animatedIndex, child) {
        final activeCenter = (animatedIndex * itemWidth) + (itemWidth / 2);

        return SizedBox(
          height: 95 + bottomPadding,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // Shadow tipis untuk memberi depth di bagian atas navbar
              Positioned(
                top: 20,
                child: IgnorePointer(
                  child: Container(
                    width: screenWidth,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 14,
                          offset: Offset(0, -5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Latar belakang dengan lekukan mengikuti item aktif + shadow lembut
              Container(
                width: screenWidth,
                height: 80 + bottomPadding,
                decoration: const BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: CustomPaint(
                  size: Size(screenWidth, 70 + bottomPadding),
                  painter: _NavBarPainter(
                    activeCenter: activeCenter,
                    height: 70 + bottomPadding,
                  ),
                ),
              ),
              // Tombol bulat biru yang mengikuti posisi item aktif
              Positioned(
                bottom: 59 + bottomPadding,
                left: activeCenter - 30,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: MyApp.primaryBlue,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: MyApp.primaryBlue.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    _getActiveIcon(),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
              // Deretan item: masing-masing diberi lebar sama supaya center
              Positioned(
                bottom: 3 + bottomPadding,
                child: SizedBox(
                  width: screenWidth,
                  height: 70,
                  child: Row(
                    children: List.generate(navItems.length, (index) {
                      final item = navItems[index];
                      return SizedBox(
                        width: itemWidth,
                        child: _buildNavItem(
                          item['icon'] as IconData,
                          item['label'] as String,
                          index,
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _getActiveIcon() {
    switch (_currentIndex) {
      case 0:
        return Icons.home_outlined;
      case 1:
        return Icons.explore_outlined;
      case 2:
        return Icons.favorite_outline;
      case 3:
        return Icons.calendar_today_outlined;
      case 4:
        return Icons.person_outline;
      default:
        return Icons.home_outlined;
    }
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _currentIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onTabSelected(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Opacity(
            opacity: isActive ? 0 : 1,
            child: Icon(
              icon,
              size: 25,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? MyApp.primaryBlue : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  void _onTabSelected(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _previousNavIndex = _currentIndex.toDouble();
      _currentIndex = index;
    });
  }
}

class _NavBarPainter extends CustomPainter {
  final double activeCenter;
  final double height;

  _NavBarPainter({
    required this.activeCenter,
    required this.height,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF7F7F7)
      ..style = PaintingStyle.fill;

    final Path path = Path()
      ..moveTo(0, 0)
      ..lineTo(activeCenter - 46, 0)
      ..quadraticBezierTo(
        activeCenter - 28,
        0,
        activeCenter - 24,
        18,
      )
      ..quadraticBezierTo(
        activeCenter,
        44,
        activeCenter + 24,
        18,
      )
      ..quadraticBezierTo(
        activeCenter + 28,
        0,
        activeCenter + 46,
        0,
      )
      ..lineTo(size.width, 0)
      ..lineTo(size.width, height)
      ..lineTo(0, height)
      ..close();

    canvas.drawShadow(path, Colors.black.withOpacity(0.15), 8, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}