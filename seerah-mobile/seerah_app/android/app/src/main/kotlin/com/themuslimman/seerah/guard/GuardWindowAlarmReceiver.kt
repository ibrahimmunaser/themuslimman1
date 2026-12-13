package com.themuslimman.seerah.guard

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Fires at the exact moment a prayer enters (scheduled by [AppGuardPlugin]
 * alongside the ordinary prayer notification/AlarmKit alert) and starts the
 * 15-minute [AppGuardForegroundService] window.
 *
 * Reads enabled/guarded-packages fresh from [GuardPrefs] at fire time, so a
 * setting the user changed after scheduling is always honored.
 */
class GuardWindowAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val windowId = intent.getIntExtra(AppGuardForegroundService.EXTRA_WINDOW_ID, -1)
        val prayer = intent.getStringExtra(AppGuardForegroundService.EXTRA_PRAYER) ?: "Prayer"
        GuardPrefs.removePendingWindow(context, windowId)

        // If the service is ever taken back out of the manifest, this flag
        // must be false first. An alarm from an older install can still
        // fire after an update, and starting an undeclared service crashes
        // this receiver.
        if (!GuardFeature.ENABLED) return

        if (!GuardPrefs.isEnabled(context) || GuardPrefs.guardedPackages(context).isEmpty()) {
            return
        }

        val endAt = System.currentTimeMillis() + GuardScheduling.WINDOW_DURATION_MS
        val serviceIntent = Intent(context, AppGuardForegroundService::class.java).apply {
            putExtra(AppGuardForegroundService.EXTRA_PRAYER, prayer)
            putExtra(AppGuardForegroundService.EXTRA_END_AT, endAt)
            putExtra(AppGuardForegroundService.EXTRA_WINDOW_ID, windowId)
        }
        androidx.core.content.ContextCompat.startForegroundService(context, serviceIntent)
    }
}
