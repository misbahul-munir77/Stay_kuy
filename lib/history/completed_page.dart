import 'package:flutter/material.dart';
import 'order_model.dart';
import '../review/add_review_page.dart';
import '../booking/booking_page.dart';
import 'empty_state.dart';

import 'package:firebase_auth/firebase_auth.dart';
import '../core/api_service.dart';
import 'e_receipt_page.dart';

class CompletedPage extends StatefulWidget {
  const CompletedPage({super.key});

  @override
  State<CompletedPage> createState() => _CompletedPageState();
}

class _CompletedPageState extends State<CompletedPage> {
  List<OrderModel> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final fetched = await ApiService.fetchBookingHistory(user.uid);
        if (fetched.isNotEmpty) {
          setState(() {
            _orders = fetched.where((o) => o.status == 'Sukses' || o.status == 'Selesai').toList();
            _isLoading = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('Error loading completed orders: $e');
    }

    // Fallback list
    setState(() {
      _orders = [
        OrderModel(
          id: 'ORD-001',
          title: 'StayKuy Tembung',
          image: 'assets/images/hotel1.jpg',
          date: '10 Oktober 2025',
          status: 'Selesai',
          total: 411000,
          location: 'Tembung, Uni Emirate Arab',
          roomType: 'Suite King Bed',
          guestName: 'Rizky Adi',
          checkIn: '10 Okt 2025',
          checkOut: '12 Okt 2025',
          duration: '2 Malam',
          price: 411000,
          tax: 0,
          discount: 0,
          roomInfo: 'Kamar suite luas dengan kasur king, sarapan, dan pemandangan kota.',
        ),
        OrderModel(
          id: 'ORD-002',
          title: 'StayKuy Cirebon',
          image: 'assets/images/hotel1.jpg',
          date: '20 Oktober 2025',
          status: 'Selesai',
          total: 356000,
          location: 'Cirebon, Indonesia',
          roomType: 'Deluxe Room',
          guestName: 'Rizky Adi',
          checkIn: '20 Okt 2025',
          checkOut: '22 Okt 2025',
          duration: '2 Malam',
          price: 356000,
          tax: 0,
          discount: 0,
          roomInfo: 'Kamar nyaman dengan fasilitas lengkap dan pemandangan kota.',
        ),
      ];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF009BEB)),
        ),
      );
    }

    if (_orders.isEmpty) {
      return const EmptyState(
        title: 'Tidak Ada Yang Selesai',
        subtitle: 'Mulailah merencanakan petualangan Anda berikutnya.\nJelajahi hotel kami sekarang.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: 100, // Padding untuk navbar
      ),
      itemCount: _orders.length,
      itemBuilder: (context, index) {
        final order = _orders[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Bagian atas: gambar & info hotel
              Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: order.image.startsWith('assets/')
                          ? Image.asset(
                              order.image,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildHotelFallbackIcon();
                              },
                            )
                          : Image.network(
                              order.image,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildHotelFallbackIcon();
                              },
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 11, color: Colors.grey),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  order.location ?? '-',
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.grey),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(Icons.bed_outlined,
                                  size: 11, color: Colors.grey),
                              const SizedBox(width: 3),
                              Text(
                                order.roomType ?? '-',
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 🔹 Info waktu & durasi
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Check in
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Check in",
                          style: TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          order.checkIn ?? '-',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),

                    // Durasi di tengah
                    Column(
                      children: [
                        const Icon(Icons.nights_stay_rounded, color: Color(0xFF009BEB), size: 18),
                        const SizedBox(height: 3),
                        Text(
                          order.duration ?? '-',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),

                    // Check out
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          "Check out",
                          style: TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          order.checkOut ?? '-',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // 🔹 Total harga
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      _formatPrice(order.total),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF009BEB),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // 🔹 Tombol Aksi
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFE8F6FF),
                          side: const BorderSide(color: Color(0xFF009BEB), width: 1),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookingPage(order: order),
                            ),
                          );
                        },
                        child: const Text(
                          "Pesan Ulang",
                          style: TextStyle(
                            color: Color(0xFF009BEB),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 3,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.grey, width: 1),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddReviewPage(order: order),
                            ),
                          );
                        },
                        child: const Text(
                          "+ Ulasan",
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 3,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF009BEB),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EReceiptPage(order: order),
                            ),
                          );
                        },
                        child: const Text(
                          "Detail",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHotelFallbackIcon() {
    return Container(
      width: 60,
      height: 60,
      color: Colors.grey.shade300,
      child: Icon(
        Icons.hotel,
        size: 25,
        color: Colors.grey.shade400,
      ),
    );
  }

  String _formatPrice(double price) {
    try {
      String priceStr = price.toStringAsFixed(0);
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
      
      return 'Rp $formatted';
    } catch (e) {
      return 'Rp ${price.toStringAsFixed(0)}';
    }
  }
}


