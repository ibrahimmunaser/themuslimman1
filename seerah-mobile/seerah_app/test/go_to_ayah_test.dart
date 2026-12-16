import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/models/quran_models.dart';
import 'package:seerah_app/features/salah/screens/surah_reader_screen.dart';
import 'package:seerah_app/l10n/quran_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

SurahContent _surah({
  required int number,
  required String name,
  required int count,
  required String revelation,
}) {
  return SurahContent(
    meta: SurahMeta(
      number: number,
      arabicName: name,
      englishName: name,
      englishTranslation: name,
      verseCount: count,
      revelationType: revelation,
    ),
    verses: [
      for (var i = 1; i <= count; i++)
        QuranVerse(
          globalNumber: i,
          numberInSurah: i,
          page: 1,
          juz: 1,
          arabic: 'آية $i',
          translation: 'Verse $i',
          transliteration: 'Ayah $i',
        ),
    ],
  );
}

SurahContent _baqarah() =>
    _surah(number: 2, name: 'Al-Baqarah', count: 286, revelation: 'Medinan');

SurahContent _ikhlas() =>
    _surah(number: 112, name: 'Al-Ikhlas', count: 4, revelation: 'Meccan');

Widget _app(String lang, SurahContent content) {
  return ProviderScope(
    overrides: [
      courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed(lang)),
    ],
    child: MaterialApp(
      locale: Locale(lang),
      supportedLocales: [for (final o in kCourseLangOptions) Locale(o.code)],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: SurahReaderScreen(
        key: ValueKey('$lang-${content.meta.number}'),
        surahNumber: content.meta.number,
        initialContent: content,
      ),
    ),
  );
}

Future<void> _open(
  WidgetTester tester,
  String lang,
  SurahContent content,
) async {
  tester.view.physicalSize = const Size(400, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(lang, content));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  expect(find.byKey(const ValueKey('go-to-ayah')), findsOneWidget);
}

Future<void> _jump(WidgetTester tester, String digits) async {
  await tester.tap(find.byKey(const ValueKey('go-to-ayah')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.enterText(
    find.byKey(const ValueKey('go-to-ayah-field')),
    digits,
  );
  await tester.tap(find.byKey(const ValueKey('go-to-ayah-go')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.applyTheme(kAppThemeOptions.first);
  });

  test('the new labels exist in every language', () {
    const keys = [
      'goToAyah',
      'goToAyahHint',
      'goToAyahRange',
      'goToAyahInvalid',
    ];
    for (final key in keys) {
      final seen = <String>{};
      for (final option in kCourseLangOptions) {
        final text = tq(option.code, key, {'from': 1, 'to': 286});
        expect(text.trim(), isNotEmpty, reason: '$key ${option.code}');
        expect(text, isNot(key), reason: '$key ${option.code}');
        expect(text.contains('{from}'), isFalse, reason: key);
        seen.add(text);
      }
      expect(seen.length, greaterThan(10), reason: key);
    }
  });

  testWidgets('a jumped-to ayah stays verse-by-verse when the list was last used', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'quran_reader_verse_by_verse': false,
    });
    tester.view.physicalSize = const Size(400, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          courseLangProvider.overrideWith(
            (ref) => CourseLangNotifier.fixed('en'),
          ),
        ],
        child: MaterialApp(
          home: SurahReaderScreen(
            surahNumber: 14,
            initialVerse: 7,
            initialContent: _surah(
              number: 14,
              name: 'Ibrahim',
              count: 52,
              revelation: 'Meccan',
            ),
            verseByVerse: true,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const ValueKey('verse-next')), findsOneWidget);
  });

  testWidgets('first, middle, and last ayah of Al-Baqarah, then a bad number', (
    tester,
  ) async {
    await _open(tester, 'en', _baqarah());
    expect(
      find.text(tq('en', 'goToAyahRange', {'from': 1, 'to': 286})),
      findsNothing,
    );

    await _jump(tester, '1');
    expect(find.byKey(const ValueKey('ayah-highlight-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('go-to-ayah')), findsOneWidget);

    await _jump(tester, '143');
    expect(find.byKey(const ValueKey('ayah-highlight-143')), findsOneWidget);
    expect(find.byKey(const ValueKey('ayah-highlight-1')), findsNothing);

    await _jump(tester, '286');
    expect(find.byKey(const ValueKey('ayah-highlight-286')), findsOneWidget);
    // The button stays in the header after a jump to the end.
    expect(find.byKey(const ValueKey('go-to-ayah')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1700));
    await _jump(tester, '287');
    expect(find.byKey(const ValueKey('go-to-ayah-field')), findsOneWidget);
    expect(
      find.text(tq('en', 'goToAyahInvalid', {'from': 1, 'to': 286})),
      findsOneWidget,
    );
    expect(
      find.text(tq('en', 'goToAyahRange', {'from': 1, 'to': 286})),
      findsOneWidget,
    );
    // The reader did not move to a verse that does not exist.
    expect(find.byKey(const ValueKey('ayah-highlight-286')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('after switching surahs the range is the new surah', (
    tester,
  ) async {
    await _open(tester, 'en', _baqarah());
    await _jump(tester, '286');
    expect(find.byKey(const ValueKey('ayah-highlight-286')), findsOneWidget);

    await _open(tester, 'en', _ikhlas());
    await _jump(tester, '286');
    expect(
      find.text(tq('en', 'goToAyahInvalid', {'from': 1, 'to': 4})),
      findsOneWidget,
    );
    expect(
      find.text(tq('en', 'goToAyahRange', {'from': 1, 'to': 4})),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const ValueKey('go-to-ayah-field')), '4');
    await tester.tap(find.byKey(const ValueKey('go-to-ayah-go')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const ValueKey('ayah-highlight-4')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('verse-by-verse shows the ayah, translation, and juz line', (
    tester,
  ) async {
    await _open(tester, 'en', _ikhlas());
    expect(find.byKey(const ValueKey('verse-juz-progress')), findsOneWidget);
    expect(find.byKey(const ValueKey('verse-done')), findsOneWidget);
    expect(find.byKey(const ValueKey('verse-next')), findsOneWidget);
    expect(find.byKey(const ValueKey('verse-heart')), findsOneWidget);
    expect(
      find.text(tq('en', 'ayahOfCount', {'n': 1, 'total': 4})),
      findsOneWidget,
    );
    expect(find.text('Verse 1'), findsOneWidget);
    expect(find.text('Ayah 1'), findsOneWidget);
    expect(find.text('+30'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);
    expect(find.byIcon(Icons.visibility_outlined), findsNothing);

    await tester.tap(find.byKey(const ValueKey('verse-next')));
    await tester.pump();
    expect(
      find.text(tq('en', 'ayahOfCount', {'n': 2, 'total': 4})),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a verse note is saved and shown again', (tester) async {
    await _open(tester, 'en', _ikhlas());
    await tester.tap(find.byKey(const ValueKey('verse-note')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Review this ayah');
    await tester.tap(find.text(tq('en', 'save')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('verse-note')));
    await tester.pumpAndSettle();
    expect(find.text('Review this ayah'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the dialog follows a right-to-left language', (tester) async {
    await _open(tester, 'ar', _baqarah());
    await tester.tap(find.byKey(const ValueKey('go-to-ayah')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      Directionality.of(
        tester.element(find.byKey(const ValueKey('go-to-ayah-field'))),
      ),
      TextDirection.rtl,
    );
    expect(find.text(tq('ar', 'goToAyah')), findsWidgets);
    expect(
      find.text(tq('ar', 'goToAyahRange', {'from': 1, 'to': 286})),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
