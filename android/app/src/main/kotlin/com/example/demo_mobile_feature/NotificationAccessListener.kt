package com.example.demo_mobile_feature

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class NotificationAccessListener : NotificationListenerService() {

    override fun onListenerConnected() {
        super.onListenerConnected()
        // Đọc ngay các thông báo đang nằm sẵn trên thanh trạng thái khi vừa bật quyền
        try {
            activeNotifications?.forEach { sbn ->
                processNotification(sbn)
            }
        } catch (_: Exception) {
        }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn != null) {
            processNotification(sbn)
        }
    }

    private fun processNotification(sbn: StatusBarNotification) {
        if (sbn.packageName == packageName) return

        val notification = sbn.notification ?: return
        val extras = notification.extras ?: return

        // Bỏ qua thông báo cha tổng hợp (Group Summary) của Gmail/Zalo để tránh trùng hoặc rỗng nội dung
        val isGroupSummary = (notification.flags and Notification.FLAG_GROUP_SUMMARY) != 0
        if (isGroupSummary && extras.getCharSequenceArray(Notification.EXTRA_TEXT_LINES) == null) {
            return
        }

        val title = (
                extras.getCharSequence(Notification.EXTRA_TITLE)
                    ?: extras.getCharSequence(Notification.EXTRA_TITLE_BIG)
                )?.toString()?.trim().orEmpty()

        // Lấy nội dung theo thứ tự ưu tiên: bigText -> text -> textLines (Zalo/Gmail) -> subText
        val textLines = extras.getCharSequenceArray(Notification.EXTRA_TEXT_LINES)
            ?.joinToString("\n") { it.toString().trim() }
            ?.takeIf { it.isNotBlank() }

        val body = (
                extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
                    ?: extras.getCharSequence(Notification.EXTRA_TEXT)
                    ?: textLines
                    ?: extras.getCharSequence(Notification.EXTRA_SUB_TEXT)
                )?.toString()?.trim().orEmpty()

        if (title.isBlank() && body.isBlank()) return

        val appName = resolveAppName(sbn.packageName)

        NotificationEventBridge.send(
            mapOf(
                "appName" to appName,
                "packageName" to sbn.packageName,
                "title" to title,
                "body" to body,
                "receivedAtLabel" to SimpleDateFormat("HH:mm", Locale.getDefault())
                    .format(Date(sbn.postTime)),
            ),
        )
    }

    private fun resolveAppName(pkg: String): String {
        return when (pkg) {
            "com.zing.zalo" -> "Zalo"
            "com.google.android.gm" -> "Gmail"
            "com.facebook.orca" -> "Messenger"
            "com.samsung.android.messaging", "com.google.android.apps.messaging" -> "Message"
            else -> try {
                val appInfo = packageManager.getApplicationInfo(pkg, 0)
                packageManager.getApplicationLabel(appInfo).toString()
            } catch (_: Exception) {
                pkg
            }
        }
    }
}