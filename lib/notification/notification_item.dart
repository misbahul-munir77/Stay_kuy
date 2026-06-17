class NotificationItem {
  final String id;
  final String title;
  final String description;
  final String time;
  final DateTime date;
  final NotificationType type;

  NotificationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.date,
    required this.type,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'time': time,
    'date': date.toIso8601String(),
    'type': type.name,
  };

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      time: json['time'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      type: NotificationType.values.firstWhere(
        (e) => e.name == (json['type'] as String? ?? ''),
        orElse: () => NotificationType.discount,
      ),
    );
  }
}

enum NotificationType {
  bookingSuccess,
  discount,
  paymentExpired,
  review,
}

