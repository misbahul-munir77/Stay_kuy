import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../history/order_model.dart';

class ApiService {
  ApiService._();

  // Returns the API base URL based on platform/environment
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    }
    // Android physical devices and emulators can access the host PC via its local network IP
    try {
      return Platform.isAndroid ? 'http://10.223.188.241:3000' : 'http://localhost:3000';
    } catch (_) {
      return 'http://localhost:3000';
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
  }) async {
    final url = Uri.parse('$baseUrl/api/users');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'uid': uid,
          'name': name,
          'email': email,
          'phone': phone,
          'photoUrl': photoUrl,
          'provider': provider,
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

  /// Updates the FCM token for a user in the MySQL database
  static Future<bool> updateFcmToken({
    required String uid,
    required String token,
  }) async {
    final url = Uri.parse('$baseUrl/api/users/$uid/fcm');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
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

  /// Fetches a user record from the MySQL database to check status (active/blocked)
  static Future<Map<String, dynamic>?> getUserStatus(String uid) async {
    final url = Uri.parse('$baseUrl/api/users/$uid');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 3));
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
        headers: {'Content-Type': 'application/json'},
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
      final response = await http.get(url).timeout(const Duration(seconds: 3));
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
        headers: {'Content-Type': 'application/json'},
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
      final response = await http.get(url).timeout(const Duration(seconds: 3));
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
        headers: {'Content-Type': 'application/json'},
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
        headers: {'Content-Type': 'application/json'},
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
}

