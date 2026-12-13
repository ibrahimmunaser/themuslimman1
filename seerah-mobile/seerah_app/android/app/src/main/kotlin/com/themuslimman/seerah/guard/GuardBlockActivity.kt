package com.themuslimman.seerah.guard

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The App Guard block screen. It runs the same Flutter prayer-call scene as
 * the in-app "Allah is calling" screen ([guardMain] in guard_main.dart),
 * for whichever of the five daily prayers is in progress.
 *
 * The engine is created by this activity, and the Dart entrypoint is named
 * with its library URI. Starting a second engine from the foreground
 * service, without that URI, never ran Dart and left only the green window.
 */
class GuardBlockActivity : FlutterActivity() {
    companion object {
        const val EXTRA_PRAYER = "prayer"
        const val EXTRA_BLOCKED_PACKAGE = "blocked_package"
        const val EXTRA_END_AT = "end_at_millis"
        private const val CHANNEL = "com.themuslimman.seerah/app_guard_screen"

        fun start(
            context: android.content.Context,
            prayer: String,
            blockedPackage: String,
            endAtMillis: Long,
        ) {
            // Open the prayer call in the main app. A second Flutter engine
            // stays on this activity's green window and never draws the call.
            val canonical = GuardStrings.canonicalFive(prayer)
                ?: GuardPrefs.prayerInProgress(context)
                ?: return
            GuardPrefs.setPendingGuardScreen(context, canonical, blockedPackage)
            AppGuardPlugin.dispatchGuardCall()
            val launch = Intent(context, com.themuslimman.seerah.MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra(com.themuslimman.seerah.MainActivity.EXTRA_INCOMING_CALL, true)
                putExtra(EXTRA_PRAYER, canonical)
                putExtra(EXTRA_BLOCKED_PACKAGE, blockedPackage)
                putExtra(EXTRA_END_AT, endAtMillis)
            }
            try {
                context.startActivity(launch)
            } catch (e: Exception) {
                android.util.Log.w("AppGuard", "Could not open the prayer call", e)
            }
        }

        fun prewarm(@Suppress("UNUSED_PARAMETER") context: android.content.Context) {}
    }

    private var screenChannel: MethodChannel? = null

    override fun getDartEntrypointFunctionName(): String = "guardMain"

    override fun getDartEntrypointLibraryUri(): String =
        "package:seerah_app/features/salah/guard_main.dart"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON,
            )
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        screenChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getConfig" -> result.success(configMap())
                "answer" -> {
                    goHome()
                    finishAndRemoveTask()
                    result.success(null)
                }
                "decline" -> {
                    val pkg = intent.getStringExtra(EXTRA_BLOCKED_PACKAGE).orEmpty()
                    if (pkg.isNotEmpty()) {
                        AppGuardForegroundService.exemptPackageForCurrentWindow(pkg)
                    }
                    finishAndRemoveTask()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        screenChannel?.invokeMethod("configure", configMap())
    }

    private fun configMap(): Map<String, Any?> {
        val prayer = GuardStrings.canonicalFive(intent.getStringExtra(EXTRA_PRAYER))
            ?: GuardPrefs.prayerInProgress(this)
        val pkg = intent.getStringExtra(EXTRA_BLOCKED_PACKAGE).orEmpty()
        val label = try {
            if (pkg.isEmpty()) {
                ""
            } else {
                packageManager.getApplicationLabel(
                    packageManager.getApplicationInfo(pkg, 0),
                ).toString()
            }
        } catch (_: Exception) {
            ""
        }
        return mapOf(
            "prayer" to (prayer ?: ""),
            "blockedPackage" to pkg,
            "blockedAppLabel" to label,
            "endAt" to intent.getLongExtra(EXTRA_END_AT, 0L),
        )
    }

    private fun goHome() {
        val home = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(home)
    }
}
