package com.kudukudupukaaran.kudukudupukaaran

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Re-arms everything after reboot, app update, clock/timezone change. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        if (i.action == Intent.ACTION_BOOT_COMPLETED) // idle time before reboot is unknown
            c.getSharedPreferences("kk_native", Context.MODE_PRIVATE).edit().putLong("last_off", 0L).apply()
        Engine.apply(c)
    }
}

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        Engine.deliver(c, "scheduled")
        Engine.apply(c) // schedule tomorrow
    }
}
