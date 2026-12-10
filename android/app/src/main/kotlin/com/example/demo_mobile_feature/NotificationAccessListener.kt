package com.example.demo_mobile_feature

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class NotificationAccessListener : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification) {
        if (sbn.packageName == packageName) return

        val extras = sbn.notification.extras
        val title = extras.getCharSequence("android.title")?.toString().orEmpty()
        val body = (
            extras.getCharSequence("android.bigText")
                ?: extras.getCharSequence("android.text")
                ?: extras.getCharSequence("android.subText")
            )?.toString().orEmpty()
        if (title.isBlank() && body.isBlank()) return

        val appName = try {
            val appInfo = packageManager.getApplicationInfo(sbn.packageName, 0)
            packageManager.getApplicationLabel(appInfo).toString()
        } catch (_: Exception) {
            sbn.packageName
        }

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
}
