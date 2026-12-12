import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/course_langs.dart';
import '../../../l10n/salah_phrases.dart';
import '../data/dua_citation.dart';
import '../data/dua_reading.dart';
import '../models/dua_library_models.dart';

/// Arabic, reading line, translation, and the citation for one library entry.
///
/// A language that is not in [DuaEntry.verifiedLanguages] keeps the English
/// meaning and shows the existing "translation pending" line.
class DuaMyselfReading extends StatelessWidget {
  final DuaEntry entry;
  final String lang;
  final String? heading;

  /// The full "Make Dua for Everything" page. Arabic and the reading
  /// line follow [includeArabic] and [includeTransliteration], except
  /// Arabic is always shown when the app language is Arabic.
  /// A single du'a still shows Arabic, the reading line, and the meaning.
  final bool translationOnly;
  final bool includeArabic;
  final bool includeTransliteration;

  const DuaMyselfReading({
    super.key,
    required this.entry,
    required this.lang,
    this.heading,
    this.translationOnly = false,
    this.includeArabic = false,
    this.includeTransliteration = false,
  });

  @override
  Widget build(BuildContext context) {
    final shown = entry.textFor(lang);
    final align = isRtlCourseLang(lang) ? TextAlign.right : TextAlign.left;
    final showArabic = !translationOnly || lang == 'ar' || includeArabic;
    final showReading = !translationOnly || includeTransliteration;
    final reading = showReading ? _readingLine(entry, lang, shown.text) : null;
    final meaning = shown.text.translation.trim();
    final showMeaning =
        meaning.isNotEmpty &&
        (lang != 'ar' || !showArabic) &&
        meaning != entry.arabic.trim();
    final count = entry.repetitionLabel != null
        ? translateSalah(lang, entry.repetitionLabel!)
        : (entry.repetitions == null
              ? null
              : tv(lang, 'duaRepeatTimes', {'n': entry.repetitions}));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (heading != null) ...[
          Text(
            heading!,
            textAlign: align,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (showArabic)
          Text(
            entry.arabic,
            textAlign: align,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontSize: 26,
              height: 1.8,
              fontWeight: FontWeight.w600,
              color: AppColors.gold,
            ),
          ),
        if (reading != null) ...[
          const SizedBox(height: 14),
          Text(
            reading,
            textAlign: align,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: 15,
              height: 1.45,
              fontStyle: FontStyle.italic,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        if (showMeaning) ...[
          const SizedBox(height: 14),
          Text(
            meaning,
            textAlign: align,
            style: TextStyle(
              fontSize: 16,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
          // When the meaning is the English fallback, say so right under it
          // so it is not read as the user's own language.
          if (shown.isPending) ...[
            const SizedBox(height: 6),
            Text(
              t(lang, 'duaTranslationPending'),
              key: const ValueKey('dua-reading-english-fallback'),
              textAlign: align,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
        const SizedBox(height: 12),
        Text(
          localizeDuaSource(lang, entry.source),
          textAlign: align,
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        if (count != null) ...[
          const SizedBox(height: 6),
          Text(
            count,
            textAlign: align,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        // No meaning is shown (Arabic reading only): keep the note at the end.
        if (shown.isPending && !showMeaning) ...[
          const SizedBox(height: 10),
          Text(
            t(lang, 'duaTranslationPending'),
            textAlign: align,
            style: TextStyle(fontSize: 12, color: AppColors.textReadable),
          ),
        ],
      ],
    );
  }
}

/// The reading line, written in the reader's own script.
String? _readingLine(DuaEntry entry, String lang, DuaLanguageText shown) =>
    duaReadingLine(entry, lang);
