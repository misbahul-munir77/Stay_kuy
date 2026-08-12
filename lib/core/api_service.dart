import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../history/order_model.dart';

class ApiService {
  ApiService._();

  static String _baseUrl = 'https://surreal-implement-bobble.ngrok-free.dev';

  static String get baseUrl => _baseUrl;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': '69420',
      };

  // Initialize base URL from SharedPreferences or default fallback
  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customUrl = prefs.getString('custom_base_url');
      if (customUrl != null && customUrl.isNotEmpty) {
        // Abaikan URL dari SharedPreferences untuk memaksa aplikasi menggunakan URL baru di bawah
        // String url = customUrl.trim();
        // if (url.endsWith('/')) url = url.substring(0, url.length - 1);
        // _baseUrl = url;
        // debugPrint('Loaded custom API baseUrl: $_baseUrl');
        // return;
      }
    } catch (e) {
      debugPrint('Error loading custom base URL: $e');
    }
    try {
      if (kIsWeb) {
        _baseUrl = 'https://surreal-implement-bobble.ngrok-free.dev';
      } else {
        // Fallback depending on platform
        _baseUrl = 'https://surreal-implement-bobble.ngrok-free.dev';
      }
    } catch (e) {
      debugPrint('Error setting platform default URL: $e');
    }
    debugPrint('Using default API baseUrl: $_baseUrl');
  }

  // Update base URL dynamically
  static Future<void> setBaseUrl(String newUrl) async {
    newUrl = newUrl.trim();
    if (newUrl.endsWith('/')) newUrl = newUrl.substring(0, newUrl.length - 1);
    _baseUrl = newUrl;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('custom_base_url', _baseUrl);
      debugPrint('Saved new API baseUrl: $_baseUrl');
    } catch (e) {
      debugPrint('Error saving custom base URL: $e');
    }
  }

  /// Syncs a user record to the MySQL database on registration or login
  static Future<bool> syncUser({
    required String uid,
    required String name,
    required String email,
    String? phone,
    String? photoUrl,
    required String provider,
    String? username,
    String? gender,
    String? address,
  }) async {
    final url = Uri.parse('$baseUrl/api/users');
    try {
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({
          'uid': uid,
          'name': name,
          'email': email,
          'phone': phone,
          'photoUrl': photoUrl,
          'provider': provider,
          'username': username,
          'gender': gender,
          'address': address,
        }),
      ).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('User synced to MySQL successfully: $uid');
        return true;
      } else {
        debugPrint('Failed to sync user: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Error syncing user: $e');
      return false;
    }
  }

  /// Uploads a Base64-encoded avatar image to MySQL backend
  static Future<String?> uploadAvatar({
    required String uid,
    required String base64Image,
  }) async {
    final url = Uri.parse('$baseUrl/api/users/$uid/avatar');
    try {
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({'avatar': base64Image}),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['photoUrl'] as String?;
      } else {
        debugPrint('Failed to upload avatar: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Error uploading avatar: $e');
    }
    return null;
  }

  /// Updates the FCM token for a user in the MySQL database
  static Future<bool> updateFcmToken({
    required String uid,
    required String token,
  }) async {
    final url = Uri.parse('$baseUrl/api/users/$uid/fcm');
    try {
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({'token': token}),
      ).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        debugPrint('FCM token updated in MySQL successfully');
        return true;
      } else {
        debugPrint('Failed to update FCM token: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Error updating FCM token: $e');
      return false;
    }
  }

  /// Fetches reviews for a specific hotel from MySQL
  static Future<List<dynamic>> getHotelReviews(String hotelId) async {
    final url = Uri.parse('$baseUrl/api/hotels/$hotelId/reviews');
    try {
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'] as List<dynamic>;
      } else {
        debugPrint('Failed to get hotel reviews: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getting hotel reviews: $e');
    }
    return [];
  }

  /// Fetches a user record from the MySQL database to check status (active/blocked)
  static Future<Map<String, dynamic>?> getUserStatus(String uid) async {
    final url = Uri.parse('$baseUrl/api/users/$uid');
    try {
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        debugPrint('Failed to get user status: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Error getting user status: $e');
    }
    return null;
  }

  /// Initiates a Midtrans transaction and returns Snap token and redirect url
  static Future<Map<String, dynamic>?> createPaymentToken({
    required OrderModel order,
    required String userId,
    required String paymentMethod,
    String? email,
    String? name,
  }) async {
    final url = Uri.parse('$baseUrl/api/payments/charge');
    try {
      final payload = {
        'id': order.id,
        'user_id': userId,
        'title': order.title,
        'image': order.image,
        'location': order.location,
        'room_type': order.roomType,
        'guest_name': order.guestName,
        'room_info': order.roomInfo,
        'check_in': order.checkIn,
        'check_out': order.checkOut,
        'duration': order.duration,
        'price': order.price ?? order.total,
        'tax': order.tax ?? 0.0,
        'discount': order.discount ?? 0.0,
        'total': order.total,
        'payment_method': paymentMethod,
        'user_email': email,
        'user_name': name,
      };

      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        debugPrint('Failed to get Midtrans payment token: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Error initiating Midtrans payment: $e');
    }
    return null;
  }

  /// Queries current status of a Midtrans transaction from the backend
  static Future<String?> checkPaymentStatus(String orderId) async {
    final url = Uri.parse('$baseUrl/api/payments/status/$orderId');
    try {
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['bookingStatus'] as String?;
      } else {
        debugPrint('Failed to check payment status: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Error checking payment status: $e');
    }
    return null;
  }

  /// Saves a booking transaction to the MySQL database
  static Future<bool> saveBooking({
    required OrderModel order,
    required String userId,
    required String paymentMethod,
  }) async {
    final url = Uri.parse('$baseUrl/api/bookings');
    try {
      final payload = {
        'id': order.id,
        'hotel_id': order.hotelId,
        'user_id': userId,
        'title': order.title,
        'image': order.image,
        'location': order.location,
        'room_type': order.roomType,
        'guest_name': order.guestName,
        'room_info': order.roomInfo,
        'check_in': order.checkIn,
        'check_out': order.checkOut,
        'duration': order.duration,
        'price': order.price ?? order.total,
        'tax': order.tax ?? 0.0,
        'discount': order.discount ?? 0.0,
        'total': order.total,
        'status': order.status,
        'payment_method': paymentMethod,
      };

      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('Booking transaction saved to MySQL: ${order.id}');
        return true;
      } else {
        debugPrint('Failed to save booking: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Error saving booking: $e');
      return false;
    }
  }

  /// Fetches the booking transaction history from the MySQL database
  static Future<List<OrderModel>> fetchBookingHistory(String userId) async {
    final url = Uri.parse('$baseUrl/api/bookings?userId=$userId');
    try {
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => OrderModel.fromJson(item)).toList();
      } else {
        debugPrint('Failed to fetch booking history: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error fetching booking history: $e');
      return [];
    }
  }

  /// Saves a notification received from Firebase to the MySQL database
  static Future<bool> saveNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
  }) async {
    final url = Uri.parse('$baseUrl/api/notifications');
    try {
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({
          'userId': userId,
          'title': title,
          'body': body,
          'type': type,
          'skipFcm': true,
        }),
      ).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('Notification saved to MySQL: $title');
        return true;
      } else {
        debugPrint('Failed to save notification: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Error saving notification: $e');
      return false;
    }
  }

  /// Updates a booking's status in the MySQL database
  static Future<bool> updateBookingStatus(String id, String status) async {
    final url = Uri.parse('$baseUrl/api/bookings/$id/status');
    try {
      final response = await http.put(
        url,
        headers: _headers,
        body: jsonEncode({'status': status}),
      ).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        debugPrint('Booking status updated in MySQL successfully: $id to $status');
        return true;
      } else {
        debugPrint('Failed to update booking status: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Error updating booking status: $e');
      return false;
    }
  }

  /// Fetches hotels from MySQL database with optional filters
  static Future<List<Map<String, dynamic>>> fetchHotels({
    String? search,
    double? distance,
    double? minPrice,
    double? maxPrice,
    int? aula,
    int? gym,
    int? spa,
    int? kolam,
    double? userLat,
    double? userLng,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (userLat != null && userLng != null) {
      queryParams['lat'] = userLat.toString();
      queryParams['lng'] = userLng.toString();
    }
    if (distance != null && distance > 0) {
      queryParams['distance'] = distance.round().toString();
    }
    if (minPrice != null) {
      queryParams['minPrice'] = minPrice.round().toString();
    }
    if (maxPrice != null) {
      queryParams['maxPrice'] = maxPrice.round().toString();
    }
    if (aula != null && aula > 0) {
      queryParams['aula'] = aula.toString();
    }
    if (gym != null && gym > 0) {
      queryParams['gym'] = gym.toString();
    }
    if (spa != null && spa > 0) {
      queryParams['spa'] = spa.toString();
    }
    if (kolam != null && kolam > 0) {
      queryParams['kolam'] = kolam.toString();
    }

    // Menggabungkan base URL dengan endpoint '/api/hotels' beserta parameter pencariannya
    final uri = Uri.parse('$baseUrl/api/hotels').replace(queryParameters: queryParams);
    try {
      // Mengirim request GET ke server API Laravel yang dibuat sebelumnya
      final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 4));
      
      // Status code 200 berarti request berhasil (OK) tanpa error dari server
      if (response.statusCode == 200) {
        // Menerjemahkan teks JSON dari server ke dalam struktur data yang dikenali Dart
        final decoded = jsonDecode(response.body);
        List<dynamic> dataList = [];
        
        if (decoded is List) {
          dataList = decoded; // Menangani respons jika berbentuk array langsung
        } else if (decoded is Map<String, dynamic> && decoded['data'] is List) {
          // Menangani respons khas Laravel yang mana datanya dibungkus dalam properti 'data'
          dataList = decoded['data']; 
        }
        
        final typedList = dataList.cast<Map<String, dynamic>>();
        
        // Fix image URLs for uploaded files
        for (var hotel in typedList) {
          String? img = hotel['image_url'] ?? hotel['imageUrl'];
          if (img != null && img.startsWith('img/')) {
             hotel['image_url'] = '$baseUrl/$img';
             hotel['imageUrl'] = '$baseUrl/$img';
          }
        }
        
        return typedList;
      } else {
        debugPrint('Failed to fetch hotels: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Error fetching hotels: $e');
    }
    return [];
  }
  // =====================================
  // FAVORITES
  // =====================================
  static Future<List<dynamic>> getFavorites(String userId) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/favorites?user_id=$userId'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'] as List<dynamic>;
        }
      }
    } catch (e) {
      debugPrint('Error getting favorites: $e');
    }
    return [];
  }

  static Future<bool> toggleFavorite(String userId, String hotelId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/favorites/toggle'),
        headers: _headers,
        body: jsonEncode({
          'user_id': userId,
          'hotel_id': hotelId,
        }),
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['is_favorite'] == true;
      }
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
    }
    return false;
  }

  // =====================================
  // NOTIFICATIONS
  // =====================================
  static Future<List<dynamic>> getNotifications(String userId) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/notifications?user_id=$userId'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'] as List<dynamic>;
        }
      }
    } catch (e) {
      debugPrint('Error getting notifications: $e');
    }
    return [];
  }

  // =====================================
  // REVIEWS
  // =====================================
  static Future<bool> storeReview(Map<String, dynamic> reviewData, {File? imageFile}) async {
    try {
      if (imageFile != null) {
        var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/api/reviews'));
        request.headers['Accept'] = 'application/json';
        reviewData.forEach((key, value) {
          request.fields[key] = value.toString();
        });
        
        request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
        
        final streamedResponse = await request.send().timeout(const Duration(seconds: 10));
        final response = await http.Response.fromStream(streamedResponse);
        
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return data['success'] == true;
        }
      } else {
        final response = await http.post(
          Uri.parse('$_baseUrl/api/reviews'),
          headers: _headers,
          body: jsonEncode(reviewData),
        ).timeout(const Duration(seconds: 5));
        
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return data['success'] == true;
        }
      }
    } catch (e) {
      debugPrint('Error storing review: $e');
    }
    return false;
  }
}

