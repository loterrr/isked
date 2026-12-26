package com.isked.isked

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.os.Build
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

object WidgetHelper {
    const val ACTION_AUTO_TICK = "com.isked.isked.WIDGET_AUTO_TICK"
    private const val ALARM_REQUEST_CODE = 4001
    private val PREF_CANDIDATES = arrayOf("HomeWidgetPreferences", "group.com.isked.app", "FlutterSharedPreferences")
    private val PROVIDERS = arrayOf(SchedAIWidgetProvider::class.java, WeeklyCalendarWidgetProvider::class.java, DeadlinesWidgetProvider::class.java)

    fun getWidgetPreferences(context: Context): SharedPreferences {
        for (name in PREF_CANDIDATES) {
            val prefs = context.getSharedPreferences(name, Context.MODE_PRIVATE)
            val keys = prefs.all.keys
            if (keys.any { it in setOf("schedule_snapshot_json", "deadlines_snapshot_json", "active_entries_json", "flutter.active_entries_json", "status_label", "deadlines_count") }) return prefs
        }
        return context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
    }

    private fun value(context: Context, prefs: SharedPreferences, key: String): Any? {
        // Empty strings/zero/false are deliberate clears, never a reason to revive an old cache.
        val primary = prefs.all
        if (primary.containsKey(key)) return primary[key]
        if (primary.containsKey("flutter.$key")) return primary["flutter.$key"]
        // Complete snapshots are authoritative; missing fields must not mix with legacy state.
        if (primary.containsKey("schedule_snapshot_json") || primary.containsKey("deadlines_snapshot_json")) return null
        for (name in PREF_CANDIDATES) {
            val all = context.getSharedPreferences(name, Context.MODE_PRIVATE).all
            if (all.containsKey(key)) return all[key]
            if (all.containsKey("flutter.$key")) return all["flutter.$key"]
        }
        return null
    }

    fun getString(context: Context, prefs: SharedPreferences, key: String, defaultVal: String = ""): String = value(context, prefs, key)?.toString() ?: defaultVal
    fun getInt(context: Context, prefs: SharedPreferences, key: String, defaultVal: Int = 0): Int = when (val v = value(context, prefs, key)) {
        is Number -> v.toInt()
        is String -> v.toIntOrNull() ?: defaultVal
        else -> defaultVal
    }
    fun getBoolean(context: Context, prefs: SharedPreferences, key: String, defaultVal: Boolean = false): Boolean = when (val v = value(context, prefs, key)) {
        is Boolean -> v
        is Number -> v.toInt() != 0
        is String -> v.toBooleanStrictOrNull() ?: defaultVal
        else -> defaultVal
    }

    fun scheduleSnapshot(context: Context, prefs: SharedPreferences): JSONObject? {
        val raw = getString(context, prefs, "schedule_snapshot_json")
        if (raw.isEmpty()) return null
        val snapshot = JSONObject(raw)
        require(snapshot.getInt("version") == 1)
        snapshot.getJSONArray("entries")
        return snapshot
    }
    fun scheduleJson(context: Context, prefs: SharedPreferences): String = try {
        scheduleSnapshot(context, prefs)?.getJSONArray("entries")?.toString()
            ?: getString(context, prefs, "active_entries_json")
    } catch (error: Exception) {
        Log.e("iSkedWidget", "Invalid schedule snapshot", error)
        "invalid snapshot"
    }
    fun use24h(context: Context, prefs: SharedPreferences): Boolean = try {
        scheduleSnapshot(context, prefs)?.optBoolean("use24h", false)
            ?: getBoolean(context, prefs, "use_24h", false)
    } catch (_: Exception) { false }
    fun leadMinutes(context: Context, prefs: SharedPreferences): Int = try {
        (scheduleSnapshot(context, prefs)?.optInt("leadMinutes", 15)
            ?: getInt(context, prefs, "reminder_lead_minutes", 15)).coerceIn(0, 120)
    } catch (_: Exception) { 15 }

    fun parseTime(time: String): Int {
        if (!Regex("^\\d{2}:\\d{2}$").matches(time)) return -1
        val h = time.substring(0, 2).toIntOrNull() ?: return -1
        val m = time.substring(3, 5).toIntOrNull() ?: return -1
        return if (h in 0..23 && m in 0..59) h * 60 + m else -1
    }
    fun validEntry(entry: JSONObject): Boolean {
        val start = parseTime(entry.optString("startTime"))
        val end = parseTime(entry.optString("endTime"))
        return entry.optInt("dayOfWeek", 0) in 1..7 && start >= 0 && end > start && entry.optString("title").isNotBlank()
    }
    fun formatTime(time: String, use24h: Boolean): String {
        val minutes = parseTime(time)
        if (minutes < 0) return "Choose time"
        if (use24h) return time
        val h = minutes / 60
        return "${if (h % 12 == 0) 12 else h % 12}:${(minutes % 60).toString().padStart(2, '0')} ${if (h < 12) "AM" else "PM"}"
    }
    fun subjectAccent(entry: JSONObject?): Int {
        if (entry == null || entry.isNull("color")) return Color.rgb(194, 65, 12)
        val color = entry.optLong("color").toInt()
        // Darken pastel subject colors for readable text on the pale class cards.
        return Color.rgb((Color.red(color) * 0.48).toInt(), (Color.green(color) * 0.48).toInt(), (Color.blue(color) * 0.48).toInt())
    }

