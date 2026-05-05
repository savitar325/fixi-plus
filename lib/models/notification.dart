import 'package:flutter/material.dart'; // For IconData

enum NotificationType { success, warning, info, error }

class AppNotification {
  final String id;
  final String message;
  final String timeAgo;
  final NotificationType type;

  AppNotification({
    required this.id,
    required this.message,
    required this.timeAgo,
    required this.type,
  });

  IconData get iconData {
    switch (type) {
      case NotificationType.success:
        return Icons.check_circle_outline;
      case NotificationType.warning:
        return Icons.warning_amber_outlined;
      case NotificationType.info:
        return Icons.info_outline;
      case NotificationType.error:
        return Icons.error_outline;
    }
  }

  Color get iconColor {
    switch (type) {
      case NotificationType.success:
        return Colors.green;
      case NotificationType.warning:
        return Colors.orange;
      case NotificationType.info:
        return Colors.blue;
      case NotificationType.error:
        return Colors.red;
    }
  }
}
