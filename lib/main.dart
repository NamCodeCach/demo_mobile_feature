import 'package:material_ui/material_ui.dart';

import 'models/notification_item.dart';
import 'screens/notification_detail_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const NotificationItem _sampleNotification = NotificationItem(
    appName: 'Zalo',
    packageName: 'com.zing.zalo',
    receivedAtLabel: '17:30:08 · 08/12/2026',
    title: 'Tin nhắn mới từ Minh Anh',
    body: 'Bạn ơi, mai mình gặp nhau lúc 9:00 nhé. Mình gửi địa chỉ quán ở dưới:\n\n'
        'Cà phê Mộc\n'
        '18 Nguyễn Du, Quận 1, TP. Hồ Chí Minh\n\n'
        'Tới nơi thì nhắn mình nha!',
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chi tiết thông báo',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D61E7)),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const NotificationDetailScreen(notification: _sampleNotification),
    );
  }
}
