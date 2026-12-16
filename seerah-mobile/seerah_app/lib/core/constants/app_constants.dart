class AppConstants {
  /// The single free-preview part of the course. Every other part (1-14,
  /// 16-100) requires `hasAccess`. Mirrors the website's `FREE_PART_NUMBER`
  /// in lib/free-part-number.ts — keep both in sync if this ever changes.
  static const int kFreePartNumber = 15;

  // API
  static const String baseUrl = 'https://themuslimman.com';

  // Storage keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserEmail = 'user_email';
  static const String keyUserName = 'user_name';
  static const String keyHasAccess = 'has_access';

  /// Persists [UserModel.hasPremium] — an active monthly/yearly
  /// subscription. Read by the Salah scheduler and the home-screen widgets
  /// (no Riverpod container there) via premium_access.dart.
  static const String keyHasPremium = 'has_premium';

  /// Persists [UserModel.isLifetimePremium] — a grandfathered Lifetime
  /// purchase, which also grants the whole Premium bundle (see
  /// premium_access.dart's `premiumFromPrefs`).
  static const String keyIsLifetimePremium = 'is_lifetime_premium';
  static const String keyIsFamily = 'is_family';
  static const String keyUserRole = 'user_role';
  static const String keyIsAnonymous = 'is_anonymous';
  static const String keyEmailVerified = 'email_verified';

  /// "stripe" | "google" | "apple" | null (no active access). Mirrors
  /// /api/access/check's `purchasePlatform` — tells "Manage Subscription"
  /// where to actually route the user instead of guessing from the OS the
  /// app happens to be running on today (a Stripe web subscriber signed in
  /// on Android must NOT be sent to the Play Store subscription center, and
  /// a Play purchaser must NOT be sent to Stripe's web billing portal).
  static const String keyPurchasePlatform = 'purchase_platform';

  /// Last known active learner profile id — used to scope the local
  /// on-device progress cache per profile so switching profiles on a
  /// shared family device never shows one learner's progress merged into
  /// another's. Kept out of [authPrefKeys] on purpose: progressProvider
  /// clears it explicitly (see ProgressNotifier.clearAll).
  static const String keyActiveProfileId = 'active_profile_id';

  /// Whether this device has ever shown the first-launch WelcomeScreen.
  /// Device-level, not account-level (set before any session even exists),
  /// so deliberately kept out of [authPrefKeys] — signing out/in must never
  /// bring the onboarding screen back on a device that's already seen it.
  static const String keyHasSeenWelcome = 'has_seen_welcome';

  /// Whether this device has ever launched the app at all, checked once at
  /// startup BEFORE it's set, to tell a genuinely fresh install apart from
  /// an existing device updating into a new version (see
  /// onboarding_provider.dart — [keyMajorUpdateIntroSeen] uses this to pick
  /// "Welcome" vs "What's new" framing for the forced intro/theme funnel).
  /// Device-level, kept out of [authPrefKeys] for the same reason as
  /// [keyHasSeenWelcome].
  static const String keyAppEverLaunched = 'app_ever_launched';

  /// One-time flag for the forced intro/"what's new" + theme-picker funnel
  /// introduced alongside the Salah/Quran/Seerah merge + 15 languages +
  /// color themes. Shown exactly once to every device — new installs get
  /// "Welcome" framing, existing devices updating into this build get
  /// "What's new" framing (decided via [keyAppEverLaunched]) — then never
  /// shown again. Device-level, kept out of [authPrefKeys]: signing out/in
  /// must never bring it back.
  static const String keyMajorUpdateIntroSeen = 'major_update_intro_v2_seen';

  /// One-time flag for a focused, single-screen "what's new" spotlight on
  /// one specific feature — lighter than [keyMajorUpdateIntroSeen]'s full
  /// language/theme-picker funnel, meant for calling out something added
  /// after that funnel was already shown and seen. Shown once to every
  /// device (new installs and existing devices updating into this build
  /// alike — see dua_feature_intro_provider.dart), independent of whether
  /// the big funnel has run. Bump the suffix (`_v2`, `_v3`, ...) to
  /// announce a new feature later the same way; each version is its own
  /// key, so bumping it does NOT re-show earlier spotlights. Device-level,
  /// kept out of [authPrefKeys]: signing out/in must never bring it back.
  static const String keyDuaFeatureIntroSeen = 'dua_feature_intro_v1_seen';

  /// Set when the one-time spotlight tour is finished or skipped.
  static const String keyAppTourSeen = 'app_tour_v5_seen';

  // All auth-related pref keys — used for selective clear on logout
  static const List<String> authPrefKeys = [
    keyIsLoggedIn,
    keyUserEmail,
    keyUserName,
    keyHasAccess,
    keyHasPremium,
    keyIsLifetimePremium,
    keyIsFamily,
    keyUserRole,
    keyIsAnonymous,
    keyEmailVerified,
    keyPurchasePlatform,
  ];

  // No price constants live here on purpose.
  // The price on screen is ProductDetails.price from App Store or Play,
  // which is already the user's storefront price — the app never computes
  // or displays a price itself. Pricing is country-tiered (see
  // COUNTRY_PRICING_ENABLED + COUNTRY_TIER in lib/country-pricing.ts on the
  // website, which is the source of truth for which countries get which
  // tier): App Store Connect and Google Play Console each have custom
  // per-territory prices configured on seerah_monthly_individual and
  // seerah_lifetime_individual so every storefront shows the matching
  // Standard / Tier C / Tier D price automatically — no app code needed.

  // In-App Purchase product IDs
  // These must match exactly what is registered in App Store Connect and Google Play Console.
  static const String iapMonthlyIndividual = 'seerah_monthly_individual';
  static const String iapMonthlyFamily = 'seerah_monthly_family';

  /// Replaces Lifetime for new checkout. Same Premium bundle as Monthly, at
  /// a yearly price.
  static const String iapYearlyIndividual = 'seerah_yearly_individual';

  /// Retired from new checkout (see [iapPublicPlanIds]) but kept here, and
  /// in [iapProductIds], so an existing owner can still restore it after a
  /// reinstall or a new phone. Never remove these IDs.
  static const String iapLifetimeIndividual = 'seerah_lifetime_individual';
  static const String iapLifetimeFamily = 'seerah_lifetime_family';

  // Legacy reverse-DNS IDs — queried defensively alongside the seerah_* IDs.
  // A stale doc (STORE_RELEASE_CHECKLIST.md) suggested App Store Connect may
  // still have these registered from before the seerah_* rename, which would
  // silently break "Buy" on iOS (Apple rejection Guideline 2.1(b)) since
  // queryProductDetails would never find seerah_* there. Querying both sets
  // and using whichever one the store actually returns is a safe no-op if
  // the IDs already match.
  static const String iapMonthlyIndividualLegacy =
      'com.themuslimman.seerah.monthly.individual';
  static const String iapMonthlyFamilyLegacy =
      'com.themuslimman.seerah.monthly.family';
  static const String iapLifetimeIndividualLegacy =
      'com.themuslimman.seerah.lifetime.individual';
  static const String iapLifetimeFamilyLegacy =
      'com.themuslimman.seerah.lifetime.family';

  /// Public plans offered in the paywall UI: Individual Monthly and Yearly.
  /// Lifetime is retired from new checkout (existing owners keep it — see
  /// [iapLifetimeIndividual]'s doc comment). Family SKUs stay queryable for
  /// restore / existing accounts but are not sold as a public purchase
  /// option.
  static const List<String> iapPublicPlanIds = [
    iapMonthlyIndividual,
    iapYearlyIndividual,
  ];

  /// Number of distinct plans on the public paywall (used for "X of Y plans
  /// loaded" UI messaging) — NOT the same as iapProductIds.length, which
  /// includes family + legacy candidate IDs for restore compatibility.
  static const int iapPlanCount = 2;

  /// Maps each canonical plan ID to every product ID that might represent it
  /// in the store. [IAPState.productForPlan] tries them in order.
  static const Map<String, List<String>> iapProductIdCandidates = {
    iapMonthlyIndividual: [iapMonthlyIndividual, iapMonthlyIndividualLegacy],
    iapMonthlyFamily: [iapMonthlyFamily, iapMonthlyFamilyLegacy],
    iapYearlyIndividual: [iapYearlyIndividual],
    iapLifetimeIndividual: [iapLifetimeIndividual, iapLifetimeIndividualLegacy],
    iapLifetimeFamily: [iapLifetimeFamily, iapLifetimeFamilyLegacy],
  };

  // Full set queried from the store — includes legacy fallbacks and family
  // SKUs, plus retired Lifetime, so an existing purchase of any of these can
  // still be found and restored.
  static const Set<String> iapProductIds = {
    iapMonthlyIndividual,
    iapMonthlyFamily,
    iapYearlyIndividual,
    iapLifetimeIndividual,
    iapLifetimeFamily,
    iapMonthlyIndividualLegacy,
    iapMonthlyFamilyLegacy,
    iapLifetimeIndividualLegacy,
    iapLifetimeFamilyLegacy,
  };
}