    fun handleReceive(context: Context, intent: Intent) {
        if (intent.action in setOf(ACTION_AUTO_TICK, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED,
                Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED, Intent.ACTION_USER_PRESENT, Intent.ACTION_SCREEN_ON)) {
            updateAllWidgets(context)
        }
    }
    fun hasWidgets(context: Context): Boolean {
        val manager = AppWidgetManager.getInstance(context)
        return PROVIDERS.any { manager.getAppWidgetIds(ComponentName(context, it)).isNotEmpty() }
    }
    fun updateAllWidgets(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val prefs = getWidgetPreferences(context)
        for (provider in PROVIDERS) {
            val ids = manager.getAppWidgetIds(ComponentName(context, provider))
            if (ids.isEmpty()) continue
            try {
                when (provider) {
                    SchedAIWidgetProvider::class.java -> SchedAIWidgetProvider().onUpdate(context, manager, ids, prefs)
                    WeeklyCalendarWidgetProvider::class.java -> WeeklyCalendarWidgetProvider().onUpdate(context, manager, ids, prefs)
                    DeadlinesWidgetProvider::class.java -> DeadlinesWidgetProvider().onUpdate(context, manager, ids, prefs)
                }
            } catch (error: Exception) { Log.e("iSkedWidget", "Refresh failed: ${provider.simpleName}", error) }
        }
        scheduleNextUpdate(context)
    }
    private fun alarmIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(context, ALARM_REQUEST_CODE,
        Intent(context, SchedAIWidgetProvider::class.java).apply { action = ACTION_AUTO_TICK },
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)

    private fun nextBoundary(context: Context, now: Long): Long {
        val prefs = getWidgetPreferences(context)
        val cal = Calendar.getInstance()
        val today = (cal.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1
        val minutes = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        val manager = AppWidgetManager.getInstance(context)
        val classWidget = manager.getAppWidgetIds(ComponentName(context, SchedAIWidgetProvider::class.java)).isNotEmpty()
        val weeklyWidget = manager.getAppWidgetIds(ComponentName(context, WeeklyCalendarWidgetProvider::class.java)).isNotEmpty()
        val deadlineWidget = manager.getAppWidgetIds(ComponentName(context, DeadlinesWidgetProvider::class.java)).isNotEmpty()
        var next = now + 30 * 60_000L
        val midnight = (cal.clone() as Calendar).apply {
            add(Calendar.DAY_OF_YEAR, 1); set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        next = minOf(next, midnight)
        try {
            val entries = JSONArray(scheduleJson(context, prefs).ifEmpty { "[]" })
            for (i in 0 until entries.length()) {
                val entry = entries.optJSONObject(i) ?: continue
                if (!validEntry(entry) || entry.optInt("dayOfWeek") != today) continue
                val start = parseTime(entry.optString("startTime"))
                val end = parseTime(entry.optString("endTime"))
                if ((classWidget && minutes in (start - 60) until end) ||
                    (weeklyWidget && minutes in (start - leadMinutes(context, prefs)) until end)) {
                    next = minOf(next, (now / 60_000L + 1) * 60_000L)
                } else if (classWidget && start > minutes) next = minOf(next, now + 5 * 60_000L)
                if (classWidget || weeklyWidget) for (boundary in listOf(start - leadMinutes(context, prefs), start, end)) {
                    val at = (cal.clone() as Calendar).apply {
                        set(Calendar.HOUR_OF_DAY, boundary / 60); set(Calendar.MINUTE, boundary % 60)
                        set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
                    }.timeInMillis
                    if (at > now) next = minOf(next, at)
                }
            }
            val rawTasks = getString(context, prefs, "deadlines_snapshot_json")
            if (deadlineWidget && rawTasks.isNotEmpty()) {
                val tasks = JSONObject(rawTasks).getJSONArray("tasks")
                for (i in 0 until tasks.length()) {
                    val due = tasks.optJSONObject(i)?.optLong("dueMillis", 0L) ?: continue
                    if (due > now) next = minOf(next, due)
                }
            }
        } catch (error: Exception) { Log.w("iSkedWidget", "Could not compute widget refresh boundary", error) }
        return maxOf(now + 1_000L, next)
    }

    fun scheduleNextUpdate(context: Context, nextWakeMillis: Long? = null) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val pending = alarmIntent(context)
        if (!hasWidgets(context)) { alarm.cancel(pending); return }
        val now = System.currentTimeMillis()
        val trigger = minOf(nextBoundary(context, now), nextWakeMillis?.takeIf { it > now } ?: Long.MAX_VALUE)
        try {
            // Widget repainting must never create a user-visible alarm-clock entry or wake a sleeping device every minute.
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarm.canScheduleExactAlarms()) {
                alarm.setExact(AlarmManager.RTC, trigger, pending)
            } else { alarm.set(AlarmManager.RTC, trigger, pending) }
        } catch (error: Exception) {
            Log.w("iSkedWidget", "Exact widget refresh unavailable", error)
            try { alarm.set(AlarmManager.RTC, trigger, pending) }
            catch (fallback: Exception) { Log.e("iSkedWidget", "Widget refresh scheduling failed", fallback) }
        }
    }
}
