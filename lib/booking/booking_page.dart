import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import '../history/order_model.dart';
import 'payment_detail_page.dart';

// Import helper functions from table_calendar
bool isSameDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) return false;
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// ============================================================================
///  BOOKING PAGE
/// ============================================================================

const primaryColor = Color(0xFF009BEB);
const textGrey = Color(0xFF757575);

class BookingPage extends StatefulWidget {
  final OrderModel? order;
  final double? hotelPrice; // Harga asli hotel (tanpa pajak)

  const BookingPage({super.key, this.order, this.hotelPrice});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? checkIn;
  DateTime? checkOut;
  int rooms = 1;
  int adults = 2;
  int children = 0;
  String roomType = 'Standard';
  List<String> requests = [];
  bool hasSelectedRoomGuest = false;
  int currentStep = 1;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool _attemptedInfoSubmit = false;
  String _selectedPaymentMethod = "Mandiri Virtual Account";
  int? _selectedPromoIndex;

  final List<_PromoOption> _promoOptions = const [
    _PromoOption(
      title: "Rp50.000 Diskon",
      description: "Berlaku sampai 31 Desember 2025",
      discountPercent: 0.05,
    ),
    _PromoOption(
      title: "15% Uang Kembali",
      description: "Masuk saldo dalam 3 hari kerja",
      discountPercent: 0.15,
    ),
    _PromoOption(
      title: "35% Diskon",
      description: "Berlaku pakai 31 Desember 2025",
      discountPercent: 0.35,
    ),
    _PromoOption(
      title: "15% Diskon",
      description: "Promo akhir pekan",
      discountPercent: 0.15,
    ),
  ];

  final Map<String, _PaymentMethodDetail> _paymentDetails =
      <String, _PaymentMethodDetail>{
    "Mandiri Virtual Account": _PaymentMethodDetail(
      methodName: "Mandiri Virtual Account",
      subtitle: "Konfirmasi Pembayaran Otomatis",
      displayNumber: "8975 0001 00001",
      copyNumber: "8975000100001",
      icon: Icons.account_balance,
      accentColor: const Color(0xFF0056A3),
    ),
    "Dana": _PaymentMethodDetail(
      methodName: "Dana",
      subtitle: "Dompet Digital DANA",
      displayNumber: "DANA Instant Checkout",
      copyNumber: "DANA",
      icon: Icons.account_balance_wallet,
      accentColor: const Color(0xFF118EEA),
    ),
    "GoPay": _PaymentMethodDetail(
      methodName: "GoPay",
      subtitle: "Dompet Digital GoPay",
      displayNumber: "GoPay Instant Checkout",
      copyNumber: "GoPay",
      icon: Icons.qr_code,
      accentColor: const Color(0xFF00AED6),
    ),
    "ShopeePay": _PaymentMethodDetail(
      methodName: "ShopeePay",
      subtitle: "Dompet Digital ShopeePay",
      displayNumber: "ShopeePay Instant Checkout",
      copyNumber: "ShopeePay",
      icon: Icons.payment,
      accentColor: const Color(0xFFEE4D2D),
    ),
    "QRIS": _PaymentMethodDetail(
      methodName: "QRIS",
      subtitle: "Pindai Kode QRIS",
      displayNumber: "QRIS Dynamic Checkout",
      copyNumber: "QRIS",
      icon: Icons.qr_code_scanner,
      accentColor: const Color(0xFFE52C27),
    ),
  };

  _PaymentMethodDetail _currentPaymentDetail() {
    return _paymentDetails[_selectedPaymentMethod] ??
        _paymentDetails.values.first;
  }

