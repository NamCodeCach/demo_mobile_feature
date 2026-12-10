import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/notification_item.dart';
import '../widgets/notification_card.dart';
import '../services/notification_service.dart';
import 'notification_detail_screen.dart';

class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  bool _isListening = true;
  StreamSubscription<NotificationItem>? _notificationSubscription;
  String _selectedFilter = 'Tất cả';
  String _searchKeyword = '';

  List<String> get _filters {
    final appNames = _notifications
        .map((item) => item.appName.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
    return ['Tất cả', ...appNames];
  }

  final List<NotificationItem> _notifications = [];

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  // Đọc thông báo
  void _startListening() {
    _notificationSubscription?.cancel();
    _notificationSubscription = NotificationService.notifications.listen(
      (notification) {
        if (!mounted) return;
        setState(() => _notifications.insert(0, notification));
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() => _isListening = false);
      },
    );
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    super.dispose();
  }

  // Lọc danh sách theo chip và từ khóa tìm kiếm trên UI
  List<NotificationItem> get _filteredList {
    return _notifications.where((item) {
      final matchFilter =
          _selectedFilter == 'Tất cả' || item.appName == _selectedFilter;
      final keyword = _searchKeyword.toLowerCase();
      final matchSearch =
          keyword.isEmpty ||
          item.title.toLowerCase().contains(keyword) ||
          item.body.toLowerCase().contains(keyword) ||
          item.appName.toLowerCase().contains(keyword);
      return matchFilter && matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final displayList = _filteredList;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          // TẦNG 1 & 2: Header + Tìm kiếm + Lọc (Nền trắng)
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 14),
                  _buildSearchBar(),
                  const SizedBox(height: 12),
                  _buildFilterChips(),
                ],
              ),
            ),

            // TẦNG 3: Thanh "GẦN ĐÂY" và số lượng
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'GẦN ĐÂY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  Text(
                    '${displayList.length} thông báo',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),

            // TẦNG 4: Danh sách thẻ thông báo
            Expanded(
              child: displayList.isEmpty
                  ? const Center(
                      child: Text(
                        'Chưa có thông báo nào',
                        style: TextStyle(color: Color(0xFF94A3B8)),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: displayList.length,
                      itemBuilder: (context, index) {
                        return NotificationCard(
                          item: displayList[index],
                          onTap: () {
                            final notification = displayList[index];
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => NotificationDetailScreen(
                                  notification: notification,
                                  onDelete: () {
                                    setState(
                                      () => _notifications.remove(notification),
                                    );
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ),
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

  // Header
  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Thông báo đã đọc',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
        ),

        // Chấm tròn xanh/xám báo trạng thái
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: _isListening ? const Color(0xFF16A34A) : Colors.grey,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          _isListening ? 'Đang bật' : 'Đang tắt',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _isListening ? const Color(0xFF16A34A) : Colors.grey,
          ),
        ),
        const SizedBox(width: 6),
        Switch(
          value: _isListening,
          activeTrackColor: const Color(0xFF2563EB),
          onChanged: (value) {
            setState(() => _isListening = value);
            if (value) {
              _startListening();
            } else {
              _notificationSubscription?.cancel();
              _notificationSubscription = null;
            }
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Color(0xFF475569)),
          onPressed: () {
            setState(() {
              _notifications.clear();
              _selectedFilter = 'Tất cả';
            });
          },
        ),
      ],
    );
  }

  // Hàm vẽ ô tìm kiếm
  Widget _buildSearchBar() {
    return TextField(
      // Mỗi lần gõ 1 chữ, onChanged chạy và cập nhật _searchKeyword -> list tự lọc lại ngay
      onChanged: (value) => setState(() => _searchKeyword = value),
      decoration: InputDecoration(
        hintText: 'Tìm kiếm từ khóa ứng dụng...',
        hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none, // Ẩn đường viền mặc định của TextField
        ),
      ),
    );
  }

  // Hàm vẽ hàng nút lọc cuộn ngang
  Widget _buildFilterChips() {
    return SizedBox(
      height: 36, // ListView cuộn ngang bắt buộc phải có chiều cao cố định
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        // Cho phép vuốt ngang
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        // Khoảng cách giữa các chip
        itemBuilder: ((context, index) {
          final label = _filters[index];
          final isSelected =
              _selectedFilter ==
              label; // Kiểm tra chip này có đang được chọn không

          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = label),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFBFDBFE)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                children: [
                  // Chỉ hiện dấu tích ✓ nếu chip đang được chọn
                  if (isSelected) ...[
                    const Icon(Icons.check, size: 16, color: Color(0xFF2563EB)),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF2563EB)
                          : const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
