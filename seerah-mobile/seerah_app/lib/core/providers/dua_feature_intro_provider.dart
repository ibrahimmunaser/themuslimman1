import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Whether the one-time "What's New: Du'a for Loved Ones" spotlight still
/// needs to be shown on this device.
///
/// Loaded from SharedPreferences and injected via `overrideWith` in main()
/// BEFORE runApp() — same pattern as [onboardingPendingProvider] in
/// onboarding_provider.dart, for the same reason: app_router's redirect
/// needs to read it synchronously on the very first frame, with no extra
/// "loading" state to coordinate.
///
/// Deliberately independent of [onboardingPendingProvider]: that forced
/// funnel (language + theme pickers) already shipped and has been seen by
/// existing devices, so re-running it just to mention one new feature would
/// drag everyone back through screens they've already completed. This flag
/// exists so a single new feature can be spotlighted on its own, to new and
/// existing devices alike, without touching the big funnel's own flag.
///
/// Defaults to false so a context missing the main() override (e.g. a
/// widget test harness) never gets unexpectedly routed into this screen —
/// in real app runs this default is always replaced before first use.
final duaFeatureIntroPendingProvider = StateProvider<bool>((ref) => false);

/// Reads the persisted flag — called once in main() before runApp(), same
/// as [loadOnboardingStartupInfo] in onboarding_provider.dart.
Future<bool> loadDuaFeatureIntroPending() async {
  final prefs = await SharedPreferences.getInstance();
  return !(prefs.getBool(AppConstants.keyDuaFeatureIntroSeen) ?? false);
}

/// Marks the spotlight as completed so it never reappears on this device
/// again. Flips the provider immediately (so app_router's redirect stops
/// sending the user back to /whats-new/dua on the very next navigation) and
/// persists it.
Future<void> markDuaFeatureIntroSeen(WidgetRef ref) async {
  if (!ref.read(duaFeatureIntroPendingProvider)) return;
  ref.read(duaFeatureIntroPendingProvider.notifier).state = false;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(AppConstants.keyDuaFeatureIntroSeen, true);
}
