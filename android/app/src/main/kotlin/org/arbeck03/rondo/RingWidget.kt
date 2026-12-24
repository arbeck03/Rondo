package org.arbeck03.rondo

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.view.KeyEvent
import android.widget.RemoteViews

/** The ring, 2 by 2: how far into the album. Tap to pause or go on. */
class RingWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val state = if (WidgetState.isSignedOut(context)) null else WidgetState.read(context)
        val views = RemoteViews(context.packageName, R.layout.widget_ring).apply {
            setImageViewBitmap(
                R.id.widget_ring,
                ringBitmap(
                    context,
                    size = 408,
                    progress = state?.progress ?: 0f,
                    cover = state?.cover,
                    stroke = 0.05f,
                    coverSize = 0.53f,
                    coverRadius = 0.1f,
                ),
            )
            setContentDescription(
                R.id.widget_ring,
                if (state == null) {
                    context.getString(R.string.widget_idle_subtitle)
                } else {
                    val action = if (state.playing) R.string.widget_pause else R.string.widget_play
                    "${context.getString(action)}, ${state.title}"
                },
            )
            setOnClickPendingIntent(
                R.id.widget_root,
                if (state == null) {
                    openApp(context)
                } else {
                    mediaButton(context, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE)
                },
            )
        }
        manager.updateAppWidget(ids, views)
    }
}
