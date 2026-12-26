package com.isked.isked

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

open class SchedAIWidgetProvider : HomeWidgetProvider() {

    companion object {
        const val ACTION_AUTO_TICK = WidgetHelper.ACTION_AUTO_TICK

        fun scheduleNextUpdate(context: Context, nextWakeMillis: Long? = null) {
            WidgetHelper.scheduleNextUpdate(context, nextWakeMillis)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        WidgetHelper.handleReceive(context, intent)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        WidgetHelper.scheduleNextUpdate(context)
    }

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        WidgetHelper.scheduleNextUpdate(context)
    }

    override fun onAppWidgetOptionsChanged(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int, newOptions: android.os.Bundle) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        onUpdate(context, appWidgetManager, intArrayOf(appWidgetId), WidgetHelper.getWidgetPreferences(context))
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val prefs = WidgetHelper.getWidgetPreferences(context)
        val scheduleState = evaluateRealtimeSchedule(context, prefs)

        for (appWidgetId in appWidgetIds) {
            val width = appWidgetManager.getAppWidgetOptions(appWidgetId).getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 280)
            val views = RemoteViews(context.packageName, R.layout.widget_layout).apply {
                setViewVisibility(R.id.widget_logo, if (width < 260) View.GONE else View.VISIBLE)
                setViewVisibility(R.id.widget_countdown_container, if (width < 220) View.GONE else View.VISIBLE)
                setTextViewText(R.id.widget_label, scheduleState.statusLabel)
                setTextViewText(R.id.widget_title, scheduleState.title)

                // 🎨 1.2 Dynamic Status Badge Styling
                val badgeBg = when {
                    scheduleState.isLive || scheduleState.statusLabel.contains("LIVE") -> R.drawable.widget_badge_coral
                    scheduleState.statusLabel.contains("NEXT CLASS") -> R.drawable.widget_badge_teal
                    else -> R.drawable.widget_badge_slate
                }
                setInt(R.id.widget_label, "setBackgroundResource", badgeBg)

                if (scheduleState.timeLocation.isNotEmpty()) {
                    setTextViewText(R.id.widget_time_location, scheduleState.timeLocation)
                } else {
                    setTextViewText(R.id.widget_time_location, "")
                }

                if (scheduleState.countdown.isNotEmpty()) {
                    setTextViewText(R.id.widget_starts_in_label, scheduleState.countdownLabel)
                    setTextViewText(R.id.widget_countdown, scheduleState.countdown)
                } else {
                    setTextViewText(R.id.widget_starts_in_label, "")
                    setTextViewText(R.id.widget_countdown, "")
                }

                // 📊 1.1 Live Class Progress Bar
                if (scheduleState.isLive) {
                    setViewVisibility(R.id.widget_live_progress, View.VISIBLE)
                    setProgressBar(R.id.widget_live_progress, 100, scheduleState.progressPercent, false)
                } else {
                    setViewVisibility(R.id.widget_live_progress, View.GONE)
                }

                // Interactive touch launch intent to open app directly to Dashboard
                val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    scheduleState.eventId?.let { Uri.Builder().scheme("isked").authority("event").appendPath(it).build() } ?: Uri.parse("isked://home")
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        // Arm the next background alarm for continuous live updates
        WidgetHelper.scheduleNextUpdate(context, scheduleState.nextWakeMillis)
    }

    private data class RealtimeWidgetState(
        val statusLabel: String,
        val title: String,
        val timeLocation: String,
        val countdownLabel: String,
        val countdown: String,
        val isLive: Boolean = false,
        val progressPercent: Int = 0,
        val nextWakeMillis: Long? = null,
        val eventId: String? = null
    )

