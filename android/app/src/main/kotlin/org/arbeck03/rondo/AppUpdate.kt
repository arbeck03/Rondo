package org.arbeck03.rondo

import android.Manifest
import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.core.content.IntentCompat
import androidx.core.content.pm.PackageInfoCompat
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.TimeUnit
import kotlin.concurrent.thread

/**
 * New versions of the app: the background check that shows a notification
 * when one is announced, and the installer behind the Update button.
 *
 * The announcement is a small JSON file next to the APKs. The Dart side
 * (`app_update.dart`) reads the same file while the app is open, downloads
 * the APK and checks it; this side only installs it.
 */
object AppUpdate {
    private const val TAG = "RondoUpdate"
    private const val CHANNEL = "org.arbeck03.rondo/app_update"
    private const val NOTIFICATION_CHANNEL = "org.arbeck03.rondo.updates"
    private const val NOTIFICATION_ID = 7301
    private const val PERMISSION_REQUEST = 7302
    private const val WORK = "app-update-check"

    /** What a tapped notification asks for: "show" or "install". */
    private const val EXTRA_LAUNCH = "org.arbeck03.rondo.update"

    private const val PREFS = "app_update"
    private const val KEY_URL = "url"
    private const val KEY_NOTIFIED = "notified"
    private const val KEY_INSTALLING = "installing"
    private const val KEY_ASKED = "asked_permission"

    private val main = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null
    private var pendingLaunch: String? = null

    /** The activity while it is in front; the install dialog needs one. */
    private var resumed: Activity? = null

    val inFront get() = resumed != null

    private var pendingConfirm: Intent? = null

    /** The running install; answers about earlier ones are ignored. */
    @Volatile
    private var session = -1

    // ---- The activity's hooks ----

