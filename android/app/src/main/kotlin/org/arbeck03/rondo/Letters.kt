package org.arbeck03.rondo

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Notifies when there is a letter for the listener. Runs with the update
 * check; the Dart side (`letters.dart`) reads the same index and shows it.
 */
object Letters {
    private const val CHANNEL = "org.arbeck03.rondo/letters"
    private const val NOTIFICATION_CHANNEL = "org.arbeck03.rondo.letters"
    private const val NOTIFICATION_ID = 7311
    private const val EXTRA_LETTER = "org.arbeck03.rondo.letter"

    private const val PREFS = "letters"
    private const val KEY_URL = "url"
    private const val KEY_SLOTS = "slots"
    private const val KEY_NOTIFIED = "notified_ids"

    private val main = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null
    private var tapped = false

    fun attach(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        channel = MethodChannel(messenger, CHANNEL).apply {
            setMethodCallHandler { call, result -> handle(app, call, result) }
        }
    }

    /** Keeps the tap until Dart takes it. */
    fun onIntent(intent: Intent?) {
        if (intent?.getBooleanExtra(EXTRA_LETTER, false) != true) return
        intent.removeExtra(EXTRA_LETTER)
        tapped = true
        channel?.invokeMethod("tapped", null)
    }

    private fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "watch" -> {
                prefs(context).edit()
                    .putString(KEY_URL, call.argument<String>("url"))
                    .putStringSet(KEY_SLOTS, call.argument<List<String>>("slots").orEmpty().toSet())
                    .apply()
                result.success(null)
            }
            "takeTap" -> {
                result.success(tapped)
                tapped = false
            }
            "seen" -> {
                (call.arguments as? String)?.let { remember(context, it) }
                NotificationManagerCompat.from(context).cancel(NOTIFICATION_ID)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** Reads the index and notifies about a letter that is due, once. */
    fun check(
        context: Context,
        inFront: Boolean,
        today: String = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date()),
        fetch: (String) -> JSONObject?,
    ) {
        val prefs = prefs(context)
        val url = prefs.getString(KEY_URL, null) ?: return
        val slots = prefs.getStringSet(KEY_SLOTS, null).orEmpty()
        if (slots.isEmpty()) return
        val index = fetch(url) ?: return
        val notified = prefs.getStringSet(KEY_NOTIFIED, null).orEmpty()
        val id = slots.mapNotNull { index.optJSONObject(it) }
            .firstOrNull { it.getString("id") !in notified && today >= it.getString("from") }
            ?.getString("id") ?: return
        if (inFront) {
            // The app is open: it shows the letter itself.
            main.post { channel?.invokeMethod("arrived", null) }
            return
        }
        if (notify(context)) remember(context, id)
    }

    private fun remember(context: Context, id: String) {
        val prefs = prefs(context)
        val known = prefs.getStringSet(KEY_NOTIFIED, null).orEmpty()
        prefs.edit().putStringSet(KEY_NOTIFIED, known + id).apply()
    }

    /** False when the user has not allowed notifications. */
    private fun notify(context: Context): Boolean {
        val manager = NotificationManagerCompat.from(context)
        if (!manager.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        if (Build.VERSION.SDK_INT >= 26) {
            context.getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(
                    NOTIFICATION_CHANNEL,
                    "Messages",
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply { description = "Messages sent to you" },
            )
        }
        val open = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java)
                .setAction(Intent.ACTION_VIEW)
                .setData(Uri.parse("rondo-letter:open"))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra(EXTRA_LETTER, true),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        manager.notify(
            NOTIFICATION_ID,
            NotificationCompat.Builder(context, NOTIFICATION_CHANNEL)
                .setSmallIcon(R.drawable.ic_stat_music)
                .setAutoCancel(true)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_MESSAGE)
                .setContentTitle("A message for you")
                .setContentText("Tap to read it")
                .setContentIntent(open)
                .build(),
        )
        return true
    }

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
}