  @override
  void initState() {
    super.initState();
    if (widget.order?.roomType != null && widget.order!.roomType!.isNotEmpty) {
      roomType = widget.order!.roomType!;
    }
    if (widget.order != null) {
      final o = widget.order!;
      if (o.checkIn != null && o.checkIn!.isNotEmpty) {
        try {
          checkIn = DateTime.tryParse(o.checkIn!);
        } catch (e) {
          checkIn = null;
        }
      }
      if (o.checkOut != null && o.checkOut!.isNotEmpty) {
        try {
          checkOut = DateTime.tryParse(o.checkOut!);
        } catch (e) {
          checkOut = null;
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String _formatPrice(double price) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return 'Rp${formatter.format(price.toInt())}';
  }

  String formatDate(DateTime? d) {
    if (d == null) return 'Pilih tanggal';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}';
  }

  Future<void> _openDatePicker() async {
    try {
      if (!mounted) return;
      
      final result = await showModalBottomSheet<Map<String, DateTime?>>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) => _SelectDateSheet(
          initialCheckIn: checkIn,
          initialCheckOut: checkOut,
        ),
      );

      if (result != null && mounted) {
        setState(() {
          checkIn = result['checkIn'];
          checkOut = result['checkOut'];
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _openRoomGuestPicker() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _RoomGuestSheet(
        rooms: rooms,
        adults: adults,
        children: children,
      ),
    );

    if (result != null) {
      setState(() {
        hasSelectedRoomGuest = true;
        rooms = result['rooms'] ?? rooms;
        adults = result['adults'] ?? adults;
        children = result['children'] ?? children;
      });
    }
  }

  Future<void> _openRequestSheet() async {
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _RequestSheet(requests: requests),
    );

    if (result != null) {
      setState(() => requests = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Booking and Payment",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600, fontSize: 16),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () {
            if (currentStep > 1) {
              setState(() {
                currentStep--;
                _attemptedInfoSubmit = false;
              });
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 12),
              _buildProgressIndicator(),
              const SizedBox(height: 16),
              if (currentStep == 1)
                _buildBookingForm(order)
              else if (currentStep == 2)
                _buildInfoForm()
              else
                _buildPaymentForm(order),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: _buildPrimaryButton(),
      ),
    );
  }

  // ──────────────────────────────
  // WIDGET HELPERS
  // ──────────────────────────────

  Widget _buildProgressIndicator() {
    final steps = <({int step, String label})>[
      (step: 1, label: 'Pesanan'),
      (step: 2, label: 'Info Pemesan'),
      (step: 3, label: 'Pembayaran'),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          // Gunakan Expanded untuk step yang tidak aktif, dan tidak wrap untuk step aktif
          if (steps[i].step == currentStep)
            _buildStepItem(
              step: steps[i].step,
              label: steps[i].label,
              isActive: true,
            )
          else
            Flexible(
              child: _buildStepItem(
                step: steps[i].step,
                label: steps[i].label,
                isActive: false,
              ),
            ),
          if (i != steps.length - 1)
            Container(
              width: 20,
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color:
                  currentStep > steps[i].step ? primaryColor : Colors.grey[300],
            ),
        ],
      ],
    );
  }

