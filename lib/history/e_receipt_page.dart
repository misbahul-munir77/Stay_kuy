import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'order_model.dart';
import '../core/api_service.dart';


class EReceiptPage extends StatefulWidget {
  final OrderModel order;

  const EReceiptPage({super.key, required this.order});

  @override
  State<EReceiptPage> createState() => _EReceiptPageState();
}

class _EReceiptPageState extends State<EReceiptPage> {
  bool _isLoading = false;

  void _handleDownload() async {
    setState(() {
      _isLoading = true;
    });

    final url = Uri.parse('${ApiService.baseUrl}/api/bookings/${widget.order.id}/receipt');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final htmlContent = response.body;
        
        await Printing.layoutPdf(
          onLayout: (format) async => await Printing.convertHtml(
            html: htmlContent,
            format: format,
          ),
          name: 'StayKuy_Receipt_${widget.order.id}',
        );
      } else {
        throw 'Gagal memuat data dari server (status: ${response.statusCode})';
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Gagal mencetak struk: $e';
        if (e.toString().contains('TimeoutException')) {
          errorMessage = 'Timeout koneksi ke server. Pastikan IP PC Anda (${ApiService.baseUrl}) sudah benar di api_service.dart dan server backend sudah dijalankan.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 7),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text("Detail", style: TextStyle(color: Colors.black)),
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Scrollable content
                  Expanded(
                    child: SingleChildScrollView(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade300),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 🏨 Info Hotel
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: order.image.startsWith('http')
                                      ? Image.network(
                                          order.image,
                                          height: 70,
                                          width: 70,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              height: 70,
                                              width: 70,
                                              color: Colors.grey.shade300,
                                              child: Icon(
                                                Icons.hotel,
                                                size: 30,
                                                color: Colors.grey.shade400,
                                              ),
                                            );
                                          },
                                        )
                                      : Image.asset(
                                          order.image.isNotEmpty ? order.image : 'assets/images/hotel1.jpg',
                                          height: 70,
                                          width: 70,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              height: 70,
                                              width: 70,
                                              color: Colors.grey.shade300,
                                              child: Icon(
                                                Icons.hotel,
                                                size: 30,
                                                color: Colors.grey.shade400,
                                              ),
                                            );
                                          },
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on,
                                              color: Colors.grey, size: 14),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              order.location ?? "-",
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 13,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.bed,
                                              color: Colors.grey, size: 14),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              order.roomType ?? "-",
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 13,
                                              ),
                                              overflow: TextOverflow.ellipsis,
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

                            // 🕓 Check-in / Check-out
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildDateInfo("Check in", order.checkIn ?? "-"),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Column(
                                    children: [
                                      const Icon(Icons.nights_stay,
                                          color: Color(0xFF009BEB), size: 20),
                                      Text(
                                        order.duration != null && order.duration!.isNotEmpty
                                            ? order.duration!
                                            : '0 Malam',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                                _buildDateInfo("Check out", order.checkOut ?? "-", alignRight: true),
                              ],
                            ),

                            const SizedBox(height: 12),
                            const Divider(),

                            // 👥 Info Tamu
                            _infoRow("Kamar dan Tamu",
                                order.roomInfo ?? "1 Kamar | 2 Dewasa"),
                            const SizedBox(height: 4),
                            _infoRow("Info Tamu", order.guestName ?? "-"),

                            const SizedBox(height: 12),
                            const Divider(),

                            // 💰 Harga
                            _priceRow("Harga", (order.price ?? order.total).toDouble()),
                            _priceRow("PPN (11%)", (order.tax ?? 0).toDouble()),
                            _priceRow("Diskon 35%", -((order.discount ?? 0).toDouble())),
                            const Divider(),
                            _priceRow("Total", order.total.toDouble(), bold: true),

                            const SizedBox(height: 16),
                            const Divider(),

                            // 📦 Barcode
                            Center(
                              child: Container(
                                height: 70,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.black12),
                                  color: Colors.white,
                                ),
                                child: Image.asset(
                                  'assets/barcode.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      padding: const EdgeInsets.all(8),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: List.generate(50, (index) {
                                          return Container(
                                            width: 2,
                                            height: 50,
                                            margin: const EdgeInsets.symmetric(horizontal: 1),
                                            color: index % 2 == 0 
                                                ? Colors.black 
                                                : Colors.transparent,
                                          );
                                        }),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 🔘 Tombol bawah
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.popUntil(context, (route) => route.isFirst);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade200,
                            foregroundColor: Colors.black54,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text("Back"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleDownload,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF009BEB),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text("Download",
                              style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // 🔵 Overlay loading
        if (_isLoading)
          Container(
            // ignore: deprecated_member_use
            color: Colors.white.withOpacity(0.95),
            width: double.infinity,
            height: double.infinity,
            child: const Center(child: LoadingDots()),
          ),
      ],
    );
  }

  Widget _buildDateInfo(String label, String date, {bool alignRight = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            _formatDate(date),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty || dateStr == '-') return '-';
    try {
      final parsed = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(parsed);
    } catch (e) {
      if (dateStr.length >= 10) return dateStr.substring(0, 10);
      return dateStr;
    }
  }

  Widget _infoRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _priceRow(String title, double value, {bool bold = false}) {
    final bool isNegative = value < 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14)),
          Text(
            "${isNegative ? '-' : ''}${_formatPrice(value.abs())}",
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: bold
                  ? Colors.black
                  : (isNegative ? Colors.red : Colors.grey[800]),
            ),
          ),
        ],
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

// 🔵 Animasi Loading Titik
class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
          ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            double phase = (i * 0.3 + _controller.value) % 1.0;
            double scale = 0.5 + (0.5 * (1 - (phase * 2 - 1).abs()));
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              child: Transform.scale(
                scale: scale,
                child: const CircleAvatar(
                  radius: 6,
                  backgroundColor: Color(0xFF009BEB),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

