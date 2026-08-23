package com.rivethorn.gheymato

import android.app.Application
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import java.util.concurrent.TimeUnit

/**
 * Schedules the 30-minute price refresh for the home-screen widgets as
 * soon as the app process starts.
 */
class GheymatoApplication : Application() {

    override fun onCreate() {
        super.onCreate()

        val request = PeriodicWorkRequestBuilder<PriceWorker>(30, TimeUnit.MINUTES).build()
        WorkManager.getInstance(this).enqueueUniquePeriodicWork(
            PriceWorker.WORK_NAME,
            ExistingPeriodicWorkPolicy.KEEP,
            request,
        )
    }
}
