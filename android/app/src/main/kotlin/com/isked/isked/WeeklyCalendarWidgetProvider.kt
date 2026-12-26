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
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

class WeeklyCalendarWidgetProvider : HomeWidgetProvider() {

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
        val calendar = Calendar.getInstance()
        val currentCalDay = calendar.get(Calendar.DAY_OF_WEEK)
        val currentDayOfWeek = when (currentCalDay) {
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

        val rawJson = WidgetHelper.scheduleJson(context, prefs)
        val leadMinutes = WidgetHelper.leadMinutes(context, prefs)

        val use24h = WidgetHelper.use24h(context, prefs)
        var dataError = false
        val entriesByDay = mutableMapOf<Int, MutableList<JSONObject>>()
        if (rawJson.isNotEmpty()) {
            try {
                val jsonArray = JSONArray(rawJson)
                for (i in 0 until jsonArray.length()) {
                    val item = jsonArray.optJSONObject(i) ?: continue
                    if (!WidgetHelper.validEntry(item)) continue
                    val d = item.optInt("dayOfWeek", 0)
                    entriesByDay.getOrPut(d) { mutableListOf() }.add(item)
                }
                for ((_, list) in entriesByDay) {
                    list.sortBy { parseTimeToMinutes(it.optString("startTime", "00:00")) }
                }
            } catch (e: Exception) {
                dataError = true
                android.util.Log.e("iSkedWidget", "Could not read weekly schedule", e)
            }
        }

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_weekly_calendar).apply {
                val totalSessions = entriesByDay.values.sumOf { it.size }
                val ready = rawJson.isNotEmpty() && !dataError
                setTextViewText(R.id.widget_weekly_summary, if (dataError) "Could not load" else if (!ready) "Open app to load" else "$totalSessions classes")
                val weekend = listOf(6 to "SAT", 7 to "SUN").mapNotNull { (day, label) ->
                    val items = entriesByDay[day] ?: return@mapNotNull null
                    val first = items.firstOrNull() ?: return@mapNotNull null
                    "$label: ${WidgetHelper.formatTime(first.optString("startTime"), use24h)} ${first.optString("title")}${if (items.size > 1) " +${items.size - 1} more" else ""}"
                }
                setTextViewText(R.id.widget_weekend_summary, weekend.joinToString("\n"))
                setViewVisibility(R.id.widget_weekend_summary, if (weekend.isEmpty()) View.GONE else View.VISIBLE)
                val freeTextIds = intArrayOf(R.id.day_1_free_text, R.id.day_2_free_text, R.id.day_3_free_text, R.id.day_4_free_text, R.id.day_5_free_text)
                val dayLabels = arrayOf("MON", "TUE", "WED", "THU", "FRI")

                val headerIds = intArrayOf(
                    R.id.day_1_header,
                    R.id.day_2_header,
                    R.id.day_3_header,
                    R.id.day_4_header,
                    R.id.day_5_header
                )

                // Single class view IDs
                val singleCardIds = intArrayOf(
                    R.id.day_1_single_card,
                    R.id.day_2_single_card,
                    R.id.day_3_single_card,
                    R.id.day_4_single_card,
                    R.id.day_5_single_card
                )
                val singleTimeIds = intArrayOf(
                    R.id.day_1_single_time,
                    R.id.day_2_single_time,
                    R.id.day_3_single_time,
                    R.id.day_4_single_time,
                    R.id.day_5_single_time
                )
                val singleTitleIds = intArrayOf(
                    R.id.day_1_single_title,
                    R.id.day_2_single_title,
                    R.id.day_3_single_title,
                    R.id.day_4_single_title,
                    R.id.day_5_single_title
                )
                val singleLocIds = intArrayOf(
                    R.id.day_1_single_loc,
                    R.id.day_2_single_loc,
                    R.id.day_3_single_loc,
                    R.id.day_4_single_loc,
                    R.id.day_5_single_loc
                )

                // Double class view IDs
                val doubleContainerIds = intArrayOf(
                    R.id.day_1_double_container,
                    R.id.day_2_double_container,
                    R.id.day_3_double_container,
                    R.id.day_4_double_container,
                    R.id.day_5_double_container
                )
                val card1Ids = intArrayOf(
                    R.id.day_1_card_1,
                    R.id.day_2_card_1,
                    R.id.day_3_card_1,
                    R.id.day_4_card_1,
                    R.id.day_5_card_1
                )
                val time1Ids = intArrayOf(
                    R.id.day_1_time_1,
                    R.id.day_2_time_1,
                    R.id.day_3_time_1,
                    R.id.day_4_time_1,
                    R.id.day_5_time_1
                )
                val title1Ids = intArrayOf(
                    R.id.day_1_title_1,
                    R.id.day_2_title_1,
                    R.id.day_3_title_1,
                    R.id.day_4_title_1,
                    R.id.day_5_title_1
                )
                val loc1Ids = intArrayOf(
                    R.id.day_1_loc_1,
                    R.id.day_2_loc_1,
                    R.id.day_3_loc_1,
                    R.id.day_4_loc_1,
                    R.id.day_5_loc_1
                )

                val card2Ids = intArrayOf(
                    R.id.day_1_card_2,
                    R.id.day_2_card_2,
                    R.id.day_3_card_2,
                    R.id.day_4_card_2,
                    R.id.day_5_card_2
                )
                val time2Ids = intArrayOf(
                    R.id.day_1_time_2,
                    R.id.day_2_time_2,
                    R.id.day_3_time_2,
                    R.id.day_4_time_2,
                    R.id.day_5_time_2
                )
                val title2Ids = intArrayOf(
                    R.id.day_1_title_2,
                    R.id.day_2_title_2,
                    R.id.day_3_title_2,
                    R.id.day_4_title_2,
                    R.id.day_5_title_2
                )
                val loc2Ids = intArrayOf(
                    R.id.day_1_loc_2,
                    R.id.day_2_loc_2,
                    R.id.day_3_loc_2,
                    R.id.day_4_loc_2,
                    R.id.day_5_loc_2
                )

                // Free day view IDs
                val freeCardIds = intArrayOf(
                    R.id.day_1_free_card,
                    R.id.day_2_free_card,
                    R.id.day_3_free_card,
                    R.id.day_4_free_card,
                    R.id.day_5_free_card
                )

                for (i in 0 until 5) {
                    val dayNum = i + 1 // 1=Mon, 2=Tue, 3=Wed, 4=Thu, 5=Fri
                    val isToday = (currentDayOfWeek == dayNum)

                    val dayEntries = entriesByDay[dayNum] ?: emptyList()
                    // Advance past finished classes so the third/fourth class can become visible.
                    val upcoming = if (isToday) dayEntries.filter { WidgetHelper.parseTime(it.optString("endTime")) > currentMinutes } else dayEntries
                    val visible = if (upcoming.isEmpty() && isToday) dayEntries.takeLast(2) else upcoming.take(2)
                    val entry1 = visible.getOrNull(0)
                    val entry2 = visible.getOrNull(1)
                    val title1 = entry1?.optString("title") ?: ""
                    val title2 = entry2?.optString("title") ?: ""
                    val time1 = entry1?.let { WidgetHelper.formatTime(it.optString("startTime"), use24h) } ?: ""
                    val time2 = entry2?.let { WidgetHelper.formatTime(it.optString("startTime"), use24h) } ?: ""
                    val loc1 = entry1?.optString("location") ?: ""
                    val extra = (dayEntries.size - visible.size).coerceAtLeast(0)
                    val loc2 = listOfNotNull(entry2?.optString("location")?.takeIf { it.isNotBlank() },
                        if (extra > 0) "+$extra other" else null).joinToString(" · ")
                    setTextViewText(headerIds[i], if (dayEntries.isEmpty()) dayLabels[i] else "${dayLabels[i]} · ${dayEntries.size}")
                    setTextViewText(freeTextIds[i], if (ready) "Free" else "—")
                    setTextColor(time1Ids[i], WidgetHelper.subjectAccent(entry1))
                    setTextColor(time2Ids[i], WidgetHelper.subjectAccent(entry2))
                    setTextColor(singleTimeIds[i], WidgetHelper.subjectAccent(entry1))

                    // ONLY highlight if today AND class is currently LIVE or within class reminder lead time!
                    val isClass1Active = isToday && isClassActiveOrWithinReminder(entry1, currentMinutes, leadMinutes)
                    val isClass2Active = isToday && isClassActiveOrWithinReminder(entry2, currentMinutes, leadMinutes)

                    // Day Header Pill: Lights up in coral orange if it is the day today!
                    if (isToday) {
                        setInt(headerIds[i], "setBackgroundResource", R.drawable.widget_day_header_today)
                    } else {
                        setInt(headerIds[i], "setBackgroundResource", R.drawable.widget_day_header_normal)
                    }

                    if (title1.isNotEmpty() && title2.isNotEmpty()) {
                        // 2 Classes -> Show 2 separate rounded bordered cards
                        setViewVisibility(singleCardIds[i], View.GONE)
                        setViewVisibility(freeCardIds[i], View.GONE)
                        setViewVisibility(doubleContainerIds[i], View.VISIBLE)

                        val bg1 = if (isClass1Active) R.drawable.widget_subject_card_today else R.drawable.widget_subject_card_normal
                        setInt(card1Ids[i], "setBackgroundResource", bg1)
                        setTextViewText(time1Ids[i], time1)
                        setTextViewText(title1Ids[i], title1)
                        setTextViewText(loc1Ids[i], loc1)

                        val bg2 = if (isClass2Active) R.drawable.widget_subject_card_today else R.drawable.widget_subject_card_normal
                        setInt(card2Ids[i], "setBackgroundResource", bg2)
                        setTextViewText(time2Ids[i], time2)
                        setTextViewText(title2Ids[i], title2)
                        setTextViewText(loc2Ids[i], loc2)
                    } else if (title1.isNotEmpty()) {
                        // 1 Class -> Show full-height rounded bordered card
                        setViewVisibility(doubleContainerIds[i], View.GONE)
                        setViewVisibility(freeCardIds[i], View.GONE)
                        setViewVisibility(singleCardIds[i], View.VISIBLE)

                        val singleBg = if (isClass1Active) R.drawable.widget_subject_card_today else R.drawable.widget_subject_card_normal
                        setInt(singleCardIds[i], "setBackgroundResource", singleBg)
                        setTextViewText(singleTimeIds[i], time1)
                        setTextViewText(singleTitleIds[i], title1)
                        setTextViewText(singleLocIds[i], loc1)
                    } else {
                        // 0 Classes -> Show Free card (always clean normal)
                        setViewVisibility(singleCardIds[i], View.GONE)
                        setViewVisibility(doubleContainerIds[i], View.GONE)
                        setViewVisibility(freeCardIds[i], View.VISIBLE)

                        setInt(freeCardIds[i], "setBackgroundResource", R.drawable.widget_subject_card_normal)
                    }
                }

                // Deep-link to open the app to /schedule
                val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("isked://schedule")
                )
                setOnClickPendingIntent(R.id.widget_weekly_root, pendingIntent)
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
        WidgetHelper.scheduleNextUpdate(context)
    }

    private fun isClassActiveOrWithinReminder(entry: JSONObject?, currentMinutes: Int, leadMinutes: Int): Boolean {
        if (entry == null || !WidgetHelper.validEntry(entry)) return false
        val start = WidgetHelper.parseTime(entry.optString("startTime"))
        val end = WidgetHelper.parseTime(entry.optString("endTime"))
        return currentMinutes in (start - leadMinutes) until end
    }
    private fun parseTimeToMinutes(time: String): Int = WidgetHelper.parseTime(time)
}
