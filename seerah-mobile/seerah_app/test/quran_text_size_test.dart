import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:seerah_app/features/salah/models/quran_models.dart';
import 'package:seerah_app/features/salah/screens/surah_reader_screen.dart';
import 'package:seerah_app/features/salah/utils/quran_fonts.dart';
import 'package:seerah_app/features/salah/utils/quran_l10n.dart';
import 'package:seerah_app/l10n/quran_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.applyTheme(kAppThemeOptions.first);
  });

  test('sizes are saved, and a missing or wild value comes back safe', () {
    expect(const PrayerSettings().quranArabicScale, 1);
    expect(const PrayerSettings().quranTranslationScale, 1);

    final saved = const PrayerSettings().copyWith(
      quranArabicScale: 1.4,
      quranTranslationScale: 0.9,
    );
    final back = PrayerSettings.fromJson(saved.toJson());
    expect(back.quranArabicScale, 1.4);
    expect(back.quranTranslationScale, 0.9);
    expect(back.quranFont, saved.quranFont);

    final legacy = PrayerSettings.fromJson(const {'quranFont': 'amiriQuran'});
    expect(legacy.quranArabicScale, 1);
    expect(legacy.quranTranslationScale, 1);
    expect(legacy.quranFont, QuranFontOption.amiriQuran);

    final removed = PrayerSettings.fromJson(const {
      'quranFont': 'notoNaskhArabic',
    });
    expect(removed.quranFont, QuranFontOption.scheherazadeNew);

    final wild = PrayerSettings.fromJson(const {
      'quranArabicScale': 9,
      'quranTranslationScale': 0.01,
    });
    expect(wild.quranArabicScale, quranTextScaleMax);
    expect(wild.quranTranslationScale, quranTextScaleMin);
  });

  test('a translation follows its own reading direction', () {
    for (final option in kCourseLangOptions) {
      final rtl =
          option.code == 'ar' || option.code == 'ur' || option.code == 'fa';
      expect(
        quranTranslationDirection(option.code),
        rtl ? TextDirection.rtl : TextDirection.ltr,
        reason: option.code,
      );
    }
  });

  test('the new labels are written in every language', () {
    const keys = [
      'textSizeTitle',
      'textSizeSubtitle',
      'arabicSize',
      'translationSize',
      'textSizePreview',
    ];
    for (final key in keys) {
      final seen = <String>{};
      for (final option in kCourseLangOptions) {
        final text = tq(option.code, key);
        expect(text.trim(), isNotEmpty, reason: '$key ${option.code}');
        expect(text, isNot(key), reason: '$key ${option.code}');
        seen.add(text);
      }
      expect(seen.length, greaterThan(10), reason: key);
    }
  });

  testWidgets('the preview follows each size on its own', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    double? arabic;
    double? translation;
    await tester.pumpWidget(
      _sheet(
        lang: 'en',
        textScale: 1,
        onChanged: (nextFont, nextArabic, nextTranslation) {
          arabic = nextArabic;
          translation = nextTranslation;
        },
      ),
    );
    await tester.pump();

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('quran-text-preview-arabic')))
          .style!
          .fontSize,
      24,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('quran-text-preview-translation')),
          )
          .style!
          .fontSize,
      15,
    );

    await tester.tap(find.byKey(const ValueKey('quran-arabic-larger')));
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('quran-text-preview-arabic')))
          .style!
          .fontSize,
      closeTo(24 * 1.1, 0.01),
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('quran-text-preview-translation')),
          )
          .style!
          .fontSize,
      15,
    );
    expect(arabic, closeTo(1.1, 0.001));
    expect(translation, 1);

    expect(find.text(tq('en', 'textSizeTitle')), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('quran-text-preview-translation')),
          )
          .data,
      'In the name of Allah, the Most Gracious, the Most Merciful.',
    );

    await tester.tap(find.byKey(const ValueKey('quran-translation-smaller')));
    await tester.pump();
    expect(translation, closeTo(0.9, 0.001));
    expect(arabic, closeTo(1.1, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the sheet fits a narrow screen in every direction', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final option in kCourseLangOptions) {
      final lang = option.code;
      for (final scale in [1.0, 1.6]) {
        await tester.pumpWidget(
          _sheet(
            lang: lang,
            arabicScale: scale,
            translationScale: scale,
            onChanged: (font, arabic, translation) {},
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$lang scale $scale');
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$lang at $scale');
      }
    }
  });

  testWidgets('a verse still fits when both sizes are at their ends', (
    tester,
  ) async {
    const metrics = QuranReadingMetrics(
      arabicScale: 1.6,
      translationScale: 0.8,
    );
    const flipped = QuranReadingMetrics(
      arabicScale: 0.8,
      translationScale: 1.6,
    );
    final themes = [
      kAppThemeOptions.firstWhere((theme) => theme.id == 'blackGold'),
      kAppThemeOptions.firstWhere((theme) => theme.id == 'ivoryForest'),
    ];
    for (final theme in themes) {
      AppColors.applyTheme(theme);
      for (final option in kCourseLangOptions) {
        final lang = option.code;
        for (final sideBySide in [false, true]) {
          for (final size in [metrics, flipped]) {
            SharedPreferences.setMockInitialValues({
              'quran_verse_layout_side_by_side': sideBySide,
            });
            tester.view.physicalSize = const Size(320, 640);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              _reader(lang: lang, metrics: size, textScale: 1.3),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 50));
            expect(
              tester.takeException(),
              isNull,
              reason: '${theme.id} $lang side=$sideBySide ${size.arabicScale}',
            );
          }
        }
      }
    }
  });
}

