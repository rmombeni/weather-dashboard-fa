package ir.timit.weather_dashboard_fa

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (AlertScheduler.isEnabled(context)) {
            AlertScheduler.schedule(context)
        }
        HavaWidgetProvider.updateAll(context)
    }
}
