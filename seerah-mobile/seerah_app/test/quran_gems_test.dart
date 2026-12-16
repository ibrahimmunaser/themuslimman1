import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/quran_gems.dart';
import 'package:seerah_app/features/salah/screens/quran_gems_screen.dart';
import 'package:seerah_app/l10n/course_langs.dart';
import 'package:seerah_app/l10n/quran_strings.dart';

void main() {
  setUp(() => AppColors.applyTheme(kAppThemeOptions.first));

  test('every gem cites a real ayah and names every language', () {
    expect(
      kQuranGems.map((gem) => gem.id).toSet(),
      hasLength(kQuranGems.length),
    );
    for (final gem in kQuranGems) {
      expect(gemVersesFit(gem), isTrue, reason: gem.id);
      final english = gem.name('en');
      for (final option in kCourseLangOptions) {
        final text = gem.name(option.code);
        expect(text.trim(), isNotEmpty, reason: '${gem.id} ${option.code}');
        if (option.code != 'en') {
          expect(text, isNot(english), reason: '${gem.id} ${option.code}');
        }
      }
    }
    expect(tq('ar', 'quranicGems'), isNot(tq('en', 'quranicGems')));
    expect(tq('fr', 'gemsSubtitle'), isNot(tq('en', 'gemsSubtitle')));
  });

  testWidgets('the grid fits a narrow phone and a gem opens its verses', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app('en', textScale: 1.3));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Quranic Gems'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('gem-rope')),
      400,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('gem-rope')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gem-verse-3-103')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic names the same grid', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app('ar'));
    await tester.pump();
    expect(find.text('جواهر قرآنية'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('اعتصام بحبل الله'), 400);
    await tester.pump();
    expect(find.text('اعتصام بحبل الله'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(String lang, {double textScale = 1}) {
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
      home: const QuranGemsScreen(),
    ),
  );
}
