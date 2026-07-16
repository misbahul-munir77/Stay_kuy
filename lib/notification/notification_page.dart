import 'package:flutter/material.dart';
import 'notification_item.dart';
import 'notification_service.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  @override
  void initState() {
    super.initState();
    // Fetch notifications from Laravel API
    NotificationService.loadFromAPI();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back,
                      color: Colors.grey.shade700,
                      size: 24,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Notifikasi',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance for back button
                ],
              ),
            ),
            // Notifications List
            Expanded(
              child: ValueListenableBuilder<List<NotificationItem>>(
                valueListenable: NotificationService.notifications,
                builder: (context, data, _) {
                  final groupedNotifications = _groupNotificationsByDate(data);
                  if (groupedNotifications.isEmpty) {
                    return const Center(
                      child: Text('Belum ada notifikasi.'),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: groupedNotifications.length,
                    itemBuilder: (context, index) {
                      final group = groupedNotifications[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 24, bottom: 16),
                            child: Text(
                              group['dateLabel'] as String,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          ...(group['notifications'] as List<NotificationItem>)
                              .map((notification) => _buildNotificationItem(notification)),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _groupNotificationsByDate(
      List<NotificationItem> notifications) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    final groups = <Map<String, dynamic>>[];
    String? currentDateLabel;
    List<NotificationItem>? currentGroup;

    for (final notification in notifications) {
      String dateLabel;
      if (_isSameDay(notification.date, today)) {
        dateLabel = 'Hari Ini';
      } else if (_isSameDay(notification.date, yesterday)) {
        dateLabel = 'Kemarin';
      } else {
        dateLabel = _formatDate(notification.date);
      }

      if (dateLabel != currentDateLabel) {
        if (currentGroup != null) {
          groups.add({
            'dateLabel': currentDateLabel,
            'notifications': currentGroup,
          });
        }
        currentDateLabel = dateLabel;
        currentGroup = [notification];
      } else {
        currentGroup!.add(notification);
      }
    }

    if (currentGroup != null) {
      groups.add({
        'dateLabel': currentDateLabel,
        'notifications': currentGroup,
      });
    }

    return groups;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  String _formatDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Widget _buildNotificationItem(NotificationItem notification) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          _buildNotificationIcon(notification.type),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  notification.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Time
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              notification.time,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.bookingSuccess:
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF81D4FA), // Light blue
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Icon(
            Icons.check,
            color: Colors.white,
            size: 22,
          ),
        );
      case NotificationType.discount:
        return Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFF81D4FA), // Light blue
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Text(
              '%',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      case NotificationType.paymentExpired:
        return Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFFE57373), // Red
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Text(
              '%',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      case NotificationType.review:
        return Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFFFFF59D), // Light yellow
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.more_horiz,
            color: Colors.black87,
            size: 22,
          ),
        );
    }
  }
}