    fun attach(activity: Activity, messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).apply {
            setMethodCallHandler { call, result -> handle(activity, call, result) }
        }
    }

    /** Keeps what the notification asked for until Dart takes it. */
    fun onIntent(intent: Intent?) {
        val launch = intent?.getStringExtra(EXTRA_LAUNCH) ?: return
        // Once only: the activity keeps its intent when it is recreated.
        intent.removeExtra(EXTRA_LAUNCH)
        pendingLaunch = launch
        channel?.invokeMethod("launched", null)
    }

    fun onResume(activity: Activity) {
        resumed = activity
        pendingConfirm?.let {
            pendingConfirm = null
            confirm(it)
        }
    }

    fun onPause(activity: Activity) {
        if (resumed === activity) resumed = null
    }

    private fun handle(activity: Activity, call: MethodCall, result: MethodChannel.Result) {
        val context = activity.applicationContext
        when (call.method) {
            "schedule" -> {
                schedule(context, call.arguments as? String)
                result.success(null)
            }
            "askPermission" -> {
                askPermission(activity, again = call.arguments as? Boolean ?: false)
                result.success(null)
            }
            "takeLaunch" -> {
                result.success(pendingLaunch)
                pendingLaunch = null
            }
            "seen" -> {
                prefs(context).edit().putString(KEY_NOTIFIED, call.arguments as? String).apply()
                NotificationManagerCompat.from(context).cancel(NOTIFICATION_ID)
                result.success(null)
            }
            "install" -> {
                val file = File(call.arguments as String)
                thread(name = "app-update-install") {
                    val error = runCatching { install(context, file) }.exceptionOrNull()
                    main.post {
                        if (error == null) {
                            result.success(null)
                        } else {
                            Log.w(TAG, "install failed", error)
                            result.error("install", error.message ?: error.toString(), null)
                        }
                    }
                }
            }
            else -> result.notImplemented()
        }
    }

    // ---- The background check ----

    /** Checks [url] in the background from now on; null turns it off. */
    private fun schedule(context: Context, url: String?) {
        prefs(context).edit().putString(KEY_URL, url).apply()
        val work = WorkManager.getInstance(context)
        if (url == null) {
            work.cancelUniqueWork(WORK)
            return
        }
        // 15 minutes is the shortest period Android allows. The app itself
        // checks when it opens, so the first run can wait.
        val request = PeriodicWorkRequestBuilder<UpdateCheckWorker>(15, TimeUnit.MINUTES)
            .setInitialDelay(15, TimeUnit.MINUTES)
            .setConstraints(
                Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build(),
            )
            .build()
        work.enqueueUniquePeriodicWork(WORK, ExistingPeriodicWorkPolicy.KEEP, request)
    }

    /** Reads the announcement and notifies about it, once. */
    fun check(context: Context) {
        val prefs = prefs(context)
        val url = prefs.getString(KEY_URL, null) ?: return
        val release = fetch(url) ?: return
        val id = release.getString("id")
        if (release.getLong("versionCode") <= versionCode(context)) return
        if (id == prefs.getString(KEY_NOTIFIED, null)) return
        if (resumed != null) {
            // The app is open: it shows its own banner.
            main.post { channel?.invokeMethod("announced", null) }
            return
        }
        if (notifyAvailable(context, release)) {
            prefs.edit().putString(KEY_NOTIFIED, id).apply()
        }
    }

    /** The JSON file at [url], or null when there is none. Throws when offline. */
    fun fetch(url: String): JSONObject? {
        val connection = URL(url).openConnection() as HttpURLConnection
        try {
            connection.connectTimeout = 15_000
            connection.readTimeout = 15_000
            connection.useCaches = false
            if (connection.responseCode != HttpURLConnection.HTTP_OK) return null
            return JSONObject(connection.inputStream.bufferedReader().use { it.readText() })
        } finally {
            connection.disconnect()
        }
    }

    // ---- Notifications ----

    private fun askPermission(activity: Activity, again: Boolean) {
        if (NotificationManagerCompat.from(activity).areNotificationsEnabled()) return
        val permission = Manifest.permission.POST_NOTIFICATIONS
        val prefs = prefs(activity)
        val asked = prefs.getBoolean(KEY_ASKED, false)
        if (asked && !again) return
        if (Build.VERSION.SDK_INT >= 33 &&
            (!asked || activity.shouldShowRequestPermissionRationale(permission))
        ) {
            prefs.edit().putBoolean(KEY_ASKED, true).apply()
            activity.requestPermissions(arrayOf(permission), PERMISSION_REQUEST)
        } else if (again && Build.VERSION.SDK_INT >= 26) {
            // Android no longer shows its question; only its settings help.
            activity.startActivity(
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName),
            )
        }
    }

    private fun notifyAvailable(context: Context, release: JSONObject): Boolean {
        val notes = release.optJSONArray("notes")
        val lines = (0 until (notes?.length() ?: 0)).map { notes!!.getString(it) }
        val builder = notification(context)
            .setContentTitle("Rondo ${release.getString("version")} is available")
            .setContentText(lines.firstOrNull() ?: "Tap to see what's new and update")
            .setContentIntent(openApp(context, "show"))
            .addAction(0, "Update", openApp(context, "install"))
        if (lines.isNotEmpty()) {
            builder.setStyle(
                NotificationCompat.BigTextStyle().bigText(lines.joinToString("\n") { "• $it" }),
            )
        }
        return post(context, builder)
    }

    /** After an update from inside the app: Android closed it, so offer the way back. */
    fun onReplaced(context: Context) {
        val manager = NotificationManagerCompat.from(context)
        manager.cancel(NOTIFICATION_ID)
        val prefs = prefs(context)
        if (!prefs.getBoolean(KEY_INSTALLING, false)) return
        prefs.edit().remove(KEY_INSTALLING).apply()
        val version = packageInfo(context).versionName
        post(
            context,
            notification(context)
                .setContentTitle("Rondo was updated to $version")
                .setContentText("Tap to open")
                .setContentIntent(openApp(context, null)),
        )
    }

    private fun notification(context: Context): NotificationCompat.Builder {
        if (Build.VERSION.SDK_INT >= 26) {
            context.getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(
                    NOTIFICATION_CHANNEL,
                    "App updates",
                    NotificationManager.IMPORTANCE_DEFAULT,
                ).apply { description = "New versions of Rondo" },
            )
        }
        return NotificationCompat.Builder(context, NOTIFICATION_CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_music)
            .setAutoCancel(true)
            .setCategory(NotificationCompat.CATEGORY_RECOMMENDATION)
    }

    /** False when the user has not allowed notifications. */
    private fun post(context: Context, builder: NotificationCompat.Builder): Boolean {
        val manager = NotificationManagerCompat.from(context)
        if (!manager.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        manager.notify(NOTIFICATION_ID, builder.build())
        return true
    }

    private fun openApp(context: Context, launch: String?): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_VIEW)
            // PendingIntents are told apart by their data, not their extras.
            .setData(Uri.parse("rondo-update:${launch ?: "open"}"))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        if (launch != null) intent.putExtra(EXTRA_LAUNCH, launch)
        return PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    // ---- Installing ----

    private fun install(context: Context, file: File) {
        val archive = context.packageManager.getPackageArchiveInfo(file.path, 0)
            ?: error("The downloaded file is not an app")
        check(archive.packageName == context.packageName) {
            "The update is for ${archive.packageName}, not for this app"
        }
        check(PackageInfoCompat.getLongVersionCode(archive) > versionCode(context)) {
            "This version is already installed"
        }

        val installer = context.packageManager.packageInstaller
        // Sessions left over from an update that was never finished.
        installer.mySessions.forEach { runCatching { installer.abandonSession(it.sessionId) } }
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
        params.setAppPackageName(context.packageName)
        params.setSize(file.length())
        if (Build.VERSION.SDK_INT >= 31) {
            // Android asks the first time; once Rondo installed itself, the
            // Update button is enough.
            params.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
        }
        val id = installer.createSession(params)
        session = id
        try {
            installer.openSession(id).use { session ->
                session.openWrite("rondo.apk", 0, file.length()).use { output ->
                    file.inputStream().use { it.copyTo(output, 1 shl 16) }
                    session.fsync(output)
                }
                prefs(context).edit().putBoolean(KEY_INSTALLING, true).commit()
                val mutable = if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
                val status = PendingIntent.getBroadcast(
                    context,
                    id,
                    Intent(context, UpdateInstallReceiver::class.java),
                    PendingIntent.FLAG_UPDATE_CURRENT or mutable,
                )
                session.commit(status.intentSender)
            }
        } catch (error: Exception) {
            runCatching { installer.abandonSession(id) }
            throw error
        }
    }

    /** Android's answer to the install session. */
    fun onInstallStatus(context: Context, intent: Intent) {
        if (!intent.hasExtra(PackageInstaller.EXTRA_STATUS)) return
        // Abandoning an old session reports it as cancelled, possibly after
        // the next one has started.
        val id = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, session)
        if (session != -1 && id != session) return
        when (
            val status = intent.getIntExtra(
                PackageInstaller.EXTRA_STATUS,
                PackageInstaller.STATUS_FAILURE,
            )
        ) {
            PackageInstaller.STATUS_PENDING_USER_ACTION ->
                IntentCompat.getParcelableExtra(intent, Intent.EXTRA_INTENT, Intent::class.java)
                    ?.let(::confirm)
            PackageInstaller.STATUS_SUCCESS -> Unit
            else -> {
                pendingConfirm = null
                prefs(context).edit().remove(KEY_INSTALLING).apply()
                val message = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
                Log.w(TAG, "install status $status: $message")
                channel?.invokeMethod(
                    "installFailed",
                    mapOf(
                        "cancelled" to (status == PackageInstaller.STATUS_FAILURE_ABORTED),
                        "message" to when (status) {
                            PackageInstaller.STATUS_FAILURE_STORAGE ->
                                "There is not enough free space on the phone"
                            PackageInstaller.STATUS_FAILURE_CONFLICT ->
                                "The update is signed with another key than the installed app"
                            PackageInstaller.STATUS_FAILURE_BLOCKED ->
                                "The phone blocked the installation"
                            else -> message ?: "Android could not install the update"
                        },
                    ),
                )
            }
        }
    }

    /** Opens Android's install dialog, now or when the app is back in front. */
    private fun confirm(intent: Intent) {
        val activity = resumed
        if (activity == null) {
            pendingConfirm = intent
            return
        }
        activity.startActivity(intent)
    }

    // ---- Helpers ----

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun packageInfo(context: Context): PackageInfo =
        context.packageManager.getPackageInfo(context.packageName, 0)

    private fun versionCode(context: Context): Long =
        PackageInfoCompat.getLongVersionCode(packageInfo(context))
}

class UpdateCheckWorker(context: Context, params: WorkerParameters) : Worker(context, params) {
    override fun doWork(): Result {
        // A failed check waits for the next one, 15 minutes later.
        runCatching { AppUpdate.check(applicationContext) }
            .onFailure { Log.w("RondoUpdate", "check failed", it) }
        runCatching { Letters.check(applicationContext, AppUpdate.inFront, fetch = AppUpdate::fetch) }
            .onFailure { Log.w("RondoUpdate", "letters failed", it) }
        return Result.success()
    }
}

class UpdateInstallReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) =
        AppUpdate.onInstallStatus(context, intent)
}

class AppReplacedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) AppUpdate.onReplaced(context)
    }
}
