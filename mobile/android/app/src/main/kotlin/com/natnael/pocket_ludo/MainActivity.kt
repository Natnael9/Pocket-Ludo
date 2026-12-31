package com.natnael.pocket_ludo

import android.content.Intent
import com.google.zxing.client.android.Intents
import com.journeyapps.barcodescanner.ScanOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val scanRequest = 0x4C55
    private var pendingScan: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pocket_ludo/qr")
            .setMethodCallHandler { call, result ->
                when {
                    call.method != "scan" -> result.notImplemented()
                    pendingScan != null -> result.error("busy", "Scanner already open", null)
                    else -> {
                        pendingScan = result
                        val options = ScanOptions()
                            .setDesiredBarcodeFormats(ScanOptions.QR_CODE)
                            .setPrompt("Scan the QR code in the Pocket Ludo lobby")
                            .setBeepEnabled(false)
                            .setOrientationLocked(false)
                        try {
                            startActivityForResult(options.createScanIntent(this), scanRequest)
                        } catch (e: RuntimeException) {
                            pendingScan = null
                            result.error("camera", "Cannot open camera", null)
                        }
                    }
                }
            }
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

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != scanRequest) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pendingScan ?: return
        pendingScan = null
        when {
            data?.getBooleanExtra(Intents.Scan.MISSING_CAMERA_PERMISSION, false) == true ->
                result.error("permission", "Camera access denied", null)
            resultCode == RESULT_OK -> result.success(data?.getStringExtra(Intents.Scan.RESULT))
            else -> result.success(null)
        }
    }
}
