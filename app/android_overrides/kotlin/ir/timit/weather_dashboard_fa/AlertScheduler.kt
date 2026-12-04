package ir.timit.weather_dashboard_fa

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.SystemClock

object AlertScheduler {
    const val PREFS = "hava_bridge"
    private const val REQUEST_CODE = 7301
    private const val CHECK_ACTION = "ir.timit.weather_dashboard_fa.CHECK_ALERTS"
    private const val FIRST_DELAY_MS = 10 * 60 * 1000L
    const val REPEAT_DELAY_MS = 3 * 60 * 60 * 1000L

    fun isEnabled(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getBoolean("notifications", false)

    fun refresh(context: Context, enabled: Boolean) {
        if (!enabled) {
            cancel(context)
            return
        }
        val existing = PendingIntent.getBroadcast(
            context,
            REQUEST_CODE,
            checkIntent(context),
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
        if (existing == null) schedule(context, FIRST_DELAY_MS)
    }

    fun schedule(context: Context, delayMs: Long = FIRST_DELAY_MS) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val triggerAt = SystemClock.elapsedRealtime() + delayMs
        try {
            alarm.setAndAllowWhileIdle(
                AlarmManager.ELAPSED_REALTIME_WAKEUP,
                triggerAt,
                pendingIntent(context),
            )
        } catch (_: SecurityException) {
            alarm.set(
                AlarmManager.ELAPSED_REALTIME_WAKEUP,
                triggerAt,
                pendingIntent(context),
            )
        }
    }

    fun cancel(context: Context) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarm.cancel(pendingIntent(context))
    }

    private fun checkIntent(context: Context): Intent =
        Intent(context, WeatherAlertReceiver::class.java).apply {
            action = CHECK_ACTION
        }

    private fun pendingIntent(context: Context): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            REQUEST_CODE,
            checkIntent(context),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
}
