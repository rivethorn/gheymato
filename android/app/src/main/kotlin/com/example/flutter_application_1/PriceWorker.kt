package com.rivethorn.gheymato

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.net.HttpURLConnection
import java.net.URL

/**
 * Background job that refreshes prices every 30 minutes and updates all
 * placed home-screen widgets.
 */
class PriceWorker(
    context: Context,
    params: WorkerParameters,
) : Worker(context, params) {

    override fun doWork(): Result {
        return try {
            val connection = URL(API_URL).openConnection() as HttpURLConnection
            connection.connectTimeout = 10_000
            connection.readTimeout = 10_000
            val body = connection.inputStream.use { it.readBytes().toString(Charsets.UTF_8) }

            applicationContext
                .getSharedPreferences(PriceWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putString(PriceWidgetProvider.MARKET_DATA_KEY, body)
                .apply()

            PriceWidgetProvider.refreshAll(applicationContext)
            Result.success()
        } catch (_: Exception) {
            // Retry a few times with back-off before giving up until the
            // next periodic tick.
            if (runAttemptCount < 3) Result.retry() else Result.failure()
        }
    }

    companion object {
        const val API_URL = "https://curapi.vercel.app/api/data"
        const val WORK_NAME = "price_widget_refresh"
    }
}
