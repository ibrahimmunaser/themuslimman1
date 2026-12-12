import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/dua_library/data/dua_entries.dart';
import 'package:seerah_app/features/dua_library/widgets/dua_myself_reading.dart';
import 'package:seerah_app/l10n/app_strings.dart';

/// The Du'a for Myself opening is verified in Arabic and English only.
/// Other languages must show the Arabic and the English meaning, and say
/// plainly that the meaning is English. They must never show the
/// "needs review" message, and never present English as the chosen language.
void main() {
  Future<void> pumpReading(WidgetTester tester, String lang) async {
    final entry = duaEntryById('myself_short_opening')!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DuaMyselfReading(entry: entry, lang: lang),
          ),
        ),
      ),
    );
  }

  test('the opening is registered with Arabic and English only', () {
    final entry = duaEntryById('myself_short_opening');
    expect(entry, isNotNull);
    expect(entry!.verifiedLanguages, {'ar', 'en'});
  });

  for (final lang in ['id', 'zh', 'ur', 'fr']) {
    testWidgets('$lang shows Arabic, English and the English-fallback line', (
      tester,
    ) async {
      await pumpReading(tester, lang);
      final entry = duaEntryById('myself_short_opening')!;
      expect(find.text(entry.arabic), findsOneWidget);
      expect(find.text(entry.texts['en']!.translation), findsOneWidget);
      expect(
        find.text(t(lang, 'duaTranslationPending')),
        findsOneWidget,
        reason: 'the fallback must be labelled in the reader\'s language',
      );
      expect(
        find.byKey(const ValueKey('dua-reading-english-fallback')),
        findsOneWidget,
      );
      expect(find.text(t(lang, 'duaMyselfNeedsReview')), findsNothing);
    });
  }

  for (final lang in ['en', 'ar']) {
    testWidgets('$lang is verified and shows no fallback line', (tester) async {
      await pumpReading(tester, lang);
      expect(find.text(t(lang, 'duaTranslationPending')), findsNothing);
      expect(find.text(t(lang, 'duaMyselfNeedsReview')), findsNothing);
    });
  }
}
