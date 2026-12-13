package __PACKAGE__

import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "noir_boost/crosshair"
        ).setMethodCallHandler { call, result ->
            val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()

            when (call.method) {
                "start", "update" -> {
                    if (!Settings.canDrawOverlays(this)) {
                        result.error("PERMISSION", "Overlay permission required", null)
                        return@setMethodCallHandler
                    }

                    val intent = Intent(this, CrosshairOverlayService::class.java)
                    intent.action = if (call.method == "start") "START" else "UPDATE"
                    intent.putExtra("design", (args["design"] as? Number)?.toInt() ?: 0)
                    intent.putExtra("color", (args["color"] as? Number)?.toInt() ?: -12648448)
                    intent.putExtra("opacity", (args["opacity"] as? Number)?.toFloat() ?: 1f)
                    intent.putExtra("size", (args["size"] as? Number)?.toFloat() ?: 55f)
                    intent.putExtra("thickness", (args["thickness"] as? Number)?.toFloat() ?: 2f)

                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                        startForegroundService(intent)
                    else
                        startService(intent)

                    result.success(true)
                }

                "stop" -> {
                    val intent = Intent(this, CrosshairOverlayService::class.java)
                    intent.action = "STOP"
                    startService(intent)
                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "noir_boost/fire_button"
        ).setMethodCallHandler { call, result ->
            if (call.method != "fireStart" && call.method != "fireStop") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            if (call.method == "fireStart" && !Settings.canDrawOverlays(this)) {
                result.error("PERMISSION", "Overlay permission required", null)
                return@setMethodCallHandler
            }

            val intent = Intent(this, FireButtonOverlayService::class.java)
            intent.action = if (call.method == "fireStart") "START" else "STOP"

            if (call.method == "fireStart" &&
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
            ) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
            result.success(true)
        }
    }
}
