import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../history/order_model.dart';
import '../history/e_receipt_page.dart';
import '../home/home_page.dart';
import '../core/api_service.dart';
import '../notification/notification_service.dart';
import '../notification/notification_item.dart';
import '../main.dart';

const primaryColor = Color(0xFF009BEB);

class PaymentDetailPage extends StatefulWidget {
  final OrderModel order;
  final String paymentMethod;
  final String virtualAccountNumber;
  final double subtotal;
  final double tax;
  final double discount;
  final int rooms;
  final int adults;

  const PaymentDetailPage({
    super.key,
    required this.order,
    required this.paymentMethod,
    required this.virtualAccountNumber,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.rooms,
    required this.adults,
  });

  @override
  State<PaymentDetailPage> createState() => _PaymentDetailPageState();
}

class _PaymentDetailPageState extends State<PaymentDetailPage> {
  bool _isPaid = false;
  int _remainingSeconds = 360; // 6 menit = 360 detik
  late DateTime _checkInDate;
  late DateTime _checkOutDate;

  String? _midtransRedirectUrl;
  bool _isInitiatingPayment = false;
  bool _isVerifying = false;
  bool _isTimeoutHandled = false;

  @override
  void initState() {
    super.initState();
    _parseDates();
    _startTimer();
    _initiateMidtransPayment();
  }

