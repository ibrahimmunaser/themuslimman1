import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/screens/quran_leaderboard_screen.dart';
import 'package:seerah_app/features/salah/services/quran_progress_service.dart';
import 'package:seerah_app/l10n/course_langs.dart';
import 'package:seerah_app/l10n/quran_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    AppColors.applyTheme(kAppThemeOptions.first);
    SharedPreferences.setMockInitialValues({});
    QuranProgressService.instance.debugReset();
  });

  test('the leaderboard labels exist in every language', () {
    for (final key in ['leaderboard', 'leaderboardDaily', 'leaderboardYou']) {
      final english = tq('en', key);
      for (final option in kCourseLangOptions) {
        final text = tq(option.code, key);
        expect(text.trim(), isNotEmpty, reason: '$key ${option.code}');
        if (option.code != 'en') {
          expect(text, isNot(english), reason: '$key ${option.code}');
        }
      }
    }
  });

  testWidgets('today shows this phone’s hasanat and all-time can differ', (
    tester,
  ) async {
    final now = DateTime.now();
    final today =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    SharedPreferences.setMockInitialValues({
      'quran_daily_records': jsonEncode({
        today: {'v': 2, 'h': 30, 's': 15, 'n': 1, 'p': 1, 'f': 0},
      }),
    });
    QuranProgressService.instance.debugReset();
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(textScale: 1.3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Personal records'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(find.text('30'), findsOneWidget);
    expect(tester.takeException(), isNull);

    expect(
      find.text('Resets at the start of each day on this phone'),
      findsOneWidget,
    );
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(
      find.text('Resets at the start of each day on this phone'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _app({double textScale = 1}) {
  return ProviderScope(
    overrides: [
      courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed('en')),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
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
      home: const QuranLeaderboardScreen(),
    ),
  );
}
