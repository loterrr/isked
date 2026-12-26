package com.isked.isked

import android.appwidget.AppWidgetManager
import android.content.Intent
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

class DeadlinesWidgetProvider : HomeWidgetProvider() {

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        WidgetHelper.handleReceive(context, intent)
    }

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        WidgetHelper.scheduleNextUpdate(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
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
        val raw = WidgetHelper.getString(context, prefs, "deadlines_snapshot_json")
        var dataError = false
        var use24h = WidgetHelper.getBoolean(context, prefs, "use_24h", false)
        val tasks = mutableListOf<JSONObject>()
        if (raw.isNotEmpty()) try {
            val snapshot = JSONObject(raw)
            require(snapshot.getInt("version") == 1)
            use24h = snapshot.optBoolean("use24h", false)
            val array = snapshot.getJSONArray("tasks")
            for (i in 0 until array.length()) {
                val item = array.optJSONObject(i) ?: continue
                if (item.optString("title").isNotBlank() && item.optLong("dueMillis", 0L) > 0L) tasks.add(item)
            }
            tasks.sortBy { it.optLong("dueMillis") }
        } catch (error: Exception) {
            dataError = true
            android.util.Log.e("iSkedWidget", "Could not read deadlines", error)
        }
        val now = System.currentTimeMillis()
        val ready = raw.isNotEmpty() && !dataError
        fun due(item: JSONObject?): String {
            if (item == null) return ""
            val millis = item.optLong("dueMillis")
            val cal = Calendar.getInstance()
            val startToday = (cal.clone() as Calendar).apply {
                set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
            }
            val startTomorrow = (startToday.clone() as Calendar).apply { add(Calendar.DAY_OF_YEAR, 1) }.timeInMillis
            val dayAfter = (startToday.clone() as Calendar).apply { add(Calendar.DAY_OF_YEAR, 2) }.timeInMillis
            val time = SimpleDateFormat(if (use24h) "HH:mm" else "h:mm a", Locale.getDefault()).format(Date(millis))
            val date = when {
                millis >= startToday.timeInMillis && millis < startTomorrow -> "Today"
                millis >= startTomorrow && millis < dayAfter -> "Tomorrow"
                else -> SimpleDateFormat(if (Calendar.getInstance().apply { timeInMillis = millis }.get(Calendar.YEAR) == cal.get(Calendar.YEAR)) "MMM d" else "MMM d, yyyy", Locale.getDefault()).format(Date(millis))
            }
            return "${if (millis <= now) "Overdue · " else ""}$date, $time"
        }

        for (appWidgetId in appWidgetIds) {
            val height = appWidgetManager.getAppWidgetOptions(appWidgetId).getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 160)
            val visibleLimit = if (height < 150) 1 else 2
            val views = RemoteViews(context.packageName, R.layout.widget_deadlines).apply {
                val count = if (ready) tasks.size else 0

                // Header Count Badge
                val badgeText = if (dataError) "RETRY IN APP" else if (!ready) "OPEN APP" else "$count PENDING"
                setTextViewText(R.id.widget_deadlines_count_badge, badgeText)

                if (count == 0) {
                    setTextViewText(R.id.widget_deadlines_empty_title, if (dataError) "Could not load tasks" else if (!ready) "Load your tasks" else "All caught up")
                    setTextViewText(R.id.widget_deadlines_empty_sub, if (!ready) "Open iSked to refresh" else "No pending deadlines")
                    // Empty state visible
                    setViewVisibility(R.id.widget_deadlines_empty_view, View.VISIBLE)
                    setViewVisibility(R.id.widget_deadlines_list_container, View.GONE)
                } else {
                    setViewVisibility(R.id.widget_deadlines_empty_view, View.GONE)
                    setViewVisibility(R.id.widget_deadlines_list_container, View.VISIBLE)

                    // Task 1
                    val task1 = tasks.getOrNull(0)
                    val t1Title = task1?.optString("title") ?: ""
                    val t1Due = due(task1)
                    val t1Type = task1?.optString("type", "task") ?: "task"

                    if (t1Title.isNotEmpty()) {
                        setViewVisibility(R.id.widget_task_1_container, View.VISIBLE)
                        setTextViewText(R.id.widget_task_1_title, t1Title)
                        setTextViewText(R.id.widget_task_1_due, t1Due)
                        setTextColor(R.id.widget_task_1_due, if ((task1?.optLong("dueMillis") ?: Long.MAX_VALUE) <= now) android.graphics.Color.rgb(251, 146, 60) else android.graphics.Color.rgb(148, 163, 184))
                        setTextViewText(R.id.widget_task_1_type, t1Type.uppercase())
                    } else {
                        setViewVisibility(R.id.widget_task_1_container, View.GONE)
                    }

                    // Task 2
                    val task2 = tasks.getOrNull(1)
                    val t2Title = task2?.optString("title") ?: ""
                    val t2Due = due(task2)
                    val t2Type = task2?.optString("type", "task") ?: "task"

                    if (t2Title.isNotEmpty() && visibleLimit >= 2) {
                        setViewVisibility(R.id.widget_task_2_container, View.VISIBLE)
                        setTextViewText(R.id.widget_task_2_title, t2Title)
                        setTextViewText(R.id.widget_task_2_due, t2Due)
                        setTextColor(R.id.widget_task_2_due, if ((task2?.optLong("dueMillis") ?: Long.MAX_VALUE) <= now) android.graphics.Color.rgb(251, 146, 60) else android.graphics.Color.rgb(148, 163, 184))
                        setTextViewText(R.id.widget_task_2_type, t2Type.uppercase())
                    } else {
                        setViewVisibility(R.id.widget_task_2_container, View.GONE)
                    }

                    // More tasks indicator
                    if (count > visibleLimit) {
                        val more = count - visibleLimit
                        val moreStr = if (more == 1) "+1 more task in app" else "+$more more tasks in app"
                        setViewVisibility(R.id.widget_tasks_more, View.VISIBLE)
                        setTextViewText(R.id.widget_tasks_more, moreStr)
                    } else {
                        setViewVisibility(R.id.widget_tasks_more, View.GONE)
                    }
                }

                // Interactive touch launch intent -> navigates to dashboard/tasks
                val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("isked://home")
                )
                setOnClickPendingIntent(R.id.widget_deadlines_root, pendingIntent)
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
        WidgetHelper.scheduleNextUpdate(context)
    }
}
