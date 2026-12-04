package ir.timit.weather_dashboard_fa

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "hava/native"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "sync" -> {
                        saveSnapshot(call)
                        HavaWidgetProvider.updateAll(this)
                        AlertScheduler.refresh(this, call.argument<Boolean>("notifications") == true)
                        result.success(true)
                    }
                    "requestNotificationPermission" -> {
                        result.success(requestNotificationPermission())
                    }
                    "refreshWidget" -> {
                        HavaWidgetProvider.updateAll(this)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun saveSnapshot(call: MethodCall) {
        val prefs = getSharedPreferences(AlertScheduler.PREFS, MODE_PRIVATE)
        prefs.edit().apply {
            putString("city", call.argument<String>("city") ?: "")
            putString("temp", call.argument<String>("temp") ?: "—")
            putString("condition", call.argument<String>("condition") ?: "")
            putString("meta", call.argument<String>("meta") ?: "")
            putString("lang", call.argument<String>("lang") ?: "fa")
            putString("units", call.argument<String>("units") ?: "metric")
            putBoolean("notifications", call.argument<Boolean>("notifications") == true)
            val latitude = call.argument<Double>("latitude")
            val longitude = call.argument<Double>("longitude")
            if (latitude != null && longitude != null &&
                !latitude.isNaN() && !longitude.isNaN()
            ) {
                putFloat("latitude", latitude.toFloat())
                putFloat("longitude", longitude.toFloat())
            }
        }.apply()
    }

    private fun requestNotificationPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return true
        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            return true
        }
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 4102)
        return true
    }
}
