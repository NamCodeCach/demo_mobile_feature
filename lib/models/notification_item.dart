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

  factory NotificationItem.fromMap(Map<Object?, Object?> data) {
    final packageName = data['packageName'] as String? ?? '';
    final appName = data['appName'] as String? ?? packageName;
    final app = appName.toLowerCase();
    final (icon, iconColor, bgColor) = app.contains('zalo')
        ? (Icons.chat_bubble, const Color(0xFF2563EB), const Color(0xFFEFF6FF))
        : app.contains('message') || app.contains('messenger')
        ? (Icons.message, const Color(0xFF7C3AED), const Color(0xFFF3E8FF))
        : app.contains('mail') || app.contains('gmail')
        ? (Icons.mail, const Color(0xFFEA580C), const Color(0xFFFFF7ED))
        : app.contains('bank') || app.contains('ngân hàng')
        ? (Icons.account_balance, const Color(0xFF16A34A), const Color(0xFFECFDF5))
        : (Icons.notifications, const Color(0xFF2563EB), const Color(0xFFEFF6FF));

    return NotificationItem(
      appName: appName,
      packageName: packageName,
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      receivedAtLabel: data['receivedAtLabel'] as String? ?? '',
      icon: icon,
      iconColor: iconColor,
      bgColor: bgColor,
    );
  }
}
