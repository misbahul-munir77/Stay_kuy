import 'package:flutter/material.dart';
import '../booking/booking_page.dart';
import '../core/api_service.dart';
import 'package:intl/intl.dart';
import '../history/order_model.dart';

class AllReviewsPage extends StatelessWidget {
  final String hotelId;
  final String hotelName;
  final int price;
  final OrderModel? order;

  const AllReviewsPage({
    super.key,
    required this.hotelId,
    required this.hotelName,
    required this.price,
    this.order,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FutureBuilder<List<dynamic>>(
          future: ApiService.getHotelReviews(hotelId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final dynamicReviews = snapshot.data ?? [];
            final reviews = dynamicReviews.map((reviewData) {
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

              return _ReviewData(
                name: name,
                avatar: user['photo_url'] ?? 'assets/images/Rectangle68.png',
                rating: rating,
                date: formattedDate,
                review: reviewText,
              );
            }).toList();

            double averageRating = 0.0;
            if (reviews.isNotEmpty) {
              averageRating = reviews.fold<double>(
                0.0,
                (sum, review) => sum + review.rating,
              ) / reviews.length;
            }

            final ratingDistribution = <int, int>{
              5: reviews.where((r) => r.rating >= 4.5).length,
              4: reviews.where((r) => r.rating >= 3.5 && r.rating < 4.5).length,
              3: reviews.where((r) => r.rating >= 2.5 && r.rating < 3.5).length,
              2: reviews.where((r) => r.rating >= 1.5 && r.rating < 2.5).length,
              1: reviews.where((r) => r.rating < 1.5).length,
            };

            final totalReviews = reviews.length;
            int maxCount = 0;
            if (ratingDistribution.isNotEmpty) {
              maxCount = ratingDistribution.values.reduce((a, b) => a > b ? a : b);
            }
            if (maxCount == 0) maxCount = 1; // Prevent division by zero

            return Column(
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
                          order: order,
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
        );
      },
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
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: review.avatar.startsWith('http')
                    ? NetworkImage(review.avatar)
                    : const AssetImage('assets/images/Rectangle68.png') as ImageProvider,
                child: !review.avatar.startsWith('http')
                    ? Icon(
                        Icons.person,
                        size: 20,
                        color: Colors.grey.shade600,
                      )
                    : null,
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

