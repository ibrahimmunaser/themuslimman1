import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/quran_challenges.dart';
import 'package:seerah_app/features/salah/screens/quran_challenges_screen.dart';
import 'package:seerah_app/features/salah/services/quran_progress_service.dart';
import 'package:seerah_app/l10n/course_langs.dart';
import 'package:seerah_app/l10n/quran_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

QuranChallenge _byId(String id) => kChallengeLevels
    .expand((level) => level.challenges)
    .firstWhere((challenge) => challenge.id == id);

void main() {
  setUp(() {
    AppColors.applyTheme(kAppThemeOptions.first);
    SharedPreferences.setMockInitialValues({});
    QuranProgressService.instance.debugReset();
  });

  test('every challenge has a name in every language', () {
    expect(kChallengeLevels, hasLength(4));
    for (final level in kChallengeLevels) {
      expect(level.names, hasLength(15), reason: level.id);
      expect(level.challenges, isNotEmpty, reason: level.id);
      for (final challenge in level.challenges) {
        expect(challenge.names, hasLength(15), reason: challenge.id);
      }
    }
    expect(tq('ar', 'quranChallenges'), isNot(tq('en', 'quranChallenges')));
    expect(tq('de', 'challengeOpen'), isNot(tq('en', 'challengeOpen')));
  });

  test('a finished surah, a counted ayah, and a reading streak', () {
    const empty = ChallengeFacts();
    expect(_byId('quls').isMet(empty), isFalse);
    expect(_byId('kursi').isMet(empty), isFalse);

    const quls = ChallengeFacts(finishedSurahs: {112, 113, 114});
    expect(_byId('quls').isMet(quls), isTrue);
    expect(_byId('last-ten').isMet(quls), isFalse);

    final kursi = ChallengeFacts(readVerses: {'2:255'});
    expect(_byId('kursi').isMet(kursi), isTrue);
    expect(_byId('longest').isMet(kursi), isFalse);

    final start = {for (var ayah = 1; ayah <= 24; ayah++) '2:$ayah'};
    expect(
      _byId('baqarah-24').isMet(ChallengeFacts(readVerses: start)),
      isTrue,
    );
    expect(
      _byId('one-percent').isMet(const ChallengeFacts(versesRead: 63)),
      isTrue,
    );
    expect(
      _byId('one-percent').isMet(const ChallengeFacts(versesRead: 62)),
      isFalse,
    );

    final facts = ChallengeFacts.fromDays(
      readVerses: const {},
      finishedSurahs: const {},
      versesRead: 0,
      pagesRead: 0,
      days: const [
        (date: '2026-01-01', verses: 10, seconds: 0, pages: 0, surahs: 0),
        (date: '2026-01-02', verses: 10, seconds: 0, pages: 0, surahs: 0),
        (date: '2026-01-03', verses: 120, seconds: 3600, pages: 4, surahs: 10),
      ],
    );
    expect(facts.longestStreak, 3);
    expect(facts.bestDayVerses, 120);
    expect(facts.bestDaySeconds, 3600);
    expect(facts.bestDaySurahs, 10);
    expect(_byId('three-day').isMet(facts), isTrue);
    expect(_byId('hundred-a-day').isMet(facts), isTrue);
    expect(_byId('juz-hour').isMet(facts), isTrue);
    expect(_byId('ten-in-one').isMet(facts), isTrue);
  });

  testWidgets('Alif level lists its challenges as not complete', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Quran Challenges'), findsOneWidget);
    expect(find.text('Alif Level'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('level-alif')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const ValueKey('challenge-quls')), findsOneWidget);
    expect(find.text('Not complete'), findsWidgets);
    expect(find.text('Complete'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('German at large text does not overflow the level list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(lang: 'de', textScale: 1.3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('level-wow')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
  });
}

Widget _app({String lang = 'en', double textScale = 1}) {
  return ProviderScope(
    overrides: [
      courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed(lang)),
    ],
    child: MaterialApp(
      locale: Locale(lang),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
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
      home: const QuranChallengesScreen(),
    ),
  );
}
