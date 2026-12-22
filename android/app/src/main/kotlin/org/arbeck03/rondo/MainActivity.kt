package org.arbeck03.rondo

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.KeyEvent
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    companion object {
        private const val VOLUME_KEYS_CHANNEL = "org.arbeck03.rondo/volume_keys"
        private const val APP_ICON_CHANNEL = "org.arbeck03.rondo/app_icon"
        private const val DEVICE_CHANNEL = "org.arbeck03.rondo/device"
    }

    private var volumeKeysChannel: MethodChannel? = null
    private var captureVolumeKeys = false

    override fun onCreate(savedInstanceState: Bundle?) {
        CrashLog.install(this)
        super.onCreate(savedInstanceState)
        // A recreated activity still has the intent it was first opened with.
        if (savedInstanceState == null) AppUpdate.onIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        AppUpdate.onIntent(intent)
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
