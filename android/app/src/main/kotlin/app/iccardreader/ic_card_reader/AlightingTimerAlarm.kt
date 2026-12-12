package app.iccardreader.ic_card_reader

import android.Manifest
import android.app.Activity
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

private const val CHANNEL = "alighting_timer"
private const val NOTIFICATION_ID = 7621
private val vibration = longArrayOf(0, 350, 180, 350, 180, 550)
private fun Context.store() = getSharedPreferences("alighting_timer", Context.MODE_PRIVATE)
private fun Context.alarms() = getSystemService(Context.ALARM_SERVICE) as AlarmManager
private fun Context.notifications() = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
private fun Context.bootCount() = Settings.Global.getInt(contentResolver, "boot_count", -1)
private fun Context.notificationIssue(): String? {
    val manager = notifications()
    if (!manager.areNotificationsEnabled()) return "notifications"
    if (Build.VERSION.SDK_INT >= 26) {
        val channel = manager.getNotificationChannel(CHANNEL)
        if (channel != null &&
            (channel.importance < NotificationManager.IMPORTANCE_DEFAULT || !channel.shouldVibrate())) {
            return "channel"
        }
    }
    return null
}

private fun Context.canSchedule() = Build.VERSION.SDK_INT < 31 || alarms().canScheduleExactAlarms()
private data class Reservation(val id: String, val at: Long, val boot: Int, val title: String, val body: String)
private fun Context.reservations(): List<Reservation> {
    val preferences = store()
    val raw = preferences.getString("reservations", null)
    if (raw != null) {
        val rows = JSONArray(raw)
        return (0 until rows.length()).map {
            val row = rows.getJSONObject(it)
            Reservation(row.getString("id"), row.getLong("at"), row.getInt("boot"),
                row.getString("title"), row.getString("body"))
        }
    }
    // The former single alarm already has a PendingIntent keyed by its time.
    // Keep that token so an upgrade neither loses nor duplicates the alarm.
    val time = preferences.getLong("at", 0L)
    return if (time == 0L) emptyList() else listOf(Reservation(
        time.toString(), time, preferences.getInt("boot", -1),
        preferences.getString("title", "") ?: "", preferences.getString("body", "") ?: ""))
}
private fun Context.saveReservations(rows: List<Reservation>): Boolean {
    val array = JSONArray()
    rows.forEach { row -> array.put(JSONObject().put("id", row.id).put("at", row.at)
        .put("boot", row.boot).put("title", row.title).put("body", row.body)) }
    return store().edit().putString("reservations", array.toString())
        .remove("at").remove("boot").remove("title").remove("body").commit()
}
private fun Context.pending(id: String, flags: Int): PendingIntent? =
    PendingIntent.getBroadcast(
        this, 0, Intent(this, AlightingTimerReceiver::class.java)
            .setData(Uri.parse("alighting://timer/$id")),
        flags or PendingIntent.FLAG_IMMUTABLE
    )

internal class AlightingTimerAlarm(private val activity: Activity) {
    private val store = activity.store()

    private fun ensureChannel(name: String) {
        if (Build.VERSION.SDK_INT >= 26 && activity.notifications().getNotificationChannel(CHANNEL) == null) {
            val channel = NotificationChannel(CHANNEL, name, NotificationManager.IMPORTANCE_HIGH)
            channel.setSound(null, null)
            channel.enableVibration(true)
            channel.vibrationPattern = vibration
            activity.notifications().createNotificationChannel(channel)
        }
    }

    private fun permissionIssue(): String? {
        return activity.notificationIssue() ?: if (activity.canSchedule()) null else "exact"
    }

    private fun cancelId(id: String) {
        activity.pending(id, PendingIntent.FLAG_NO_CREATE)?.let {
            activity.alarms().cancel(it)
            it.cancel()
        }
    }

