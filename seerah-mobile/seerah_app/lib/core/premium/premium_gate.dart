import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../providers/part_provider.dart' show courseLangProvider;
import '../theme/app_colors.dart';
import 'premium_access.dart';
import 'premium_strings.dart';

export 'premium_access.dart';

/// True while this person has Premium. Watch it to redraw when that changes.
final isPremiumProvider = Provider<bool>((ref) {
  if (!PremiumConfig.enforced) return true;
  return ref.watch(authProvider.select((s) => s.user?.isPremium ?? false));
});

/// True when this person has Premium right now. Does not show anything.
/// Without a ProviderScope above [context] (some widget tests) it is true.
bool hasPremium(BuildContext context) {
  try {
    return ProviderScope.containerOf(
      context,
      listen: false,
    ).read(isPremiumProvider);
  } catch (_) {
    return true;
  }
}

/// Asks for Premium at a locked door.
///
/// Returns true when this person already has Premium and the feature may go
/// ahead. Otherwise it shows what Premium includes, with one button to the
/// plan, and returns false.
///
/// Without a ProviderScope above [context] (some widget tests) there is
/// nobody to ask, so the feature is allowed.
Future<bool> ensurePremium(BuildContext context, PremiumFeature feature) async {
  final ProviderContainer container;
  try {
    container = ProviderScope.containerOf(context, listen: false);
  } catch (_) {
    return true;
  }
  if (container.read(isPremiumProvider)) return true;
  final lang = container.read(courseLangProvider);
  final seePlan = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => PremiumSheet(feature: feature, lang: lang),
  );
  if (seePlan == true && context.mounted) {
    // Signed-in people go to the plan; everyone else signs in first.
    final loggedIn = container.read(authProvider).isLoggedIn;
    GoRouter.of(context).push(loggedIn ? '/pricing' : '/landing');
  }
  return false;
}

/// The bottom sheet that names one Premium door.
class PremiumSheet extends StatelessWidget {
  const PremiumSheet({super.key, required this.feature, required this.lang});

  final PremiumFeature feature;
  final String lang;

  @override
  Widget build(BuildContext context) {
    // The sheet sits above the tab bar, which already clears the system
    // nav. Reserving that inset again left a blank band under "Not now".
    return SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.goldFaded,
                shape: BoxShape.circle,
              ),
              child: Icon(
                feature == PremiumFeature.appGuard
                    ? Icons.shield_outlined
                    : Icons.workspace_premium_rounded,
                color: AppColors.gold,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              premiumT(lang, feature.name),
              key: const ValueKey('premium-sheet-title'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              premiumT(
                lang,
                feature == PremiumFeature.appGuard ? 'appGuardSheet' : 'body',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton(
              key: const ValueKey('premium-sheet-see'),
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.onGold,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                premiumT(lang, 'seePremium'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              key: const ValueKey('premium-sheet-later'),
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textReadable,
                minimumSize: const Size.fromHeight(44),
              ),
              child: Text(premiumT(lang, 'notNow')),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small gold "Premium" tag for a row that needs it. Shows nothing once
/// the person has Premium.
class PremiumTag extends StatelessWidget {
  const PremiumTag({super.key});

  @override
  Widget build(BuildContext context) {
    // Some widget tests have no ProviderScope; there is nothing to show then.
    try {
      ProviderScope.containerOf(context, listen: false);
    } catch (_) {
      return const SizedBox.shrink();
    }
    return const _PremiumTagBody();
  }
}

class _PremiumTagBody extends ConsumerWidget {
  const _PremiumTagBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isPremiumProvider)) return const SizedBox.shrink();
    final lang = ref.watch(courseLangProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        premiumT(lang, 'premium'),
        style: TextStyle(
          color: AppColors.onGold,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
