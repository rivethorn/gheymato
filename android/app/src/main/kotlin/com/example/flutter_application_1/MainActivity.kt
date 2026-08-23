package com.rivethorn.gheymato

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            when (call.method) {
                "updateMarketData" -> {
                    val data = call.argument<String>("data")
                    if (data == null) {
                        result.error("bad_arguments", "Missing 'data' argument.", null)
                    } else {
                        // Store the payload where the widgets (and the
                        // background worker) can read it, then re-render.
                        applicationContext
                            .getSharedPreferences(
                                PriceWidgetProvider.PREFS_NAME,
                                Context.MODE_PRIVATE,
                            )
                            .edit()
                            .putString(PriceWidgetProvider.MARKET_DATA_KEY, data)
                            .apply()
                        PriceWidgetProvider.refreshAll(applicationContext)
                        result.success(true)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    companion object {
        private const val CHANNEL = "gheymato/widget"
    }
}

