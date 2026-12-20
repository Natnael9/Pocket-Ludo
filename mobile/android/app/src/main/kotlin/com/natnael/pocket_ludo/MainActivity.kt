package com.natnael.pocket_ludo

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences("profile", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pocket_ludo/profile")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> result.success(prefs.getString(call.arguments as String, null))
                    "write" -> {
                        prefs.edit().putString(call.argument<String>("key"), call.argument<String>("value")).apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
