package com.themuslimman.seerah.widgets

import android.app.ActivityOptions
import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.SystemClock
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import com.themuslimman.seerah.MainActivity
import com.themuslimman.seerah.R
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject

/**
 * Draws the seven home-screen widgets.
 *
 * The Flutter app works out every word (language, theme, progress) and saves
 * it as plain strings: `hw_<kind>_label`, `_title`, `_sub`, `_foot`, plus the
 * colors `hw_bg`, `hw_accent`, `hw_text`, `hw_muted`. This code only shows
 * them. The prayer widget also gets `hw_prayer_json` so it can count down to
 * the right prayer without the app running.
 */
object SeerahWidgetRenderer {
    private const val URL_SCHEME = "seerahwidget"
    private const val FALLBACK_BG = "FF141414"
    private const val FALLBACK_ACCENT = "FFD4A017"
    private const val FALLBACK_TEXT = "FFFFFFFF"
    private const val FALLBACK_MUTED = "FF9A9A9A"

    private fun color(prefs: SharedPreferences, key: String, fallback: String): Int {
        val hex = prefs.getString(key, null) ?: fallback
        return try {
            Color.parseColor("#$hex")
        } catch (_: IllegalArgumentException) {
            Color.parseColor("#$fallback")
        }
    }

    private fun defaultLabel(context: Context, kind: String): String {
        val id = context.resources.getIdentifier("hw_name_$kind", "string", context.packageName)
        return if (id != 0) context.getString(id) else ""
    }

    fun update(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray,
        prefs: SharedPreferences,
        kind: String,
        provider: Class<*>,
    ) {
        for (id in ids) {
            manager.updateAppWidget(id, build(context, prefs, kind, provider, ids))
        }
    }

    private fun build(
        context: Context,
        prefs: SharedPreferences,
        kind: String,
        provider: Class<*>,
        ids: IntArray,
    ): RemoteViews {
        val views = RemoteViews(
            context.packageName,
            when (kind) {
                "name" -> R.layout.hw_widget_center
                "tasbeeh" -> R.layout.hw_widget_tasbeeh
                else -> R.layout.hw_widget
            },
        )
        val accent = color(prefs, "hw_accent", FALLBACK_ACCENT)
        val text = color(prefs, "hw_text", FALLBACK_TEXT)
        val muted = color(prefs, "hw_muted", FALLBACK_MUTED)

        views.setInt(R.id.hw_bg, "setColorFilter", color(prefs, "hw_bg", FALLBACK_BG))
        views.setTextColor(R.id.hw_label, accent)
        views.setTextColor(R.id.hw_title, text)
        views.setTextColor(R.id.hw_timer, accent)
        views.setTextColor(R.id.hw_sub, muted)
        views.setTextColor(R.id.hw_foot, muted)

        val label = prefs.getString("hw_${kind}_label", null) ?: defaultLabel(context, kind)
        var title = prefs.getString("hw_${kind}_title", null) ?: ""
        var sub = prefs.getString("hw_${kind}_sub", null) ?: ""
        val foot = prefs.getString("hw_${kind}_foot", null) ?: ""
        var showTimer = false

        if (kind == "prayer") {
            val next = nextPrayer(prefs.getString("hw_prayer_json", null))
            if (next != null) {
                title = next.name
                sub = next.timeLabel
                showTimer = Build.VERSION.SDK_INT >= Build.VERSION_CODES.N
                if (showTimer) {
                    val base = SystemClock.elapsedRealtime() + (next.at - System.currentTimeMillis())
                    views.setChronometerCountDown(R.id.hw_timer, true)
                    views.setChronometer(R.id.hw_timer, base, null, true)
                }
                scheduleRefresh(context, provider, ids, next.at)
            } else {
                val json = prefs.getString("hw_prayer_json", null)
                title = if (json == null || json == "[]") {
                    prefs.getString("hw_prayer_empty", null) ?: ""
                } else {
                    prefs.getString("hw_prayer_stale", null) ?: ""
                }
                sub = ""
            }
        }

        views.setTextViewText(R.id.hw_label, label)
        views.setTextViewText(R.id.hw_title, title)
        views.setTextViewText(R.id.hw_sub, sub)
        views.setTextViewText(R.id.hw_foot, foot)
        views.setViewVisibility(R.id.hw_timer, if (showTimer) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.hw_sub, if (sub.isEmpty()) View.GONE else View.VISIBLE)
        views.setViewVisibility(R.id.hw_foot, if (foot.isEmpty()) View.GONE else View.VISIBLE)
        views.setViewVisibility(R.id.hw_title, if (title.isEmpty()) View.GONE else View.VISIBLE)

        // Arabic lines are larger and may take more room than the rest.
        // Tasbeeh sizes itself in the layout so a long dhikr shrinks to fit
        // instead of being cut off. Setting a text size here would turn that off.
        if (kind != "tasbeeh") {
            val bigArabic = kind == "name" || kind == "dua"
            views.setTextViewTextSize(
                R.id.hw_title,
                TypedValue.COMPLEX_UNIT_SP,
                when (kind) {
                    "name" -> 34f
                    "dua" -> 21f
                    else -> 24f
                },
            )
            views.setInt(R.id.hw_title, "setMaxLines", if (bigArabic) 3 else 2)
        }
        views.setInt(R.id.hw_sub, "setMaxLines", if (kind == "dua") 3 else 2)

        // Counting needs the dhikr list the app shares. Until the app has
        // been opened once after an update there is none, so open the app.
        // Counting from the widget is Premium: without it, a tap opens the app.
        val canCount = kind == "tasbeeh" &&
            prefs.getString("hw_premium", null) == "1" &&
            prefs.getString("hw_tasbeeh_state", null) != null
        views.setOnClickPendingIntent(
            R.id.hw_root,
            if (canCount) countTasbeeh(context) else openApp(context, kind),
        )
        return views
    }

