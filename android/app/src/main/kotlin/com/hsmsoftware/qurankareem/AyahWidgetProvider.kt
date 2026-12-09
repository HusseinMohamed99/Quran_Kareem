package com.hsmsoftware.qurankareem

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class AyahWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.ayah_widget).apply {
                setTextViewText(
                    R.id.ayah_text,
                    widgetData.getString("ayah_text", "آية اليوم")
                )
                setTextViewText(
                    R.id.ayah_ref,
                    widgetData.getString("ayah_ref", "قرآن كريم")
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
