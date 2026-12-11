package com.naskala.lebih_baik

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

/**
 * Jembatan Flutter <-> Android untuk membaca waktu pemakaian aplikasi (seperti "Kesejahteraan digital").
 * Flutter memanggil lewat MethodChannel "lebih_baik/usage".
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lebih_baik/usage")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasPermission" -> result.success(hasUsagePermission())
                    "openSettings" -> {
                        startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                        result.success(null)
                    }
                    "minutesPerDay" -> {
                        val pkg = call.argument<String>("package")!!
                        val days = call.argument<Int>("days") ?: 7
                        result.success(minutesPerDay(pkg, days))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** Apakah pengguna sudah mengizinkan "Akses data penggunaan" untuk aplikasi ini? */
    private fun hasUsagePermission(): Boolean {
        val ops = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = ops.unsafeCheckOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    /**
     * Menit pemakaian [pkg] per hari selama [days] hari terakhir (index terakhir = hari ini),
     * dihitung dari kejadian "aplikasi tampil di layar" (RESUMED) dan "disembunyikan" (PAUSED).
     */
    private fun minutesPerDay(pkg: String, days: Int): List<Int> {
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val out = ArrayList<Int>()
        for (back in days - 1 downTo 0) {
            val start = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, -back)
                set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
            }.timeInMillis
            val end = minOf(start + 24L * 60 * 60 * 1000, System.currentTimeMillis())
            out.add((foregroundMillis(usm, pkg, start, end) / 60000L).toInt())
        }
        return out
    }

    private fun foregroundMillis(usm: UsageStatsManager, pkg: String, start: Long, end: Long): Long {
        val events = usm.queryEvents(start, end)
        val e = UsageEvents.Event()
        val open = HashSet<String>()   // layar (activity) aplikasi itu yang sedang tampil
        var since = -1L
        var total = 0L
        var first = true
        while (events.hasNextEvent()) {
            events.getNextEvent(e)
            if (e.packageName != pkg) continue
            val cls = e.className ?: ""
            when (e.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED -> {
                    if (open.isEmpty()) since = e.timeStamp
                    open.add(cls)
                }
                UsageEvents.Event.ACTIVITY_PAUSED -> {
                    // Sudah terbuka sejak sebelum tengah malam: hitung dari awal hari.
                    if (first && open.isEmpty()) total += e.timeStamp - start
                    if (open.remove(cls) && open.isEmpty() && since >= 0) {
                        total += e.timeStamp - since
                        since = -1L
                    }
                }
            }
            first = false
        }
        if (open.isNotEmpty() && since >= 0) total += end - since   // masih dibuka sekarang
        return total
    }
}
