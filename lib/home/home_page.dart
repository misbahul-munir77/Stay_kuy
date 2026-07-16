import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../core/api_service.dart';
import '../favorite/favorite_service.dart';
import '../favorite/favorite_item.dart';
import '../notification/notification_page.dart';
import '../hotel/hotel_detail_page.dart';
import '../filter/filter.dart';
import '../profile/profile_page.dart';
import 'package:geolocator/geolocator.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final TextEditingController _searchController;
  String _searchQuery = '';
  Position? _currentPosition;

  final List<Map<String, dynamic>> _popularHotels = const [
    {
      'id': 'pop1',
      'name': 'StayKuy Tembung',
      'location': 'Sabang',
      'rating': 4.9,
      'price': 1500000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
    {
      'id': 'pop2',
      'name': 'StayKuy Marela',
      'location': 'Marelan',
      'rating': 4.5,
      'price': 1200000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
    {
      'id': 'pop3',
      'name': 'StayKuy Aceh',
      'location': 'Aceh',
      'rating': 4.7,
      'price': 1100000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
  ];

  final List<Map<String, dynamic>> _nearbyHotels = const [
    {
      'id': 'nearby1',
      'name': 'StayKuy Tembung',
      'location': 'Medan Tembung',
      'rating': 4.6,
      'price': 1500000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
    {
      'id': 'nearby2',
      'name': 'StayKuy Aceh',
      'location': 'Banda Aceh',
      'rating': 4.4,
      'price': 1000000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
    {
      'id': 'nearby3',
      'name': 'StayKuy Belawan',
      'location': 'Belawan',
      'rating': 4.2,
      'price': 700000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
    {
      'id': 'nearby4',
      'name': 'StayKuy Marelan',
      'location': 'Marelan',
      'rating': 4.1,
      'price': 600000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
  ];

  Map<String, dynamic>? _activeFilters;
  List<Map<String, dynamic>> _hotels = [];

  static const Map<String, Map<String, int>> _mockHotelFeatures = {
    'exp1': {'aula': 1, 'gym': 0, 'spa': 1, 'kolam': 1, 'distance': 400},
    'exp2': {'aula': 0, 'gym': 1, 'spa': 0, 'kolam': 1, 'distance': 800},
    'exp3': {'aula': 1, 'gym': 1, 'spa': 1, 'kolam': 2, 'distance': 150},
    'exp4': {'aula': 0, 'gym': 0, 'spa': 0, 'kolam': 0, 'distance': 1200},
    'exp5': {'aula': 1, 'gym': 1, 'spa': 0, 'kolam': 0, 'distance': 600},
    'exp6': {'aula': 2, 'gym': 2, 'spa': 1, 'kolam': 1, 'distance': 300},
    'pop1': {'aula': 1, 'gym': 0, 'spa': 1, 'kolam': 1, 'distance': 400},
    'pop2': {'aula': 1, 'gym': 1, 'spa': 0, 'kolam': 0, 'distance': 600},
    'pop3': {'aula': 0, 'gym': 0, 'spa': 0, 'kolam': 0, 'distance': 1200},
    'nearby1': {'aula': 1, 'gym': 0, 'spa': 1, 'kolam': 1, 'distance': 400},
    'nearby2': {'aula': 0, 'gym': 0, 'spa': 0, 'kolam': 0, 'distance': 1200},
    'nearby3': {'aula': 0, 'gym': 0, 'spa': 1, 'kolam': 0, 'distance': 950},
    'nearby4': {'aula': 1, 'gym': 1, 'spa': 0, 'kolam': 0, 'distance': 600},
  };

  bool _matchesFilter(String hotelId, int price, Map<String, dynamic>? filters) {
    if (filters == null) return true;

    // 1. Price check
    final RangeValues? priceRange = filters['priceRange'] as RangeValues?;
    if (priceRange != null) {
      if (price < priceRange.start || price > priceRange.end) {
        return false;
      }
    }

    final hotelFeatures = _mockHotelFeatures[hotelId] ?? {
      'aula': 0,
      'gym': 0,
      'spa': 0,
      'kolam': 0,
      'distance': 1000,
    };

    // 2. Distance check
    final double? distanceFilter = filters['distance'] as double?;
    if (distanceFilter != null && distanceFilter > 0) {
      final hotelDist = (hotelFeatures['distance'] ?? 1000).toDouble();
      if (hotelDist > distanceFilter) {
        return false;
      }
    }

    // 3. Features check
    final Map<String, dynamic>? featuresFilter = filters['features'] as Map<String, dynamic>?;
    if (featuresFilter != null) {
      for (final entry in featuresFilter.entries) {
        final valStr = entry.value as String? ?? '';
        if (valStr.isNotEmpty) {
          final reqVal = int.tryParse(valStr) ?? 0;
          if (reqVal > 0) {
            final hasVal = hotelFeatures[entry.key] ?? 0;
            if (hasVal < reqVal) {
              return false;
            }
          }
        }
      }
    }

    return true;
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _determinePosition();
    
    // Load favorites from API
    Future.microtask(() {
      if (mounted) {
        Provider.of<FavoriteService>(context, listen: false).loadFavorites();
      }
    });
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _loadHotels();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _loadHotels();
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      _loadHotels();
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium);
      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    } catch (e) {
      debugPrint("Failed to get position: $e");
    }
    
    // Call API after determining position (or failing to)
    _loadHotels();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadHotels() async {
    
    // Parse filter details
    String? search = _searchQuery.isNotEmpty ? _searchQuery : null;
    double? distance;
    double? minPrice;
    double? maxPrice;
    int? aula;
    int? gym;
    int? spa;
    int? kolam;

    if (_activeFilters != null) {
      final RangeValues? priceRange = _activeFilters!['priceRange'] as RangeValues?;
      if (priceRange != null) {
        minPrice = priceRange.start;
        maxPrice = priceRange.end;
      }
      distance = _activeFilters!['distance'] as double?;
      
      final Map<String, dynamic>? features = _activeFilters!['features'] as Map<String, dynamic>?;
      if (features != null) {
        aula = int.tryParse(features['aula'] as String? ?? '');
        gym = int.tryParse(features['gym'] as String? ?? '');
        spa = int.tryParse(features['spa'] as String? ?? '');
        kolam = int.tryParse(features['kolam'] as String? ?? '');
      }
    }

    try {
      final dbHotels = await ApiService.fetchHotels(
        search: search,
        distance: distance,
        minPrice: minPrice,
        maxPrice: maxPrice,
        aula: aula,
        gym: gym,
        spa: spa,
        kolam: kolam,
        userLat: _currentPosition?.latitude,
        userLng: _currentPosition?.longitude,
      );

      if (dbHotels.isNotEmpty) {
        final normalized = dbHotels.map((h) {
          final copy = Map<String, dynamic>.from(h);
          copy['imageUrl'] = h['image_url'] ?? h['imageUrl'] ?? 'assets/images/hotel1.jpg';
          return copy;
        }).toList();

        setState(() {
          _hotels = normalized;
        });
        return;
      } else {
        setState(() {
          _hotels = [];
        });
        return;
      }
    } catch (e) {
      debugPrint('Failed to load hotels in home page: $e');
      setState(() {
        _hotels = [];
      });
    }
  }

  List<Map<String, dynamic>> get _filteredPopularHotels {
    final pop = _hotels.where((hotel) => (hotel['rating'] as num? ?? 0) >= 4.5).toList();
    pop.sort((a, b) => (b['rating'] as num).compareTo(a['rating'] as num));
    return pop;
  }

  List<Map<String, dynamic>> get _filteredNearbyHotels {
    final List<Map<String, dynamic>> nearby = List.from(_hotels);
    
    if (_currentPosition != null) {
      for (var hotel in nearby) {
        if (hotel['latitude'] != null && hotel['longitude'] != null) {
          double dist = Geolocator.distanceBetween(
            _currentPosition!.latitude, 
            _currentPosition!.longitude,
            (hotel['latitude'] as num).toDouble(),
            (hotel['longitude'] as num).toDouble()
          );
          hotel['calculated_distance'] = dist;
        } else {
          hotel['calculated_distance'] = double.infinity;
        }
      }
      nearby.sort((a, b) => (a['calculated_distance'] as double).compareTo(b['calculated_distance'] as double));
    } else {
      nearby.sort((a, b) => (a['distance'] as num? ?? 1000).compareTo(b['distance'] as num? ?? 1000));
    }
    
    return nearby;
  }

  List<Map<String, dynamic>> get _searchResults {
    if (_searchQuery.isEmpty) return [];
    final query = _searchQuery.toLowerCase();
    return _hotels
        .where((hotel) => (hotel['name'] as String).toLowerCase().contains(query))
        .toList();
  }

  String _formatPrice(int price) {
    final priceStr = price.toString();
    final buffer = StringBuffer();
    int count = 0;

    for (int i = priceStr.length - 1; i >= 0; i--) {
      buffer.write(priceStr[i]);
      count++;
      if (count == 3 && i != 0) {
        buffer.write('.');
        count = 0;
      }
    }

    return 'Rp. ${buffer.toString().split('').reversed.join()}';
  }

  // Navigasi ke halaman detail hotel
  void _navigateToHotelDetail(BuildContext context, Map<String, dynamic> hotel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HotelDetailPage(hotel: hotel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displaySource = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!.trim()
        : (user?.email?.trim() ?? 'Pengguna');
    final initial = displaySource.substring(0, 1).toUpperCase();
    final photoUrl = user?.photoURL;

    return Container(
      color: Colors.white,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar with bell and profile
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NotificationPage(),
                          ),
                        );
                      },
                      child: Icon(
                        Icons.notifications_outlined,
                        size: 24,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProfilePage(),
                          ),
                        ).then((_) => setState(() {}));
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 2,
                          ),
                        ),
                        child: ClipOval(
                          child: (photoUrl != null && photoUrl.isNotEmpty)
                              ? Image.network(
                                  photoUrl,
                                  width: 36,
                                  height: 36,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return _buildGmailStyleAvatar(initial);
                                  },
                                )
                              : _buildGmailStyleAvatar(initial),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Temukan Hotel\nImpianmu!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade900,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Search bar and filter button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(150, 0, 0, 0),
                              blurRadius: 3,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                            _loadHotels();
                          },
                          decoration: InputDecoration(
                            hintText: 'Cari Tempat',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.grey.shade600,
                              size: 20,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () async {
                        final result = await Navigator.push<Map<String, dynamic>>(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FilterPage(),
                          ),
                        );
                        if (result != null) {
                          setState(() {
                            _activeFilters = result;
                          });
                          _loadHotels();
                        }
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: MyApp.primaryBlue,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(150, 0, 0, 0),
                              blurRadius: 3,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(Icons.tune, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),

              if (_searchQuery.isNotEmpty) ...[
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Hasil Pencarian',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade900,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Consumer<FavoriteService>(
                  builder: (context, favoriteService, child) {
                    final results = _searchResults;
                    if (results.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Tidak ada hotel dengan nama "$_searchQuery".',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (context, index) {
                        final hotel = results[index];
                        final isFavorite = favoriteService.isFavorite(hotel['id'] as String);

                        return _SearchResultCard(
                          context: context,
                          hotel: hotel,
                          isFavorite: isFavorite,
                          formatPrice: _formatPrice,
                          onToggleFavorite: () {
                            _handleFavoriteToggle(
                              favoriteService,
                              hotel,
                              isFavorite,
                            );
                          },
                        );
                      },
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemCount: results.length,
                    );
                  },
                ),
              ],

              const SizedBox(height: 24),

              // Hotel Populer Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Hotel Populer',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade900,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Hotel Populer Cards (Horizontal Scroll)
              Consumer<FavoriteService>(
                builder: (context, favoriteService, child) {
                  final list = _filteredPopularHotels;
                  if (list.isEmpty) {
                    return const SizedBox(
                      height: 240,
                      child: Center(
                        child: Text(
                          'Tidak ada hotel populer yang sesuai filter.',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ),
                    );
                  }
                  return SizedBox(
                    height: 240,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final hotel = list[index];
                        final isFavorite = favoriteService.isFavorite(hotel['id'] as String);
                        return _buildPopularHotelCard(
                          context: context,
                          hotel: hotel,
                          isFavorite: isFavorite,
                          onFavoriteToggle: () {
                            _handleFavoriteToggle(
                              favoriteService,
                              hotel,
                              isFavorite,
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Hotel Terdekat Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Hotel Terdekat',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade900,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Hotel Terdekat Cards (Horizontal Scroll)
              Consumer<FavoriteService>(
                builder: (context, favoriteService, child) {
                  final list = _filteredNearbyHotels;
                  if (list.isEmpty) {
                    return const SizedBox(
                      height: 110,
                      child: Center(
                        child: Text(
                          'Tidak ada hotel terdekat yang sesuai filter.',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ),
                    );
                  }
                  return SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final hotel = list[index];
                        final isFavorite = favoriteService.isFavorite(hotel['id'] as String);

                        return _buildNearbyHotelCard(
                          context: context,
                          hotel: hotel,
                          isFavorite: isFavorite,
                          formatPrice: _formatPrice,
                          onFavoriteToggle: () => _handleFavoriteToggle(
                            favoriteService,
                            hotel,
                            isFavorite,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 130), // Increased space for bottom nav
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGmailStyleAvatar(String initial) {
    return Container(
      color: const Color(0xFF1565C0),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildHotelImage(String imageUrl, {double? width, double? height, BoxFit fit = BoxFit.cover, double iconSize = 40}) {
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade300,
            child: Icon(
              Icons.hotel,
              size: iconSize,
              color: Colors.grey.shade400,
            ),
          );
        },
      );
    } else {
      return Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade300,
            child: Icon(
              Icons.hotel,
              size: iconSize,
              color: Colors.grey.shade400,
            ),
          );
        },
      );
    }
  }

  void _handleFavoriteToggle(
    FavoriteService favoriteService,
    Map<String, dynamic> hotel,
    bool isFavorite,
  ) {
    final hotelId = hotel['id'] as String;
    final name = hotel['name'] as String;
    final location = hotel['location'] as String;
    final rating = (hotel['rating'] as num?)?.toDouble() ?? 4.0;
    final price = (hotel['price'] as num?)?.toInt() ?? 1000000;
    final imageUrl = hotel['imageUrl'] as String? ?? 'assets/images/hotel1.jpg';

    if (isFavorite) {
      favoriteService.removeFavorite(hotelId);
    } else {
      favoriteService.addFavorite(
        FavoriteItem(
          id: hotelId,
          name: name,
          location: location,
          rating: rating,
          price: price,
          imageUrl: imageUrl,
        ),
      );
    }
  }

  Widget _buildPopularHotelCard({
    required BuildContext context,
    required Map<String, dynamic> hotel,
    required bool isFavorite,
    required VoidCallback onFavoriteToggle,
  }) {
    final name = hotel['name'] as String? ?? '';
    final location = hotel['location'] as String? ?? '';
    final rating = (hotel['rating'] as num?)?.toDouble() ?? 4.0;
    final imageUrl = hotel['imageUrl'] as String? ?? 'assets/images/hotel1.jpg';

    return GestureDetector(
      onTap: () => _navigateToHotelDetail(context, hotel),
      child: Container(
        width: 240,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300.withOpacity(0.4),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Hotel Image
              Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.grey.shade300,
                child: _buildHotelImage(imageUrl, iconSize: 60),
              ),
              // Gradient overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                    ),
                  ),
                ),
              ),
              // Content overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 3),
                          Text(
                            rating.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Colors.white.withOpacity(0.9),
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            location,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onFavoriteToggle,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.favorite,
                      color: isFavorite ? Colors.redAccent : Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNearbyHotelCard({
    required BuildContext context,
    required Map<String, dynamic> hotel,
    required bool isFavorite,
    required String Function(int) formatPrice,
    required VoidCallback onFavoriteToggle,
  }) {
    final name = hotel['name'] as String? ?? '';
    final price = (hotel['price'] as num?)?.toInt() ?? 1000000;
    final imageUrl = hotel['imageUrl'] as String? ?? 'assets/images/hotel1.jpg';

    return GestureDetector(
      onTap: () => _navigateToHotelDetail(context, hotel),
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          color: MyApp.primaryBlue,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: MyApp.primaryBlue.withOpacity(0.25),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail Image
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 84,
                  height: 84,
                  color: Colors.grey.shade300,
                  child: _buildHotelImage(imageUrl, iconSize: 30),
                ),
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatPrice(price),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Heart Icon (clickable)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onFavoriteToggle,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.favorite,
                    key: ValueKey<bool>(isFavorite),
                    color: isFavorite ? Colors.red.shade400 : Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  final BuildContext context;
  final Map<String, dynamic> hotel;
  final bool isFavorite;
  final String Function(int) formatPrice;
  final VoidCallback onToggleFavorite;

  const _SearchResultCard({
    required this.context,
    required this.hotel,
    required this.isFavorite,
    required this.formatPrice,
    required this.onToggleFavorite,
  });

  void _navigateToHotelDetail() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HotelDetailPage(hotel: hotel),
      ),
    );
  }

  Widget _buildHotelImage(String imageUrl, {double? width, double? height, BoxFit fit = BoxFit.cover, double iconSize = 40}) {
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade300,
            child: Icon(
              Icons.hotel,
              size: iconSize,
              color: Colors.grey.shade400,
            ),
          );
        },
      );
    } else {
      return Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade300,
            child: Icon(
              Icons.hotel,
              size: iconSize,
              color: Colors.grey.shade400,
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = hotel['name'] as String? ?? '';
    final location = hotel['location'] as String? ?? '';
    final rating = (hotel['rating'] as num?)?.toDouble() ?? 4.0;
    final price = (hotel['price'] as num?)?.toInt() ?? 1000000;
    final imageUrl = hotel['imageUrl'] as String? ?? 'assets/images/hotel1.jpg';

    return GestureDetector(
      onTap: _navigateToHotelDetail,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: Container(
                width: 80,
                height: 90,
                color: Colors.grey.shade200,
                child: _buildHotelImage(imageUrl, iconSize: 30),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Colors.grey.shade500,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            location,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.amber.shade600,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          rating.toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatPrice(price),
                          style: TextStyle(
                            color: MyApp.primaryBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: onToggleFavorite,
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
