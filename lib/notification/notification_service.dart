import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_item.dart';
import '../core/api_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  await NotificationService.saveRemoteNotificationToMySQL(message);
}

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  static final ValueNotifier<List<NotificationItem>> notifications =
      ValueNotifier<List<NotificationItem>>([]);

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'staykuy_general',
    'StayKuy Notifications',
    description: 'Notifikasi promo, pembayaran, dan status booking',
    importance: Importance.high,
  );

  static const _cacheKey = 'staykuy_notifications_cache_v1';

  static Future<void> initialize() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _local.initialize(settings);

    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    await _loadCachedNotifications();

    // Sync token if user is already logged in
    syncTokenForCurrentUser();

    // Listen to token refresh
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await ApiService.updateFcmToken(uid: uid, token: newToken);
      }
    });

    FirebaseMessaging.onMessage.listen((message) async {
      await _pushNotificationFromRemote(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) async {
      debugPrint('FCM: Notification tapped (app was in background)');
      await saveRemoteNotificationToMySQL(message);
    });

    FirebaseMessaging.instance.getInitialMessage().then((message) async {
      if (message != null) {
        debugPrint('FCM: Notification tapped (app was terminated)');
        await saveRemoteNotificationToMySQL(message);
      }
    });

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  static Future<void> syncTokenForCurrentUser() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await ApiService.updateFcmToken(uid: uid, token: token);
        }
      }
    } catch (e) {
      debugPrint('Error syncing FCM token for logged in user: $e');
    }
  }

  static Future<void> pushLocalNotification({
    required String title,
    required String body,
    required NotificationType type,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.remainder(2147483647);

    await _local.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );

    final item = NotificationItem(
      id: '$id',
      title: title,
      description: body,
      time: _formatTime(DateTime.now()),
      date: DateTime.now(),
      type: type,
    );
    await addInAppNotification(item);
  }

  static Future<void> addInAppNotification(NotificationItem item) async {
    final current = [...notifications.value];
    current.insert(0, item);
    notifications.value = current;
    await _persistNotifications();
  }

  static Future<void> seedIfEmpty() async {
    if (notifications.value.isNotEmpty) return;
    await addInAppNotification(
      NotificationItem(
        id: 'seed-1',
        title: 'Diskon 10% Hari Ini',
        description:
            'Nikmati diskon 10% untuk seluruh pemesanan hotel sampai malam ini.',
        time: _formatTime(DateTime.now()),
        date: DateTime.now(),
        type: NotificationType.discount,
      ),
    );
  }

  static Future<void> saveRemoteNotificationToMySQL(RemoteMessage msg) async {
    debugPrint('FCM: Starting saveRemoteNotificationToMySQL for: ${msg.notification?.title}');
    try {
      final title = msg.notification?.title ?? 'Notifikasi StayKuy';
      final body = msg.notification?.body ?? 'Ada update baru untuk akun Anda.';
      final type = msg.data['type'] as String? ?? 'discount';
      
      String userId = 'all';
      try {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          userId = currentUser.uid;
        }
      } catch (e) {
        debugPrint('FCM: Error getting currentUser inside isolate: $e');
      }

      debugPrint('FCM: Sending REST sync request: title=$title, userId=$userId, type=$type');
      final success = await ApiService.saveNotification(
        userId: userId,
        title: title,
        body: body,
        type: type,
      );
      debugPrint('FCM: MySQL REST sync result: $success');
    } catch (e) {
      debugPrint('Error saving remote notification to MySQL: $e');
    }
  }

  static Future<void> _pushNotificationFromRemote(RemoteMessage msg) async {
    final title = msg.notification?.title ?? 'Notifikasi StayKuy';
    final body = msg.notification?.body ?? 'Ada update baru untuk akun Anda.';
    final type = _typeFromString(msg.data['type'] as String?);
    await pushLocalNotification(title: title, body: body, type: type);
    await saveRemoteNotificationToMySQL(msg);
  }

  static NotificationType _typeFromString(String? raw) {
    switch (raw) {
      case 'booking':
        return NotificationType.bookingSuccess;
      case 'payment':
        return NotificationType.paymentExpired;
      case 'review':
        return NotificationType.review;
      case 'discount':
      default:
        return NotificationType.discount;
    }
  }

  static String _formatTime(DateTime date) {
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '$hh.$mm';
  }

  static Future<void> loadFromAPI() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final userId = user?.uid;
      if (userId == null) return;
      
      final data = await ApiService.getNotifications(userId);
      final List<NotificationItem> apiNotifications = [];
      
      for (final json in data) {
        final typeRaw = json['type'] as String?;
        NotificationType type = NotificationType.discount;
        if (typeRaw == 'alert') type = NotificationType.paymentExpired;
        if (typeRaw == 'info') type = NotificationType.bookingSuccess;
        
        final createdAt = DateTime.parse(json['created_at']).toLocal();
        
        apiNotifications.add(NotificationItem(
          id: json['id'].toString(),
          title: json['title'] ?? 'Notifikasi',
          description: json['body'] ?? '',
          time: _formatTime(createdAt),
          date: createdAt,
          type: type,
        ));
      }
      
      notifications.value = apiNotifications;
      await _persistNotifications();
    } catch (e) {
      debugPrint('Error loading notifications from API: $e');
    }
  }

  static Future<void> _loadCachedNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_cacheKey) ?? [];
    notifications.value = raw
        .map((e) => NotificationItem.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  static Future<void> _persistNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final list = notifications.value
        .map((e) => jsonEncode(e.toJson()))
        .toList(growable: false);
    await prefs.setStringList(_cacheKey, list);
  }
}
