import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/dua_library/data/tasbeeh_dhikr.dart';
import 'package:seerah_app/features/dua_library/providers/tasbeeh_provider.dart';
import 'package:seerah_app/features/dua_library/screens/tasbeeh_screen.dart';
import 'package:seerah_app/features/dua_library/widgets/tasbeeh_beads.dart';
import 'package:seerah_app/l10n/app_strings.dart';
import 'package:seerah_app/l10n/translit_dua.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _keys = [
  'tasbeehTitle',
  'tasbeehSubtitle',
  'tasbeehChooseDhikr',
  'tasbeehGoal',
  'tasbeehHowMany',
  'tasbeehCustom',
  'tasbeehNoLimit',
  'tasbeehReset',
  'tasbeehUndo',
  'tasbeehResetQuestion',
  'tasbeehCancel',
  'tasbeehSet',
  'tasbeehCompleted',
  'tasbeehNextRound',
  'tasbeehRounds',
  'tasbeehNumberHint',
  'tapToCount',
];

/// Words that are the same in several languages, so "differs from
/// English" is the wrong check for them.
const _sharedSpelling = {'tasbeehTitle'};

/// Indonesian keeps the English word on the button that clears the count.
bool _mayMatchEnglish(String key, String lang) =>
    _sharedSpelling.contains(key) || (key == 'tasbeehReset' && lang == 'id');

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Widget _app(String lang) => ProviderScope(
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
    home: const TasbeehScreen(),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1000));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.applyTheme(kAppThemeOptions.first);
  });

  group('tasbeeh wording', () {
    test('every label is written in every app language', () {
      for (final option in kCourseLangOptions) {
        final lang = option.code;
        for (final key in _keys) {
          final shown = t(lang, key);
          expect(shown.trim(), isNotEmpty, reason: '$key in $lang');
          expect(shown, isNot(key), reason: '$key in $lang');
          if (lang != 'en' && !_mayMatchEnglish(key, lang)) {
            expect(shown, isNot(t('en', key)), reason: '$key in $lang');
          }
        }
      }
    });

    test('every dhikr is cited and has a meaning in every language', () {
      final codes = kCourseLangOptions.map((o) => o.code).toSet();
      expect(kTasbeehDhikr.length, greaterThanOrEqualTo(8));
      expect(
        kTasbeehDhikr.map((e) => e.id).toSet().length,
        kTasbeehDhikr.length,
      );
      for (final entry in kTasbeehDhikr) {
        expect(entry.arabic.trim(), isNotEmpty, reason: entry.id);
        expect(entry.source.trim(), isNotEmpty, reason: entry.id);
        expect(entry.verifiedLanguages, codes, reason: entry.id);
        for (final lang in codes) {
          final result = entry.textFor(lang);
          expect(result.isPending, isFalse, reason: '${entry.id} in $lang');
          expect(
            result.text.translation.trim(),
            isNotEmpty,
            reason: '${entry.id} in $lang',
          );
          // Arabic, Urdu and Persian readers read the Arabic script itself, so
          // the app hides the Latin reading for them on purpose
          // (translitIsHidden). Everyone else gets a reading line.
          if (translitIsHidden(lang)) {
            expect(
              tasbeehReadingLine(entry, lang),
              isNull,
              reason: '${entry.id} in $lang',
            );
          } else {
            expect(
              tasbeehReadingLine(entry, lang),
              isNotNull,
              reason: '${entry.id} in $lang',
            );
          }
        }
      }
    });

    test('numbers use the language\'s own digits', () {
      expect(tasbeehNumber('en', 33), '33');
      expect(tasbeehNumber('ar', 33), '٣٣');
      expect(tasbeehNumber('fa', 100), '۱۰۰');
      expect(tasbeehNumber('zh', 99), '99');
    });
  });

  group('tasbeeh counting', () {
    test('counts, completes, moves to the next dhikr, undoes, and resets', () {
      final notifier = TasbeehNotifier();
      final first = kTasbeehDhikr[0].id;
      final second = kTasbeehDhikr[1].id;
      notifier.setGoal(3);
      expect(notifier.tap(), TasbeehTap.counted);
      expect(notifier.tap(), TasbeehTap.counted);
      expect(notifier.tap(), TasbeehTap.completed);
      expect(notifier.state.countFor(first), 3);
      expect(notifier.state.roundsFor(first), 1);
      expect(notifier.state.dhikrId, second);
      expect(notifier.state.count, 0);

      expect(notifier.tap(), TasbeehTap.counted);
      expect(notifier.state.dhikrId, second);
      expect(notifier.state.count, 1);

      notifier.undo();
      expect(notifier.state.count, 0);
      notifier.undo();
      expect(notifier.state.count, 0);

      notifier.select(first);
      expect(notifier.state.isComplete, isTrue);
      notifier.undo();
      expect(notifier.state.dhikrId, first);
      expect(notifier.state.count, 2);
      expect(notifier.state.completedRounds, 0);

      notifier.reset();
      expect(notifier.state.count, 0);
      expect(notifier.state.completedRounds, 0);
    });

    test('no limit keeps counting, and each dhikr keeps its own count', () {
      final notifier = TasbeehNotifier();
      final first = kTasbeehDhikr[0].id;
      final second = kTasbeehDhikr[1].id;
      notifier.setGoal(0);
      for (var i = 0; i < 150; i++) {
        expect(notifier.tap(), TasbeehTap.counted);
      }
      expect(notifier.state.count, 150);

      notifier.select(second);
      expect(notifier.state.count, 0);
      notifier.tap();
      notifier.select(first);
      expect(notifier.state.count, 150);
      expect(notifier.state.countFor(second), 1);

      // A goal below the current count starts that count again.
      notifier.setGoal(100);
      expect(notifier.state.count, 0);
    });

    test('a dhikr starts with its narrated number', () {
      final state = TasbeehState(dhikrId: kTasbeehDhikr.first.id);
      expect(state.goalFor('tasbeeh_subhanallah'), 33);
      expect(state.goalFor('dhikr_oneness_hundred'), 100);
      expect(state.goalFor('tasbeeh_la_hawla'), kTasbeehDefaultGoal);
    });

    test('progress is saved and comes back', () async {
      final notifier = TasbeehNotifier();
      await Future<void>.delayed(Duration.zero);
      notifier.select('needs_istighfar');
      notifier.setGoal(500);
      for (var i = 0; i < 7; i++) {
        notifier.tap();
      }
      await Future<void>.delayed(Duration.zero);

      final again = TasbeehNotifier();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(again.state.loaded, isTrue);
      expect(again.state.dhikrId, 'needs_istighfar');
      expect(again.state.count, 7);
      expect(again.state.goal, 500);
    });
  });

  group('tasbeeh in every colour theme', () {
    test('beads and ring stay visible on every theme', () {
      for (final theme in kAppThemeOptions) {
        AppColors.applyTheme(theme);
        final colors = TasbeehColors(
          accent: AppColors.gold,
          accentLight: AppColors.goldLight,
          accentDark: AppColors.goldDark,
          background: AppColors.background,
          surface: AppColors.card,
          text: AppColors.textPrimary,
          muted: AppColors.textMuted,
          isDark: AppColors.isDark,
        );
        final id = theme.id;
        // A counted bead and the ring's arc stand out from the page.
        expect(
          _contrast(colors.accent, colors.background),
          greaterThan(2.5),
          reason: id,
        );
        // A waiting bead is still a visible bead, and is clearly not a
        // counted one.
        expect(
          _contrast(colors.waitingBead, colors.background),
          greaterThan(1.12),
          reason: id,
        );
        expect(colors.waitingBead, isNot(colors.accent), reason: id);
        // The count and the goal button's label are readable.
        expect(
          _contrast(AppColors.textPrimary, AppColors.background),
          greaterThan(7),
          reason: id,
        );
        expect(
          _contrast(AppColors.onGold, AppColors.gold),
          greaterThan(3),
          reason: id,
        );
      }
    });

    testWidgets('the screen draws and counts on every theme', (tester) async {
      for (final theme in kAppThemeOptions) {
        SharedPreferences.setMockInitialValues({});
        AppColors.applyTheme(theme);
        await tester.pumpWidget(
          KeyedSubtree(key: UniqueKey(), child: _app('en')),
        );
        await _settle(tester);
        expect(find.text('0'), findsOneWidget, reason: theme.id);
        await tester.tap(find.byKey(const ValueKey('tasbeeh-tap-area')));
        await tester.pump(const Duration(milliseconds: 150));
        await _settle(tester);
        expect(find.text('1'), findsOneWidget, reason: theme.id);
        expect(tester.takeException(), isNull, reason: theme.id);
      }
    });
  });

  group('tasbeeh in every language and size', () {
    for (final option in kCourseLangOptions) {
      testWidgets('${option.code}: fits, counts, and completes', (
        tester,
      ) async {
        final lang = option.code;
        for (final size in const [Size(320, 568), Size(412, 915)]) {
          SharedPreferences.setMockInitialValues({});
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            KeyedSubtree(
              key: UniqueKey(),
              child: MediaQuery(
                data: MediaQueryData(
                  size: size,
                  textScaler: const TextScaler.linear(1.3),
                ),
                child: _app(lang),
              ),
            ),
          );
          await _settle(tester);

          expect(
            Directionality.of(tester.element(find.byType(TasbeehBeads))),
            option.rtl ? TextDirection.rtl : TextDirection.ltr,
          );
          expect(find.text(t(lang, 'tapToCount')), findsOneWidget);

          final area = find.byKey(const ValueKey('tasbeeh-tap-area'));
          for (var i = 0; i < 33; i++) {
            await tester.tap(area);
            await tester.pump(const Duration(milliseconds: 40));
          }
          await _settle(tester);
          // Finishing the round moves to the next dhikr, back at zero.
          expect(
            tester
                .widget<Text>(find.byKey(const ValueKey('tasbeeh-count')))
                .data,
            tasbeehNumber(lang, 0),
          );
          expect(find.text(kTasbeehDhikr[1].arabic), findsOneWidget);
          expect(find.text(t(lang, 'tapToCount')), findsOneWidget);

          // The longest dhikr still fits.
          await tester.tap(find.byKey(const ValueKey('tasbeeh-dhikr-card')));
          await _settle(tester);
          final pick = find.byKey(
            const ValueKey('tasbeeh-pick-dhikr_salawat_ibrahim'),
          );
          await tester.scrollUntilVisible(
            pick,
            200,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.ensureVisible(pick);
          await _settle(tester);
          await tester.tap(pick);
          await _settle(tester);
          expect(find.text(tasbeehNumber(lang, 0)), findsOneWidget);

          // The goal sheet opens and sets a goal.
          await tester.tap(find.byKey(const ValueKey('tasbeeh-goal')));
          await _settle(tester);
          await tester.tap(find.byKey(const ValueKey('tasbeeh-goal-99')));
          await _settle(tester);
          expect(
            find.text(
              t(lang, 'tasbeehGoal').replaceAll('{n}', tasbeehNumber(lang, 99)),
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull, reason: '$lang at $size');
        }
      });
    }
  });
}
