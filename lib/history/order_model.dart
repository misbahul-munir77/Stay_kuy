import '../core/api_service.dart';

class OrderModel {
  // 🆔 Identitas dan status pesanan
  final String id;
  final String title;
  final String date;
  final String status;
  final double total;

  // 🏨 Informasi tambahan (opsional)
  final String? hotelId;
  final String? location;
  final String? roomType;
  final String image;
  final String? guestName;
  final String? roomInfo;
  final String? checkIn;
  final String? checkOut;
  final String? duration;

  // 💰 Detail harga
  final double? price;
  final double? tax;
  final double? discount;

  const OrderModel({
    // required
    required this.id,
    required this.title,
    required this.date,
    required this.status,
    required this.total,
    required this.image,

    // optional
    this.hotelId,
    this.location,
    this.roomType,
    this.guestName,
    this.roomInfo,
    this.checkIn,
    this.checkOut,
    this.duration,
    this.price,
    this.tax,
    this.discount,
  });

  // 🧩 Tambahan opsional: helper untuk menghitung total akhir
  double get finalTotal {
    double subtotal = price ?? total;
    double taxValue = tax ?? 0;
    double discountValue = discount ?? 0;
    return subtotal + taxValue - discountValue;
  }

  static String _formatDbDate(String? dbDate) {
    if (dbDate == null || dbDate.isEmpty) return '';
    try {
      final parsed = DateTime.tryParse(dbDate);
      if (parsed != null) {
        final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
        return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
      }
    } catch (_) {}
    return dbDate;
  }

  // 🔄 Factory method untuk parsing dari JSON (kalau nanti ambil dari API)
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    String img = json['image'] ?? '';
    if (img.contains('/img/')) {
      final parts = img.split('/img/');
      img = '${ApiService.baseUrl}/img/${parts.last}';
    } else if (img.startsWith('img/')) {
      img = '${ApiService.baseUrl}/$img';
    }

    return OrderModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      date: json['date'] ?? _formatDbDate(json['created_at']),
      status: json['status'] ?? '',
      total: (json['total'] ?? 0).toDouble(),
      image: img,

      hotelId: json['hotel_id'] ?? json['hotelId'],
      location: json['location'],
      roomType: json['roomType'] ?? json['room_type'],
      guestName: json['guestName'] ?? json['guest_name'],
      roomInfo: json['roomInfo'] ?? json['room_info'],
      checkIn: json['checkIn'] ?? json['check_in'],
      checkOut: json['checkOut'] ?? json['check_out'],
      duration: json['duration'],
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      tax: json['tax'] != null ? (json['tax'] as num).toDouble() : null,
      discount: json['discount'] != null ? (json['discount'] as num).toDouble() : null,
    );
  }

  // 🔁 Convert ke JSON (kalau mau disimpan/diupload)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'status': status,
      'total': total,
      'image': image,
      
      'hotel_id': hotelId,
      'location': location,
      'roomType': roomType,
      'guestName': guestName,
      'roomInfo': roomInfo,
      'checkIn': checkIn,
      'checkOut': checkOut,
      'duration': duration,
      'price': price,
      'tax': tax,
      'discount': discount,
    };
  }
}

