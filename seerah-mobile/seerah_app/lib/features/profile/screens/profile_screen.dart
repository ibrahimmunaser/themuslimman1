import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/profile_model.dart';
import '../../../core/error_reporter.dart';
import '../../../core/network/cookie_helper.dart' as cookies;
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/iap_provider.dart';
import '../../../core/providers/profiles_provider.dart';
import '../../../core/providers/progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../tour/app_tour.dart';
import '../../../core/utils/system_insets.dart';
import '../../../core/utils/webview_nav_policy.dart';
import '../../../core/widgets/adaptive_icons.dart';
import '../../../core/providers/part_provider.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../core/widgets/webview_error_overlay.dart';
import '../../../features/salah/utils/formatting.dart' show formatDate;
import '../../../l10n/app_strings.dart';
import 'change_password_screen.dart';
import 'contact_us_screen.dart';
import 'help_faq_screen.dart';
import 'legal_text_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.titleKey = 'myProfile'});

  final String titleKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user;
    final profilesState = ref.watch(profilesProvider).valueOrNull;
    final activeProfile = profilesState?.activeProfile;
    final progress = ref.watch(progressProvider).valueOrNull;
    final lang = ref.watch(courseLangProvider);
    final guestHasData = auth.isAnonymous &&
        _guestHasDeletableData(
          hasAccess: auth.hasAccess,
          progress: progress,
          profiles: profilesState,
        );

    return Scaffold(
      appBar: AppBar(title: Text(t(lang, titleKey))),
      body: AppGradientBackground(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            40 + bottomSystemInset(context),
          ),
          children: [
            SizedBox(height: auth.isAnonymous ? 12 : 28),

            // ── Avatar & identity ──────────────────────────────────────────
            // A guest can already own the course, so sign-in status and
            // course access stay separate: a compact header for the account
            // state, and the plan chip for what they can open.
            if (auth.isAnonymous)
              _GuestHeader(
                hasAccess: auth.hasAccess,
                lang: lang,
                onSignIn: () => context.push('/login'),
                onCreateAccount: () => context.push('/signup'),
              ).animate().fadeIn(duration: 450.ms)
            else
              _AvatarSection(
                user: user,
                hasAccess: auth.hasAccess,
                lang: lang,
              ).animate().fadeIn(duration: 450.ms).slideY(begin: -0.08, end: 0),

            const SizedBox(height: 16),

            // ── Current plan — individual and family customers alike should
            // be able to see which plan they're on and what it costs,
            // without digging into "Billing & Subscription" first.
            if (auth.hasAccess)
              _CurrentPlanCard(
                user: user,
                isFamily: auth.isFamily,
                lang: lang,
              ).animate(delay: 15.ms).fadeIn(duration: 350.ms),

            const SizedBox(height: 8),

            // ── App language ────────────────────────────────────────────────
            const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(14)),
              child: AppLangSwitcherRow(),
            ).animate(delay: 10.ms).fadeIn(duration: 350.ms),

            const SizedBox(height: 10),

            // ── App theme ────────────────────────────────────────────────────
            const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(14)),
              child: AppThemeSwitcherRow(),
            ).animate(delay: 10.ms).fadeIn(duration: 350.ms),

            const SizedBox(height: 10),

            const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(14)),
              child: AppTourReplayTile(),
            ).animate(delay: 10.ms).fadeIn(duration: 350.ms),

            const SizedBox(height: 20),

            // ── Verify email nudge — real accounts only ─────────────────────
            // Audit H6 fix: this comment previously claimed mobile never
            // gates anything on emailVerified — that's false. The shared
            // backend (lib/part-access.ts's checkPartAccess, used by every
            // part-content API both web and mobile call) blocks ALL part
            // content for any non-anonymous, unverified account regardless
            // of hasAccess. A real account that upgraded before completing a
            // purchase would hit that wall the moment they tried to open a
            // part they just paid for — /api/mobile-purchases/verify now
            // auto-verifies the email as soon as a purchase grants access
            // (mirroring the exemption /api/auth/upgrade-account already
            // applies when access existed at upgrade time), which is why
            // this banner should rarely be seen by anyone who's actually paid.
            if (!auth.isAnonymous && user != null && !user.emailVerified)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _VerifyEmailBanner(lang: lang),
              ).animate(delay: 20.ms).fadeIn(duration: 350.ms),

            const SizedBox(height: 24),

            // ── Learner profiles ───────────────────────────────────────────
            _GroupLabel(t(lang, 'learnerProfile')),
            _SettingsGroup(
              items: [
                _SettingsDatum(
                  icon: Icons.person_outline_rounded,
                  label: activeProfile?.displayName ?? t(lang, 'myProfile'),
                  subtitle:
                      activeProfile != null &&
                          (profilesState?.hasMultipleProfiles ?? false)
                      ? t(lang, 'tapToSwitchLearner')
                      : null,
                  color: const Color(0xFF9A7AB8),
                  onTap: () => context.push('/profiles'),
                ),
                if (profilesState != null &&
                    (profilesState.canAddMore ||
                        profilesState.hasMultipleProfiles))
                  _SettingsDatum(
                    icon: Icons.group_outlined,
                    label: t(lang, 'manageProfiles'),
                    color: AppColors.gold,
                    onTap: () => context.push('/profiles'),
                  ),
              ],
            ).animate(delay: 40.ms).fadeIn(duration: 350.ms),

            const SizedBox(height: 20),

            // ── Account ────────────────────────────────────────────────────
            _GroupLabel(t(lang, 'account')),
            _SettingsGroup(
              items: [
                if (!auth.isAnonymous)
                  _SettingsDatum(
                    icon: Icons.lock_outline_rounded,
                    label: t(lang, 'changePassword'),
                    color: const Color(0xFF5A90B0),
                    // Was a WebView pointed at the website's /change-password
                    // *page* — that page is actually a first-time "set a
                    // password" flow for guest checkouts with no password
                    // yet, and immediately redirects anyone who already has
                    // one (i.e. almost every real mobile account) to their
                    // dashboard instead of showing a form at all. This native
                    // screen hits the website's own authenticated
                    // change-password API directly — see
                    // AuthNotifier.changePassword's doc comment.
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordScreen(),
                      ),
                    ),
                  ),
                _SettingsDatum(
                  icon: Icons.receipt_long_outlined,
                  label: t(lang, 'billingSubscription'),
                  color: AppColors.gold,
                  onTap: () => _openBilling(context, auth, lang),
                ),
                _SettingsDatum(
                  icon: Icons.restore_rounded,
                  label: t(lang, 'restorePurchases'),
                  color: AppColors.gold,
                  onTap: () => _restorePurchases(ref),
                ),
                // Gifting was only offered for the lifetime plan, which is no
                // longer sold — removed from the menu rather than linking to a
                // dead-end flow.
              ],
            ).animate(delay: 70.ms).fadeIn(duration: 350.ms),

            const SizedBox(height: 20),

            // ── Support ────────────────────────────────────────────────────
            _GroupLabel(t(lang, 'support')),
            _SettingsGroup(
              items: [
                _SettingsDatum(
                  icon: Icons.help_outline_rounded,
                  label: t(lang, 'helpAndFaq'),
                  color: const Color(0xFF4AA87E),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HelpFaqScreen()),
                  ),
                ),
                _SettingsDatum(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: t(lang, 'contactUs'),
                  color: const Color(0xFF8A7AB0),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ContactUsScreen()),
                  ),
                ),
              ],
            ).animate(delay: 120.ms).fadeIn(duration: 350.ms),

            const SizedBox(height: 20),

            // ── Legal ──────────────────────────────────────────────────────
            _GroupLabel(t(lang, 'legal')),
            _SettingsGroup(
              items: [
                _SettingsDatum(
                  icon: Icons.shield_outlined,
                  label: t(lang, 'privacyPolicyTitle'),
                  color: AppColors.textMuted,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LegalTextScreen(
                        titleKey: 'privacyPolicyTitle',
                        headerIcon: Icons.shield_outlined,
                        sections: privacySections(),
                      ),
                    ),
                  ),
                ),
                _SettingsDatum(
                  icon: Icons.gavel_outlined,
                  label: t(lang, 'termsOfUseTitle'),
                  color: AppColors.textMuted,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LegalTextScreen(
                        titleKey: 'termsOfUseTitle',
                        headerIcon: Icons.gavel_outlined,
                        sections: termsSections(),
                      ),
                    ),
                  ),
                ),
              ],
            ).animate(delay: 170.ms).fadeIn(duration: 350.ms),

            const SizedBox(height: 32),

            // ── Sign out ───────────────────────────────────────────────────
            Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => _confirmLogout(context, ref),
                borderRadius: BorderRadius.circular(14),
                child: Ink(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.logout_rounded,
                        color: AppColors.error,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      // A guest never actually "signed in" (no email/password —
                      // just a silent device-linked session), so labeling this
                      // "Sign Out" read as nonsensical to anyone who hasn't
                      // created an account. Same action (and the same loss-of-
                      // access warning below), clearer label for that case.
                      Text(
                        t(lang, auth.isAnonymous ? 'exitGuestMode' : 'signOut'),
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ).animate(delay: 220.ms).fadeIn(duration: 350.ms),

            // A guest with no progress and no purchase has nothing for this
            // action to clear. Signed-in accounts always can delete.
            if (!auth.isAnonymous || guestHasData) ...[
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => _confirmDelete(
                    context,
                    ref,
                    isAnonymous: auth.isAnonymous,
                    hasAccess: auth.hasAccess,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textMuted,
                  ),
                  child: Text(
                    t(
                      lang,
                      auth.isAnonymous ? 'deleteGuestData' : 'deleteAccount',
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ).animate(delay: 250.ms).fadeIn(duration: 350.ms),
            ],

            const SizedBox(height: 24),
            const Center(child: LiveVersionLabel()),
          ],
        ),
      ),
    );
  }

  // "stripe" | "google" | "apple" | null — see UserModel.purchasePlatform doc.
  // Routing this by the ACTUAL purchase platform (not just which OS the app
  // happens to be running on) matters both ways: a Google Play subscriber
  // must land in the Play Store subscription center, not Stripe's web
  // billing portal (which has no record of their purchase at all); and an
  // Apple subscriber must be told to use Settings, per Guideline 3.1.1 —
  // even if, say, they're now signed in on Android after buying on iOS.
  void _openBilling(BuildContext context, AuthState auth, String lang) {
    if (!context.mounted) return;
    final platform = auth.user?.purchasePlatform;

    if (platform == 'apple') {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(t(lang, 'manageSubscription')),
          content: Text(t(lang, 'appleSubscriptionBody')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t(lang, 'ok')),
            ),
          ],
        ),
      );
      return;
    }

    if (platform == 'google') {
      _openPlayStoreSubscriptions(context, lang);
      return;
    }

    if (!auth.hasAccess) {
      context.push('/pricing');
      return;
    }
    // Stripe (web) purchase, or a legacy access grant with no traceable
    // purchase row — the Stripe web billing portal is the correct place to
    // manage it. This isn't the "alternative purchasing mechanism"
    // Guideline 3.1.1 is about even when shown on iOS: the purchase itself
    // already happened outside Apple's IAP, so there's nothing for Apple to
    // manage in the first place.
    _launch('${AppConstants.baseUrl}/billing?app=1', context, lang);
  }

  Future<void> _openPlayStoreSubscriptions(
    BuildContext context,
    String lang,
  ) async {
    final uri = Uri.parse(
      'https://play.google.com/store/account/subscriptions?package=com.themuslimman.seerah',
    );
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return;
    } catch (_) {}
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t(lang, 'couldNotOpenPlayStore')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _launch(String url, BuildContext context, String lang) {
    if (!context.mounted) return;
    final title = _titleFor(url, lang);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _InAppWebScreen(url: url, title: title, lang: lang),
      ),
    );
  }

  String _titleFor(String url, String lang) {
    if (url.contains('change-password')) return t(lang, 'changePassword');
    if (url.contains('gift-checkout')) return t(lang, 'giftCourse');
    if (url.contains('billing')) return t(lang, 'billingSubscription');
    if (url.contains('help')) return t(lang, 'helpAndFaq');
    if (url.contains('contact')) return t(lang, 'contactUs');
    if (url.contains('privacy')) return t(lang, 'privacyPolicyTitle');
    if (url.contains('terms')) return t(lang, 'termsOfUseTitle');
    return 'themuslimman.com';
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final isAnonymous = ref.read(authProvider).isAnonymous;
    final lang = ref.read(courseLangProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          t(lang, isAnonymous ? 'exitGuestModeQuestion' : 'signOutQuestion'),
        ),
        content: Text(
          isAnonymous
              ? t(lang, 'signOutGuestWarning')
              : t(lang, 'needToSignInAgain'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t(lang, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              t(lang, isAnonymous ? 'exitGuestMode' : 'signOut'),
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authProvider.notifier).logout();
      // Explicitly navigate rather than relying solely on app_router's
      // redirect to notice the auth-state change: this screen is reached
      // via context.push('/profile') (see dashboard_screen.dart), and a
      // refreshListenable-triggered redirect doesn't reliably unwind that
      // imperatively-pushed page. Mirrors the identical fix applied to
      // login_screen.dart's successful-login path.
      if (context.mounted) context.go('/login');
    }
  }

  void _restorePurchases(WidgetRef ref) {
    ref.read(authProvider.notifier).ensureSession().then((ready) {
      if (!ready || !ref.read(authProvider).isLoggedIn) return;
      ref.read(iapProvider.notifier).restorePurchases();
    });
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref, {
    required bool isAnonymous,
    required bool hasAccess,
  }) async {
    String? password;
    final lang = ref.read(courseLangProvider);
    final titleKey = isAnonymous
        ? 'deleteGuestDataQuestion'
        : 'deleteAccountQuestion';
    final actionKey = isAnonymous ? 'deleteGuestData' : 'deleteAccount';
    final warning = isAnonymous
        ? t(
            lang,
            hasAccess
                ? 'deleteGuestDataPurchaseWarning'
                : 'deleteGuestDataWarning',
          )
        : t(lang, 'deleteAccountWarning');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(t(lang, titleKey)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                warning +
                    // Apple provides no server-side subscription cancellation API
                    // (only the account/subscriber owns that, via Settings) — so
                    // unlike Stripe/Google Play, deleting here can't touch an
                    // active App Store subscription. Without this note, an iOS
                    // subscriber who deletes their account would keep being
                    // billed by Apple indefinitely with no record left anywhere
                    // in the app to even show them what's still charging them.
                    (Platform.isIOS && hasAccess
                        ? t(lang, 'appStoreCancelNote')
                        : ''),
              ),
              if (!isAnonymous) ...[
                const SizedBox(height: 16),
                TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: t(lang, 'confirmYourPassword'),
                  ),
                  onChanged: (v) => setDialogState(() => password = v),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t(lang, 'cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                t(lang, actionKey),
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    final error = await ref
        .read(authProvider.notifier)
        .deleteAccount(password: password);
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    context.go('/welcome');
  }
}

// ── Avatar section ─────────────────────────────────────────────────────────────

class _AvatarSection extends StatelessWidget {
  final dynamic user;
  final bool hasAccess;
  final String lang;
  const _AvatarSection({
    required this.user,
    required this.hasAccess,
    required this.lang,
  });

  String _initials() {
    final name = user?.name as String?;
    final email = user?.email as String?;
    if (name != null && name.isNotEmpty) {
      final parts = name.trim().split(' ');
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return name[0].toUpperCase();
    }
    if (email != null && email.isNotEmpty) return email[0].toUpperCase();
    return 'U';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          // Gradient-ring avatar with glow
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.goldLight,
                  AppColors.gold,
                  AppColors.goldDark,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.25),
                  blurRadius: 28,
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.all(2.5),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
              ),
              child: Center(
                child: Text(
                  _initials(),
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          if (user?.name != null)
            Text(
              user!.name!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),

          const SizedBox(height: 4),
          Text(
            user?.email ?? t(lang, 'student'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: hasAccess
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.goldFaded,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: hasAccess
                    ? AppColors.success.withValues(alpha: 0.4)
                    : AppColors.gold.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hasAccess ? Icons.verified_rounded : Icons.star_rounded,
                  color: hasAccess ? AppColors.success : AppColors.gold,
                  size: 13,
                ),
                const SizedBox(width: 5),
                Text(
                  hasAccess ? t(lang, 'fullAccess') : t(lang, 'freePlan'),
                  style: TextStyle(
                    color: hasAccess ? AppColors.success : AppColors.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Current plan card ────────────────────────────────────────────────────────────

/// Shows the plan type (Individual/Family) and — when the figure is actually
/// knowable on this server — what it costs, for anyone with active access.
/// Separate from the "Billing & Subscription" row below, which deep-links
/// into managing it (Stripe portal / App Store / Play Store); this card is
/// pure at-a-glance info so the user doesn't have to tap through just to see
/// what plan they're on.
class _CurrentPlanCard extends StatelessWidget {
  final dynamic user;
  final bool isFamily;
  final String lang;
  const _CurrentPlanCard({
    required this.user,
    required this.isFamily,
    required this.lang,
  });

  String? _amountLine() {
    final interval = user?.planInterval as String?;
    final cents = user?.planAmountCents as int?;
    final currency = user?.planCurrency as String?;
    if (interval == 'lifetime') {
      return cents != null && currency != null
          ? '${_formatAmount(cents, currency)} · ${t(lang, 'lifetimeAccess')}'
          : t(lang, 'lifetimeAccess');
    }
    if (interval == 'monthly' && cents != null && currency != null) {
      return '${_formatAmount(cents, currency)}${t(lang, 'perMonth')}';
    }
    return null;
  }

  String _formatAmount(int cents, String currency) {
    final major = (cents / 100).toStringAsFixed(2);
    // Only USD is ever reported by the server today (Stripe prices here are
    // all USD-denominated) — a $ prefix is correct for that case and a safe
    // fallback (currency code suffix) for anything else added later.
    return currency.toLowerCase() == 'usd'
        ? '\$$major'
        : '$major ${currency.toUpperCase()}';
  }

  String? _renewalLine() {
    final interval = user?.planInterval as String?;
    if (interval != 'monthly') return null;
    final renewsAt = user?.planRenewsAt as String?;
    if (renewsAt == null) return null;
    final date = DateTime.tryParse(renewsAt);
    if (date == null) return null;
    final dateStr = formatDate(date);
    final cancels = user?.planCancelAtPeriodEnd as bool?;
    return cancels == true
        ? tv(lang, 'cancelsOn', {'date': dateStr})
        : tv(lang, 'renewsOn', {'date': dateStr});
  }

  String? _storeNote() {
    final platform = user?.purchasePlatform as String?;
    if (platform == 'apple') return t(lang, 'billedViaAppStore');
    if (platform == 'google') return t(lang, 'billedViaPlayStore');
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final amountLine = _amountLine();
    final renewalLine = _renewalLine();
    final storeNote = _storeNote();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              isFamily ? Icons.family_restroom_rounded : Icons.verified_rounded,
              color: AppColors.gold,
              size: 17,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(lang, 'currentPlan'),
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isFamily ? t(lang, 'familyPlan') : t(lang, 'individualPlan'),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (amountLine != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    amountLine,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
                if (renewalLine != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    renewalLine,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
                if (storeNote != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    storeNote,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// True when deleting the guest session would remove a purchase, course
/// progress, or an extra learner profile. A fresh guest has none of those,
/// so the delete action stays hidden.
bool _guestHasDeletableData({
  required bool hasAccess,
  required ProgressState? progress,
  required ProfilesState? profiles,
}) {
  if (hasAccess) return true;
  if (progress != null &&
      (progress.viewedParts.isNotEmpty ||
          progress.completedParts.isNotEmpty ||
          progress.quizScores.isNotEmpty ||
          progress.videoWatchPercents.isNotEmpty ||
          progress.lastPartNumber != null)) {
    return true;
  }
  if (profiles == null) return false;
  if (profiles.hasMultipleProfiles) return true;
  return profiles.profiles.any((p) => p.partsStudied > 0);
}

// ── Guest header ────────────────────────────────────────────────────────────────

/// Compact sign-in path for a guest. Course access is the plan chip (and,
/// when they have paid, one sentence about that purchase). Creating an
/// account stays optional — Apple Guideline 5.1.1(v).
class _GuestHeader extends StatelessWidget {
  final bool hasAccess;
  final String lang;
  final VoidCallback onSignIn;
  final VoidCallback onCreateAccount;

  const _GuestHeader({
    required this.hasAccess,
    required this.lang,
    required this.onSignIn,
    required this.onCreateAccount,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = hasAccess ? AppColors.success : AppColors.gold;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t(lang, 'guest'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t(lang, 'guestNotSignedIn'),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: chipColor.withValues(alpha: hasAccess ? 0.1 : 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: chipColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasAccess ? Icons.verified_rounded : Icons.star_rounded,
                      color: chipColor,
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        t(lang, hasAccess ? 'fullAccess' : 'freePlan'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: chipColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (hasAccess) ...[
          const SizedBox(height: 10),
          Text(
            t(lang, 'guestPurchaseOnDevice'),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onSignIn,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.gold,
                  side: BorderSide(color: AppColors.gold),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  t(lang, 'signIn'),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: onCreateAccount,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.onGold,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  t(lang, 'createAnAccount'),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Verify email nudge ───────────────────────────────────────────────────────────

class _VerifyEmailBanner extends ConsumerStatefulWidget {
  final String lang;
  const _VerifyEmailBanner({required this.lang});

  @override
  ConsumerState<_VerifyEmailBanner> createState() => _VerifyEmailBannerState();
}

class _VerifyEmailBannerState extends ConsumerState<_VerifyEmailBanner> {
  bool _sending = false;
  bool _sent = false;

  Future<void> _resend() async {
    setState(() => _sending = true);
    final error = await ref
        .read(authProvider.notifier)
        .resendVerificationEmail();
    if (!mounted) return;
    setState(() => _sending = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.mark_email_unread_outlined,
            color: AppColors.gold,
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(lang, 'verifyYourEmail'),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _sent
                      ? t(lang, 'verificationEmailSent')
                      : t(lang, 'verifyEmailNeededBody'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                if (!_sent) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 32,
                    child: OutlinedButton(
                      onPressed: _sending ? null : _resend,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.gold,
                        side: BorderSide(
                          color: AppColors.gold.withValues(alpha: 0.5),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _sending
                          ? SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.gold,
                              ),
                            )
                          : Text(
                              t(lang, 'resendEmail'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Settings helpers ────────────────────────────────────────────────────────────

class _GroupLabel extends StatelessWidget {
  final String text;
  const _GroupLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

class _SettingsDatum {
  final IconData icon;
  final String label;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;
  const _SettingsDatum({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.color,
    required this.onTap,
  });
}

class _SettingsGroup extends StatelessWidget {
  final List<_SettingsDatum> items;
  const _SettingsGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final isLast = i == items.length - 1;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: AppColors.card,
                child: InkWell(
                  onTap: item.onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(item.icon, color: item.color, size: 17),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.label,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (item.subtitle != null)
                                Text(
                                  item.subtitle!,
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        ForwardChevronIcon(
                          color: AppColors.textMuted,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!isLast)
                Container(
                  height: 1,
                  color: AppColors.border,
                  margin: const EdgeInsets.only(left: 64),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ── In-app WebView ──────────────────────────────────────────────────────────────

class _InAppWebScreen extends StatefulWidget {
  final String url;
  final String title;
  final String lang;
  const _InAppWebScreen({
    required this.url,
    required this.title,
    required this.lang,
  });

  @override
  State<_InAppWebScreen> createState() => _InAppWebScreenState();
}

class _InAppWebScreenState extends State<_InAppWebScreen> {
  late final WebViewController _ctrl;
  bool _loading = true;
  bool _hasError = false;
  Timer? _loadTimeout;

  // Without this, a hung connection (dead server, captive Wi-Fi portal, a
  // stalled TLS handshake) that never fires onPageFinished/onWebResourceError
  // left the user staring at an infinite spinner with no way to recover.
  void _armLoadTimeout() {
    _loadTimeout?.cancel();
    _loadTimeout = Timer(const Duration(seconds: 20), () {
      if (mounted && _loading) {
        setState(() {
          _loading = false;
          _hasError = true;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.background)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (shouldBlockInAppPurchaseNavigation(request.url)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _loading = true;
                _hasError = false;
              });
            }
            _armLoadTimeout();
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? true) {
              _loadTimeout?.cancel();
              if (mounted) {
                setState(() {
                  _loading = false;
                  _hasError = true;
                });
              }
            }
          },
          onPageFinished: (_) async {
            _loadTimeout?.cancel();
            if (mounted) setState(() => _loading = false);
            await _ctrl.runJavaScript('''
            (function() {
              var s = document.createElement('style');
              s.textContent = [
                '[aria-controls="mobile-drawer"] { display: none !important; }',
                '#mobile-drawer, [aria-label="mobile-drawer"] { display: none !important; }',
                'aside { display: none !important; }',
                'main { margin-left: 0 !important; padding-left: 0 !important; width: 100% !important; }',
                '.lg\\\\:hidden.fixed.inset-0 { display: none !important; }',
                'a[href*="/pricing"], a[href*="/checkout"], a[href*="/upgrade"] { display: none !important; }'
              ].join(' ');
              document.head.appendChild(s);
            })();
          ''');
          },
        ),
      );
    _injectCookiesAndLoad();
  }

  Future<void> _injectCookiesAndLoad() async {
    final jar = cookies.getCurrentCookies();
    final cookieManager = WebViewCookieManager();
    final domain = Uri.parse(AppConstants.baseUrl).host;
    for (final entry in jar.entries) {
      await cookieManager.setCookie(
        WebViewCookie(
          name: entry.key,
          value: entry.value,
          domain: domain,
          path: '/',
        ),
      );
    }
    await _ctrl.loadRequest(Uri.parse(widget.url));
    _armLoadTimeout();
  }

  @override
  void dispose() {
    _loadTimeout?.cancel();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _hasError = false;
      _loading = true;
    });
    _injectCookiesAndLoad();
  }

  // See legal_web_screen.dart's identical helper — same rationale: a plain
  // AppBar back button / bare pop() bypasses the WebView's in-page history,
  // which Android's hardware back button and edge-swipe gesture both expect
  // to step through first.
  Future<void> _handleBack(BuildContext context) async {
    if (await _ctrl.canGoBack()) {
      await _ctrl.goBack();
    } else if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          leading: IconButton(
            icon: const BackIcon(size: 20),
            tooltip: t(widget.lang, 'back'),
            onPressed: () => _handleBack(context),
          ),
          title: Text(
            widget.title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          centerTitle: false,
          elevation: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: AppColors.border),
          ),
        ),
        body: _hasError
            ? WebViewErrorOverlay(onRetry: _retry)
            : Stack(
                children: [
                  WebViewWidget(controller: _ctrl),
                  if (_loading)
                    Center(
                      child: CircularProgressIndicator.adaptive(
                        valueColor: AlwaysStoppedAnimation(AppColors.gold),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// App version shown on the Account page, read live from the installed
/// package (same source as Settings' version tile) instead of a hardcoded
/// string — a hardcoded value silently drifts out of date every release.
///
/// Public (not `_`-prefixed): also used by [AccountScreen]'s signed-out
/// view, which previously showed no version at all — see that file.
class LiveVersionLabel extends ConsumerStatefulWidget {
  const LiveVersionLabel({super.key});

  @override
  ConsumerState<LiveVersionLabel> createState() => _LiveVersionLabelState();
}

class _LiveVersionLabelState extends ConsumerState<LiveVersionLabel> {
  String? _version;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform()
        .then((info) {
          if (mounted) {
            setState(() => _version = '${info.version} (${info.buildNumber})');
          }
        })
        .catchError((Object _) {
          if (mounted) setState(() => _version = '');
        });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    if (_version == null) return const SizedBox.shrink();
    // Long-press copies the recorded uncaught-error report so a user whose
    // app misbehaves can paste it into a support message — there is no
    // crash-reporting service yet (see ErrorReporter).
    return GestureDetector(
      onLongPress: () async {
        final messenger = ScaffoldMessenger.maybeOf(context);
        final report = await ErrorReporter.formatReport(appVersion: _version);
        await Clipboard.setData(ClipboardData(text: report));
        messenger?.showSnackBar(
          const SnackBar(content: Text('Error report copied to clipboard.')),
        );
      },
      child: Text(
        tv(lang, 'versionLabel', {'v': _version!}),
        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
      ),
    );
  }
}
