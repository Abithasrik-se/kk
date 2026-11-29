package com.kudukudupukaaran.kudukudupukaaran

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.Random

/** UI-independent notification engine. Reads settings written by Flutter
 *  (FlutterSharedPreferences, keys prefixed "flutter.") and writes history back. */
object Engine {
    private const val FLUTTER = "FlutterSharedPreferences"
    private const val NATIVE = "kk_native"
    const val ACTION_ALARM = "com.kudukudupukaaran.kudukudupukaaran.MORNING_ALARM"
    @Volatile var serviceRunning = false

    private fun fp(c: Context) = c.getSharedPreferences(FLUTTER, Context.MODE_PRIVATE)
    private fun np(c: Context) = c.getSharedPreferences(NATIVE, Context.MODE_PRIVATE)

    fun settings(c: Context): JSONObject = try {
        JSONObject(fp(c).getString("flutter.kk_settings", "{}") ?: "{}")
    } catch (e: Exception) { JSONObject() }

    // ---- lifecycle -------------------------------------------------------
    fun apply(c: Context) {
        val s = settings(c)
        val active = s.optBoolean("enabled", true) && s.optBoolean("onboarded", false)
        cancelAlarm(c)
        if (!active) { stopService(c); return }
        if (s.optString("mode", "unlock") == "unlock") startService(c)
        else { stopService(c); scheduleAlarm(c, s) }
    }

    private fun startService(c: Context) {
        try { ContextCompat.startForegroundService(c, Intent(c, UnlockService::class.java)) }
        catch (e: Exception) { android.util.Log.w("KK", "FGS start refused by OS: $e") }
    }
    private fun stopService(c: Context) { c.stopService(Intent(c, UnlockService::class.java)); serviceRunning = false }

    // ---- scheduled mode --------------------------------------------------
    private fun alarmIntent(c: Context) = PendingIntent.getBroadcast(c, 77,
        Intent(c, AlarmReceiver::class.java).setAction(ACTION_ALARM),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)

    fun canExact(c: Context): Boolean {
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        return Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()
    }

