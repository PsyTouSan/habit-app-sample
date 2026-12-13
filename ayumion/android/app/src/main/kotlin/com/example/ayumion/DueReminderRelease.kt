package com.example.ayumion

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
import org.json.JSONArray
import java.time.Instant
import java.time.LocalDateTime
import java.time.ZoneId
import java.time.ZonedDateTime

/// 端末の時刻が変わったとき、期限を過ぎた予約を通知シェードへ出す。
///
/// AlarmManager は、アラームより前の時刻変更を挟むと予約を落とすことがある。
/// プラグインが残している予約文面から、今すでに過ぎているものだけを表示する。
object DueReminderRelease {
    private const val preferences = "scheduled_notifications"
    private const val detailsExtra = "notificationDetails"

    fun deliver(context: Context) {
        try {
            val json =
                context.getSharedPreferences(preferences, Context.MODE_PRIVATE)
                    .getString(preferences, null) ?: return
            val scheduled = JSONArray(json)
            val now = Instant.now()
            for (index in 0 until scheduled.length()) {
                val item = scheduled.getJSONObject(index)
                val wall = item.optString("scheduledDateTime")
                val zone = item.optString("timeZoneName")
                if (wall.isEmpty() || zone.isEmpty()) {
                    continue
                }
                val due = ZonedDateTime.of(
                    LocalDateTime.parse(wall),
                    ZoneId.of(zone),
                ).toInstant()
                if (due.isAfter(now)) {
                    continue
                }
                showNow(context, item.toString())
            }
        } catch (_: Exception) {
        }
    }

    private fun showNow(context: Context, json: String) {
        try {
            val plugin =
                Class.forName(
                    "com.dexterous.flutterlocalnotifications.FlutterLocalNotificationsPlugin",
                )
            val gson =
                plugin.getDeclaredMethod("buildGson").apply { isAccessible = true }
                    .invoke(null)
            val detailsClass =
                Class.forName(
                    "com.dexterous.flutterlocalnotifications.models.NotificationDetails",
                )
            val details =
                gson.javaClass.getMethod("fromJson", String::class.java, Class::class.java)
                    .invoke(gson, json, detailsClass)
            plugin.getDeclaredMethod("showNotification", Context::class.java, detailsClass)
                .apply { isAccessible = true }
                .invoke(null, context, details)
            plugin.getDeclaredMethod(
                "scheduleNextNotification",
                Context::class.java,
                detailsClass,
            ).apply { isAccessible = true }.invoke(null, context, details)
        } catch (_: Exception) {
            val show = Intent(context, ScheduledNotificationReceiver::class.java)
            show.putExtra(detailsExtra, json)
            context.sendBroadcast(show)
        }
    }
}

class SystemTimeReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        DueReminderRelease.deliver(context.applicationContext)
        SystemTimeSignals.changed()
    }
}
