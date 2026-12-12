import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/dua_feature_intro_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/system_insets.dart';
import '../../salah/navigation.dart' show rootNavigatorKey;
import '../../salah/screens/dua_reminders_screen.dart';

/// One-time, single-screen "what's new" spotlight for the Du'a-for-loved-
/// ones reminder feature — see dua_feature_intro_provider.dart for how
/// app_router routes here and leaves, and why this is separate from the
/// bigger forced intro funnel (intro_screen.dart's `IntroScreen`) rather
/// than a new page inside it.
///
/// Shown to every device once, regardless of whether it's a brand-new
/// install or one updating into this build — unlike `IntroScreen`, there's
/// no "Welcome" vs "What's new" framing split here, since a single feature
/// spotlight reads the same either way.
class DuaFeatureIntroScreen extends ConsumerWidget {
  const DuaFeatureIntroScreen({super.key});

  Future<void> _dismiss(WidgetRef ref, BuildContext context) async {
    HapticFeedback.selectionClick();
    await markDuaFeatureIntroSeen(ref);
    if (!context.mounted) return;
    context.go('/salah');
  }

  Future<void> _tryItNow(WidgetRef ref, BuildContext context) async {
    HapticFeedback.mediumImpact();
    await markDuaFeatureIntroSeen(ref);
    if (!context.mounted) return;
    // Lands the underlying tab on Salah first, then pushes the setup
    // screen imperatively on the shared root navigator — the same
    // technique PartScreen uses to go full-screen over the tabbed shell
    // (see app_router.dart's ShellRoute doc comments). AppController is
    // provided at the root of the widget tree (see main.dart), so
    // DuaRemindersScreen can read it here regardless of which tab's
    // subtree happens to be mounted underneath.
    context.go('/salah');
    rootNavigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const DuaRemindersScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      // Nothing behind this on the nav stack — same reasoning as
      // IntroScreen's PopScope. The two buttons below are the only way out.
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Text(
                  "What's New",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                ).animate().fadeIn(duration: 300.ms),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.goldFaded,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              'NEW',
                              style: TextStyle(
                                color: AppColors.readableOn(
                                  Color.alphaBlend(
                                    AppColors.goldFaded,
                                    AppColors.background,
                                  ),
                                  AppColors.gold,
                                ),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Icon(
                              Icons.favorite_rounded,
                              color: AppColors.gold,
                              size: 38,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.5),
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              "Du'a for Your Loved Ones",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Add the people you love — parents, siblings, '
                            'children, and more — and get a gentle reminder '
                            "to make du'a for them. When it's time, suggested "
                            "du'as appear in your language, or you can make "
                            "du'a in your own words instead.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14.5,
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    0,
                    8,
                    0,
                    16 + bottomSystemInset(context),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _tryItNow(ref, context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: AppColors.onGold,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                          ),
                          child: const Text(
                            'Try It Now',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => _dismiss(ref, context),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textReadable,
                        ),
                        child: const Text('Maybe Later'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
