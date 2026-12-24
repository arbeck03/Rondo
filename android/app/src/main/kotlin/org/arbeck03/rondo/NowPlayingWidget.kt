package org.arbeck03.rondo

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.media.browse.MediaBrowser
import android.media.session.MediaController
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.util.TypedValue
import android.view.KeyEvent
import android.view.View
import android.widget.RemoteViews
import com.ryanheise.audioservice.AudioService

class NowPlayingWidget : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_CUSTOM) {
            intent.getStringExtra(EXTRA_CUSTOM_ACTION)?.let {
                sendCustomAction(context, it, goAsync())
            }
            return
        }
        super.onReceive(context, intent)
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val state = WidgetState.read(context)
        for (id in ids) manager.updateAppWidget(id, views(context, manager, id, state))
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) {
        manager.updateAppWidget(id, views(context, manager, id, WidgetState.read(context)))
    }

    private fun views(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        state: WidgetState?,
    ): RemoteViews {
        if (WidgetState.isSignedOut(context)) return renderSignedOut(context)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return RemoteViews(
                buildMap {
                    for (width in listOf(COMPACT_MIN_WIDTH, FULL_MIN_WIDTH, WIDE_MIN_WIDTH)) {
                        for (height in listOf(LOW_HEIGHT, TALL_MIN_HEIGHT)) {
                            put(SizeF(width, height), render(context, state, width, height))
                        }
                    }
                },
            )
        }
        val options = manager.getAppWidgetOptions(id)
        return render(
            context,
            state,
            options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH).toFloat(),
            options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT).toFloat(),
        )
    }

    /**
     * The cover is as wide as the widget is high, so a tall one has room for
     * three buttons. Shuffle, repeat and the heart show where they still fit.
     */
    private fun render(
        context: Context,
        state: WidgetState?,
        width: Float,
        height: Float,
    ): RemoteViews {
        val tall = height >= TALL_MIN_HEIGHT
        val full = width >= if (tall) WIDE_MIN_WIDTH else FULL_MIN_WIDTH
        val foreground = context.getColor(R.color.widget_text)

        return RemoteViews(context.packageName, R.layout.widget_now_playing).apply {
            setTextViewTextSize(R.id.widget_title, TypedValue.COMPLEX_UNIT_SP, if (tall) 18f else 14f)
            setTextViewTextSize(R.id.widget_artist, TypedValue.COMPLEX_UNIT_SP, if (tall) 14f else 12f)
            setTextViewText(
                R.id.widget_title,
                state?.title ?: context.getString(R.string.widget_idle_title),
            )
            setTextViewText(
                R.id.widget_artist,
                state?.artist ?: context.getString(R.string.widget_idle_subtitle),
            )

            val open = openApp(context)
            setOnClickPendingIntent(R.id.widget_root, open)
            setOnClickPendingIntent(R.id.widget_cover, open)
            setOnClickPendingIntent(R.id.widget_info, open)
            setViewVisibility(R.id.widget_controls, View.VISIBLE)

            val cover = state?.cover
            if (cover != null) {
                setImageViewBitmap(R.id.widget_cover, cover)
            } else {
                setImageViewResource(R.id.widget_cover, R.drawable.ic_widget_logo)
            }

            val playing = state?.playing ?: false
            setImageViewResource(
                R.id.widget_play_pause,
                if (playing) R.drawable.ic_widget_pause else R.drawable.ic_widget_play,
            )
            setContentDescription(
                R.id.widget_play_pause,
                context.getString(if (playing) R.string.widget_pause else R.string.widget_play),
            )
            for ((id, keyCode) in MEDIA_BUTTONS) {
                setInt(id, "setColorFilter", foreground)
                setOnClickPendingIntent(id, mediaButton(context, keyCode))
            }

            val heart = state != null && (full || !tall)
            setViewVisibility(R.id.widget_like, if (heart) View.VISIBLE else View.GONE)
            if (state != null && heart) {
                val liked = state.liked
                setImageViewResource(
                    R.id.widget_like,
                    if (liked) R.drawable.ic_auto_favourite else R.drawable.ic_auto_favourite_border,
                )
                setContentDescription(
                    R.id.widget_like,
                    context.getString(if (liked) R.string.widget_unlike else R.string.widget_like),
                )
                setInt(
                    R.id.widget_like,
                    "setColorFilter",
                    if (liked) context.getColor(R.color.widget_on) else foreground,
                )
                setOnClickPendingIntent(R.id.widget_like, customAction(context, FAVOURITE_ACTION))
            }

            val toggles = if (full) View.VISIBLE else View.GONE
            setViewVisibility(R.id.widget_shuffle, toggles)
            setViewVisibility(R.id.widget_repeat, toggles)
            if (full) {
                val shuffle = state?.shuffle ?: false
                setImageViewResource(
                    R.id.widget_shuffle,
                    if (shuffle) R.drawable.ic_widget_shuffle_on else R.drawable.ic_widget_shuffle,
                )
                setToggleColor(context, R.id.widget_shuffle, on = shuffle)
                setOnClickPendingIntent(R.id.widget_shuffle, customAction(context, SHUFFLE_ACTION))

                val repeat = state?.repeat ?: "off"
                setImageViewResource(
                    R.id.widget_repeat,
                    when (repeat) {
                        "all" -> R.drawable.ic_widget_repeat_on
                        "one" -> R.drawable.ic_widget_repeat_one_on
                        else -> R.drawable.ic_widget_repeat
                    },
                )
                setToggleColor(context, R.id.widget_repeat, on = repeat != "off")
                setOnClickPendingIntent(R.id.widget_repeat, customAction(context, REPEAT_ACTION))
            }
        }
    }

    private fun renderSignedOut(context: Context): RemoteViews =
        RemoteViews(context.packageName, R.layout.widget_now_playing).apply {
            setTextViewText(R.id.widget_title, context.getString(R.string.widget_idle_title))
            setTextViewText(
                R.id.widget_artist,
                context.getString(R.string.widget_signed_out_subtitle),
            )
            setImageViewResource(R.id.widget_cover, R.drawable.ic_widget_logo)
            setViewVisibility(R.id.widget_like, View.GONE)
            setViewVisibility(R.id.widget_controls, View.GONE)
            setOnClickPendingIntent(R.id.widget_root, openApp(context))
        }

    /** Ice blue means on, as in the app. */
    private fun RemoteViews.setToggleColor(context: Context, id: Int, on: Boolean) {
        setInt(id, "setColorFilter", context.getColor(if (on) R.color.widget_on else R.color.widget_text))
    }

    private fun customAction(context: Context, action: String): PendingIntent {
        val intent = Intent(context, NowPlayingWidget::class.java)
            .setAction(ACTION_CUSTOM)
            .putExtra(EXTRA_CUSTOM_ACTION, action)
        return PendingIntent.getBroadcast(context, action.hashCode(), intent, PENDING_FLAGS)
    }

    private fun sendCustomAction(receiverContext: Context, action: String, pending: PendingResult) {
        val context = receiverContext.applicationContext
        var finished = false
        lateinit var browser: MediaBrowser
        fun finish() {
            if (finished) return
            finished = true
            browser.disconnect()
            pending.finish()
        }
        browser = MediaBrowser(
            context,
            ComponentName(context, AudioService::class.java),
            object : MediaBrowser.ConnectionCallback() {
                override fun onConnected() {
                    MediaController(context, browser.sessionToken)
                        .transportControls
                        .sendCustomAction(action, null)
                    finish()
                }

                override fun onConnectionFailed() = finish()

                override fun onConnectionSuspended() = finish()
            },
            null,
        )
        browser.connect()
    }

    private companion object {
        const val ACTION_CUSTOM = "org.arbeck03.rondo.widget.CUSTOM_ACTION"
        const val EXTRA_CUSTOM_ACTION = "action"
        const val SHUFFLE_ACTION = "rondo.shuffle"
        const val REPEAT_ACTION = "rondo.repeat"
        const val FAVOURITE_ACTION = "rondo.favourite"
        const val COMPACT_MIN_WIDTH = 180f
        const val FULL_MIN_WIDTH = 300f
        const val WIDE_MIN_WIDTH = 420f
        const val LOW_HEIGHT = 40f
        const val TALL_MIN_HEIGHT = 120f

        val MEDIA_BUTTONS = listOf(
            R.id.widget_previous to KeyEvent.KEYCODE_MEDIA_PREVIOUS,
            R.id.widget_play_pause to KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE,
            R.id.widget_next to KeyEvent.KEYCODE_MEDIA_NEXT,
        )
    }
}