    /**
     * Opens the app on the screen for [kind]. The `homeWidget` query is what
     * the iPhone plugin looks for; Android reads the link as it is. Each kind
     * gets its own request code so one widget's click cannot replace another's.
     */
    private fun openApp(context: Context, kind: String): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
            data = Uri.parse("$URL_SCHEME://$kind?homeWidget=1")
        }
        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= 23) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }
        val code = kind.hashCode()
        if (Build.VERSION.SDK_INT < 34) {
            return PendingIntent.getActivity(context, code, intent, flags)
        }
        val options = ActivityOptions.makeBasic()
        if (Build.VERSION.SDK_INT >= 35) {
            options.setPendingIntentCreatorBackgroundActivityStartMode(
                ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED,
            )
        } else {
            options.pendingIntentBackgroundActivityStartMode =
                ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED
        }
        return PendingIntent.getActivity(context, code, intent, flags, options.toBundle())
    }

    /** A tap on the tasbeeh widget counts, instead of opening the app. */
    private fun countTasbeeh(context: Context): PendingIntent {
        val intent = Intent(context, TasbeehTapReceiver::class.java)
            .setAction(TasbeehTapReceiver.ACTION)
        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= 23) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }
        return PendingIntent.getBroadcast(context, 7202, intent, flags)
    }

    private class NextPrayer(val name: String, val at: Long, val timeLabel: String)

    private fun nextPrayer(json: String?): NextPrayer? {
        if (json.isNullOrEmpty()) return null
        return try {
            val now = System.currentTimeMillis()
            val list = JSONArray(json)
            for (i in 0 until list.length()) {
                val item = list.getJSONObject(i)
                val at = item.getLong("t")
                if (at > now) {
                    return NextPrayer(item.getString("n"), at, item.optString("l", ""))
                }
            }
            null
        } catch (_: Exception) {
            null
        }
    }

    /** Wakes the widget again just after the prayer starts, to show the one after. */
    private fun scheduleRefresh(context: Context, provider: Class<*>, ids: IntArray, at: Long) {
        try {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, provider)
                .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            val pending = PendingIntent.getBroadcast(
                context,
                7101,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val fireAt = at + 1500
            val exactOk = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms()
            if (exactOk) {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC, fireAt, pending)
            } else {
                alarms.setAndAllowWhileIdle(AlarmManager.RTC, fireAt, pending)
            }
        } catch (_: SecurityException) {
            // Without the alarm, the widget still refreshes about every 30 minutes.
        }
    }
}

abstract class BaseWidgetProvider(private val kind: String) : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        SeerahWidgetRenderer.update(context, appWidgetManager, appWidgetIds, widgetData, kind, javaClass)
    }
}

class PrayerWidgetProvider : BaseWidgetProvider("prayer")
class QuranWidgetProvider : BaseWidgetProvider("quran")
class DuaWidgetProvider : BaseWidgetProvider("dua")
class LovedWidgetProvider : BaseWidgetProvider("loved")
class NameWidgetProvider : BaseWidgetProvider("name")
class SeerahWidgetProvider : BaseWidgetProvider("seerah")
class TasbeehWidgetProvider : BaseWidgetProvider("tasbeeh")

/**
 * Counts one dhikr when the tasbeeh widget is tapped, then redraws it.
 * Reaching the goal moves to the next dhikr, matching the in-app counter.
 * The new count is written where both the widget and the Flutter app read it.
 */
class TasbeehTapReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != ACTION) return
        // One press can be delivered more than once while the widget redraws
        // under the finger. A second delivery that close is the same tap.
        val now = SystemClock.elapsedRealtime()
        if (now - lastTapElapsed < TAP_GAP_MS) return
        lastTapElapsed = now
        val widgetPrefs = context.getSharedPreferences(WIDGET_PREFS, Context.MODE_PRIVATE)
        // A tap queued from before Premium ended must not count.
        if (widgetPrefs.getString("hw_premium", null) != "1") return
        val raw = widgetPrefs.getString(STATE_KEY, null) ?: return
        val json = try {
            JSONObject(raw)
        } catch (_: Exception) {
            return
        }
        val order = json.optJSONArray("order") ?: return
        if (order.length() == 0) return
        val ids = List(order.length()) { order.getString(it) }
        var id = json.optString("dhikrId", ids.first())
        if (id !in ids) id = ids.first()
        val counts = intMap(json.optJSONObject("counts"))
        val goals = intMap(json.optJSONObject("goals"))
        val rounds = intMap(json.optJSONObject("rounds"))
        // Already finished: don't count 34, 35, 36 past a goal of 33.
        // Move on, and count this tap on the next dhikr instead.
        val already = goals[id] ?: 33
        if (already > 0 && (counts[id] ?: 0) >= already) {
            if ((counts[id] ?: 0) > already) counts[id] = already
            id = ids[(ids.indexOf(id) + 1) % ids.size]
        }
        val started = id
        val goal = goals[started] ?: 33
        var count = (counts[started] ?: 0) + 1
        if (goal > 0 && count > goal) count = goal
        counts[started] = count
        if (goal > 0 && count >= goal) {
            rounds[started] = (rounds[started] ?: 0) + 1
            val at = ids.indexOf(started).let { if (it < 0) 0 else it }
            id = ids[(at + 1) % ids.size]
            val nextGoal = goals[id] ?: 33
            if (nextGoal > 0 && (counts[id] ?: 0) >= nextGoal) counts[id] = 0
        }
        // A clock time, not a small counter. The app's own copy uses the same
        // clock, so a tap here is never older than a count the app saved earlier
        // and a later sync cannot snap the widget back to that older place.
        val rev = maxOf(System.currentTimeMillis(), json.optLong("rev", 0L) + 1L)
        json.put("rev", rev)
        json.put("dhikrId", id)
        json.put("counts", jsonInts(counts))
        json.put("rounds", jsonInts(rounds))
        val shown = counts[id] ?: 0
        val shownGoal = goals[id] ?: 33
        val arabic = json.optJSONObject("arabic")?.optString(id, "") ?: ""
        val foot = json.optJSONObject("foot")?.optString(id, "") ?: ""
        val sub = if (shownGoal > 0) "$shown / $shownGoal" else "$shown"
        widgetPrefs.edit()
            .putString(STATE_KEY, json.toString())
            .putString("hw_tasbeeh_title", arabic)
            .putString("hw_tasbeeh_sub", sub)
            .putString("hw_tasbeeh_foot", foot)
            .apply()
        context.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE).edit()
            .putString(
                "flutter.tasbeeh_counter_v1",
                JSONObject()
                    .put("rev", rev)
                    .put("dhikrId", id)
                    .put("counts", jsonInts(counts))
                    .put("goals", json.optJSONObject("goals") ?: JSONObject())
                    .put("rounds", jsonInts(rounds))
                    .toString(),
            )
            .apply()
        val manager = AppWidgetManager.getInstance(context)
        val idsOnScreen = manager.getAppWidgetIds(
            ComponentName(context, TasbeehWidgetProvider::class.java),
        )
        SeerahWidgetRenderer.update(
            context,
            manager,
            idsOnScreen,
            widgetPrefs,
            "tasbeeh",
            TasbeehWidgetProvider::class.java,
        )
    }

    private fun jsonInts(map: Map<String, Int>): JSONObject {
        val obj = JSONObject()
        for ((key, value) in map) obj.put(key, value)
        return obj
    }

    private fun intMap(raw: JSONObject?): MutableMap<String, Int> {
        val out = mutableMapOf<String, Int>()
        if (raw == null) return out
        val keys = raw.keys()
        while (keys.hasNext()) {
            val key = keys.next()
            out[key] = raw.optInt(key, 0)
        }
        return out
    }

    companion object {
        const val ACTION = "com.themuslimman.seerah.TASBEEH_TAP"
        private const val TAP_GAP_MS = 120L
        private var lastTapElapsed = 0L
        private const val WIDGET_PREFS = "HomeWidgetPreferences"
        private const val FLUTTER_PREFS = "FlutterSharedPreferences"
        private const val STATE_KEY = "hw_tasbeeh_state"
    }
}
