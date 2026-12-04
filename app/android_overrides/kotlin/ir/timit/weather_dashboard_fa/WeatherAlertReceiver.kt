package ir.timit.weather_dashboard_fa

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import java.net.HttpURLConnection
import java.net.URL
import java.util.Locale
import org.json.JSONObject

class WeatherAlertReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (!AlertScheduler.isEnabled(context)) return
        val pendingResult = goAsync()
        Thread {
            try {
                checkWeather(context)
            } catch (_: Exception) {
                // A background check must fail silently.
            } finally {
                try {
                    if (AlertScheduler.isEnabled(context)) {
                        AlertScheduler.schedule(context, AlertScheduler.REPEAT_DELAY_MS)
                    }
                } finally {
                    pendingResult.finish()
                }
            }
        }.start()
    }

    private fun checkWeather(context: Context) {
        val prefs = context.getSharedPreferences(AlertScheduler.PREFS, Context.MODE_PRIVATE)
        val latitude = prefs.getFloat("latitude", Float.NaN).toDouble()
        val longitude = prefs.getFloat("longitude", Float.NaN).toDouble()
        if (latitude.isNaN() || longitude.isNaN()) return
        val lang = prefs.getString("lang", "fa") ?: "fa"
        val units = prefs.getString("units", "metric") ?: "metric"
        val url = URL(
            "https://api.open-meteo.com/v1/forecast" +
                "?latitude=${String.format(Locale.US, "%.4f", latitude)}" +
                "&longitude=${String.format(Locale.US, "%.4f", longitude)}" +
                "&current=temperature_2m,weather_code,wind_speed_10m,wind_gusts_10m,precipitation" +
                "&daily=precipitation_probability_max,temperature_2m_max,temperature_2m_min," +
                "wind_gusts_10m_max,uv_index_max,weather_code" +
                "&forecast_days=1&timezone=auto",
        )
        val connection = (url.openConnection() as HttpURLConnection).apply {
            connectTimeout = 15000
            readTimeout = 15000
            requestMethod = "GET"
            setRequestProperty("User-Agent", "HavaShenasi/2.4")
            setRequestProperty("Accept", "application/json")
        }
        val body = try {
            connection.inputStream.bufferedReader().use { it.readText() }
        } finally {
            connection.disconnect()
        }
        val root = JSONObject(body)
        val current = root.optJSONObject("current")
        val daily = root.optJSONObject("daily") ?: return
        val temp = current?.optDouble("temperature_2m", Double.NaN)?.takeIf { !it.isNaN() }
        val code = current?.optInt("weather_code", -1)?.takeIf { it >= 0 }
        val maxTemp = firstDouble(daily, "temperature_2m_max")
        val minTemp = firstDouble(daily, "temperature_2m_min")
        val rainChance = firstDouble(daily, "precipitation_probability_max")
        val gust = firstDouble(daily, "wind_gusts_10m_max")
        val uv = firstDouble(daily, "uv_index_max")
        val dailyCode = firstInt(daily, "weather_code") ?: code

        if (temp != null) {
            val meta = buildList {
                if (maxTemp != null) add("↑ ${formatTemp(maxTemp, units)}")
                if (minTemp != null) add("↓ ${formatTemp(minTemp, units)}")
                if (rainChance != null) add("☔ ${rainChance.toInt()}%")
            }.joinToString(" · ")
            prefs.edit()
                .putString("temp", formatTemp(temp, units))
                .putString("condition", conditionFor(dailyCode ?: code ?: -1, lang))
                .putString("meta", meta)
                .apply()
            HavaWidgetProvider.updateAll(context)
        }

        val alerts = mutableListOf<String>()
        if ((rainChance ?: 0.0) >= 65.0) {
            alerts.add(
                if (lang == "fa") "احتمال بارش ${rainChance!!.toInt()}٪"
                else "Rain chance ${rainChance!!.toInt()}%",
            )
        }
        if ((gust ?: 0.0) >= 50.0) {
            alerts.add(
                if (lang == "fa") "باد شدید تا ${formatWind(gust!!, units)}"
                else "Strong gusts up to ${formatWind(gust!!, units)}",
            )
        }
        if ((maxTemp ?: 0.0) >= 38.0) {
            alerts.add(
                if (lang == "fa") "گرمای شدید تا ${formatTemp(maxTemp!!, units)}"
                else "High heat up to ${formatTemp(maxTemp!!, units)}",
            )
        }
        if (minTemp != null && minTemp <= 0.0) {
            alerts.add(
                if (lang == "fa") "خطر یخبندان تا ${formatTemp(minTemp, units)}"
                else "Frost risk down to ${formatTemp(minTemp, units)}",
            )
        }
        if (isSnow(dailyCode) || isSnow(code)) {
            alerts.add(if (lang == "fa") "بارش برف پیش‌بینی می‌شود" else "Snow is expected")
        }
        if ((uv ?: 0.0) >= 8.0) {
            alerts.add(
                if (lang == "fa") "UV بسیار بالا (${uv!!.toInt()})"
                else "Very high UV (${uv!!.toInt()})",
            )
        }
        if (alerts.isEmpty()) return

        val signature = alerts.joinToString("|")
        val now = System.currentTimeMillis()
        val lastSignature = prefs.getString("lastAlertSignature", "")
        val lastAt = prefs.getLong("lastAlertAt", 0L)
        if (signature == lastSignature && now - lastAt < 12 * 60 * 60 * 1000L) {
            return
        }
        if (!canNotify(context)) return
        val title = if (lang == "fa") "هشدار آب‌وهوا" else "Weather alert"
        showNotification(context, title, alerts.joinToString(" • "), lang)
        prefs.edit()
            .putString("lastAlertSignature", signature)
            .putLong("lastAlertAt", now)
            .apply()
    }

    private fun canNotify(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return true
        return context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun showNotification(
        context: Context,
        title: String,
        body: String,
        lang: String,
    ) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val channelId = "weather_alerts"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                if (lang == "fa") "هشدارهای آب‌وهوا" else "Weather alerts",
                NotificationManager.IMPORTANCE_DEFAULT,
            )
            manager.createNotificationChannel(channel)
        }
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
        val pending = if (launch == null) {
            null
        } else {
            PendingIntent.getActivity(
                context,
                0,
                launch,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(android.R.drawable.ic_dialog_alert)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .setAutoCancel(true)
        if (pending != null) builder.setContentIntent(pending)
        manager.notify(9001, builder.build())
    }

    private fun firstDouble(daily: JSONObject, key: String): Double? {
        val array = daily.optJSONArray(key) ?: return null
        if (array.length() == 0) return null
        val value = array.optDouble(0, Double.NaN)
        return if (value.isNaN()) null else value
    }

    private fun firstInt(daily: JSONObject, key: String): Int? {
        val array = daily.optJSONArray(key) ?: return null
        if (array.length() == 0) return null
        val value = array.optInt(0, -999)
        return if (value == -999) null else value
    }

    private fun isSnow(code: Int?): Boolean {
        val value = code ?: return false
        return value in 71..77 || value == 85 || value == 86
    }

    private fun formatTemp(celsius: Double, units: String): String {
        val value = if (units == "imperial") celsius * 9 / 5 + 32 else celsius
        return String.format(Locale.US, "%.0f°%s", value, if (units == "imperial") "F" else "C")
    }

    private fun formatWind(kmh: Double, units: String): String {
        val value = if (units == "imperial") kmh * 0.621371 else kmh
        return String.format(Locale.US, "%.0f %s", value, if (units == "imperial") "mph" else "km/h")
    }

    private fun conditionFor(code: Int, lang: String): String {
        val fa = lang == "fa"
        return when (code) {
            0 -> if (fa) "آسمان صاف" else "Clear sky"
            1, 2 -> if (fa) "نیمه‌ابری" else "Partly cloudy"
            3 -> if (fa) "ابری" else "Overcast"
            45, 48 -> if (fa) "مه" else "Fog"
            in 51..57 -> if (fa) "نم‌نم باران" else "Drizzle"
            in 61..67 -> if (fa) "باران" else "Rain"
            in 71..77 -> if (fa) "برف" else "Snow"
            in 80..82 -> if (fa) "رگبار" else "Showers"
            85, 86 -> if (fa) "رگبار برف" else "Snow showers"
            in 95..99 -> if (fa) "رعد و برق" else "Thunderstorm"
            else -> if (fa) "هواشناسی" else "Weather"
        }
    }
}