    private fun evaluateRealtimeSchedule(context: Context, prefs: SharedPreferences): RealtimeWidgetState {
        val rawJson = WidgetHelper.scheduleJson(context, prefs)
        val use24h = WidgetHelper.use24h(context, prefs)

        if (rawJson.isEmpty()) return RealtimeWidgetState(
            statusLabel = "OPEN ISKED", title = "Load your schedule",
            timeLocation = "", countdownLabel = "", countdown = "")

        try {
            val entriesArray = JSONArray(rawJson)
            val calendar = Calendar.getInstance()
            val currentDayOfWeek = when (calendar.get(Calendar.DAY_OF_WEEK)) {
                Calendar.MONDAY -> 1
                Calendar.TUESDAY -> 2
                Calendar.WEDNESDAY -> 3
                Calendar.THURSDAY -> 4
                Calendar.FRIDAY -> 5
                Calendar.SATURDAY -> 6
                Calendar.SUNDAY -> 7
                else -> 1
            }
            val currentMinutes = calendar.get(Calendar.HOUR_OF_DAY) * 60 + calendar.get(Calendar.MINUTE)

            var liveClass: JSONObject? = null
            var liveStartMin = 0
            var liveEndMin = 0

            var nextClassToday: JSONObject? = null
            var nextClassStartMin = Int.MAX_VALUE
            var nextClassEndMin = 0

            for (i in 0 until entriesArray.length()) {
                val item = entriesArray.optJSONObject(i) ?: continue
                if (!WidgetHelper.validEntry(item)) continue
                val dayOfWeek = item.optInt("dayOfWeek", 0)
                if (dayOfWeek == currentDayOfWeek) {
                    val sTime = item.optString("startTime", "00:00")
                    val eTime = item.optString("endTime", "00:00")
                    val sMin = parseTimeToMinutes(sTime)
                    val eMin = parseTimeToMinutes(eTime)

                    if (currentMinutes in sMin until eMin) {
                        liveClass = item
                        liveStartMin = sMin
                        liveEndMin = eMin
                        break
                    } else if (sMin > currentMinutes && sMin < nextClassStartMin) {
                        nextClassToday = item
                        nextClassStartMin = sMin
                        nextClassEndMin = eMin
                    }
                }
            }

            if (liveClass != null) {
                // 🔴 LIVE CLASS active right now
                val title = liveClass.optString("title", "Class")
                val loc = liveClass.optString("location", "")
                val sTime = liveClass.optString("startTime", "")
                val eTime = liveClass.optString("endTime", "")
                val formattedTime = formatTimeRange(sTime, eTime, use24h)
                val timeLoc = if (loc.isEmpty()) formattedTime else "$formattedTime · $loc"

                val diff = liveEndMin - currentMinutes
                val countdown = if (diff >= 60) "${diff / 60}h ${diff % 60}m" else "${diff}m"

                val totalDuration = Math.max(1, liveEndMin - liveStartMin)
                val elapsed = Math.max(0, currentMinutes - liveStartMin)
                val progress = Math.min(100, Math.max(0, (elapsed * 100) / totalDuration))

                // Refresh every 1 minute while live class is in progress
                val wakeMillis = System.currentTimeMillis() + 60 * 1000L

                return RealtimeWidgetState(
                    statusLabel = "LIVE CLASS",
                    eventId = liveClass.optString("id").takeIf { it.isNotBlank() },
                    title = title,
                    timeLocation = timeLoc,
                    countdownLabel = "Remaining",
                    countdown = countdown,
                    isLive = true,
                    progressPercent = progress,
                    nextWakeMillis = wakeMillis
                )
            } else if (nextClassToday != null) {
                // ⏳ UPCOMING CLASS TODAY
                val title = nextClassToday.optString("title", "Class")
                val loc = nextClassToday.optString("location", "")
                val sTime = nextClassToday.optString("startTime", "")
                val eTime = nextClassToday.optString("endTime", "")
                val formattedTime = formatTimeRange(sTime, eTime, use24h)
                val timeLoc = if (loc.isEmpty()) formattedTime else "$formattedTime · $loc"

                val diff = nextClassStartMin - currentMinutes
                val countdown = if (diff >= 60) "${diff / 60}h ${diff % 60}m" else "${diff}m"

                // If within 60 minutes, tick every 1 minute for live countdown!
                val wakeMillis = if (diff <= 60) {
                    System.currentTimeMillis() + 60 * 1000L
                } else {
                    System.currentTimeMillis() + Math.min((diff - 60) * 60 * 1000L, 5 * 60 * 1000L)
                }

                return RealtimeWidgetState(
                    statusLabel = "NEXT CLASS",
                    eventId = nextClassToday.optString("id").takeIf { it.isNotBlank() },
                    title = title,
                    timeLocation = timeLoc,
                    countdownLabel = "Starts in",
                    countdown = countdown,
                    isLive = false,
                    progressPercent = 0,
                    nextWakeMillis = wakeMillis
                )
            } else {
                // 🏁 NO MORE CLASSES TODAY -> Find next upcoming day's first class
                var nextUpcoming: JSONObject? = null
                var nextUpcomingDayOffset = Int.MAX_VALUE
                var nextUpcomingStartMin = Int.MAX_VALUE

                for (i in 0 until entriesArray.length()) {
                    val item = entriesArray.optJSONObject(i) ?: continue
                if (!WidgetHelper.validEntry(item)) continue
                    val dayOfWeek = item.optInt("dayOfWeek", 0)
                    var dayDiff = dayOfWeek - currentDayOfWeek
                    if (dayDiff <= 0) dayDiff += 7

                    val sMin = parseTimeToMinutes(item.optString("startTime", "00:00"))

                    if (dayDiff < nextUpcomingDayOffset ||
                        (dayDiff == nextUpcomingDayOffset && sMin < nextUpcomingStartMin)
                    ) {
                        nextUpcoming = item
                        nextUpcomingDayOffset = dayDiff
                        nextUpcomingStartMin = sMin
                    }
                }

                if (nextUpcoming != null) {
                    val title = nextUpcoming.optString("title", "Class")
                    val loc = nextUpcoming.optString("location", "")
                    val sTime = nextUpcoming.optString("startTime", "")
                    val eTime = nextUpcoming.optString("endTime", "")
                    val formattedTime = formatTimeRange(sTime, eTime, use24h)
                    val timeLoc = if (loc.isEmpty()) formattedTime else "$formattedTime · $loc"
                    val dayName = getDayName(nextUpcoming.optInt("dayOfWeek", 1))

                    val statusLabel = if (nextUpcomingDayOffset == 1) "TOMORROW" else "NEXT: $dayName"
                    val displayTime = formatTimeDisplay(sTime, use24h)

                    // Wake up at midnight (+1 min) to roll over to today's schedule
                    val midnightCal = Calendar.getInstance().apply {
                        add(Calendar.DAY_OF_YEAR, 1)
                        set(Calendar.HOUR_OF_DAY, 0)
                        set(Calendar.MINUTE, 1)
                        set(Calendar.SECOND, 0)
                        set(Calendar.MILLISECOND, 0)
                    }

                    return RealtimeWidgetState(
                        statusLabel = statusLabel,
                        eventId = nextUpcoming.optString("id").takeIf { it.isNotBlank() },
                        title = title,
                        timeLocation = timeLoc,
                        countdownLabel = "Starts",
                        countdown = displayTime,
                        isLive = false,
                        progressPercent = 0,
                        nextWakeMillis = Math.min(midnightCal.timeInMillis, System.currentTimeMillis() + 30 * 60 * 1000L)
                    )
                }

                return RealtimeWidgetState(
                    statusLabel = "NO CLASSES",
                    title = "No scheduled classes",
                    timeLocation = "",
                    countdownLabel = "",
                    countdown = "",
                    isLive = false,
                    progressPercent = 0,
                    nextWakeMillis = System.currentTimeMillis() + 30 * 60 * 1000L
                )
            }
        } catch (e: Exception) {
            android.util.Log.e("iSkedWidget", "Could not read schedule", e)
            return RealtimeWidgetState(
                statusLabel = "OPEN ISKED",
                title = "Could not load schedule",
                timeLocation = "",
                countdownLabel = "",
                countdown = "",
                isLive = false,
                progressPercent = 0,
                nextWakeMillis = System.currentTimeMillis() + 30 * 60 * 1000L
            )
        }
    }

    private fun parseTimeToMinutes(time: String): Int = WidgetHelper.parseTime(time)
    private fun formatTimeRange(start: String, end: String, use24h: Boolean): String =
        "${WidgetHelper.formatTime(start, use24h)} – ${WidgetHelper.formatTime(end, use24h)}"
    private fun formatTimeDisplay(time: String, use24h: Boolean): String = WidgetHelper.formatTime(time, use24h)

    private fun getDayName(dayOfWeek: Int): String {
        return when (dayOfWeek) {
            1 -> "MON"
            2 -> "TUE"
            3 -> "WED"
            4 -> "THU"
            5 -> "FRI"
            6 -> "SAT"
            7 -> "SUN"
            else -> "MON"
        }
    }
}
