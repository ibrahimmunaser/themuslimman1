package com.themuslimman.seerah.guard

/**
 * App Guard ships. Play Console's foreground-service declaration for the
 * specialUse subtype is approved ("No issues found"), and the matching
 * permission plus [AppGuardForegroundService] are declared in the manifest.
 *
 * Keep this false only if that service is removed from the manifest again.
 * A scheduled alarm must never try to start a service the manifest does
 * not declare.
 */
object GuardFeature {
    const val ENABLED = true
}