  void _parseDates() {
    if (widget.order.checkIn != null) {
      _checkInDate = DateTime.tryParse(widget.order.checkIn!) ?? DateTime.now();
    } else {
      _checkInDate = DateTime.now();
    }
    if (widget.order.checkOut != null) {
      _checkOutDate = DateTime.tryParse(widget.order.checkOut!) ?? DateTime.now();
    } else {
      _checkOutDate = DateTime.now();
    }
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && !_isPaid) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          }
        });
        if (_remainingSeconds == 0 && !_isTimeoutHandled) {
          _isTimeoutHandled = true;
          _handlePaymentTimeout();
        } else if (!_isPaid && _remainingSeconds > 0) {
          _startTimer();
        }
      }
    });
  }

  Future<void> _handlePaymentTimeout() async {
    // Update booking status to Batal in the database
    await ApiService.updateBookingStatus(widget.order.id, 'Batal');

    if (!mounted) return;

    // Show a dialog informing the user
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.redAccent),
              SizedBox(width: 8),
              Text(
                "Waktu Habis",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const Text(
            "Waktu pembayaran Anda telah habis. Pemesanan ini dibatalkan secara otomatis.",
            style: TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // pop dialog
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const MainNavigator(initialIndex: 0)),
                  (route) => false,
                );
              },
              child: const Text(
                "Kembali ke Beranda",
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _initiateMidtransPayment() async {
    setState(() {
      _isInitiatingPayment = true;
    });

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        final paymentData = await ApiService.createPaymentToken(
          order: widget.order,
          userId: currentUser.uid,
          paymentMethod: widget.paymentMethod,
          email: currentUser.email,
          name: currentUser.displayName,
        );

        if (paymentData != null && paymentData['redirect_url'] != null) {
          setState(() {
            _midtransRedirectUrl = paymentData['redirect_url'];
          });
        }
      }
    } catch (e) {
      debugPrint('Error initiating Midtrans payment: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isInitiatingPayment = false;
        });
      }
    }
  }

  Future<void> _launchPaymentUrl() async {
    if (_midtransRedirectUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Menyiapkan gerbang pembayaran, silakan tunggu...'),
          backgroundColor: Colors.orange,
        ),
      );
      await _initiateMidtransPayment();
    }

    if (_midtransRedirectUrl != null) {
      final url = Uri.parse(_midtransRedirectUrl!);
      try {
        // Launch directly to avoid package visibility checks returning false on newer Android versions
        final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
        if (!launched) {
          throw 'Could not launch $url';
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal membuka halaman pembayaran: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _verifyPayment() async {
    setState(() {
      _isVerifying = true;
    });

    try {
      final status = await ApiService.checkPaymentStatus(widget.order.id);
      if (status == 'Sukses') {
        _handlePaymentSuccess();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Pembayaran belum diterima. Status saat ini: ${status ?? "Menunggu Pembayaran"}'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error verifying payment: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  String _formatTimer() {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    // Format: "10 Okt 2025"
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 
                    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatPrice(double price) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0)
        .format(price);
  }

  void _handlePaymentSuccess() async {
    setState(() {
      _isPaid = true;
      _remainingSeconds = 0;
    });

    final successfulOrder = OrderModel(
      id: widget.order.id,
      hotelId: widget.order.hotelId,
      title: widget.order.title,
      date: widget.order.date,
      status: 'Sukses',
      total: widget.order.total,
      image: widget.order.image,
      location: widget.order.location,
      roomType: widget.order.roomType,
      guestName: widget.order.guestName,
      roomInfo: widget.order.roomInfo,
      checkIn: widget.order.checkIn,
      checkOut: widget.order.checkOut,
      duration: widget.order.duration,
      price: widget.order.price,
      tax: widget.order.tax,
      discount: widget.order.discount,
    );

    // Save booking transaction to MySQL Database via REST API
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        await ApiService.saveBooking(
          order: successfulOrder,
          userId: currentUser.uid,
          paymentMethod: widget.paymentMethod,
        );

        // Simpan ke database agar muncul di tab Notifikasi aplikasi
        await ApiService.saveNotification(
          userId: currentUser.uid,
          title: 'Booking Berhasil!',
          body: 'Hore! Pesanan hotel ${widget.order.title} Anda telah berhasil dibayar dan dikonfirmasi.',
          type: 'booking',
        );

        // push notif
        await NotificationService.pushLocalNotification(
          title: 'Booking Berhasil!',
          body: 'Hore! Pesanan hotel ${widget.order.title} Anda telah berhasil dibayar dan dikonfirmasi.',
          type: NotificationType.bookingSuccess,
        );
        // ------------------------------------------------------------------------

        // pop up hijau
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Berhasil: Hotel ${widget.order.title} sukses dipesan!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error saving booking to MySQL: $e');
    }

    // Navigate to success screen after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentSuccessPage(
              order: successfulOrder,
              subtotal: widget.subtotal,
              tax: widget.tax,
              discount: widget.discount,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Pesanan Dan Pembayaran',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Progress Indicator
            _buildProgressIndicator(),
            // Timer
            if (!_isPaid) _buildTimer(),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Badge
                  _buildStatusBadge(),
                  const SizedBox(height: 16),
                  // Booking Summary
                  _buildBookingSummary(),
                  const SizedBox(height: 16),
                  // Price Breakdown
                  _buildPriceBreakdown(),
                  const SizedBox(height: 16),
                  // Payment Method
                  _buildMidtransPaymentCard(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildProgressStep('① Pesanan', true),
          const SizedBox(width: 8),
          _buildProgressStep('② Info Pemesan', true),
          const SizedBox(width: 8),
          _buildProgressStep('③ Pembayaran', true, isActive: true),
        ],
      ),
    );
  }

  Widget _buildProgressStep(String label, bool completed, {bool isActive = false}) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: isActive || completed ? primaryColor : Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              color: isActive ? primaryColor : Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTimer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: primaryColor,
      child: Center(
        child: Text(
          _formatTimer(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _isPaid ? Colors.green[50] : Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _isPaid ? 'Sudah dibayar' : 'Belum Dibayar',
        style: TextStyle(
          color: _isPaid ? Colors.green[700] : Colors.grey[700],
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildBookingSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryRow('Hotel', widget.order.title),
          const SizedBox(height: 12),
          _buildSummaryRow('Check in', _formatDate(_checkInDate)),
          const SizedBox(height: 12),
          _buildSummaryRow('Check out', _formatDate(_checkOutDate)),
          const SizedBox(height: 12),
          _buildSummaryRow('Kamar dan Tamu', '${widget.rooms} Kamar (${widget.order.roomType ?? "Standard"}) | ${widget.adults} Dewasa'),
          const SizedBox(height: 12),
          _buildSummaryRow('Info Tamu', widget.order.guestName ?? '-'),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceBreakdown() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPriceRow('Harga', _formatPrice(widget.subtotal)),
          const SizedBox(height: 8),
          _buildPriceRow('PPN (11%)', _formatPrice(widget.tax)),
          if (widget.discount > 0) ...[
            const SizedBox(height: 8),
            _buildPriceRow(
              'Diskon ${((widget.discount / (widget.subtotal + widget.tax)) * 100).toStringAsFixed(0)}%',
              '-${_formatPrice(widget.discount)}',
              valueColor: Colors.green,
            ),
          ],
          const Divider(height: 24),
          _buildPriceRow(
            'Total',
            _formatPrice(widget.order.total),
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: Colors.black87,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildMidtransPaymentCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Midtrans Secure Payment',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Pembayaran instan dan otomatis',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.amber[200]!),
                ),
                child: Text(
                  'SANDBOX',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber[800],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (widget.paymentMethod == "ShopeePay" && _midtransRedirectUrl != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber[200]!),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.amber[800], size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Peringatan Sandbox: ShopeePay Sandbox memerlukan aplikasi Shopee asli terinstall pada perangkat. Jika tidak terinstall, transaksi di browser akan loading terus menerus.\n\nTips: Silakan gunakan metode QRIS (yang menampilkan kode QR untuk dipindai) atau GoPay yang memiliki simulator web di browser agar lebih mudah diuji.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.amber[900],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_isInitiatingPayment)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  const SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Menyiapkan transaksi pembayaran...',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ],
              ),
            )
          else if (_midtransRedirectUrl != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Klik "Bayar Sekarang" untuk dialihkan ke gerbang pembayaran aman Midtrans Snap.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _launchPaymentUrl,
              icon: const Icon(Icons.payment, size: 20, color: Colors.white),
              label: const Text(
                'Bayar Sekarang',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isVerifying ? null : _verifyPayment,
              icon: _isVerifying
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                      ),
                    )
                  : const Icon(Icons.check_circle_outline, size: 20, color: primaryColor),
              label: Text(
                _isVerifying ? 'Memverifikasi...' : 'Saya Sudah Bayar',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: primaryColor,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: primaryColor, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red[100]!),
              ),
              child: Column(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 36),
                  const SizedBox(height: 8),
                  Text(
                    'Gagal memuat transaksi pembayaran.',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[900],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pastikan koneksi internet aktif dan silakan coba lagi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red[700],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _initiateMidtransPayment,
              icon: const Icon(Icons.refresh, size: 20),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Payment Success Page
class PaymentSuccessPage extends StatelessWidget {
  final OrderModel order;
  final double subtotal;
  final double tax;
  final double discount;

  const PaymentSuccessPage({
    super.key,
    required this.order,
    required this.subtotal,
    required this.tax,
    required this.discount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Pesanan dan Pembayaran',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            // YAY! Text
            const Text(
              'YAY!',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            // Avatar Illustration dengan gambar elemenorang51.png (tanpa bentuk lingkaran/elips)
            Image.asset(
              'assets/images/elemenorang51.png',
              width: 120,
              height: 120,
              fit: BoxFit.contain, // Menggunakan contain agar gambar tidak terpotong
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8), // Border radius kecil untuk fallback
                  ),
                  child: Icon(
                    Icons.person,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                );
              },
            ),
            const SizedBox(height: 80),
            // Success Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Checkmark Icon
                    Container(
                      width: 80,
                      height: 100,
                      decoration: const BoxDecoration(
                        color: primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                    const SizedBox(height: 60),
                    const Text(
                      'Pembayaran Sukses!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Pemesanan hotel anda selesai. Pesan konfirmasi telah dikirim ke email anda.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 115),
                    // Action Buttons - dipindahkan ke dalam container
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (context) => const MainNavigator()),
                                (route) => false,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Ke Beranda',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 30),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EReceiptPage(
                                    order: order,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'E-Receipt',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

