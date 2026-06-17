import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'onboarding_page.dart';
import 'login_screen.dart';
import '../main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// Kita tambahkan 'with TickerProviderStateMixin' untuk mengelola animasi
class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Controller untuk mengatur animasi
  late final AnimationController _controller;
  // Animasi untuk mengatur skala (besar/kecil)
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    // 1. Mengatur Controller Animasi
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000), // 1 detik per denyut
      vsync: this,
    )..repeat(reverse: true); // '..repeat(reverse: true)' membuatnya berdenyut

    // 2. Mengatur Animasi Skala
    // Kita buat dia membesar dari 0.8x ke 1.2x ukuran aslinya
    _animation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // 3. Mengatur Timer Navigasi
    _navigateToIntro();
  }

  Future<void> _navigateToIntro() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('onboarding_seen') ?? false;
    final currentUser = FirebaseAuth.instance.currentUser;

    Timer(
      const Duration(seconds: 4), // Total waktu splash screen
      () {
        // Hentikan animasi saat kita pindah halaman
        _controller.stop();
        // Gunakan 'pushReplacement' agar pengguna tidak bisa
        // menekan "kembali" ke splash screen
        if (mounted) {
          final targetPage =
              !hasSeenOnboarding
                  ? const OnboardingPage()
                  : (currentUser == null
                      ? const LoginScreen()
                      : const MainNavigator(initialIndex: 0));

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => targetPage),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    // Selalu 'dispose' controller untuk hemat memori
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Latar belakang putih
      body: Center(
        // ScaleTransition adalah widget yang menganimasikan ukuran 'child'-nya
        child: ScaleTransition(
          scale: _animation, // Hubungkan ke animasi kita
          child: Container(
            width: 80, // Ukuran awal lingkaran
            height: 80,
            decoration: BoxDecoration(
              color: MyApp.primaryBlue, // Menggunakan primaryBlue dari MyApp
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

