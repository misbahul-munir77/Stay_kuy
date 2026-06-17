import 'package:flutter/material.dart';
import 'dart:async';
import 'login_screen.dart';
import '../main.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  int _currentPage = 0;
  Timer? _imageRotationTimer;
  final Map<int, int> _currentImageIndex = {}; // Track current image index for each page

  final List<IntroPageData> _pages = [
    IntroPageData(
      title: 'Temukan Tempat Sempurna Untuk Liburan Anda',
      description:
          'Jelajahi ribuan hotel di seluruh Indonesia, mulai dari resor mewah hingga penginapan apartemen yang nyaman',
      imageSets: [
        ['assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg'],
        ['assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg'],
        ['assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg'],
      ],
    ),
    IntroPageData(
      title: 'Pilih Tanggal dan Pesan dengan Mudah',
      description:
          'Pesan hotel pilihan Anda dengan mudah hanya dengan beberapa ketukan dan nikmati pembayaran yang aman',
      imageSets: [
        ['assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg'],
        ['assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg'],
        ['assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg'],
      ],
    ),
    IntroPageData(
      title: 'Bersantai dan Nikmati Perjalanan Anda dengan Staykuy',
      description:
          'Kami akan mengurus sisanya, memastikan masa menginap anda semulus dan semenyenangkan mungkin',
      imageSets: [
        ['assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg'],
        ['assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg'],
        ['assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg'],
      ],
    ),
    IntroPageData(
      title: 'Bersantai dan Nikmati Perjalanan Anda dengan Staykuy',
      description:
          'Kami akan mengurus sisanya, memastikan masa menginap anda semulus dan semenyenangkan mungkin',
      imageSets: [
        ['assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg'],
        ['assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg'],
        ['assets/images/hotel1.jpg', 'assets/images/FreyaJKT48.jpg', 'assets/images/hotel1.jpg'],
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeIn,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    // Initialize image index for each page
    for (int i = 0; i < _pages.length; i++) {
      _currentImageIndex[i] = 0;
    }

    _animationController.forward();
    _startImageRotation();
  }

  @override
  void dispose() {
    _imageRotationTimer?.cancel();
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _startImageRotation() {
    _imageRotationTimer?.cancel();
    _imageRotationTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          final currentPageIndex = _currentImageIndex[_currentPage] ?? 0;
          final nextIndex = (currentPageIndex + 1) % (_pages[_currentPage].imageSets.length);
          _currentImageIndex[_currentPage] = nextIndex;
        });
      }
    });
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
    _animationController.reset();
    _animationController.forward();
    _startImageRotation(); // Restart timer for new page
  }

  void _skipToLogin() {
    _imageRotationTimer?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _skipToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C2C2C), // Dark grey background
      body: SafeArea(
        child: Column(
          children: [
            // Title "Tampilan awal"
            Padding(
              padding: const EdgeInsets.only(top: 16.0, left: 24.0, right: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tampilan awal',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  // Skip button
                  TextButton(
                    onPressed: _skipToLogin,
                    child: Text(
                      'Lewati',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Progress indicator (4 segments)
            _buildProgressIndicator(),

            const SizedBox(height: 24),

            // PageView with intro pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildIntroPage(_pages[index], index);
                },
              ),
            ),

            const SizedBox(height: 24),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: _currentPage == _pages.length - 1
                  ? // Last page - single "Mulai" button
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _skipToLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MyApp.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Mulai',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  : // Other pages - "Lewati" and "Berikutnya"
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: _skipToLogin,
                          child: Text(
                            'Lewati',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MyApp.primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Berikutnya',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: List.generate(
          4,
          (index) => Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index < 3 ? 8 : 0),
              decoration: BoxDecoration(
                color: index == _currentPage
                    ? MyApp.primaryBlue
                    : Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroPage(IntroPageData pageData, int pageIndex) {
    final currentImageSetIndex = _currentImageIndex[pageIndex] ?? 0;
    final currentImageSet = pageData.imageSets[currentImageSetIndex];

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Overlapping images with rotation effect
              _buildOverlappingImages(currentImageSet),

              const SizedBox(height: 32),

              // White card with content
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24.0),
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      pageData.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Description
                    Text(
                      pageData.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverlappingImages(List<String> imagePaths) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.35,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left image (rotated left)
          Positioned(
            left: 20,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: _buildRotatedImage(
                imagePaths[0],
                ValueKey('${imagePaths[0]}_left'),
                rotation: -8,
                left: 0,
                top: 20,
              ),
            ),
          ),
          // Center image (main, slightly rotated)
          Positioned(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: _buildRotatedImage(
                imagePaths[1],
                ValueKey('${imagePaths[1]}_center'),
                rotation: 2,
                left: 0,
                top: 0,
              ),
            ),
          ),
          // Right image (rotated right)
          Positioned(
            right: 20,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: _buildRotatedImage(
                imagePaths[2],
                ValueKey('${imagePaths[2]}_right'),
                rotation: 8,
                left: 0,
                top: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRotatedImage(
    String imagePath,
    Key key, {
    required double rotation,
    double left = 0,
    double top = 0,
  }) {
    return Transform.rotate(
      key: key,
      angle: rotation * 3.14159 / 180, // Convert degrees to radians
      child: Container(
        width: MediaQuery.of(context).size.width * 0.5,
        height: MediaQuery.of(context).size.width * 0.5,
        margin: EdgeInsets.only(left: left, top: top),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            imagePath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: MyApp.primaryBlue.withOpacity(0.1),
                child: Icon(
                  Icons.hotel,
                  size: 60,
                  color: MyApp.primaryBlue,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class IntroPageData {
  final String title;
  final String description;
  final List<List<String>> imageSets; // Multiple sets of 3 images for rotation

  IntroPageData({
    required this.title,
    required this.description,
    required this.imageSets,
  });
}

