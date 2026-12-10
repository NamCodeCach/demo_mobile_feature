import 'package:flutter/services.dart';

import '../models/notification_item.dart';

/// Cầu nối tới NotificationListenerService trên Android.
class NotificationService {
  NotificationService._();

  static const MethodChannel _accessChannel = MethodChannel(
    'demo_mobile_feature/notification_access',
  );
  static const EventChannel _notificationChannel = EventChannel(
    'demo_mobile_feature/notifications',
  );

  static Future<bool> hasNotificationAccess() async {
    return await _accessChannel.invokeMethod<bool>('isPermissionGranted') ??
        false;
  }

  static Future<void> openNotificationAccessSettings() {
    return _accessChannel.invokeMethod<void>('openPermissionSettings');
  }

  static Stream<NotificationItem> get notifications =>
      _notificationChannel.receiveBroadcastStream().map(
        (event) => NotificationItem.fromMap(
          Map<Object?, Object?>.from(event as Map),
        ),
      );
}