  Widget _buildStepItem({
    required int step,
    required String label,
    required bool isActive,
  }) {
    final isCurrentStep = step == currentStep;
    final isCompleted = step < currentStep;
    final Color bgColor = isCurrentStep
        ? primaryColor
        : isCompleted
            ? primaryColor.withOpacity(0.4)
            : Colors.grey[300]!;
    final Color textColor =
        isCurrentStep || isCompleted ? Colors.white : Colors.black54;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$step',
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        // Jika aktif, tampilkan penuh tanpa Flexible. Jika tidak aktif, gunakan Flexible dengan ellipsis
        if (isActive)
          Text(
            label,
            style: TextStyle(
              color: isCurrentStep || isCompleted ? primaryColor : textGrey,
              fontSize: 11,
              fontWeight: isCurrentStep ? FontWeight.w600 : FontWeight.w500,
            ),
          )
        else
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: isCurrentStep || isCompleted ? primaryColor : textGrey,
                fontSize: 11,
                fontWeight: isCurrentStep ? FontWeight.w600 : FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
      ],
    );
  }

  Widget _buildBookingForm(OrderModel? order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hotel card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: (order?.image ?? 'assets/images/hotel1.jpg').startsWith('http')
                    ? Image.network(
                        order?.image ?? 'assets/images/hotel1.jpg',
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 90,
                            height: 90,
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
                        order?.image ?? 'assets/images/hotel1.jpg',
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 90,
                            height: 90,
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order?.title ?? "StayKuy Tembung",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: Colors.grey, size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            order?.location ?? "Tembung, Uni Emirate Arab",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.door_front_door_outlined,
                            color: Colors.grey, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          order?.roomType ?? "Suite King Bed",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: _formatPrice(
                                    (widget.hotelPrice ?? 500000).toDouble()),
                                style: const TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const TextSpan(
                                text: "/malam",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.normal,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: const [
                            Icon(Icons.star, color: Colors.amber, size: 16),
                            SizedBox(width: 2),
                            Text(
                              "4.5",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Check in and Check out
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Labels
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Check in",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    "Check out",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Input fields
            Row(
              children: [
                Expanded(
                  child: _inputField(
                    value: formatDate(checkIn),
                    icon: Icons.calendar_today_outlined,
                    onTap: _openDatePicker,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _inputField(
                    value: formatDate(checkOut),
                    icon: Icons.calendar_today_outlined,
                    onTap: _openDatePicker,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Kamar dan Tamu
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Kamar dan Tamu",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            _inputField(
              value: !hasSelectedRoomGuest
                  ? "Pilih kamar dan tamu"
                  : "$rooms Kamar | $adults Dewasa",
              icon: Icons.person_outline,
              onTap: _openRoomGuestPicker,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Tipe Kamar
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Tipe Kamar",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(20),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: roomType,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: primaryColor),
                  items: ['Standard', 'Luxury'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Row(
                        children: [
                          Icon(
                            value == 'Luxury' ? Icons.star_rounded : Icons.hotel,
                            size: 18,
                            color: value == 'Luxury' ? Colors.amber : Colors.grey[600],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            value,
                            style: const TextStyle(fontSize: 13, color: Colors.black87),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    if (newValue != null) {
                      setState(() => roomType = newValue);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Tambahan permintaan
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Tambahan permintaan",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            _inputField(
              value: requests.isEmpty ? "Tambah permintaan" : requests.join(', '),
              icon: Icons.list_alt,
              onTap: _openRequestSheet,
              showPlusIcon: true,
            ),
          ],
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildInfoForm() {
    final nameError = _attemptedInfoSubmit && _nameController.text.trim().isEmpty
        ? "Masukkan nama"
        : null;
    final emailValue = _emailController.text.trim();
    String? emailError;
    if (_attemptedInfoSubmit) {
      if (emailValue.isEmpty) {
        emailError = "Masukkan email";
      } else if (!_isValidEmail(emailValue)) {
        emailError = "Masukkan email yang valid";
      }
    }
    final phoneValue = _phoneController.text.trim();
    String? phoneError;
    if (_attemptedInfoSubmit) {
      if (phoneValue.isEmpty) {
        phoneError = "Masukkan nomor telepon";
      } else if (!_isValidIndonesianPhoneNumber(phoneValue)) {
        phoneError = "Nomor telepon Indonesia tidak valid (cth: 08123456789)";
      }
    }

    InputDecoration _decoration({
      required String hint,
      required IconData icon,
      String? errorText,
    }) {
      return InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey[600], size: 20),
        filled: true,
        fillColor: Colors.white,
        errorText: errorText,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(
            color: errorText != null ? Colors.redAccent : Colors.grey[300]!,
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(
            color: errorText != null ? Colors.redAccent : primaryColor,
            width: 1.3,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.3),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Pesanan dan Pembayaran",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Nama",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              onChanged: (_) => setState(() {}),
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              decoration: _decoration(
                hint: "Masukkan nama",
                icon: Icons.person_outline,
                errorText: nameError,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Email",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _emailController,
              onChanged: (_) => setState(() {}),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: _decoration(
                hint: "Masukkan email",
                icon: Icons.email_outlined,
                errorText: emailError,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Nomor Telepon",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _phoneController,
              onChanged: (_) => setState(() {}),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              decoration: _decoration(
                hint: "Masukkan nomor telepon",
                icon: Icons.phone_outlined,
                errorText: phoneError,
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildPrimaryButton() {
    final bool isBookingReady = _isBookingStepComplete();
    final bool isInfoReady = _isInfoStepValid();
    final bool isPaymentReady = _selectedPaymentMethod.isNotEmpty;
    final bool isEnabled = currentStep == 1
        ? isBookingReady
        : currentStep == 2
            ? isInfoReady
            : isPaymentReady;

    final label = currentStep == 3 ? "Pesan" : "Selanjutnya";

    return ElevatedButton(
      onPressed: _handlePrimaryAction,
      style: ElevatedButton.styleFrom(
        backgroundColor: isEnabled ? primaryColor : Colors.grey[200],
        foregroundColor: isEnabled ? Colors.white : Colors.grey[700],
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: isEnabled ? Colors.white : Colors.black54,
        ),
      ),
    );
  }

  void _handlePrimaryAction() {
    if (currentStep == 1) {
      if (_isBookingStepComplete()) {
        setState(() {
          currentStep = 2;
          _attemptedInfoSubmit = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lengkapi tanggal dan tamu terlebih dahulu")),
        );
      }
      return;
    }

    if (currentStep == 2) {
      setState(() => _attemptedInfoSubmit = true);

      if (_isInfoStepValid()) {
        setState(() {
          currentStep = 3;
        });
      }
      return;
    }

    // Navigate to payment detail page when "Pesan" is clicked
    final order = _buildCurrentOrder();
    final paymentDetail = _currentPaymentDetail();
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentDetailPage(
          order: order,
          paymentMethod: _selectedPaymentMethod,
          virtualAccountNumber: paymentDetail.displayNumber,
          subtotal: _subtotalPrice(),
          tax: _taxAmount(),
          discount: _discountAmount(),
          rooms: rooms,
          adults: adults,
        ),
      ),
    );
  }

  bool _isBookingStepComplete() {
    return checkIn != null && checkOut != null && hasSelectedRoomGuest;
  }

  bool _isInfoStepValid() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();

    return name.isNotEmpty && _isValidEmail(email) && _isValidIndonesianPhoneNumber(phone);
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
        r"^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$");
    return emailRegex.hasMatch(email);
  }

  bool _isValidIndonesianPhoneNumber(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    final indonesianPhoneRegex = RegExp(r'^(08|\+?628)\d{8,11}$');
    return indonesianPhoneRegex.hasMatch(cleaned);
  }

  int _stayNights() {
    if (checkIn == null || checkOut == null) return 1;
    final diff = checkOut!.difference(checkIn!).inDays;
    return diff <= 0 ? 1 : diff;
  }

  double _baseRoomPrice() {
    final base = (widget.hotelPrice ?? 500000).toDouble();
    // Luxury dikenakan harga +50% dari Standard
    if (roomType == 'Luxury') return base * 1.5;
    return base;
  }

  double _subtotalPrice() {
    return _baseRoomPrice() * _stayNights();
  }

  double _taxAmount() {
    return _subtotalPrice() * 0.11;
  }

  double _discountAmount() {
    if (_selectedPromoIndex == null) return 0;
    final percent = _promoOptions[_selectedPromoIndex!].discountPercent;
    return (_subtotalPrice() + _taxAmount()) * percent;
  }

  double _grandTotal() {
    return (_subtotalPrice() + _taxAmount()) - _discountAmount();
  }

  OrderModel _buildCurrentOrder() {
    final baseOrder = widget.order;
    final now = DateTime.now();
    final guestName = _nameController.text.trim();

    return OrderModel(
      id: 'ORD-${now.millisecondsSinceEpoch}',
      hotelId: baseOrder?.hotelId,
      title: baseOrder?.title ?? "Staykuy Tembung",
      date: DateFormat('dd MMM yyyy, HH:mm').format(now),
      status: "Sukses",
      total: _grandTotal(),
      image: baseOrder?.image ?? 'assets/images/hotel1.jpg',
      location: baseOrder?.location ?? "Tembung, Uni Emirate Arab",
      roomType: roomType,
      guestName: guestName.isNotEmpty ? guestName : baseOrder?.guestName,
      roomInfo: "$rooms Kamar | $adults Dewasa",
      checkIn: checkIn != null
          ? checkIn!.toIso8601String()
          : baseOrder?.checkIn,
      checkOut: checkOut != null
          ? checkOut!.toIso8601String()
          : baseOrder?.checkOut,
      duration: "${_stayNights()} Malam",
      price: _subtotalPrice(),
      tax: _taxAmount(),
      discount: _discountAmount(),
    );
  }

  Widget _buildPaymentForm(OrderModel? order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPaymentSummaryCard(order),
        const SizedBox(height: 16),
        _buildPaymentMethodTile(),
        const SizedBox(height: 12),
        _buildPromoTile(),
        const SizedBox(height: 16),
        _buildVirtualAccountCard(),
        const SizedBox(height: 16),
        _buildPriceBreakdown(),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildPaymentSummaryCard(OrderModel? order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: (order?.image ?? 'assets/images/hotel1.jpg').startsWith('http')
                    ? Image.network(
                        order?.image ?? 'assets/images/hotel1.jpg',
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 90,
                          height: 90,
                          color: Colors.grey[200],
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image),
                        ),
                      )
                    : Image.asset(
                        order?.image ?? 'assets/images/hotel1.jpg',
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 90,
                          height: 90,
                          color: Colors.grey[200],
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order?.title ?? "Staykuy Tembung",
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order?.location ?? "Tembung, Uni Emirate Arab",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        const Text(
                          "4.5",
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                        ),
                        const Spacer(),
                        Text(
                          _formatPrice(_baseRoomPrice()),
                          style: const TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          "/malam",
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _bookingDetailItem("Check in", formatDate(checkIn)),
              const SizedBox(width: 12),
              _bookingDetailItem("Check out", formatDate(checkOut)),
            ],
          ),
          const SizedBox(height: 12),
          _inlineInfoRow("Kamar dan Tamu", "$rooms Kamar | $adults Dewasa"),
          const SizedBox(height: 8),
          _inlineInfoRow("Tipe Kamar", roomType),
          if (roomType == 'Luxury') ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                border: Border.all(color: Colors.amber.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: Colors.amber.shade700, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    "+50% harga (Luxury)",
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.amber.shade800,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          _inlineInfoRow(
            "Info Tamu",
            _nameController.text.isEmpty ? "-" : _nameController.text,
          ),
        ],
      ),
    );
  }

  Widget _bookingDetailItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _inlineInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        Text(
          value,
          style: const TextStyle(color: Colors.black54),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodTile() {
    return InkWell(
      onTap: _openPaymentMethodSheet,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            const Icon(Icons.credit_card, color: primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Pilih metode pembayaran",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _selectedPaymentMethod,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black45),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoTile() {
    final appliedPromo =
        _selectedPromoIndex != null ? _promoOptions[_selectedPromoIndex!] : null;

    return InkWell(
      onTap: _openPromoSheet,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_offer_outlined, color: primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Tambahkan promo",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    appliedPromo?.title ?? "Pilih promo yang tersedia",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black45),
          ],
        ),
      ),
    );
  }

  Widget _buildVirtualAccountCard() {
    final detail = _currentPaymentDetail();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: detail.accentColor.withOpacity(0.1),
                    child: Icon(detail.icon, color: detail.accentColor),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.methodName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        detail.subtitle,
                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: detail.copyNumber));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Nomor VA ${detail.methodName} tersalin")),
                  );
                },
                child: const Text(
                  "SALIN",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  detail.displayNumber,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
                const Icon(Icons.copy, size: 18, color: Colors.black54),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildPriceBreakdown() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          _priceRow("Harga", _formatPrice(_subtotalPrice())),
          const SizedBox(height: 6),
          _priceRow("PPN (11%)", _formatPrice(_taxAmount())),
          const SizedBox(height: 6),
          if (_discountAmount() > 0)
            _priceRow(
              "Diskon",
              "-${_formatPrice(_discountAmount())}",
              valueColor: Colors.green,
            ),
          const Divider(height: 24),
          _priceRow(
            "Total",
            _formatPrice(_grandTotal()),
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value,
      {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.black87,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? Colors.black87,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Future<void> _openPaymentMethodSheet() async {
    String localSelected = _selectedPaymentMethod;

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.75,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      "Pilih Metode Pembayaran",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: _paymentDetails.keys.map((key) {
                        final detail = _paymentDetails[key]!;
                        final isSelected = localSelected == key;
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              localSelected = key;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected ? detail.accentColor.withOpacity(0.04) : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? detail.accentColor : Colors.grey[200]!,
                                width: isSelected ? 2.0 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: detail.accentColor.withOpacity(0.1),
                                  child: Icon(detail.icon, color: detail.accentColor, size: 20),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        detail.methodName,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isSelected ? detail.accentColor : Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        detail.subtitle,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Icon(Icons.check_circle, color: detail.accentColor)
                                else
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.grey[300]!, width: 1.5),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context, localSelected);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Konfirmasi",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );

    if (selected != null) {
      setState(() => _selectedPaymentMethod = selected);
    }
  }

  Future<void> _openPromoSheet() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Pakai Promo",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 12),
              ..._promoOptions.asMap().entries.map(
                (entry) {
                  final index = entry.key;
                  final promo = entry.value;
                  final isSelected = index == _selectedPromoIndex;
                  return ListTile(
                    leading: Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: primaryColor,
                    ),
                    title: Text(
                      promo.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(promo.description),
                    onTap: () => Navigator.pop(context, index),
                  );
                },
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, null),
                child: const Text("Hapus Promo"),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );

    setState(() => _selectedPromoIndex = selected);
  }



  Widget _inputField({
    required String value,
    required IconData icon,
    required VoidCallback onTap,
    bool showPlusIcon = false,
  }) {
    final isPlaceholder = value == "Pilih tanggal" || 
                          value == "Tambah permintaan" ||
                          value == "Pilih kamar dan tamu";
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey[600], size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  color: isPlaceholder ? Colors.grey[400] : Colors.black87,
                  fontSize: 13,
                ),
              ),
            ),
            if (showPlusIcon)
              Icon(Icons.add, color: Colors.grey[600], size: 20),
          ],
        ),
      ),
    );
  }

}

class _SelectDateSheet extends StatefulWidget {
  final DateTime? initialCheckIn;
  final DateTime? initialCheckOut;

  const _SelectDateSheet({
    this.initialCheckIn,
    this.initialCheckOut,
  });

  @override
  State<_SelectDateSheet> createState() => _SelectDateSheetState();
}

class _SelectDateSheetState extends State<_SelectDateSheet> {
  DateTime? checkIn;
  DateTime? checkOut;
  DateTime focusedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    checkIn = widget.initialCheckIn;
    checkOut = widget.initialCheckOut;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.6,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Text(
                  "Pilih Tanggal",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Kalender
                TableCalendar(
                  firstDay: DateTime.now(),
                  lastDay: DateTime(DateTime.now().year + 2),
                  focusedDay: focusedDay,
                  selectedDayPredicate: (day) =>
                      isSameDay(day, checkIn) || isSameDay(day, checkOut),
                  onDaySelected: (selected, focused) {
                    setState(() {
                      focusedDay = focused;
                      if (checkIn == null || (checkIn != null && checkOut != null)) {
                        checkIn = selected;
                        checkOut = null;
                      } else if (selected.isBefore(checkIn!)) {
                        checkIn = selected;
                      } else {
                        checkOut = selected;
                      }
                    });
                  },
                  onPageChanged: (focused) {
                    setState(() {
                      focusedDay = focused;
                    });
                  },
                  calendarFormat: CalendarFormat.month,
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: Colors.grey[300],
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: const BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                    ),
                    selectedTextStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    defaultTextStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      fontSize: 13,
                    ),
                    weekendTextStyle: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    outsideTextStyle: TextStyle(
                      color: Colors.grey[400],
                      fontWeight: FontWeight.normal,
                      fontSize: 13,
                    ),
                    outsideDaysVisible: true,
                  ),
                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    leftChevronIcon: const Icon(Icons.chevron_left, color: Colors.black87),
                    rightChevronIcon: const Icon(Icons.chevron_right, color: Colors.black87),
                  ),
                  daysOfWeekStyle: const DaysOfWeekStyle(
                    weekdayStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                    weekendStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, _) {
                      if (_isBetweenSelectedRange(day)) {
                        return _buildRangeMiddleCell(day);
                      }
                      if (_isEdgeOfRange(day)) {
                        return _buildRangeEdgeCell(day);
                      }
                      return _buildNormalDayCell(day);
                    },
                    outsideBuilder: (context, day, _) {
                      if (_isBetweenSelectedRange(day)) {
                        return _buildRangeMiddleCell(day, isOutside: true);
                      }
                      if (_isEdgeOfRange(day)) {
                        return _buildRangeEdgeCell(day, isOutside: true);
                      }
                      return _buildNormalDayCell(day, isOutside: true);
                    },
                    selectedBuilder: (context, day, _) =>
                        _buildRangeEdgeCell(day),
                  ),
                ),

                const SizedBox(height: 20),

                // Check in / out
                Row(
                  children: [
                    _dateTile("Check in", checkIn),
                    const SizedBox(width: 12),
                    _dateTile("Check out", checkOut),
                  ],
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (checkIn != null && checkOut != null)
                          ? primaryColor
                          : Colors.grey[300],
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 0,
                    ),
                    onPressed: (checkIn != null && checkOut != null)
                        ? () => Navigator.pop(context, {
                              'checkIn': checkIn,
                              'checkOut': checkOut,
                            })
                        : null,
                    child: Text(
                      "Konfirmasi",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: (checkIn != null && checkOut != null)
                            ? Colors.white
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool get _hasCompleteRange {
    if (checkIn == null || checkOut == null) return false;
    return !isSameDay(checkIn, checkOut);
  }

  bool _isEdgeOfRange(DateTime day) {
    final isStart = checkIn != null && isSameDay(day, checkIn);
    final isEnd = checkOut != null && isSameDay(day, checkOut);
    return isStart || isEnd;
  }

  bool _isBetweenSelectedRange(DateTime day) {
    if (checkIn == null || checkOut == null) return false;
    return day.isAfter(checkIn!) && day.isBefore(checkOut!);
  }

  Widget _buildRangeEdgeCell(DateTime day, {bool isOutside = false}) {
    final bool isStart = checkIn != null && isSameDay(day, checkIn);
    final bool isEnd = checkOut != null && isSameDay(day, checkOut);
    final bool isSingleSelection =
        checkIn != null && (checkOut == null || isSameDay(checkIn, checkOut));

    final borderRadius = BorderRadius.horizontal(
      left: Radius.circular(isStart || isSingleSelection ? 999 : 0),
      right: Radius.circular(isEnd || isSingleSelection ? 999 : 0),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      decoration: BoxDecoration(
        color: _hasCompleteRange
            ? primaryColor.withOpacity(isOutside ? 0.12 : 0.18)
            : Colors.transparent,
        borderRadius: borderRadius,
      ),
      child: Center(
        child: Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: primaryColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '${day.day}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRangeMiddleCell(DateTime day, {bool isOutside = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(isOutside ? 0.08 : 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Center(
        child: Text(
          '${day.day}',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildNormalDayCell(DateTime day, {bool isOutside = false}) {
    final bool isToday = isSameDay(day, DateTime.now());

    if (isToday) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            '${day.day}',
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      );
    }

    return Center(
      child: Text(
        '${day.day}',
        style: TextStyle(
          color: isOutside ? Colors.grey[400] : Colors.black87,
          fontWeight: isOutside ? FontWeight.normal : FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _dateTile(String label, DateTime? date) {
    String text;
    if (date != null) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      text = '${date.day} ${months[date.month - 1]} ${date.year}';
    } else {
      text = "Pilih tanggal";
    }
    
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 13,
                      color: text == "Pilih tanggal" ? Colors.grey[400] : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


/// ─────────────────────────────
///   POPUP: Pilih Kamar & Tamu
/// ─────────────────────────────
class _RoomGuestSheet extends StatefulWidget {
  final int rooms;
  final int adults;
  final int children;

  const _RoomGuestSheet({
    required this.rooms,
    required this.adults,
    required this.children,
  });

  @override
  State<_RoomGuestSheet> createState() => _RoomGuestSheetState();
}

class _RoomGuestSheetState extends State<_RoomGuestSheet> {
  late int rooms;
  late int adults;
  late int children;
  int infants = 0;

  @override
  void initState() {
    super.initState();
    rooms = widget.rooms;
    adults = widget.adults;
    children = widget.children;
  }

  Widget _counter(String label, String subtitle, int value, VoidCallback inc, VoidCallback dec, {bool canBeZero = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Label and subtitle on the left
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          // Stepper on the right
          Row(
            children: [
              // Minus button
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  border: Border.all(
                    color: Colors.grey[300]!,
                    width: 1.5,
                  ),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: (canBeZero ? value > 0 : value > 1) ? dec : null,
                  icon: Icon(
                    Icons.remove,
                    color: (canBeZero ? value > 0 : value > 1) ? Colors.black87 : Colors.grey[400],
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // Value
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 20),
              // Plus button
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: inc,
                  icon: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Text(
                  "Pilih Kamar dan Tamu",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 24),
                _counter(
                  "Kamar",
                  "Jumlah kamar",
                  rooms,
                  () => setState(() => rooms++),
                  () => setState(() => rooms = rooms > 1 ? rooms - 1 : 1),
                ),
                _counter(
                  "Dewasa",
                  "Diatas 13 tahun",
                  adults,
                  () => setState(() => adults++),
                  () => setState(() => adults = adults > 1 ? adults - 1 : 1),
                ),
                _counter(
                  "Anak",
                  "Umur 2 - 12",
                  children,
                  () => setState(() => children++),
                  () => setState(() => children = children > 0 ? children - 1 : 0),
                  canBeZero: true,
                ),
                _counter(
                  "Bayi",
                  "Dibawah 2 tahun",
                  infants,
                  () => setState(() => infants++),
                  () => setState(() => infants = infants > 0 ? infants - 1 : 0),
                  canBeZero: true,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () => Navigator.pop(context, {
                      'rooms': rooms,
                      'adults': adults,
                      'children': children,
                    }),
                    child: const Text(
                      "Konfirmasi",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PromoOption {
  final String title;
  final String description;
  final double discountPercent;

  const _PromoOption({
    required this.title,
    required this.description,
    required this.discountPercent,
  });
}

class _PaymentMethodDetail {
  final String methodName;
  final String subtitle;
  final String displayNumber;
  final String copyNumber;
  final IconData icon;
  final Color accentColor;

  const _PaymentMethodDetail({
    required this.methodName,
    required this.subtitle,
    required this.displayNumber,
    required this.copyNumber,
    required this.icon,
    required this.accentColor,
  });
}

/// ─────────────────────────────
///   POPUP: Tambah Permintaan
/// ─────────────────────────────
class _RequestSheet extends StatefulWidget {
  final List<String> requests;
  const _RequestSheet({required this.requests});

  @override
  State<_RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<_RequestSheet> {
  final List<String> options = [
    'Ruang Merokok',
    'Ruang Penghubung',
    'Lantai Atas',
    'Lantai Bawah',
    'Dekat Kolam Renang',
    'Lainnya',
  ];
  
  Set<String> selectedOptions = {};
  final TextEditingController customController = TextEditingController();
  bool showCustomInput = false;

  @override
  void initState() {
    super.initState();
    // Initialize with existing requests
    for (var request in widget.requests) {
      if (options.contains(request)) {
        selectedOptions.add(request);
        if (request == 'Lainnya') {
          showCustomInput = true;
        }
      } else {
        // Custom request
        customController.text = request;
        selectedOptions.add('Lainnya');
        showCustomInput = true;
      }
    }
  }

  @override
  void dispose() {
    customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                // Header with title and close button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Tambah permintaan",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.black87),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Checkbox list
                ...options.map((option) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      Checkbox(
                        value: selectedOptions.contains(option),
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              selectedOptions.add(option);
                              if (option == 'Lainnya') {
                                showCustomInput = true;
                              }
                            } else {
                              selectedOptions.remove(option);
                              if (option == 'Lainnya') {
                                showCustomInput = false;
                                customController.clear();
                              }
                            }
                          });
                        },
                        activeColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          option,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
                // Custom input (shown when "Lainnya" is selected)
                if (showCustomInput) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: primaryColor.withOpacity(0.3),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: customController,
                      decoration: const InputDecoration(
                        hintText: "Mempunyai Balkon",
                        border: InputBorder.none,
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                // Konfirmasi button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      List<String> result = [];
                      // Add all selected options except "Lainnya"
                      for (var option in selectedOptions) {
                        if (option != 'Lainnya') {
                          result.add(option);
                        }
                      }
                      // Add custom input if "Lainnya" is selected and has text
                      if (selectedOptions.contains('Lainnya') && customController.text.trim().isNotEmpty) {
                        result.add(customController.text.trim());
                      }
                      Navigator.pop(context, result);
                    },
                    child: const Text(
                      "Konfirmasi",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

