package com.themuslimman.seerah

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject

/**
 * SharedPreferences store backing [IncomingCallAlarmReceiver] /
 * [IncomingCallScheduling] / [IncomingCallBootReceiver]: the one pending
 * direct-launch call (consumed by Dart the moment the app is foregrounded)
 * and the full set of alarms currently scheduled — id, trigger time and
 * what to show, not just the bare id — so a reboot can re-arm them via
 * [IncomingCallBootReceiver] exactly like [IncomingCallScheduling] did
 * originally (mirrors `app_guard`'s `GuardPrefs.PendingWindow`).
 *
 * Covers two kinds of direct launch, both force-foregrounding the app the
 * same way: a prayer entering ([KIND_PRAYER], [PendingAlarm.prayer] set)
 * and a du'a reminder's automatic full-screen takeover ([KIND_DUA],
 * [PendingAlarm.personId] set — null means the general "loved ones" du'a).
 */
object IncomingCallPrefs {
    const val KIND_PRAYER = "prayer"
    const val KIND_DUA = "dua"

    private const val PREFS_NAME = "incoming_call_prefs"
    private const val KEY_PENDING_CALL = "pending_call"
    private const val KEY_SCHEDULED = "scheduled_alarms"

    /** One scheduled-but-not-yet-fired direct-launch alarm. */
    data class PendingAlarm(
        val id: Int,
        val triggerAtMillis: Long,
        val kind: String,
        val prayer: String?,
        val personId: String?,
    )

    /** One direct-launched call waiting for Dart to consume and present. */
    data class PendingCall(val kind: String, val prayer: String?, val personId: String?)

    private fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun setPendingCall(context: Context, kind: String, prayer: String?, personId: String?) {
        val obj = JSONObject()
        obj.put("kind", kind)
        if (prayer != null) obj.put("prayer", prayer)
        if (personId != null) obj.put("personId", personId)
        prefs(context).edit().putString(KEY_PENDING_CALL, obj.toString()).apply()
    }

    /** Reads and clears the pending call, if any. */
    fun consumePendingCall(context: Context): PendingCall? {
        val p = prefs(context)
        val raw = p.getString(KEY_PENDING_CALL, null) ?: return null
        p.edit().remove(KEY_PENDING_CALL).apply()
        return try {
            val obj = JSONObject(raw)
            PendingCall(
                kind = obj.optString("kind", KIND_PRAYER),
                prayer = if (obj.has("prayer")) obj.getString("prayer") else null,
                personId = if (obj.has("personId")) obj.getString("personId") else null,
            )
        } catch (_: Exception) {
            null
        }
    }

    fun pendingAlarms(context: Context): List<PendingAlarm> {
        val raw = prefs(context).getString(KEY_SCHEDULED, null) ?: return emptyList()
        return try {
            val array = JSONArray(raw)
            (0 until array.length()).map { i ->
                val obj = array.getJSONObject(i)
                PendingAlarm(
                    id = obj.getInt("id"),
                    triggerAtMillis = obj.getLong("trigger"),
                    kind = obj.optString("kind", KIND_PRAYER),
                    prayer = if (obj.has("prayer")) obj.getString("prayer") else null,
                    personId = if (obj.has("personId")) obj.getString("personId") else null,
                )
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    fun upsertPendingAlarm(context: Context, alarm: PendingAlarm) {
        val current = pendingAlarms(context).filter { it.id != alarm.id }
        saveAlarms(context, current + alarm)
    }

    fun removePendingAlarm(context: Context, id: Int) {
        saveAlarms(context, pendingAlarms(context).filter { it.id != id })
    }

    fun clearAllPendingAlarms(context: Context) {
        saveAlarms(context, emptyList())
    }

    private fun saveAlarms(context: Context, alarms: List<PendingAlarm>) {
        val array = JSONArray()
        alarms.forEach { a ->
            val obj = JSONObject()
            obj.put("id", a.id)
            obj.put("trigger", a.triggerAtMillis)
            obj.put("kind", a.kind)
            if (a.prayer != null) obj.put("prayer", a.prayer)
            if (a.personId != null) obj.put("personId", a.personId)
            array.put(obj)
        }
        prefs(context).edit().putString(KEY_SCHEDULED, array.toString()).apply()
    }
}
