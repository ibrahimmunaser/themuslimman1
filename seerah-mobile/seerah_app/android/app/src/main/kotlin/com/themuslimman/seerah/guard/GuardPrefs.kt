package com.themuslimman.seerah.guard

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject

/**
 * Native-only persistence for App Guard, separate from the
 * `shared_preferences` plugin's store so the foreground service / receivers
 * (which run outside the Flutter engine, possibly with no Dart isolate
 * alive) never have to parse Flutter's key-prefixed prefs file.
 *
 * Written from [AppGuardPlugin] (Dart calls); read from
 * [AppGuardForegroundService], [GuardWindowAlarmReceiver] and
 * [GuardBootReceiver].
 */
object GuardPrefs {
    private const val FILE = "app_guard_prefs"
    private const val KEY_ENABLED = "enabled"
    private const val KEY_PACKAGES = "guarded_packages"
    private const val KEY_PENDING = "pending_windows"
    private const val KEY_PRAYER_TIMES = "daily_prayer_times"
    private const val KEY_SCREEN_PRAYER = "screen_prayer"
    private const val KEY_SCREEN_PACKAGE = "screen_package"

    /** One scheduled-but-not-yet-fired (or currently active) guard window. */
    data class PendingWindow(val id: Int, val triggerAtMillis: Long, val prayer: String)

    private fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun isEnabled(context: Context): Boolean = prefs(context).getBoolean(KEY_ENABLED, false)

    fun setEnabled(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean(KEY_ENABLED, enabled).apply()
    }

    fun guardedPackages(context: Context): Set<String> =
        prefs(context).getStringSet(KEY_PACKAGES, emptySet()) ?: emptySet()

    fun setGuardedPackages(context: Context, packages: Collection<String>) {
        prefs(context).edit().putStringSet(KEY_PACKAGES, packages.toSet()).apply()
    }

    fun pendingWindows(context: Context): List<PendingWindow> {
        val raw = prefs(context).getString(KEY_PENDING, null) ?: return emptyList()
        return try {
            val array = JSONArray(raw)
            (0 until array.length()).map { i ->
                val obj = array.getJSONObject(i)
                PendingWindow(obj.getInt("id"), obj.getLong("trigger"), obj.getString("prayer"))
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    fun upsertPendingWindow(context: Context, window: PendingWindow) {
        val current = pendingWindows(context).filter { it.id != window.id }
        savePendingWindows(context, current + window)
    }

    fun removePendingWindow(context: Context, id: Int) {
        savePendingWindows(context, pendingWindows(context).filter { it.id != id })
    }

    fun clearAllPendingWindows(context: Context) {
        savePendingWindows(context, emptyList())
    }

    /** The five daily starts, so the block screen can name the one in progress. */
    fun setPendingGuardScreen(context: Context, prayer: String, blockedPackage: String) {
        prefs(context).edit()
            .putString(KEY_SCREEN_PRAYER, prayer)
            .putString(KEY_SCREEN_PACKAGE, blockedPackage)
            .apply()
    }

    /** Reads and clears the guard call so it is shown once. */
    fun consumePendingGuardScreen(context: Context): Pair<String, String>? {
        val stored = prefs(context)
        val prayer = stored.getString(KEY_SCREEN_PRAYER, null)
        val blocked = stored.getString(KEY_SCREEN_PACKAGE, null)
        if (prayer.isNullOrEmpty()) return null
        stored.edit().remove(KEY_SCREEN_PRAYER).remove(KEY_SCREEN_PACKAGE).apply()
        return prayer to (blocked ?: "")
    }

    fun setDailyPrayerTimes(context: Context, times: List<Pair<String, Long>>) {
        val array = JSONArray()
        for ((prayer, at) in times) {
            val canonical = GuardStrings.canonicalFive(prayer) ?: continue
            val obj = JSONObject()
            obj.put("prayer", canonical)
            obj.put("at", at)
            array.put(obj)
        }
        prefs(context).edit().putString(KEY_PRAYER_TIMES, array.toString()).apply()
    }

    /**
     * Latest of the five daily prayers whose time has already entered.
     * Duha and Qiyam are never stored, so they cannot be returned.
     */
    fun prayerInProgress(context: Context, now: Long = System.currentTimeMillis()): String? {
        val raw = prefs(context).getString(KEY_PRAYER_TIMES, null) ?: return null
        return try {
            val array = JSONArray(raw)
            var bestName: String? = null
            var bestAt = Long.MIN_VALUE
            for (i in 0 until array.length()) {
                val obj = array.getJSONObject(i)
                val name = GuardStrings.canonicalFive(obj.getString("prayer")) ?: continue
                val at = obj.getLong("at")
                if (at <= now && at > bestAt) {
                    bestAt = at
                    bestName = name
                }
            }
            bestName
        } catch (_: Exception) {
            null
        }
    }

    private fun savePendingWindows(context: Context, windows: List<PendingWindow>) {
        val array = JSONArray()
        windows.forEach { w ->
            val obj = JSONObject()
            obj.put("id", w.id)
            obj.put("trigger", w.triggerAtMillis)
            obj.put("prayer", w.prayer)
            array.put(obj)
        }
        prefs(context).edit().putString(KEY_PENDING, array.toString()).apply()
    }
}
