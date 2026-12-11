package com.example.demo_mobile_feature

import android.content.ComponentName
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.ArrayList

private const val ACCESS_CHANNEL = "demo_mobile_feature/notification_access"
private const val NOTIFICATION_CHANNEL = "demo_mobile_feature/notifications"

object NotificationEventBridge : EventChannel.StreamHandler {
    private val mainHandler = Handler(Looper.getMainLooper())
    private val pendingQueue = ArrayList<Any>()

    @Volatile
    var sink: EventChannel.EventSink? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        if (events != null) {
            mainHandler.post {
                while (pendingQueue.isNotEmpty()) {
                    events.success(pendingQueue.removeAt(0))
                }
            }
        }
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    fun send(notification: Map<String, Any>) {
        mainHandler.post {
            val currentSink = sink
            if (currentSink != null) {
                currentSink.success(notification)
            } else {
                if (pendingQueue.size >= 50) {
                    pendingQueue.removeAt(0)
                }
                pendingQueue.add(notification)
            }
        }
    }
}

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACCESS_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isPermissionGranted" -> {
                        val enabledListeners = Settings.Secure.getString(
                            contentResolver,
                            "enabled_notification_listeners",
                        ).orEmpty()
                        val isEnabled = enabledListeners.split(':').any { listener ->
                            ComponentName.unflattenFromString(listener)?.packageName == packageName
                        }
                        result.success(isEnabled)
                    }
                    "openPermissionSettings" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                            result.success(null)
                        } catch (error: Exception) {
                            Log.e("NotificationReader", "Could not open notification settings", error)
                            result.error("SETTINGS_UNAVAILABLE", error.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, NOTIFICATION_CHANNEL)
            .setStreamHandler(NotificationEventBridge)
    }
}