import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import '../main.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'Temukan Tempat Sempurna Untuk Liburan Anda',
      description:
          'Jelajahi ribuan hotel di seluruh Indonesia, mulai dari resor mewah hingga penginapan apartemen yang nyaman',
      images: [
        'assets/images/gambar1.png',
        'assets/images/gambar2.png',
        'assets/images/gambar3.png',
      ],
    ),
    OnboardingData(
      title: 'Pilih Tanggal dan Pesan dengan Mudah',
      description:
          'Pesan hotel pilihan Anda dengan mudah hanya dengan beberapa ketukan dan nikmati pembayaran yang aman',
      images: [
        'assets/images/gambar1.png',
        'assets/images/gambar2.png',
        'assets/images/gambar3.png',
      ],
    ),
    OnboardingData(
      title: 'Bersantai dan Nikmati Perjalanan Anda dengan Staykuy',
      description:
          'Kami akan mengurus sisanya, memastikan masa menginap anda semulus dan semenyenangkan mungkin',
      images: [
        'assets/images/gambar1.png',
        'assets/images/gambar2.png',
        'assets/images/gambar3.png',
      ],
    ),
    OnboardingData(
      title: 'Bersantai dan Nikmati Perjalanan Anda dengan Staykuy',
      description:
          'Kami akan mengurus sisanya, memastikan masa menginap anda semulus dan semenyenangkan mungkin',
      images: [
        'assets/images/gambar1.png',
        'assets/images/gambar2.png',
        'assets/images/gambar3.png',
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _skipToLast() {
    _pageController.animateToPage(
      _pages.length - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _goToLogin();
    }
  }

  Future<void> _goToLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Changed from Color(0xFF424242) to white
      body: SafeArea(
        child: Column(
          children: [
            // Progress Indicator (horizontal lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final isActive = _currentPage >= index;
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                      decoration: BoxDecoration(
                        color: isActive
                            ? MyApp.primaryBlue
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            // PageView untuk onboarding screens
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildOnboardingPage(_pages[index], index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingPage(OnboardingData data, int pageIndex) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isLastPage = _currentPage == _pages.length - 1;

    return Stack(
      children: [
        // White background
        Container(
          color: Colors.white,
        ),
        // Background dengan gambar (satu gambar per halaman, berbeda untuk setiap halaman)
        Positioned.fill(
          child: _buildSingleImage(data.images, screenWidth, pageIndex),
        ),
        // White card di bawah
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            width: double.infinity,
            height: screenHeight * 0.42,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(47),
                topRight: Radius.circular(47),
              ),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15), // Shadow lebih terlihat
                  blurRadius: 8, // Blur radius lebih besar
                  offset: const Offset(0, -4), // Offset ke atas untuk efek card terangkat
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 46, bottom: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 41),
                    child: Text(
                      data.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  // Description
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 70),
                    child: Text(
                      data.description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black.withOpacity(0.5),
                        height: 1.4,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Navigation Buttons
                  if (isLastPage)
                    // Tombol "Mulai" untuk halaman terakhir
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _goToLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MyApp.primaryBlue,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Mulai',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    // Tombol "Lewati" dan "Berikutnya" untuk halaman 1-3
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 27),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: _skipToLast,
                            child: const Text(
                              'Lewati',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color.fromRGBO(0, 0, 0, 0.5),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                height: 1,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _nextPage,
                            child: const Text(
                              'Berikutnya',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color.fromRGBO(3, 169, 244, 1),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                height: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Membangun widget untuk menampilkan satu gambar per halaman onboarding
  /// Setiap halaman akan menampilkan gambar yang berbeda
  /// Gambar akan ditampilkan dengan lebar penuh layar dan posisi di atas
  Widget _buildSingleImage(List<String> images, double screenWidth, int pageIndex) {
    // Menghitung tinggi gambar dengan rasio 0.9 dari lebar layar
    final imageHeight = screenWidth * 0.9;
    
    // Memilih gambar berdasarkan index halaman
    // Halaman 0: gambar pertama (images[0])
    // Halaman 1: gambar kedua (images[1])
    // Halaman 2: gambar ketiga (images[2])
    // Halaman 3: kembali ke gambar pertama (images[0])
    final imageIndex = pageIndex % images.length; // Menggunakan modulo untuk memastikan index valid
    final selectedImage = images[imageIndex];
    
    return Stack(
      children: [
        Positioned(
          top: 20, // Posisi lebih ke atas agar foto lebih terlihat oleh user
          left: 0, // Mulai dari tepi kiri karena lebar sudah full screen
          child: Transform.rotate(
            angle: 0.3 * (math.pi / 180), // Rotasi sangat kecil untuk efek visual
            child: Container(
              width: screenWidth, // Lebar penuh layar HP
              height: imageHeight, // Tinggi sesuai rasio yang dihitung
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10), // Sudut melengkung
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25), // Shadow untuk efek kedalaman
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10), // Clip gambar sesuai border radius
                child: Image.asset(
                  selectedImage, // Menggunakan gambar yang dipilih berdasarkan index halaman
                  fit: BoxFit.cover, // Gambar mengisi container dengan mempertahankan proporsi
                  errorBuilder: (context, error, stackTrace) {
                    // Menampilkan placeholder jika gambar tidak ditemukan
                    return Container(
                      color: Colors.grey.shade300,
                      child: const Icon(
                        Icons.image,
                        size: 60,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class OnboardingData {
  final String title;
  final String description;
  final List<String> images;

  OnboardingData({
    required this.title,
    required this.description,
    required this.images,
  });
}
