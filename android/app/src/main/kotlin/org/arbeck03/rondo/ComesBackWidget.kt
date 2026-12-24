package org.arbeck03.rondo

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.view.View
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Comes back, 4 by 2: one album a day. The app writes the coming days ahead,
 * each with the reason that is true on that day.
 */
class ComesBackWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val days = widgetSnapshot(context, HOME_FILE)?.optJSONArray("comesBack")
        val entry = (0 until (days?.length() ?: 0))
            .mapNotNull { days?.optJSONObject(it) }
            .firstOrNull { it.optString("day") == today }
        val views = RemoteViews(context.packageName, R.layout.widget_comes_back).apply {
            if (entry != null) {
                setImageViewBitmap(
                    R.id.widget_cover,
                    roundedCover(
                        context,
                        entry.stringOrNull("cover")?.let(::widgetCover),
                        limit = 372,
                        radius = 0.113f,
                    ),
                )
                setTextViewText(R.id.widget_title, entry.optString("title"))
                setTextViewText(R.id.widget_artist, entry.optString("album"))
            }
            setViewVisibility(R.id.widget_cover, if (entry == null) View.GONE else View.VISIBLE)
            setOnClickPendingIntent(
                R.id.widget_root,
                openApp(context, entry?.stringOrNull("id")?.let { "album:$it" }),
            )
        }
        manager.updateAppWidget(ids, views)
    }
}

internal const val HOME_FILE = "home.json"
