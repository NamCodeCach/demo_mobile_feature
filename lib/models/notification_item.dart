import 'package:material_ui/material_ui.dart';

class NotificationItem {
  final String appName;
  final String packageName;
  final String title;
  final String body;
  final String receivedAtLabel;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  const NotificationItem({
    required this.appName,
    this.packageName = '',
    required this.title,
    required this.body,
    required this.receivedAtLabel,
    this.icon = Icons.notifications,
    this.iconColor = const Color(0xFF2563EB),
    this.bgColor = const Color(0xFFEFF6FF),
  });
}