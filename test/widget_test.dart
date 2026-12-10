import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';

import 'package:demo_mobile_feature/main.dart';

void main() {
  testWidgets('NotificationDetailScreen renders sample notification UI', (
    WidgetTester tester,
  ) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') return null;
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(const MyApp());

    expect(find.text('Chi tiết thông báo'), findsOneWidget);
    expect(find.text('Zalo'), findsOneWidget);
    expect(find.text('com.zing.zalo'), findsOneWidget);
    expect(find.text('Đã nhận'), findsOneWidget);
    expect(find.text('17:30:08 · 08/12/2026'), findsOneWidget);
    expect(find.text('NỘI DUNG THÔNG BÁO'), findsOneWidget);
    expect(find.text('Tin nhắn mới từ Minh Anh'), findsOneWidget);
    expect(find.text('Sao chép nội dung'), findsOneWidget);
    expect(find.text('Xóa'), findsOneWidget);

    await tester.tap(find.text('Sao chép nội dung'));
    await tester.pumpAndSettle();
    expect(find.text('Đã sao chép nội dung thông báo'), findsOneWidget);
  });
}
