package com.rhundei.trakki

import android.app.UiModeManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Full screen from the start, like the app itself, so Flutter's splash
        // never changes size and its centered pictures never shift.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.setDecorFitsSystemWindows(false)
        }
        // Android 12 and later fade their splash out, which would cover the
        // start of Flutter's animation. Remove it at once instead.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { it.remove() }
        }
        super.onCreate(savedInstanceState)
    }

    // The other end is lib/app/theme/app_night_mode.dart.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.rhundei.trakki/night_mode",
        ).setMethodCallHandler { call, result ->
            if (call.method == "setNightMode") {
                setNightMode(call.arguments as? String)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    // Android remembers this for the app, so the next splash has the chosen
    // color. Before Android 12 there is nothing to set.
    private fun setNightMode(choice: String?) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        getSystemService(UiModeManager::class.java).setApplicationNightMode(
            when (choice) {
                "light" -> UiModeManager.MODE_NIGHT_NO
                "dark" -> UiModeManager.MODE_NIGHT_YES
                // For a single app, AUTO means no choice: follow the phone.
                else -> UiModeManager.MODE_NIGHT_AUTO
            },
        )
    }
}
