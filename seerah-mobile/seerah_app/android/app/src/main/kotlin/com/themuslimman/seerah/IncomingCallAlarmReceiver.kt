package com.themuslimman.seerah

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Settings

/**
 * Fires at the exact moment a prayer enters, or a du'a reminder with the
 * full-screen takeover on comes due — scheduled alongside the ordinary
 * call-style notification (see `LocalNotificationService`, Android branch,
 * and `IncomingCallScheduling`).
 *
 * The notification's own `fullScreenIntent` only auto-presents while the
 * device is locked/screen-off — while unlocked and in another app, Android
 * downgrades it to a heads-up banner the user must tap. This receiver
 * closes that gap: when "Display over other apps" is granted (the same
 * permission App Guard uses), it force-launches the app directly, the same
 * way [AppGuardForegroundService]'s guard.GuardBlockActivity does.
 *
 * Always records the pending call in [IncomingCallPrefs] regardless of that
 * permission, so Dart presents the right screen (the prayer call screen, or
 * the du'a card) the instant the app is next foregrounded — by this direct
 * launch, or by the user tapping the ordinary notification a moment later.
 */
class IncomingCallAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val kind = intent.getStringExtra(IncomingCallScheduling.EXTRA_KIND)
            ?: IncomingCallPrefs.KIND_PRAYER
        val prayer = intent.getStringExtra(IncomingCallScheduling.EXTRA_PRAYER)
        val personId = intent.getStringExtra(IncomingCallScheduling.EXTRA_PERSON_ID)
        val id = intent.getIntExtra(IncomingCallScheduling.EXTRA_ALARM_ID, -1)
        if (id != -1) IncomingCallPrefs.removePendingAlarm(context, id)

        IncomingCallPrefs.setPendingCall(context, kind, prayer, personId)
        // The app may already be open. startActivity then does not resume
        // Flutter, so the call screen would never appear and the user would
        // only see the heads-up banner. Tell Dart directly.
        IncomingCallPlugin.dispatchPending()

        if (!Settings.canDrawOverlays(context)) return

        val launch = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP
            // Lets MainActivity show over the lock screen for this launch
            // only (it no longer does so unconditionally).
            putExtra(MainActivity.EXTRA_INCOMING_CALL, true)
        }
        // Android 15+ can refuse a background activity start even with the
        // overlay permission. That must never crash the receiver: the
        // pending call is already recorded above and the ordinary call
        // notification (full-screen intent / heads-up) is the fallback.
        try {
            context.startActivity(launch)
        } catch (e: Exception) {
            android.util.Log.w("IncomingCallAlarm", "Direct launch blocked", e)
        }
    }
}
