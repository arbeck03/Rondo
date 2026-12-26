package org.arbeck03.rondo

import android.content.Intent
import android.media.MediaRouter2
import android.os.Build
import android.os.Bundle
import android.os.StatFs
import android.provider.Settings
import android.view.KeyEvent
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    companion object {
        private const val VOLUME_KEYS_CHANNEL = "org.arbeck03.rondo/volume_keys"
        private const val SYSTEM_OUTPUTS_CHANNEL = "org.arbeck03.rondo/system_outputs"
        private const val APP_ICON_CHANNEL = "org.arbeck03.rondo/app_icon"
        private const val PHONE_STORAGE_CHANNEL = "org.arbeck03.rondo/phone_storage"
        private const val WIDGET_TAP_CHANNEL = "org.arbeck03.rondo/widget_tap"
        private const val DEVICE_CHANNEL = "org.arbeck03.rondo/device"
    }

    private var volumeKeysChannel: MethodChannel? = null
    private var captureVolumeKeys = false
    private var widgetTapChannel: MethodChannel? = null

    /** What was tapped on a widget, until the app asks for it. */
    private var widgetTarget: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        CrashLog.install(this)
        super.onCreate(savedInstanceState)
        // A recreated activity still has the intent it was first opened with.
        if (savedInstanceState == null) {
            AppUpdate.onIntent(intent)
            Letters.onIntent(intent)
            onWidgetIntent(intent)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        AppUpdate.onIntent(intent)
        Letters.onIntent(intent)
        onWidgetIntent(intent)
    }

    private fun onWidgetIntent(intent: Intent?) {
        // From the list of recent apps the old intent comes back.
        if ((intent?.flags ?: 0) and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        widgetTarget = intent?.getStringExtra(EXTRA_WIDGET_TARGET) ?: return
        widgetTapChannel?.invokeMethod("tapped", null)
    }

    override fun onResume() {
        super.onResume()
        AppUpdate.onResume(this)
    }

    override fun onPause() {
        AppUpdate.onPause(this)
        super.onPause()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        AppUpdate.attach(this, flutterEngine.dartExecutor.binaryMessenger)
        Letters.attach(this, flutterEngine.dartExecutor.binaryMessenger)
        volumeKeysChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VOLUME_KEYS_CHANNEL)
            .apply {
                setMethodCallHandler { call, result ->
                    when (call.method) {
                        "setCapture" -> {
                            captureVolumeKeys = call.arguments as? Boolean ?: false
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                }
            }
        widgetTapChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_TAP_CHANNEL).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    result.success(widgetTarget)
                    widgetTarget = null
                } else {
                    result.notImplemented()
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PHONE_STORAGE_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "room") {
                    val stat = StatFs(filesDir.path)
                    result.success(mapOf("free" to stat.availableBytes, "total" to stat.totalBytes))
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SYSTEM_OUTPUTS_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "open") result.success(openOutputSwitcher()) else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_ICON_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "setTheme") {
                    ThemedAppIcon.request(applicationContext, call.arguments as? String)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "name") {
                    result.success(runCatching { deviceName() }.getOrDefault(Build.MODEL))
                } else {
                    result.notImplemented()
                }
            }
    }

    /**
     * Android's output switcher: an API since 14, a settings panel on 10 to
     * 13, and the Bluetooth settings where neither is there.
     */
    private fun openOutputSwitcher(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            val shown = runCatching { MediaRouter2.getInstance(this).showSystemOutputSwitcher() }
            if (shown.getOrDefault(false)) return true
        }
        val panel = Intent("com.android.settings.panel.action.MEDIA_OUTPUT")
            .putExtra("com.android.settings.panel.extra.PACKAGE_NAME", packageName)
        return listOf(panel, Intent(Settings.ACTION_BLUETOOTH_SETTINGS))
            .any { runCatching { startActivity(it) }.isSuccess }
    }

    /** The name the user gave the device, or its model. */
    private fun deviceName(): String =
        Settings.Global.getString(contentResolver, Settings.Global.DEVICE_NAME)
            ?.takeIf { it.isNotBlank() } ?: Build.MODEL

    override fun onStop() {
        super.onStop()
        runCatching { ThemedAppIcon.apply(applicationContext) }
            .onFailure { android.util.Log.w("Rondo", "app icon switch failed", it) }
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (captureVolumeKeys) {
            val direction = when (event.keyCode) {
                KeyEvent.KEYCODE_VOLUME_UP -> "up"
                KeyEvent.KEYCODE_VOLUME_DOWN -> "down"
                else -> null
            }
            if (direction != null) {
                if (event.action == KeyEvent.ACTION_DOWN) {
                    volumeKeysChannel?.invokeMethod("press", direction)
                }
                return true
            }
        }
        return super.dispatchKeyEvent(event)
    }
}
