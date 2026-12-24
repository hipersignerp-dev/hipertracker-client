package com.hipersign.hipertracker

import android.app.NotificationManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onResume() {
        super.onResume()
        // the app is in the foreground here, so Android always allows the protection service to start
        LocationGuard.start(applicationContext)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.traccar.client/location_guard")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "check" -> {
                        LocationGuard.check(applicationContext)
                        result.success(LocationGuard.currentState(applicationContext))
                    }
                    "setDuty" -> {
                        LocationGuard.setDuty(
                            applicationContext,
                            call.argument<Boolean>("dutyMode") ?: false,
                            call.argument<Boolean>("onDuty") ?: false,
                            call.argument<Int>("alarmInterval") ?: 30,
                            call.argument<Int>("escalateAfter") ?: 1,
                        )
                        result.success(LocationGuard.currentState(applicationContext))
                    }
                    "notificationsAllowed" -> result.success(
                        getSystemService(NotificationManager::class.java)?.areNotificationsEnabled() ?: true
                    )
                    "getLocation" -> CurrentLocation.get(applicationContext, result)
                    else -> result.notImplemented()
                }
            }
    }
}
