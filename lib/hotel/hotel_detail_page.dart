import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../favorite/favorite_service.dart';
import '../booking/booking_page.dart';
import '../review/all_reviews_page.dart';
import '../core/api_service.dart';
import 'package:intl/intl.dart';
import '../history/order_model.dart';

Rclass HotelDetailPage extends StatelessWidget {
  final Map<String, dynamic> hotel;

  static const Map<String, (double, double)> hotelCoords = {
    'exp1': (3.5952, 98.6722),      // Medan Tembung
    'exp2': (-6.9175, 107.6191),    // Bandung Margahayu
    'exp3': (-8.4095, 115.1889),    // Bali Kute
    'exp4': (5.1801, 97.1507),      // Lhokseumawe
    'exp5': (3.6521, 98.6367),      // Medan Marelan
    'exp6': (-6.1519, 106.9069),    // Jakarta Kelapa Gading
    'pop1': (3.5952, 98.6722),      // Medan
    'pop2': (3.6521, 98.6367),      // Marelan
    'pop3': (5.1801, 97.1507),      // Aceh
    'nearby1': (3.5952, 98.6722),   // Medan
    'nearby2': (5.5483, 95.3238),   // Banda Aceh
    'nearby3': (3.7845, 98.6901),   // Belawan
    'nearby4': (3.6521, 98.6367),   // Marelan
  };

  const HotelDetailPage({
    super.key,
    required this.hotel,
  });

  OrderModel _buildTempOrder(Map<String, dynamic> hotel, String roomType) {
    final String hotelName = hotel['name'] as String? ?? 'StayKuy Hotel';
    final String hotelLocation = hotel['location'] as String? ?? 'Medan, Sumatera Utara';
    final String hotelImage = hotel['imageUrl'] as String? ?? 'assets/images/hotel1.jpg';
    final double hotelPriceDouble = (hotel['price'] as num? ?? 1000000).toDouble();

    return OrderModel(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      hotelId: hotel['id'] as String?,
      title: hotelName,
      date: DateFormat('dd MMM yyyy').format(DateTime.now()),
      status: 'Menunggu Pembayaran',
      total: hotelPriceDouble,
      image: hotelImage,
      location: hotelLocation,
      roomType: roomType,
      price: hotelPriceDouble,
      tax: hotelPriceDouble * 0.11,
      discount: 0.0,
      duration: '1 Malam',
      roomInfo: '1 Kamar | 2 Dewasa',
    );
  }

  // Format price dengan format Indonesia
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

    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    final name = hotel['name'] as String;
    final location = hotel['location'] as String;
    final rating = (hotel['rating'] as num?)?.toDouble() ?? 4.0;
    final price = hotel['price'] as int? ?? 1000000;
    final imageUrl = hotel['imageUrl'] as String? ?? 'assets/images/hotel1.jpg';
    
    // Sample data untuk detail hotel
    final minPrice = price;
    final maxPrice = price * 2;
    final locationParts = location.split(' | ');
    final city = locationParts.isNotEmpty ? locationParts[0] : location;
    final province = locationParts.length > 1 ? locationParts[1] : '';

    final rt = hotel['room_types'] as String? ?? 'Standard,Luxury';
    final types = rt.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final defaultTypes = types.isEmpty ? ['Standard', 'Luxury'] : types;
    
    // Gunakan static Map atau memory sederhana untuk StatelessWidget.
    // Tetapi karena ValueNotifier akan reset jika dibuild ulang dari awal (pop dan push), tidak apa-apa reset.
    // Jika hanya scroll, build() tidak dipanggil ulang terus menerus oleh ListView (ini CustomScrollView slivers, build dipanggil sekali).
    final ValueNotifier<String> selectedRoomNotifier = ValueNotifier<String>(defaultTypes.first);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<FavoriteService>(
        builder: (context, favoriteService, child) {
          return CustomScrollView(
            slivers: [
              // App Bar dengan back button
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black87),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                expandedHeight: 220,
                pinned: false,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Hero Image
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                        child: imageUrl.startsWith('http://') || imageUrl.startsWith('https://')
                            ? Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey.shade300,
                                    child: Icon(
                                      Icons.hotel,
                                      size: 60,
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
                                      size: 60,
                                      color: Colors.grey.shade400,
                                    ),
                                  );
                                },
                              ),
                      ),
                      // Gradient overlay untuk readability
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.6),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Price Overlay - sesuai desain
                      Positioned(
                        bottom: 16,
                        left: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Hotel',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.account_balance_wallet,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Rp. ${formatPrice(minPrice)} - ${formatPrice(maxPrice)}/Malam',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hotel Name, Location, Rating
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 18,
                                      color: Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        '$city, $province',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star,
                                size: 20,
                                color: Colors.amber.shade700,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Photo Gallery Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Foto',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PhotoGalleryPage(
                                    images: [imageUrl, imageUrl, imageUrl, imageUrl],
                                    initialIndex: 0,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Lihat',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.blue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 70,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          _buildPhotoThumbnail(context, imageUrl, 0, [imageUrl, imageUrl, imageUrl, imageUrl]),
                          const SizedBox(width: 8),
                          _buildPhotoThumbnail(context, imageUrl, 1, [imageUrl, imageUrl, imageUrl, imageUrl]),
                          const SizedBox(width: 8),
                          _buildPhotoThumbnail(context, imageUrl, 2, [imageUrl, imageUrl, imageUrl, imageUrl]),
                          const SizedBox(width: 8),
                          _buildPhotoThumbnail(context, imageUrl, 3, [imageUrl, imageUrl, imageUrl, imageUrl]),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Details Section (Amenities)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Text(
                        'Detail',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.0,
                        children: [
                           _buildAmenityItem(
                            icon: Icons.bed,
                            count: '400',
                            label: 'Ruang Kamar',
                          ),
                          _buildAmenityItem(
                            icon: Icons.account_balance,
                            count: (hotel['aula'] ?? 2).toString(),
                            label: 'Aula Utama',
                          ),
                          _buildAmenityItem(
                            icon: Icons.cake,
                            count: '4',
                            label: 'Cafetaria',
                          ),
                          _buildAmenityItem(
                            icon: Icons.pool,
                            count: (hotel['kolam'] ?? 8).toString(),
                            label: 'Kolam Renang',
                          ),
                          _buildAmenityItem(
                            icon: Icons.receipt_long,
                            count: '4',
                            label: 'Ruang Lobi',
                          ),
                          _buildAmenityItem(
                            icon: Icons.park,
                            count: '4',
                            label: 'Taman Hotel',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // More Facilities
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.1,
                        children: [
                          _buildAmenityItem(
                            icon: Icons.local_parking,
                            count: '4',
                            label: 'Area Parkir',
                          ),
                          _buildAmenityItem(
                            icon: Icons.spa,
                            count: (hotel['spa'] ?? 2).toString(),
                            label: 'Ruang Spa',
                          ),
                          _buildAmenityItem(
                            icon: Icons.fitness_center,
                            count: (hotel['gym'] ?? 2).toString(),
                            label: 'Ruang Gym',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Description Section
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Text(
                        'Deskripsi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'StayKuy $city adalah cabang di $province, terletak di destinasi wisata favorit, menawarkan penginapan yang nyaman dan mewah dengan sentuhan tropis yang menenangkan. Nikmati kamar-kamar luas dengan pemandangan kota metropolitan atau taman, dilengkapi fasilitas modern seperti AC, Wi-Fi gratis, TV layar datar, serta balkon pribadi.\n\n'
                        'Resor ini juga menghadirkan kolam renang infinity, kafetaria yang menyajikan hidangan lokal dan internasional, ruangan gym untuk kebugaran, serta layanan spa untuk relaksasi total. StayKuy $city adalah pilihan sempurna untuk liburan romantis, keluarga, maupun pelancong solo.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                          height: 1.6,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Contact and Reservation Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: MyApp.primaryBlue.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'StayKuy',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: MyApp.primaryBlue,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.phone,
                                      size: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '(0798) 139111',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BookingPage(
                                    order: _buildTempOrder(hotel, selectedRoomNotifier.value),
                                    hotelPrice: price.toDouble(),
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              'Reservasi',
                              style: TextStyle(
                                fontSize: 14,
                                color: MyApp.primaryBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Map Section
                    Builder(
                      builder: (context) {
                        final String hotelId = hotel['id'] as String? ?? 'exp1';
                        final double? dbLat = (hotel['latitude'] as num?)?.toDouble();
                        final double? dbLng = (hotel['longitude'] as num?)?.toDouble();
                        
                        final coords = hotelCoords[hotelId] ?? (3.5952, 98.6722);
                        final double lat = dbLat ?? coords.$1;
                        final double lon = dbLng ?? coords.$2;
                        final String mapUrl = 'https://static-maps.yandex.ru/1.x/?ll=$lon,$lat&size=600,300&z=15&l=map&pt=$lon,$lat,pm2blm';

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: GestureDetector(
                            onTap: () async {
                              final query = Uri.encodeComponent('$name, $city, $province');
                              final googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
                              try {
                                if (await canLaunchUrl(googleMapsUrl)) {
                                  await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
                                } else {
                                  throw 'Could not launch Google Maps';
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Tidak dapat membuka peta: $e'),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                }
                              }
                            },
                            child: Container(
                              height: 200,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  children: [
                                    // Background map image preview
                                    Image.network(
                                      mapUrl,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Image.asset(
                                          'assets/images/map_placeholder.png',
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey.shade200,
                                              child: const Center(
                                                child: Icon(
                                                  Icons.map,
                                                  size: 50,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                    // Map pin
                                    Align(
                                      alignment: Alignment.center,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 30,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              color: MyApp.primaryBlue,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.bed,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(4),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.1),
                                                  blurRadius: 4,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  name,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: MyApp.primaryBlue,
                                                  ),
                                                ),
                                                Text(
                                                  'Rating Tertinggi',
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                              ],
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
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Reviews Section
                    FutureBuilder<List<dynamic>>(
                      future: ApiService.getHotelReviews(hotel['id'] as String? ?? 'hotel1'),
                      builder: (context, snapshot) {
                        final reviews = snapshot.data ?? [];
                        final reviewCount = reviews.length;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Ulasan ($reviewCount)',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => AllReviewsPage(
                                            hotelId: hotel['id'] as String? ?? 'hotel1',
                                            hotelName: name,
                                            price: price,
                                            order: _buildTempOrder(hotel, selectedRoomNotifier.value),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      'Lihat Lebih Banyak',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: snapshot.connectionState == ConnectionState.waiting
                                  ? const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(20.0),
                                        child: CircularProgressIndicator(),
                                      ),
                                    )
                                  : reviews.isEmpty
                                      ? const Padding(
                                          padding: EdgeInsets.all(16.0),
                                          child: Text(
                                            'Belum ada ulasan untuk hotel ini.',
                                            style: TextStyle(color: Colors.grey),
                                          ),
                                        )
                                      : Builder(
                                          builder: (context) {
                                            final displayReviews = reviews.take(2).toList();
                                            return Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: displayReviews.map((reviewData) {
                                                final user = reviewData['user'] ?? {};
                                                final name = user['name'] ?? 'Pengguna';
                                                final rating = (reviewData['rating'] as num?)?.toDouble() ?? 5.0;
                                                final reviewText = reviewData['review_text'] ?? '';
                                                final dateStr = reviewData['created_at'] ?? '';
                                                
                                                String formattedDate = dateStr;
                                                try {
                                                  if (dateStr.isNotEmpty) {
                                                    formattedDate = DateFormat('dd/MMM/yyyy').format(DateTime.parse(dateStr));
                                                  }
                                                } catch (_) {}

                                                return Expanded(
                                                  child: Padding(
                                                    padding: EdgeInsets.only(
                                                        right: reviewData == displayReviews.last ? 0 : 12.0),
                                                    child: _buildReviewCard(
                                                      name: name,
                                                      date: formattedDate,
                                                      rating: rating,
                                                      review: reviewText,
                                                      avatarUrl: user['photo_url'],
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            );
                                          },
                                        ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Room Type Selection (Below Reviews)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tipe Kamar Tersedia',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ValueListenableBuilder<String>(
                              valueListenable: selectedRoomNotifier,
                              builder: (context, selectedRoom, child) {
                                return DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: defaultTypes.contains(selectedRoom) ? selectedRoom : defaultTypes.first,
                                    isExpanded: true,
                                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blue),
                                    items: defaultTypes.map((String value) {
                                      return DropdownMenuItem<String>(
                                        value: value,
                                        child: Text(
                                          value, 
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (newValue) {
                                      if (newValue != null) {
                                        selectedRoomNotifier.value = newValue;
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 100), // Space for button
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: MyApp.primaryBlue,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookingPage(
                  order: _buildTempOrder(hotel, selectedRoomNotifier.value),
                  hotelPrice: price.toDouble(),
                ),
              ),
            );
          },
          child: const Text(
            'Booking Sekarang!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoThumbnail(BuildContext context, String imageUrl, int index, List<String> allImages) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PhotoGalleryPage(
              images: allImages,
              initialIndex: index,
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 70,
          height: 70,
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
                        size: 24,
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
                        size: 24,
                        color: Colors.grey.shade400,
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildAmenityItem({
    required IconData icon,
    required String count,
    required String label,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 24,
          color: Colors.grey.shade700,
        ),
        const SizedBox(height: 6),
        Text(
          count,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildReviewCard({
    required String name,
    required String date,
    required double rating,
    required String review,
    String? avatarUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: avatarUrl != null && avatarUrl.startsWith('http')
                    ? NetworkImage(avatarUrl)
                    : const AssetImage('assets/images/Rectangle68.png') as ImageProvider,
                child: avatarUrl == null
                    ? Icon(
                        Icons.person,
                        size: 18,
                        color: Colors.grey.shade600,
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.star,
                    size: 14,
                    color: Colors.amber.shade700,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    rating.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class PhotoGalleryPage extends StatelessWidget {
  final List<String> images;
  final int initialIndex;

  const PhotoGalleryPage({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final PageController controller = PageController(initialPage: initialIndex);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: const Text(
          'Galeri Foto',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: PageView.builder(
        controller: controller,
        itemCount: images.length,
        itemBuilder: (context, index) {
          final img = images[index];
          return Center(
            child: InteractiveViewer(
              child: img.startsWith('assets/')
                  ? Image.asset(img, fit: BoxFit.contain)
                  : Image.network(img, fit: BoxFit.contain),
            ),
          );
        },
      ),
    );
  }
}
// Trigger Hot Reload from AI
