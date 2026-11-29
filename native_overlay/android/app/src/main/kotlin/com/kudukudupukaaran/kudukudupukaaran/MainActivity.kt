package com.kudukudupukaaran.kudukudupukaaran

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(fe: FlutterEngine) {
        super.configureFlutterEngine(fe)
        MethodChannel(fe.dartExecutor.binaryMessenger, "kk/engine").setMethodCallHandler { call, res ->
            when (call.method) {
                "apply" -> { Engine.apply(this); res.success(true) }
                "status" -> res.success(Engine.status(this) + mapOf("notif" to NotificationManagerCompat.from(this).areNotificationsEnabled()))
                "preview" -> res.success(Engine.deliver(this, "preview", true))
                "openExactAlarmSettings" -> {
                    if (android.os.Build.VERSION.SDK_INT >= 31)
                        startActivity(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:$packageName")))
                    res.success(true)
                }
                "openBatterySettings" -> { startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)); res.success(true) }
                else -> res.notImplemented()
            }
        }
    }
}
