package com.themuslimman.seerah

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/**
 * Dart-facing bridge for the direct-launch incoming-call alarm — see
 * [IncomingCallAlarmReceiver] / [IncomingCallScheduling].
 */
class IncomingCallPlugin : FlutterPlugin, MethodCallHandler {
    companion object {
        const val CHANNEL = "com.themuslimman.seerah/incoming_call"

        private var channel: MethodChannel? = null

        /// Tells a running Flutter engine that a call was just recorded.
        /// No-op when the engine is not up (a cold start reads the pending
        /// call itself). The alarm receiver runs while the app is already
        /// open, and bringing the same activity forward does not resume
        /// Flutter, so this is what actually opens the call screen then.
        fun dispatchPending() {
            val active = channel ?: return
            try {
                active.invokeMethod("onPendingCall", null)
            } catch (e: Exception) {
                android.util.Log.w("IncomingCallAlarm", "Dart notify failed", e)
            }
        }
    }

    private lateinit var appContext: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        val attached = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel = attached
        attached.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        try {
            when (call.method) {
                "schedule" -> {
                    val id = call.argument<Int>("id")
                        ?: return result.error("bad_args", "id is required", null)
                    val kind = call.argument<String>("kind") ?: IncomingCallPrefs.KIND_PRAYER
                    val prayer = call.argument<String>("prayer")
                    val personId = call.argument<String>("personId")
                    val triggerAtMillis = (call.argument<Any>("triggerAtMillis") as? Number)?.toLong()
                        ?: return result.error("bad_args", "triggerAtMillis is required", null)
                    IncomingCallScheduling.schedule(
                        appContext,
                        id,
                        kind,
                        prayer,
                        personId,
                        triggerAtMillis,
                    )
                    result.success(null)
                }
                "cancel" -> {
                    val id = call.argument<Int>("id")
                        ?: return result.error("bad_args", "id is required", null)
                    IncomingCallScheduling.cancel(appContext, id)
                    result.success(null)
                }
                "cancelAll" -> {
                    IncomingCallScheduling.cancelAll(appContext)
                    result.success(null)
                }
                "consumePending" -> {
                    val pending = IncomingCallPrefs.consumePendingCall(appContext)
                    result.success(
                        pending?.let {
                            mapOf(
                                "kind" to it.kind,
                                "prayer" to it.prayer,
                                "personId" to it.personId,
                            )
                        },
                    )
                }
                "hasOverlayPermission" -> result.success(Settings.canDrawOverlays(appContext))
                "canUseFullScreenIntent" -> {
                    val allowed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                        val manager = appContext.getSystemService(NotificationManager::class.java)
                        manager?.canUseFullScreenIntent() == true
                    } else {
                        true
                    }
                    result.success(allowed)
                }
                "requestOverlayPermission" -> {
                    val intent = Intent(
                        Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                        Uri.parse("package:${appContext.packageName}"),
                    ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    appContext.startActivity(intent)
                    result.success(null)
                }
                "openNotificationSettings" -> {
                    val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                            putExtra(Settings.EXTRA_APP_PACKAGE, appContext.packageName)
                        }
                    } else {
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                            data = Uri.parse("package:${appContext.packageName}")
                        }
                    }.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    appContext.startActivity(intent)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("incoming_call_error", e.message, null)
        }
    }
}
