package com.kudukudupukaaran.kudukudupukaaran

import android.app.*
import android.content.*
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat

/** Foreground service whose only job is to hold a dynamically registered
 *  receiver for ACTION_SCREEN_OFF / ACTION_USER_PRESENT (neither can be
 *  declared in the manifest on Android 8+). No polling, no wake locks. */
class UnlockService : Service() {
    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(c: Context, i: Intent) {
            when (i.action) {
                Intent.ACTION_SCREEN_OFF -> Engine.onScreenOff(c)
                Intent.ACTION_USER_PRESENT -> Engine.onUnlock(c)
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26)
            nm.createNotificationChannel(NotificationChannel("kk_service", "Morning companion is on", NotificationManager.IMPORTANCE_MIN))
        val n = NotificationCompat.Builder(this, "kk_service").setSmallIcon(applicationInfo.icon)
            .setContentTitle("Kudukudupukaaran is ready").setContentText("Waiting for your first morning unlock")
            .setPriority(NotificationCompat.PRIORITY_MIN).setOngoing(true).build()
        if (Build.VERSION.SDK_INT >= 34) startForeground(2002, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        else startForeground(2002, n)
        ContextCompat.registerReceiver(this, receiver,
            IntentFilter().apply { addAction(Intent.ACTION_SCREEN_OFF); addAction(Intent.ACTION_USER_PRESENT) },
            ContextCompat.RECEIVER_NOT_EXPORTED)
        Engine.serviceRunning = true
    }
    override fun onStartCommand(i: Intent?, f: Int, id: Int) = START_STICKY
    override fun onDestroy() { try { unregisterReceiver(receiver) } catch (_: Exception) {}; Engine.serviceRunning = false; super.onDestroy() }
    override fun onBind(i: Intent?): IBinder? = null
}
