import 'package:flutter/material.dart';
import '../booking/booking_page.dart';

class AllReviewsPage extends StatelessWidget {
  final String hotelId;
  final String hotelName;
  final int price;

  const AllReviewsPage({
    super.key,
    required this.hotelId,
    required this.hotelName,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    // Sample review data
    final reviews = [
      _ReviewData(
        name: 'Stewart',
        avatar: 'assets/images/Rectangle68.png',
        rating: 5.0,
        date: '18/Maret/2025',
        review:
            'Hotel paling lengkap! Fasilitas bagus dan kamar nyaman. Cocok untuk keluarga kecil seperti kami. Pelayanan juga ramah dan responsif. Recommended!',
      ),
      _ReviewData(
        name: 'Mohamed Salah',
        avatar: 'assets/images/Rectangle68.png',
        rating: 4.0,
        date: '28/Maret/2025',
        review:
            'Saya hanya ingin bilang, ruangan gym di sini sangat mantap! semua alat tersedia, anda bisa olahraga kardio dan dengan berbagai alat di sini! saya juga suka dengan area parkir yang tidak jauh dari lobi, membuat pengunjung bisa keluar-masuk dengan mudah!',
      ),
      _ReviewData(
        name: 'Elizabeth Putri',
        avatar: 'assets/images/Rectangle68.png',
        rating: 5.0,
        date: '30/Mei/2025',
        review:
            'Luar biasa! pengalaman yang mengagumkan untuk memilih hotel ini! saya kemarin menginap selama 10 hari, dan saya benar-benar jatuh cinta. Tidak hanya fasilitas lengkap, tetapi juga premium!',
      ),
      _ReviewData(
        name: 'Ahmad Rizki',
        avatar: 'assets/images/Rectangle68.png',
        rating: 5.0,
        date: '15/April/2025',
        review:
            'Kolam renang infinity-nya sangat indah! Pemandangan dari kamar juga memukau. Sarapan pagi sangat lengkap dengan berbagai pilihan. Staff sangat membantu dan profesional.',
      ),
      _ReviewData(
        name: 'Siti Nurhaliza',
        avatar: 'assets/images/Rectangle68.png',
        rating: 4.0,
        date: '22/Mei/2025',
        review:
            'Spa treatment-nya sangat recommended! Setelah seharian jalan-jalan, spa di sini benar-benar melegakan. Ruangan juga bersih dan nyaman. Hanya saja WiFi kadang agak lambat.',
      ),
      _ReviewData(
        name: 'Budi Santoso',
        avatar: 'assets/images/Rectangle68.png',
        rating: 5.0,
        date: '10/Juni/2025',
        review:
            'Perfect untuk staycation! Lokasi strategis, dekat dengan pusat perbelanjaan. Kamar suite-nya sangat luas dengan view yang bagus. Breakfast buffet sangat beragam dan enak.',
      ),
    ];

    // Calculate average rating
    final averageRating = reviews.fold<double>(
          0.0,
          (sum, review) => sum + review.rating,
        ) /
        reviews.length;

    // Calculate rating distribution
    final ratingDistribution = <int, int>{
      5: reviews.where((r) => r.rating == 5.0).length,
      4: reviews.where((r) => r.rating == 4.0).length,
      3: reviews.where((r) => r.rating == 3.0).length,
      2: reviews.where((r) => r.rating == 2.0).length,
      1: reviews.where((r) => r.rating == 1.0).length,
    };

    final totalReviews = reviews.length;
    final maxCount = ratingDistribution.values.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Semua Ulasan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40), // Balance for back button
                ],
              ),
            ),

            // Rating Summary Section
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Average Rating
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Color.fromRGBO(255, 225, 0, 1),
                                size: 40,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                averageRating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$totalReviews Ulasan',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Rating Distribution Chart
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (int i = 5; i >= 1; i--)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      '$i',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.star,
                                      size: 14,
                                      color: Color.fromRGBO(255, 225, 0, 1),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Container(
                                        height: 8,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(4),
                                          color: Colors.grey.shade300,
                                        ),
                                        child: FractionallySizedBox(
                                          alignment: Alignment.centerLeft,
                                          widthFactor: maxCount > 0
                                              ? (ratingDistribution[i] ?? 0) /
                                                  maxCount
                                              : 0,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              color: const Color.fromRGBO(
                                                  255, 225, 0, 1),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: 20,
                                      child: Text(
                                        '${ratingDistribution[i] ?? 0}',
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade700,
                                        ),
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
                ],
              ),
            ),

            // Reviews List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: reviews.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final review = reviews[index];
                  return _buildReviewCard(review);
                },
              ),
            ),

            // Booking Button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookingPage(
                          hotelPrice: price.toDouble(),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: const Color.fromRGBO(3, 169, 244, 1),
                    ),
                    child: const Center(
                      child: Text(
                        'Booking Sekarang!',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Inter',
                          fontSize: 20,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(_ReviewData review) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: Colors.grey.shade200,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Image.asset(
                    review.avatar,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade300,
                        child: Icon(
                          Icons.person,
                          color: Colors.grey.shade600,
                          size: 30,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Name and Rating
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        // Star Rating
                        ...List.generate(5, (index) {
                          return Icon(
                            index < review.rating.toInt()
                                ? Icons.star
                                : Icons.star_border,
                            size: 16,
                            color: const Color.fromRGBO(255, 225, 0, 1),
                          );
                        }),
                        const SizedBox(width: 8),
                        Text(
                          review.date,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Review Text
          Text(
            review.review,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade800,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewData {
  final String name;
  final String avatar;
  final double rating;
  final String date;
  final String review;

  _ReviewData({
    required this.name,
    required this.avatar,
    required this.rating,
    required this.date,
    required this.review,
  });
}