    private fun schedule(call: MethodCall): String {
        val time = call.argument<Number>("at")?.toLong() ?: return "error"
        val title = call.argument<String>("title") ?: return "error"
        val body = call.argument<String>("body") ?: return "error"
        ensureChannel(call.argument<String>("channelName") ?: title)
        permissionIssue()?.let { return it }
        if (time <= System.currentTimeMillis()) return "past"
        val previous = activity.reservations()
        val replace = call.argument<String>("replaceId")
        if (replace != null && previous.none { it.id == replace }) return "missing"
        val id = UUID.randomUUID().toString()
        val pending = activity.pending(id, PendingIntent.FLAG_UPDATE_CURRENT) ?: return "error"
        try {
            activity.alarms().setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, pending)
        } catch (_: SecurityException) {
            pending.cancel()
            return "exact"
        }
        val saved = activity.saveReservations(previous.filter { it.id != replace } +
            Reservation(id, time, activity.bootCount(), title, body))
        if (!saved) {
            cancelId(id)
            return "error"
        }
        if (replace != null) {
            cancelId(replace)
            activity.notifications().cancel(replace, NOTIFICATION_ID)
        }
        store.edit().remove("interruption").apply()
        return "ok"
    }

    private fun reservationStatus(): Map<String, Any?>? {
        val previous = activity.reservations()
        val now = System.currentTimeMillis()
        val canSchedule = activity.canSchedule()
        val kept = previous.filter { row ->
            val valid = row.boot == activity.bootCount() && canSchedule &&
                row.at + 120_000L > now &&
                activity.pending(row.id, PendingIntent.FLAG_NO_CREATE) != null
            if (!valid) cancelId(row.id)
            valid
        }
        if (kept != previous && !activity.saveReservations(kept)) error("Could not save alarm state")
        if (previous.isNotEmpty() && !canSchedule) {
            store.edit().putString("interruption", "exact").apply()
        }
        val interruption = store.getString("interruption", null)
        val issue = when (interruption) {
            "exact" -> if (activity.canSchedule()) null else "exact"
            else -> activity.notificationIssue()
        }
        return mapOf(
            "reservations" to kept.filter { it.at > now }.sortedBy { it.at }.map {
                mapOf("id" to it.id, "at" to it.at, "body" to it.body)
            },
            "interruption" to interruption,
            "issue" to (issue ?: activity.notificationIssue())
        )
    }

    private fun openPermission(kind: String?): Boolean {
        if (kind == "notifications" && Build.VERSION.SDK_INT >= 33 &&
            activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED &&
            (!store.getBoolean("asked", false) ||
                activity.shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS))) {
            // Keep the permission prompt state independent of the pending reservation.
            store.edit().putBoolean("asked", true).apply()
            activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 7622)
            return true
        }
        val intent = when {
            kind == "exact" && Build.VERSION.SDK_INT >= 31 ->
                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:${activity.packageName}"))
            kind == "channel" && Build.VERSION.SDK_INT >= 26 ->
                Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
                    .putExtra(Settings.EXTRA_CHANNEL_ID, CHANNEL)
            Build.VERSION.SDK_INT >= 26 ->
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
            else -> Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:${activity.packageName}"))
        }
        activity.startActivity(intent)
        return true
    }

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "schedule" -> result.success(schedule(call))
                "active" -> result.success(reservationStatus())
                "cancel" -> {
                    val id = call.argument<String>("id") ?: error("Missing reservation ID")
                    val previous = activity.reservations()
                    if (!activity.saveReservations(previous.filter { it.id != id })) error("Could not save cancellation")
                    cancelId(id)
                    store.edit().remove("interruption").apply()
                    activity.notifications().cancel(id, NOTIFICATION_ID)
                    result.success(null)
                }
                "permission" -> result.success(openPermission(call.argument<String>("kind")))
                else -> result.notImplemented()
            }
        } catch (_: Exception) {
            result.error("alighting_timer", "Android alarm operation failed", null)
        }
    }
}

class AlightingTimerReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.data?.lastPathSegment ?: return
        val store = context.store()
        val rows = context.reservations()
        val row = rows.firstOrNull { it.id == id } ?: return
        if (row.boot != context.bootCount()) return
        val time = row.at
        val title = row.title
        val body = row.body
        if (!context.saveReservations(rows.filter { it.id != id })) return
        context.pending(id, PendingIntent.FLAG_NO_CREATE)?.cancel()
        val notificationIssue = context.notificationIssue()
        if (notificationIssue != null) store.edit().putString("interruption", notificationIssue).apply()
        // Do not vibrate for a stale trip long after the requested time.
        if (System.currentTimeMillis() - time >= 120_000L || notificationIssue != null) return
        val openApp = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        @Suppress("DEPRECATION")
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, CHANNEL)
        else Notification.Builder(context).setPriority(Notification.PRIORITY_HIGH).setVibrate(vibration)
        val notification = builder.setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(title).setContentText(body).setStyle(Notification.BigTextStyle().bigText(body))
            .setCategory(Notification.CATEGORY_REMINDER).setVisibility(Notification.VISIBILITY_PRIVATE)
            .setContentIntent(openApp).setAutoCancel(true).build()
        try {
            context.notifications().notify(id, NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // Permission may be revoked between checking and delivery.
            store.edit().putString("interruption", "notifications").apply()
        }
    }
}
