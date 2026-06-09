package com.taskflow.taskflow

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class TaskFlowWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetManagerIds: IntArray,
    ) {
        for (appWidgetId in appWidgetManagerIds) {
            val views = RemoteViews(context.packageName, R.layout.taskflow_widget)
            val widgetData = HomeWidgetPlugin.getData(context)
            val todayCount = widgetData.getInt("today_count", 0)
            val pendingCount = widgetData.getInt("pending_count", 0)

            views.setTextViewText(
                R.id.widget_today_count,
                "$todayCount tasks today",
            )
            views.setTextViewText(
                R.id.widget_pending_count,
                "$pendingCount pending",
            )

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
