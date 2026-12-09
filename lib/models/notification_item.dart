import 'package:flutter/material.dart';

class NotificationItem {
  final String appName;
  final String title;
  final String content;
  final String time;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  NotificationItem({
    required this.appName,
    required this.title,
    required this.content,
    required this.time,
    required this.icon,
    required this.iconColor,
    required this.bgColor
  });
}