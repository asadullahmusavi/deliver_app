package com.example.delivery_portal

import android.Manifest
import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.lang.ref.WeakReference

private const val CHANNEL = "masar_updates"
private const val ALERT = 8231

// Device-local consent must never be restored to another phone by Android backup.
private fun Context.consent() = File(noBackupFilesDir, "masar-notifications")

private fun Context.canNotify(): Boolean {
    if (Build.VERSION.SDK_INT >= 33 &&
        checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
    ) return false
    val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    if (Build.VERSION.SDK_INT >= 24 && !manager.areNotificationsEnabled()) return false
    return Build.VERSION.SDK_INT < 26 ||
        manager.getNotificationChannel(CHANNEL)?.importance != NotificationManager.IMPORTANCE_NONE
}

class MasarNotifications(private val activity: Activity) : MethodChannel.MethodCallHandler {
    companion object {
        const val PERMISSION_REQUEST = 6153
        private var current: WeakReference<MethodChannel>? = null

        fun tokenChanged() {
            Handler(Looper.getMainLooper()).post { current?.get()?.invokeMethod("refresh", null) }
        }
    }

    private var channel: MethodChannel? = null
    private var pending: MethodChannel.Result? = null

    fun bind(messenger: BinaryMessenger) {
        val bridge = MethodChannel(messenger, "masar/notifications")
        bridge.setMethodCallHandler(this)
        channel = bridge
        current = WeakReference(bridge)
    }

    fun close() {
        if (current?.get() === channel) current = null
        channel?.setMethodCallHandler(null)
        channel = null
        pending?.error("cancelled", null, null)
        pending = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            if (call.method == "disable") {
                // Stop even an already queued delivery before contacting the network.
                val wasActive = activity.consent().delete()
                (activity.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).cancel(ALERT)
                if (wasActive && FirebaseApp.getApps(activity).isNotEmpty()) {
                    val messaging = FirebaseMessaging.getInstance()
                    messaging.isAutoInitEnabled = false
                    messaging.deleteToken()
                }
                result.success(null)
                return
            }
            if (FirebaseApp.getApps(activity).isEmpty()) {
                result.success(null)
                return
            }
            when (call.method) {
                "status" -> result.success(activity.consent().isFile)
                "request" -> {
                    if (pending != null) return result.error("busy", null, null)
                    if (Build.VERSION.SDK_INT >= 33 &&
                        activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                    ) {
                        pending = result
                        activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), PERMISSION_REQUEST)
                    } else token(result)
                }
                "token" -> if (activity.consent().isFile) token(result) else result.success(null)
                "allow" -> {
                    if (!activity.canNotify()) return result.error("denied", null, null)
                    activity.consent().createNewFile()
                    FirebaseMessaging.getInstance().isAutoInitEnabled = true
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            if (pending === result) pending = null
            result.error("unavailable", null, null)
        }
    }

    fun permissionResult() {
        val result = pending ?: return
        pending = null
        token(result)
    }

    private fun token(result: MethodChannel.Result) {
        try {
            if (!activity.canNotify()) return result.error("denied", null, null)
            FirebaseMessaging.getInstance().token.addOnCompleteListener { task ->
                if (task.isSuccessful) result.success(task.result)
                else result.error("unavailable", null, null)
            }
        } catch (error: Exception) {
            result.error("unavailable", null, null)
        }
    }
}

class MasarMessagingService : FirebaseMessagingService() {
    override fun onNewToken(token: String) {
        if (consent().isFile) MasarNotifications.tokenChanged()
    }

    @Suppress("DEPRECATION")
    override fun onMessageReceived(message: RemoteMessage) {
        if (message.data["type"] != "masar_update" || !consent().isFile || !canNotify()) return
        val arabic = message.data["locale"] == "ar"
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(NotificationChannel(
                CHANNEL, if (arabic) "إشعارات مسار" else "Masar updates", NotificationManager.IMPORTANCE_DEFAULT
            ))
            Notification.Builder(this, CHANNEL)
        } else Notification.Builder(this)
        val intent = Intent(this, MainActivity::class.java).addFlags(
            Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
        )
        val open = PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        val alert = builder.setSmallIcon(R.drawable.ic_masar_alert)
            .setContentTitle(if (arabic) "مسار" else "Masar")
            .setContentText(if (arabic) "لديك تحديث جديد في التطبيق." else "You have a new update in the app.")
            .setContentIntent(open).setAutoCancel(true).setVisibility(Notification.VISIBILITY_PRIVATE).build()
        try {
            if (consent().isFile && canNotify()) manager.notify(ALERT, alert)
        } catch (ignored: SecurityException) {
            // Permission was revoked while preparing the alert. The inbox still works.
        }
    }
}
