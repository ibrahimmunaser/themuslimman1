import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// One Premium bundle. This file has no UI and no Riverpod, so the prayer
/// scheduler, the guard and the home-screen widgets can read it too.
class PremiumConfig {
  PremiumConfig._();

  /// Set to false to give every Premium feature to everyone again, with no
  /// other change. Everything that is Premium asks this file first. Tests
  /// switch it off for themselves (see test/flutter_test_config.dart).
  static bool enforced = true;
}

/// What the Premium bundle covers. One entry per place the app can ask.
enum PremiumFeature {
  appGuard,
  duhaQiyam,
  adhkarReminders,
  duaMyselfReminders,
  lovedOnes,
  lovedReminders,
  tasbeehWidget,
  seerah,
}

/// True when this phone has Premium: an active monthly/yearly subscription,
/// or a grandfathered Lifetime purchase. Plain course access
/// ([AppConstants.keyHasAccess]) alone does not grant this — a legacy
/// Lifetime buyer is Premium too, but through [AppConstants.keyIsLifetimePremium],
/// not through [AppConstants.keyHasAccess].
///
/// Reads the answer the sign-in code saves, so it works where no Riverpod
/// container exists: scheduling, guard start-up and widgets.
bool premiumFromPrefs(SharedPreferences prefs) {
  if (!PremiumConfig.enforced) return true;
  return (prefs.getBool(AppConstants.keyHasPremium) ?? false) ||
      (prefs.getBool(AppConstants.keyIsLifetimePremium) ?? false);
}