Widget _sheet({
  required String lang,
  required void Function(
    QuranFontOption font,
    double arabic,
    double translation,
  )
  onChanged,
  double arabicScale = 1,
  double translationScale = 1,
  double textScale = 1.3,
}) {
  return ProviderScope(
    overrides: [
      courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed(lang)),
    ],
    child: MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(320, 568),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(
          body: QuranTextSettings(
            font: QuranFontOption.scheherazadeNew,
            arabicScale: arabicScale,
            translationScale: translationScale,
            onChanged: onChanged,
          ),
        ),
      ),
    ),
  );
}

String _meaning(String lang) {
  switch (lang) {
    case 'ar':
      return 'هذا معنى الآية وهو نص طويل حتى يلتف في العمود الضيق دون أن يخرج عن الحافة.';
    case 'ur':
      return 'یہ آیت کا مطلب ہے اور یہ لمبا متن تنگ جگہ میں لپٹے بغیر کنارے سے باہر نکلے۔';
    case 'fa':
      return 'این معنای آیه است و این متن بلند در جای تنگ می‌پیچد و از لبه بیرون نمی‌زند.';
    case 'zh':
      return '这是这节经文的译文，它应当在窄屏幕上自动换行，而不会超出边缘或互相重叠。';
    default:
      return 'The meaning of this verse is written out so the line can wrap on a narrow screen without running past the edge.';
  }
}

Widget _reader({
  required String lang,
  required QuranReadingMetrics metrics,
  required double textScale,
}) {
  return ProviderScope(
    overrides: [
      courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed(lang)),
    ],
    child: MaterialApp(
      locale: Locale(lang),
      supportedLocales: [
        for (final option in kCourseLangOptions) Locale(option.code),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: SurahReaderScreen(
        surahNumber: 112,
        initialContent: SurahContent(
          meta: SurahMeta(
            number: 112,
            arabicName: 'الإخلاص',
            englishName: 'Al-Ikhlas',
            englishTranslation: 'Sincerity',
            verseCount: 1,
            revelationType: 'Meccan',
          ),
          verses: [
            QuranVerse(
              globalNumber: 1,
              numberInSurah: 1,
              page: 1,
              juz: 30,
              arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
              translation: _meaning(lang),
              transliteration: 'Bismillah',
            ),
          ],
        ),
        readingMetrics: metrics,
      ),
    ),
  );
}
