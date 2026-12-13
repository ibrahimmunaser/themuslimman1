import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../salah/utils/quran_fonts.dart';

/// Qur'an 3:31, the words the English reads as “If you love Allah, then
/// follow me, and Allah will love you…”. Shown under the course heading
/// on the plan screens.
const _verseArabic =
    'إِن كُنتُمْ تُحِبُّونَ ٱللَّهَ فَٱتَّبِعُونِي يُحْبِبْكُمُ ٱللَّهُ…';

class PaywallVerse extends StatefulWidget {
  final String lang;

  const PaywallVerse({super.key, required this.lang});

  @override
  State<PaywallVerse> createState() => _PaywallVerseState();
}

class _PaywallVerseState extends State<PaywallVerse> {
  Color? _painted;

  void _paint(Color color) {
    if (_painted == color) return;
    _painted = color;
    ensureAmiriVowelColor(color).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final letter = AppColors.textPrimary;
    _paint(letter);
    final lang = widget.lang;
    return Column(
      children: [
        DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            children: [
              Text(
                _verseArabic,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: amiriQuranFamily(letter),
                  color: letter,
                  fontSize: 22,
                  height: 1.8,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (lang != 'ar') ...[
                const SizedBox(height: 6),
                Text(
                  t(lang, 'paywallVerse'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                t(lang, 'paywallVerseRef'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
        ),
        const SizedBox(height: 14),
        Text(
          t(lang, 'paywallFollowBody'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          t(lang, 'paywallFollowCta'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
