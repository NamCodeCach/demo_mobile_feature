/// Dữ liệu hiển thị cho một thông báo đã nhận.
class NotificationItem {
  const NotificationItem({
    required this.appName,
    required this.packageName,
    required this.receivedAtLabel,
    required this.title,
    required this.body,
  });

  final String appName;
  final String packageName;
  final String receivedAtLabel;
  final String title;
  final String body;
}
