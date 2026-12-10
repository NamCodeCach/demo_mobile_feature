import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'notification_list_screen.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen>
    with WidgetsBindingObserver {
  static const _channel =
  MethodChannel('com.example.demo_mobile_feature/permission');

  bool _isGranted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncPermissionStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Tự cập nhật trạng thái ngay khi người dùng gạt bật trong Cài đặt và quay lại app
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncPermissionStatus();
    }
  }

  Future<bool> _syncPermissionStatus() async {
    try {
      final bool granted =
          await _channel.invokeMethod('isNotificationPermissionGranted') ?? false;
      if (mounted) {
        setState(() {
          _isGranted = granted;
        });
      }
      return granted;
    } catch (e) {
      return false;
    }
  }

  // 1. Bấm "Mở Cài đặt cấp quyền" -> Mở màn hình Notification Access của Android
  Future<void> _openPermissionSettings() async {
    try {
      await _channel.invokeMethod('openNotificationSettings');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể mở Cài đặt: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // 2. Bấm "Kiểm tra lại" -> Nếu đã cấp quyền thì chuyển sang Trang 2
  Future<void> _checkPermissionStatus() async {
    final granted = await _syncPermissionStatus();
    if (!mounted) return;

    if (granted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const NotificationListScreen(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Bạn chưa bật quyền Notification Access cho ứng dụng. Vui lòng gạt bật trong Cài đặt!',
          ),
          backgroundColor: Color(0xFFEA580C),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            Icon(
              Icons.notifications_none_rounded,
              color: Colors.blue.shade600,
              size: 24,
            ),
            const SizedBox(width: 8),
            const Text(
              'Notification Reader',
              style: TextStyle(
                color: Color(0xFF1E293B),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFFF1F5F9),
            height: 1,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Cụm vòng tròn icon cái chuông
              SizedBox(
                width: 140,
                height: 140,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE0ECFF),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.notifications_active_rounded,
                          size: 48,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                    // Điểm trang trí dấu + nhỏ góc trên phải giống Figma
                    Positioned(
                      top: 14,
                      right: 16,
                      child: Icon(
                        Icons.add,
                        size: 16,
                        color: Colors.blue.shade400,
                      ),
                    ),
                    // Điểm tròn trang trí góc dưới trái giống Figma
                    Positioned(
                      bottom: 22,
                      left: 14,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade300,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tiêu đề chính
              const Text(
                'Cấp quyền truy cập\nthông báo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),

              // Mô tả phụ
              const Text(
                'Ứng dụng cần quyền Notification Access\nđể đọc thông báo trên điện thoại',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),

              // Thẻ trạng thái: Chưa cấp quyền | Notification Access
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _isGranted
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isGranted
                        ? const Color(0xFFA7F3D0)
                        : const Color(0xFFFED7AA),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isGranted
                          ? Icons.check_circle_outline_rounded
                          : Icons.info_outline_rounded,
                      size: 20,
                      color: _isGranted
                          ? const Color(0xFF059669)
                          : const Color(0xFFEA580C),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isGranted ? 'Đã cấp quyền' : 'Chưa cấp quyền',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: _isGranted
                            ? const Color(0xFF059669)
                            : const Color(0xFFEA580C),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Notification Access',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Nút xanh: Mở Cài đặt cấp quyền
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _openPermissionSettings,
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text(
                    'Mở Cài đặt cấp quyền',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Nút chữ bên dưới: Kiểm tra lại
              TextButton.icon(
                onPressed: _checkPermissionStatus,
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: Color(0xFF2563EB),
                ),
                label: const Text(
                  'Kiểm tra lại',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2563EB),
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