package org.arbeck03.rondo

import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Shader
import android.net.Uri
import android.view.KeyEvent
import com.ryanheise.audioservice.MediaButtonReceiver
import org.arbeck03.rondo.home_screen_widgets.HomeScreenWidgetsPlugin
import org.json.JSONObject
import java.io.File
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

/** What the home screen widgets share: files from the app, taps, the ring. */

internal const val PENDING_FLAGS = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT

internal const val EXTRA_WIDGET_TARGET = "org.arbeck03.rondo.widget.TARGET"

internal fun widgetSnapshot(context: Context, name: String): JSONObject? {
    val file = File(HomeScreenWidgetsPlugin.directory(context), name)
    if (!file.isFile) return null
    return runCatching { JSONObject(file.readText()) }.getOrNull()
}

internal fun widgetCover(path: String): Bitmap? =
    File(path).takeIf { it.isFile }?.let { BitmapFactory.decodeFile(it.path) }

internal fun JSONObject.stringOrNull(key: String): String? =
    if (isNull(key)) null else optString(key).takeIf { it.isNotEmpty() }

/** Opens the app; with a [target] ("album:<id>", "resume:<id>") right there. */
internal fun openApp(context: Context, target: String? = null): PendingIntent? {
    val intent = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
    if (target == null) return PendingIntent.getActivity(context, 0, intent, PENDING_FLAGS)
    // Extras don't tell two pending intents apart, the identifier does.
    intent.putExtra(EXTRA_WIDGET_TARGET, target)
    intent.data = Uri.fromParts("rondo-widget", target, null)
    return PendingIntent.getActivity(context, 0, intent, PENDING_FLAGS)
}

internal fun mediaButton(context: Context, keyCode: Int): PendingIntent {
    val intent = Intent(Intent.ACTION_MEDIA_BUTTON)
        .setComponent(ComponentName(context, MediaButtonReceiver::class.java))
        .putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(KeyEvent.ACTION_DOWN, keyCode))
    return PendingIntent.getBroadcast(context, keyCode, intent, PENDING_FLAGS)
}

/**
 * The ring of the app around a cover: a line from the top to where you are,
 * and a dot that is about to go on. Sizes are parts of [size].
 */
internal fun ringBitmap(
    context: Context,
    size: Int,
    progress: Float,
    cover: Bitmap?,
    stroke: Float,
    coverSize: Float,
    coverRadius: Float,
): Bitmap {
    val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    val center = size / 2f
    val line = size * stroke
    val radius = center - line * 1.4f
    val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = line
        strokeCap = Paint.Cap.ROUND
        color = context.getColor(R.color.widget_track)
    }
    canvas.drawCircle(center, center, radius, paint)
    val sweep = 360f * progress.coerceIn(0f, 1f)
    paint.color = context.getColor(R.color.widget_text)
    canvas.drawArc(
        RectF(center - radius, center - radius, center + radius, center + radius),
        -90f,
        sweep,
        false,
        paint,
    )
    paint.style = Paint.Style.FILL
    val angle = Math.toRadians(sweep - 90.0)
    canvas.drawCircle(
        center + radius * cos(angle).toFloat(),
        center + radius * sin(angle).toFloat(),
        line * 1.3f,
        paint,
    )
    val half = size * coverSize / 2
    val box = RectF(center - half, center - half, center + half, center + half)
    canvas.drawCover(box, size * coverRadius, cover, context.getColor(R.color.widget_track))
    return bitmap
}

/** [cover] cut to a square of [limit] pixels with round corners. */
internal fun roundedCover(context: Context, cover: Bitmap?, limit: Int, radius: Float): Bitmap {
    val bitmap = Bitmap.createBitmap(limit, limit, Bitmap.Config.ARGB_8888)
    val box = RectF(0f, 0f, limit.toFloat(), limit.toFloat())
    Canvas(bitmap).drawCover(box, limit * radius, cover, context.getColor(R.color.widget_track))
    return bitmap
}

private fun Canvas.drawCover(box: RectF, radius: Float, cover: Bitmap?, placeholder: Int) {
    val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
    if (cover == null) {
        paint.color = placeholder
    } else {
        val scale = max(box.width() / cover.width, box.height() / cover.height)
        paint.shader = BitmapShader(cover, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP).apply {
            setLocalMatrix(
                Matrix().apply {
                    setScale(scale, scale)
                    postTranslate(
                        box.centerX() - cover.width * scale / 2,
                        box.centerY() - cover.height * scale / 2,
                    )
                },
            )
        }
    }
    drawRoundRect(box, min(radius, box.width() / 2), min(radius, box.width() / 2), paint)
}

/** What `now_playing_widget_sync.dart` wrote about the song that plays. */
internal class WidgetState(
    val title: String,
    val artist: String,
    val playing: Boolean,
    val liked: Boolean,
    val shuffle: Boolean,
    val repeat: String,
    val cover: Bitmap?,
    /** How far into the album or queue, 0 to 1. */
    val progress: Float,
) {
    companion object {
        private const val SNAPSHOT_FILE = "now_playing.json"

        fun isSignedOut(context: Context): Boolean =
            widgetSnapshot(context, SNAPSHOT_FILE)?.optBoolean("signedOut") ?: false

        fun read(context: Context): WidgetState? {
            val json = widgetSnapshot(context, SNAPSHOT_FILE) ?: return null
            val title = json.stringOrNull("title") ?: return null
            return WidgetState(
                title = title,
                artist = json.stringOrNull("artist").orEmpty(),
                playing = json.optBoolean("playing"),
                liked = json.optBoolean("liked"),
                shuffle = json.optBoolean("shuffle"),
                repeat = json.stringOrNull("repeat") ?: "off",
                cover = json.stringOrNull("cover")?.let(::widgetCover),
                progress = json.optDouble("progress", 0.0).toFloat(),
            )
        }
    }
}
