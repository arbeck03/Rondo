package org.arbeck03.rondo

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.view.View
import android.widget.RemoteViews

/** Left halfway, 4 by 2: up to four albums with what is left. Tap to go on. */
class LeftHalfwayWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val points = widgetSnapshot(context, HOME_FILE)?.optJSONArray("leftOff")
        val count = points?.length() ?: 0
        val views = RemoteViews(context.packageName, R.layout.widget_left_halfway).apply {
            removeAllViews(R.id.widget_items)
            setViewVisibility(R.id.widget_title, if (count == 0) View.VISIBLE else View.GONE)
            setOnClickPendingIntent(R.id.widget_root, openApp(context))
            for (index in 0 until count) {
                val point = points?.optJSONObject(index) ?: continue
                val left = point.stringOrNull("left")
                val item = RemoteViews(context.packageName, R.layout.widget_left_halfway_item)
                item.setImageViewBitmap(
                    R.id.widget_ring,
                    ringBitmap(
                        context,
                        size = 174,
                        progress = point.optDouble("progress", 0.0).toFloat(),
                        cover = point.stringOrNull("cover")?.let(::widgetCover),
                        stroke = 0.055f,
                        coverSize = 0.586f,
                        coverRadius = 0.138f,
                    ),
                )
                item.setTextViewText(R.id.widget_left, left.orEmpty())
                item.setContentDescription(
                    R.id.widget_ring,
                    listOfNotNull(point.stringOrNull("title"), left).joinToString(", "),
                )
                item.setOnClickPendingIntent(
                    R.id.widget_item,
                    openApp(context, "resume:${point.optString("id")}"),
                )
                addView(R.id.widget_items, item)
            }
        }
        manager.updateAppWidget(ids, views)
    }
}
