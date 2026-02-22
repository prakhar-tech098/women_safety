package com.example.women_safety

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.example.women_safety/sos"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Start the foreground service as soon as the app launches.
        // This keeps shake detection alive when the screen is locked.
        SosService.start(this)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "autoCall" -> {
                    val number = call.argument<String>("number")
                    if (number != null) {
                        try {
                            val intent = Intent(Intent.ACTION_CALL).apply {
                                data = Uri.parse("tel:$number")
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("CALL_FAILED", e.message, null)
                        }
                    } else {
                        result.error("INVALID_NUMBER", "Phone number was null", null)
                    }
                }
                "startForegroundService" -> {
                    SosService.start(this)
                    result.success(true)
                }
                "stopForegroundService" -> {
                    SosService.stop(this)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        // Keep the service running even when activity is destroyed (screen locked)
        // Do NOT stop the service here
        super.onDestroy()
    }
}
