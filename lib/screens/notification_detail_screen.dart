import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/notification_item.dart';

/// Màn hình hiển thị chi tiết một thông báo đã nhận.
class NotificationDetailScreen extends StatelessWidget {
  const NotificationDetailScreen({
    super.key,
    required this.notification,
    this.onDelete,
  });

  final NotificationItem notification;
  final VoidCallback? onDelete;

  static const Color _bgPage = Color(0xFFF8FAFC);
  static const Color _borderCard = Color(0xFFE2E8F0);
  static const Color _dividerColor = Color(0xFFF1F5F9);
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _textBody = Color(0xFF334155);
  static const Color _primaryBlue = Color(0xFF1D61E7);
  static const Color _dangerRed = Color(0xFFC62828);

  Future<void> _copyContent(BuildContext context) async {
    final textToCopy = '${notification.title}\n\n${notification.body}';
    await Clipboard.setData(ClipboardData(text: textToCopy));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Đã sao chép nội dung thông báo'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa thông báo'),
        content: const Text('Bạn có chắc muốn xóa thông báo này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: _dangerRed),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    if (onDelete != null) {
      onDelete!();
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Đã xóa thông báo'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPage,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _textPrimary),
          tooltip: 'Quay lại',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Chi tiết thông báo',
          style: TextStyle(
            color: _textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: _borderCard,
            height: 1,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AppInfoCard(notification: notification),
              const SizedBox(height: 16),
              _NotificationContentCard(notification: notification),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () => _copyContent(context),
                  icon: const Icon(Icons.content_copy_rounded, size: 18),
                  label: const Text(
                    'Sao chép nội dung',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _primaryBlue,
                    side: const BorderSide(color: _primaryBlue, width: 1.4),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: _dangerRed,
                  ),
                  label: const Text(
                    'Xóa',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: _dangerRed,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: _dangerRed,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppInfoCard extends StatelessWidget {
  const _AppInfoCard({required this.notification});

  final NotificationItem notification;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NotificationDetailScreen._borderCard),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _AppIconBadge(packageName: notification.packageName),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.appName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: NotificationDetailScreen._textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notification.packageName,
                        style: const TextStyle(
                          fontSize: 13,
                          color: NotificationDetailScreen._textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 1,
              thickness: 1,
              color: NotificationDetailScreen._dividerColor,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: NotificationDetailScreen._textSecondary,
                ),
                const SizedBox(width: 6),
                const Text(
                  'Đã nhận',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: NotificationDetailScreen._textSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  notification.receivedAtLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AppIconBadge extends StatelessWidget {
  const _AppIconBadge({required this.packageName});

  final String packageName;

  @override
  Widget build(BuildContext context) {
    final isZalo = packageName.toLowerCase().contains('zalo');
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: isZalo
            ? const Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_rounded,
                    size: 26,
                    color: NotificationDetailScreen._primaryBlue,
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 3),
                    child: Text(
                      'Z',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              )
            : const Icon(
                Icons.notifications_rounded,
                size: 24,
                color: NotificationDetailScreen._primaryBlue,
              ),
      ),
    );
  }
}

class _NotificationContentCard extends StatelessWidget {
  const _NotificationContentCard({required this.notification});

  final NotificationItem notification;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NotificationDetailScreen._borderCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'NỘI DUNG THÔNG BÁO',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: NotificationDetailScreen._primaryBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            notification.title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: NotificationDetailScreen._textPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            notification.body,
            style: const TextStyle(
              fontSize: 14.5,
              color: NotificationDetailScreen._textBody,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
