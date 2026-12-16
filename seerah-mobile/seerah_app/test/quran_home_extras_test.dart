import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/models/quran_models.dart';
import 'package:seerah_app/features/salah/quran_ayah_day.dart';
import 'package:seerah_app/features/salah/screens/quran_hub_screen.dart';
import 'package:seerah_app/features/salah/screens/surah_reader_screen.dart';
import 'package:seerah_app/features/salah/services/quran_progress_service.dart';
import 'package:seerah_app/features/salah/utils/reading_streak.dart';
import 'package:seerah_app/l10n/course_langs.dart';
import 'package:seerah_app/l10n/quran_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

({String date, int verses}) _day(String date, int verses) =>
    (date: date, verses: verses);

SurahContent _short() {
  return SurahContent(
    meta: const SurahMeta(
      number: 112,
      arabicName: 'الإخلاص',
      englishName: 'Al-Ikhlas',
      englishTranslation: 'Sincerity',
      verseCount: 2,
      revelationType: 'Meccan',
    ),
    verses: const [
      QuranVerse(
        globalNumber: 1,
        numberInSurah: 1,
        page: 1,
        juz: 30,
        arabic: 'قل هو الله أحد',
        translation: 'Say, He is Allah, the One.',
        transliteration: 'Qul huwa Allahu ahad',
      ),
      QuranVerse(
        globalNumber: 2,
        numberInSurah: 2,
        page: 1,
        juz: 30,
        arabic: 'الله الصمد',
        translation: 'Allah, the Eternal.',
        transliteration: 'Allahu al-samad',
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory docs;
  late Uint8List segoe;

  setUpAll(() {
    segoe = File(r'C:\Windows\Fonts\segoeui.ttf').readAsBytesSync();
    GoogleFonts.config.allowRuntimeFetching = false;
    docs = Directory.systemTemp.createTempSync('quran_home_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => docs.path,
        );
  });

  setUp(() {
    AppColors.applyTheme(kAppThemeOptions.first);
    SharedPreferences.setMockInitialValues({});
    QuranProgressService.instance.debugReset();
    final cache = Directory('${docs.path}/quran_cache')
      ..createSync(recursive: true);
    for (final name in ['surah_list.json', 'juz_list.json']) {
      File(
        'test/fixtures/quran_cache/$name',
      ).copySync('${cache.path}/$name');
    }
    // google_fonts reads a previously saved file instead of the network.
    const faces = {
      'ScheherazadeNew_regular':
          '18d699ca4092b34d3e5bbb9829aec0f0d883029b1bf0266d475fb0be52ba664c',
      'ScheherazadeNew_500':
          '0e45a367ba2c7e2770f852c1e4699aa8198d07f363a6ff5cfaa2c1325b538a60',
      'ScheherazadeNew_600':
          'aab7e603105a4135c8851abbc950e7e0e1cf1593895506307a880ce98eb100ce',
      'ScheherazadeNew_700':
          '5268fd0d8a752010dae3f9e5c5dae552d0b9f69162e5e4f224d2074cb5a85279',
    };
    for (final face in faces.entries) {
      File(
        '${docs.path}/${face.key}_${face.value}.ttf',
      ).writeAsBytesSync(segoe);
    }
  });

  test('a missed day clears the streak, today still open does not', () {
    final today = DateTime(2026, 6, 10);
    expect(
      currentReadingStreak([
        _day('2026-06-10', 1),
        _day('2026-06-09', 2),
        _day('2026-06-08', 0),
      ], today),
      2,
    );
    expect(
      currentReadingStreak([
        _day('2026-06-09', 3),
        _day('2026-06-08', 1),
      ], today),
      2,
    );
    expect(currentReadingStreak([_day('2026-06-08', 4)], today), 0);
    expect(
      currentReadingStreak(
        [_day('2026-06-10', 1), _day('2026-06-09', 1)],
        today,
        earlierDays: 4,
      ),
      6,
    );
    expect(
      currentReadingStreak(
        [_day('2026-06-10', 1), _day('2026-06-08', 1)],
        today,
        earlierDays: 4,
      ),
      1,
    );
    expect(
      currentReadingStreak([
        _day('2026-06-10', 1),
        _day('2026-06-08', 5),
      ], today),
      1,
    );
  });

  test('the new home labels and the ayah of the day exist in every language', () {
    const keys = [
      'salam',
      'streakTitle',
      'streakBody',
      'readQuran',
      'notReadToday',
      'separateQuran',
      'separateQuranBody',
      'startFromVerse',
      'startReadingQuran',
      'versesRead',
      'goalReachedShort',
      'browseQuran',
      'browseQuranHint',
      'quranProgress',
      'ayahOfTheDay',
      'ayahKursi',
      'bestDay',
      'openCalendar',
    ];
    for (final key in keys) {
      final english = tq('en', key);
      expect(english, isNot(key));
      for (final option in kCourseLangOptions) {
        final text = tq(option.code, key);
        expect(text.trim(), isNotEmpty, reason: '$key ${option.code}');
        if (option.code != 'en') {
          expect(text, isNot(english), reason: '$key ${option.code}');
        }
      }
    }
    for (final ayah in kDailyAyahs) {
      final english = ayah.meaningFor('en');
      expect(ayah.arabic.trim(), isNotEmpty);
      for (final option in kCourseLangOptions) {
        final text = ayah.meaningFor(option.code);
        expect(text.trim(), isNotEmpty, reason: option.code);
        if (option.code != 'en') {
          expect(text, isNot(english), reason: '${ayah.surah}:${ayah.verse}');
        }
      }
    }
    final first = ayahForDate(DateTime(2026, 1, 1));
    final next = ayahForDate(DateTime(2026, 1, 2));
    expect(next.surah != first.surah || next.verse != first.verse, isTrue);
    expect(
      ayahForDate(DateTime(2026, 1, 8)).verse,
      ayahForDate(DateTime(2026, 1, 1)).verse,
    );
  });

  testWidgets('the home fits a narrow phone and opens the separate Quran', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app('de', const QuranHubScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text(tq('de', 'startReading')), findsOneWidget);
    expect(find.text(tq('de', 'browseQuran')), findsOneWidget);
    expect(find.text(tq('de', 'notReadToday')), findsOneWidget);
    _expectNoOverflow(tester);
    expect(find.textContaining('Reading Live'), findsNothing);
    expect(find.textContaining('Quranly'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('quran-progress')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const ValueKey('quran-streak')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(tq('de', 'streakBody')), findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const ValueKey('quran-browse')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const ValueKey('quran-practice')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(tq('de', 'startReadingQuran')), findsOneWidget);
    expect(find.text(tq('de', 'startFromVerse')), findsOneWidget);
    _expectNoOverflow(tester);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('the verse reader covers the tab bar', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final content = _short();
    await tester.pumpWidget(
      _app(
        'en',
        Scaffold(
          body: Navigator(
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () {
                    openSurahReader(
                      context,
                      SurahReaderScreen(
                        surahNumber: 112,
                        initialContent: content,
                      ),
                    );
                  },
                  child: const Text('Open reader'),
                ),
              ),
            ),
          ),
          bottomNavigationBar: const SizedBox(
            key: ValueKey('shell-tabs'),
            height: 72,
            child: Center(child: Text('Quran tab')),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Quran tab'), findsOneWidget);

    await tester.tap(find.text('Open reader'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byKey(const ValueKey('shell-tabs')), findsNothing);
    expect(find.byKey(const ValueKey('verse-previous')), findsOneWidget);
    expect(find.byKey(const ValueKey('verse-done')), findsOneWidget);
    expect(find.byKey(const ValueKey('verse-next')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('verse-done')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Quran tab'), findsOneWidget);
  });

  testWidgets('separate reading does not record, the daily reader does', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final content = _short();
    await tester.pumpWidget(
      _app(
        'en',
        SurahReaderScreen(
          surahNumber: 112,
          initialContent: content,
          practice: true,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final badge =
        '+${QuranProgressService.hasanatForText('قل هو الله أحد')}';
    expect(find.text(badge), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    final quiet = await SharedPreferences.getInstance();
    expect(quiet.getString('quran_daily_records'), isNull);
    expect(quiet.getString('quran_last_read'), isNull);

    QuranProgressService.instance.debugReset();
    await tester.pumpWidget(
      _app(
        'en',
        SurahReaderScreen(surahNumber: 112, initialContent: content),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(badge), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    final saved = await SharedPreferences.getInstance();
    expect(saved.getString('quran_last_read'), isNotNull);
    expect(saved.getString('quran_daily_records'), isNotNull);
  });

  test('a day older than the saved history still counts', () async {
    final now = DateTime.now();
    String key(int ago) {
      final day = DateTime(now.year, now.month, now.day - ago);
      return '${day.year.toString().padLeft(4, '0')}-'
          '${day.month.toString().padLeft(2, '0')}-'
          '${day.day.toString().padLeft(2, '0')}';
    }

    final records = <String, Map<String, int>>{
      for (var ago = 0; ago <= 60; ago++)
        key(ago): {'v': ago == 60 ? 200 : 1, 'h': 0, 's': 0, 'n': 0, 'p': 0, 'f': 0},
    };
    SharedPreferences.setMockInitialValues({
      'quran_daily_records': jsonEncode(records),
    });
    QuranProgressService.instance.debugReset();
    await QuranProgressService.instance.recordVerseRead(
      surah: 2,
      verse: 1,
      arabicText: 'الم',
      page: 1,
    );
    final progress = QuranProgressService.instance;
    expect(await progress.bestDayVerses(), 200);
    final days = await progress.readingDays();
    expect(
      currentReadingStreak(
        [for (final day in days) (date: day.date, verses: day.verses)],
        now,
        earlierDays: await progress.streakCarry(),
      ),
      61,
    );
  });
}

void _expectNoOverflow(WidgetTester tester) {
  final exception = tester.takeException();
  if (exception == null) return;
  expect(
    exception.toString().contains('overflowed'),
    isFalse,
    reason: exception.toString(),
  );
}

Widget _app(String lang, Widget home) {
  return ProviderScope(
    overrides: [
      courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed(lang)),
    ],
    child: MaterialApp(
      locale: Locale(lang),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      supportedLocales: [
        for (final option in kCourseLangOptions) Locale(option.code),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}
