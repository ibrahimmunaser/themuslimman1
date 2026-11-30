import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../../l10n/app_strings.dart';

/// Optional prompt after a guest purchase. Account creation stays skippable
/// so the course they just bought is usable in the app immediately.
/// Create Account upgrades the same guest (the purchase stays attached).
/// Sign In restores the store receipt onto that website account.
class GuestWebsiteAccessActions extends StatelessWidget {
  const GuestWebsiteAccessActions({super.key, required this.lang});

  final String lang;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t(lang, 'websiteAccessPrompt'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            context.go('/signup');
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.gold,
            foregroundColor: AppColors.onGold,
            minimumSize: const Size.fromHeight(50),
          ),
          child: Text(t(lang, 'createAccount')),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () {
            Navigator.of(context).pop();
            context.go('/login?from=${Uri.encodeQueryComponent('/course')}');
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.gold,
            side: BorderSide(color: AppColors.gold),
            minimumSize: const Size.fromHeight(50),
          ),
          child: Text(t(lang, 'signIn')),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            context.go('/dashboard');
          },
          child: Text(t(lang, 'notNow')),
        ),
      ],
    );
  }
}
