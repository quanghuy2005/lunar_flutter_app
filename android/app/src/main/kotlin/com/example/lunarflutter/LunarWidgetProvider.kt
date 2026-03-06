package com.example.lunarflutter

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews

class LunarWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs: SharedPreferences =
                context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)

            val lunarDate = prefs.getString("lunar_date", "-- tháng --") ?: "-- tháng --"
            val solarDate = prefs.getString("solar_date", "--/--/----") ?: "--/--/----"
            val status = prefs.getString("day_status", "---") ?: "---"
            val event1 = prefs.getString("event_1", "• Không có sự kiện") ?: "• Không có sự kiện"
            val event2 = prefs.getString("event_2", "") ?: ""
            val event3 = prefs.getString("event_3", "") ?: ""

            val views = RemoteViews(context.packageName, R.layout.lunar_widget_layout)
            views.setTextViewText(R.id.widget_lunar_date, lunarDate)
            views.setTextViewText(R.id.widget_solar_date, solarDate)
            views.setTextViewText(R.id.widget_status, status)
            views.setTextViewText(R.id.widget_event_1, event1)

            if (event2.isNotEmpty()) {
                views.setTextViewText(R.id.widget_event_2, event2)
                views.setViewVisibility(R.id.widget_event_2, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.widget_event_2, View.GONE)
            }

            if (event3.isNotEmpty()) {
                views.setTextViewText(R.id.widget_event_3, event3)
                views.setViewVisibility(R.id.widget_event_3, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.widget_event_3, View.GONE)
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
