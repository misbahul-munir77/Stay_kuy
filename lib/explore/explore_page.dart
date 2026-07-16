import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main.dart';
import '../core/api_service.dart';
import '../favorite/favorite_service.dart';
import '../favorite/favorite_item.dart';
import '../notification/notification_page.dart';
import '../hotel/hotel_detail_page.dart';
import '../filter/filter.dart';
import '../profile/profile_page.dart';
import 'package:geolocator/geolocator.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  Map<String, dynamic>? _activeFilters;
  List<Map<String, dynamic>> _hotels = [];
  bool _isHotelsLoading = true;
  late final TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _loadHotels();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadHotels() async {
    setState(() => _isHotelsLoading = true);
    
    double? userLat;
    double? userLng;

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
          // Use low/medium accuracy for fast fetching since we only need the city/area
          final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium);
          userLat = position.latitude;
          userLng = position.longitude;
        }
      }
    } catch (e) {
      debugPrint('Failed to get location for explore page: $e');
    }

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
        userLat: userLat,
        userLng: userLng,
      );

      // If we have hotels, map them and they will automatically be sorted by distance if userLat/Lng was provided
      if (dbHotels.isNotEmpty) {
        final recommended = dbHotels.map((h) {
          final copy = Map<String, dynamic>.from(h);
          copy['imageUrl'] = h['image_url'] ?? h['imageUrl'] ?? 'assets/images/hotel1.jpg';
          return copy;
        }).toList();
        setState(() {
          _hotels = recommended;
          _isHotelsLoading = false;
        });
        return;
      } else {
        setState(() {
          _hotels = [];
          _isHotelsLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('Failed to load hotels from API: $e');
      setState(() {
        _hotels = [];
        _isHotelsLoading = false;
      });
    }
  }

  // Sample hotel data
  final List<Map<String, dynamic>> _recommendedHotels = const [
    {
      'id': 'exp1',
      'name': 'StayKuy Tembung',
      'location': 'Medan, Sumatera Utara',
      'rating': 4.8,
      'price': 1800000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
    {
      'id': 'exp2',
      'name': 'StayKuy Margahayu',
      'location': 'Bandung, Jawa Barat',
      'rating': 4.9,
      'price': 2450000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
    {
      'id': 'exp3',
      'name': 'StayKuy Kute',
      'location': 'Kuta, Bali',
      'rating': 4.9,
      'price': 1900000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
    {
      'id': 'exp4',
      'name': 'StayKuy Lhokseumawe',
      'location': 'Lhokseumawe, Aceh',
      'rating': 4.9,
      'price': 1320000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
    {
      'id': 'exp5',
      'name': 'StayKuy Marelan',
      'location': 'Medan, Sumatera Utara',
      'rating': 4.7,
      'price': 1700000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
    {
      'id': 'exp6',
      'name': 'StayKuy Kelapa Gading',
      'location': 'Jakarta, DKI Jakarta',
      'rating': 4.8,
      'price': 3500000,
      'imageUrl': 'assets/images/hotel1.jpg',
    },
  ];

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
        child: Column(
          children: [
            // Top bar with bell and profile
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                      size: 22,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfilePage(),
                        ),
                      ).then((_) {
                        setState(() {});
                      });
                    },
                    child: Container(
                      width: 32,
                      height: 32,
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
                                width: 32,
                                height: 32,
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Explore',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade900,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Search bar and filter button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: const Color.fromARGB(77, 0, 0, 0), // Shadow merah tipis
                            blurRadius: 3,
                            offset: const Offset(0, 3),
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(fontSize: 14),
                        onSubmitted: (value) {
                          setState(() {
                            _searchQuery = value.trim();
                          });
                          _loadHotels();
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari Tempat',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 15,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.grey.shade600,
                            size: 18,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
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
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: MyApp.primaryBlue,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: const Color.fromARGB(77, 0, 0, 0), // Shadow merah tipis
                            blurRadius: 3,
                            offset: const Offset(0, 3),
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.tune,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Section title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Hotel yang direkomendasikan',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade900,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Hotel grid
            Expanded(
              child: _isHotelsLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Consumer<FavoriteService>(
                      builder: (context, favoriteService, child) {
                        final filteredHotels = _hotels;

                  if (filteredHotels.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tidak ada hotel yang cocok dengan filter.',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 25),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: filteredHotels.length,
                    itemBuilder: (context, index) {
                      final hotel = filteredHotels[index];
                      final hotelId = hotel['id'] as String;
                      final isFavorite = favoriteService.isFavorite(hotelId);

                      return _buildHotelCard(
                        context: context,
                        favoriteService: favoriteService,
                        hotel: hotel,
                        isFavorite: isFavorite,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotelCard({
    required BuildContext context,
    required FavoriteService favoriteService,
    required Map<String, dynamic> hotel,
    required bool isFavorite,
  }) {
    final hotelId = hotel['id'] as String;
    final name = hotel['name'] as String;
    final location = hotel['location'] as String;
    final rating = (hotel['rating'] as num?)?.toDouble() ?? 4.0;
    final price = hotel['price'] as int;
    final imageUrl = hotel['imageUrl'] as String;

    // Format price
    String formatPrice(int price) {
      String priceStr = price.toString();
      String formatted = '';
      int count = 0;

      for (int i = priceStr.length - 1; i >= 0; i--) {
        if (count == 3 && i >= 0) {
          formatted = '.$formatted';
          count = 0;
        }
        formatted = priceStr[i] + formatted;
        count++;
      }

      return 'Rp $formatted/Day';
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HotelDetailPage(hotel: hotel),
          ),
        );
      },
      child: Container(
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
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.grey.shade300,
              child: imageUrl.startsWith('http://') || imageUrl.startsWith('https://')
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade300,
                          child: Icon(
                            Icons.hotel,
                            size: 40,
                            color: Colors.grey.shade400,
                          ),
                        );
                      },
                    )
                  : Image.asset(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade300,
                          child: Icon(
                            Icons.hotel,
                            size: 40,
                            color: Colors.grey.shade400,
                          ),
                        );
                      },
                    ),
            ),

            // Price Overlay (Top Right)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  formatPrice(price),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // Content overlay (Bottom)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(10),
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
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Rating
                          Row(
                            children: [
                              Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 14,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                rating.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Hotel Name
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          // Location
                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                color: Colors.white.withOpacity(0.9),
                                size: 12,
                              ),
                              const SizedBox(width: 2),
                              Expanded(
                                child: Text(
                                  location,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 10,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    // Heart Icon
                    GestureDetector(
                      onTap: () {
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
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red.shade400 : Colors.grey.shade600,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

