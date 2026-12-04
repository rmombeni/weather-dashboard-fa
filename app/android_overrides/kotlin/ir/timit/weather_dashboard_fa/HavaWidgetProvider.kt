package ir.timit.weather_dashboard_fa

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.widget.RemoteViews

class HavaWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            update(context, appWidgetManager, id)
        }
    }

    companion object {
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, HavaWidgetProvider::class.java)
            for (id in manager.getAppWidgetIds(component)) {
                update(context, manager, id)
            }
        }

        fun update(context: Context, manager: AppWidgetManager, id: Int) {
            val prefs = context.getSharedPreferences(AlertScheduler.PREFS, Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.hava_widget)
            val fallbackCity = prefs.getString("city", "").orEmpty()
            val city = fallbackCity.ifBlank { context.getString(R.string.app_name) }
            views.setTextViewText(R.id.widget_city, city)
            views.setTextViewText(
                R.id.widget_temp,
                prefs.getString("temp", "—") ?: "—",
            )
            views.setTextViewText(
                R.id.widget_condition,
                prefs.getString("condition", "").orEmpty(),
            )
            views.setTextViewText(
                R.id.widget_meta,
                prefs.getString("meta", "").orEmpty(),
            )

            val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launchIntent != null) {
                val pending = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                views.setOnClickPendingIntent(R.id.widget_root, pending)
            }
            manager.updateAppWidget(id, views)
        }
    }
}