    private fun scheduleAlarm(c: Context, s: JSONObject) {
        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, s.optInt("hour", 7)); set(Calendar.MINUTE, s.optInt("minute", 0))
            set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_YEAR, 1)
        }
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        if (canExact(c)) am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, cal.timeInMillis, alarmIntent(c))
        else am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, cal.timeInMillis, alarmIntent(c))
    }
    private fun cancelAlarm(c: Context) =
        (c.getSystemService(Context.ALARM_SERVICE) as AlarmManager).cancel(alarmIntent(c))

    // ---- unlock mode -----------------------------------------------------
    fun onScreenOff(c: Context) { np(c).edit().putLong("last_off", System.currentTimeMillis()).apply() }

    fun onUnlock(c: Context) {
        val s = settings(c)
        if (s.optString("mode", "unlock") != "unlock") return
        val lastOff = np(c).getLong("last_off", 0L)
        if (lastOff == 0L) return // unknown (e.g. first unlock after reboot): do not guess
        val idleMs = System.currentTimeMillis() - lastOff
        if (idleMs < s.optInt("inactivityHours", 6) * 3_600_000L) return
        val hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY)
        if (!inWindow(s, hour) && s.optString("fallback", "skip") != "deliver") return
        deliver(c, "unlock")
    }

    fun inWindow(s: JSONObject, h: Int): Boolean {
        val a = s.optInt("windowStart", 4); val b = s.optInt("windowEnd", 11)
        return if (a <= b) h in a until b else (h >= a || h < b)
    }

    // ---- delivery --------------------------------------------------------
    fun deliver(c: Context, src: String, force: Boolean = false): Boolean {
        val s = settings(c)
        if (!force && !s.optBoolean("enabled", true)) return false
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        if (!force && fp(c).getString("flutter.kk_last_date", "") == today) return false // one per day
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(c, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return false
        val hist = history(c)
        val m = pick(c, s, hist) ?: return false
        val title = title(s)
        post(c, s, title, m.optString("text"))
        hist.put(JSONObject().put("id", m.optInt("id")).put("ts", System.currentTimeMillis())
            .put("title", title).put("text", m.optString("text")).put("src", src))
        val trimmed = JSONArray(); for (i in maxOf(0, hist.length() - 500) until hist.length()) trimmed.put(hist.get(i))
        val ed = fp(c).edit().putString("flutter.kk_history", trimmed.toString())
        if (!force) ed.putString("flutter.kk_last_date", today)
        ed.apply()
        return true
    }

    private fun history(c: Context) = try { JSONArray(fp(c).getString("flutter.kk_history", "[]")) } catch (e: Exception) { JSONArray() }

    private fun title(s: JSONObject): String {
        val r = Random(); val n = s.optString("name").trim(); val ta = s.optString("lang") == "ta"
        val named = n.isNotEmpty() && r.nextDouble() < 0.3
        return if (ta) { if (named) "இனிய காலை வணக்கம், $n! ☀️" else if (r.nextBoolean()) "இனிய காலை வணக்கம் ☀️" else "உனக்காக ஒரு சின்ன நினைவூட்டல் ❤️" }
        else { if (named) "Good morning, $n! ☀️" else if (r.nextBoolean()) "Good morning ☀️" else "A little thought for you ❤️" }
    }

    /** Same algorithm as lib/selector.dart: language + tone filter, 30-message
     *  exclusion, recent-category down-weighting, weighted random. */
    private fun pick(c: Context, s: JSONObject, hist: JSONArray): JSONObject? {
        val arr = JSONArray(c.assets.open("flutter_assets/assets/messages.json").bufferedReader().use { it.readText() })
        val all = (0 until arr.length()).map { arr.getJSONObject(it) }
        val lang = s.optString("lang", "en")
        var pool = all.filter { it.optString("lang") == lang }
        val pref = s.optString("pref", "mix")
        if (pref != "mix") { val t = pool.filter { it.optString("tone") == pref }; if (t.size >= 5) pool = t }
        if (pool.isEmpty()) return null
        val catOf = all.associate { it.optInt("id") to it.optInt("cat") }
        val ids = (maxOf(0, hist.length() - 30) until hist.length()).map { hist.getJSONObject(it).optInt("id") }
        var cand = pool.filter { it.optInt("id") !in ids }; if (cand.isEmpty()) cand = pool
        val recentCats = (maxOf(0, hist.length() - 3) until hist.length()).map { catOf[hist.getJSONObject(it).optInt("id")] }
        val lastCat = recentCats.lastOrNull()
        fun w(m: JSONObject): Double { val k = m.optInt("cat"); return if (k == lastCat) 0.05 else if (k in recentCats) 0.3 else 1.0 }
        var x = Random().nextDouble() * cand.sumOf { w(it) }
        for (m in cand) { x -= w(m); if (x <= 0) return m }
        return cand.last()
    }

    private fun post(c: Context, s: JSONObject, title: String, text: String) {
        val sound = s.optBoolean("sound", true); val vib = s.optBoolean("vibrate", true)
        val id = "kk_msg_${if (sound) 1 else 0}_${if (vib) 1 else 0}"
        val nm = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) {
            val ch = NotificationChannel(id, "Morning messages", if (sound) NotificationManager.IMPORTANCE_DEFAULT else NotificationManager.IMPORTANCE_LOW)
            ch.enableVibration(vib); if (!vib) ch.vibrationPattern = longArrayOf(0)
            if (!sound) ch.setSound(null, null)
            nm.createNotificationChannel(ch)
        }
        val tap = PendingIntent.getActivity(c, 1, Intent(c, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        val n = NotificationCompat.Builder(c, id).setSmallIcon(c.applicationInfo.icon).setContentTitle(title).setContentText(text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(text)).setAutoCancel(true).setContentIntent(tap)
            .setCategory(NotificationCompat.CATEGORY_RECOMMENDATION).build()
        nm.notify(1001, n)
    }

    fun status(c: Context): Map<String, Any> = mapOf(
        "exact" to canExact(c), "serviceRunning" to serviceRunning, "sdk" to Build.VERSION.SDK_INT,
        "device" to "${Build.MANUFACTURER} ${Build.MODEL}",
        "batteryIgnored" to (c.getSystemService(Context.POWER_SERVICE) as android.os.PowerManager).isIgnoringBatteryOptimizations(c.packageName))
}
