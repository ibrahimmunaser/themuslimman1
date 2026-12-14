import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/dua_library/data/tasbeeh_dhikr.dart';
import 'package:seerah_app/features/dua_library/providers/tasbeeh_provider.dart';
import 'package:seerah_app/features/iman_heart/iman_heart_celebration.dart';
import 'package:seerah_app/features/iman_heart/iman_heart_service.dart';
import 'package:seerah_app/features/iman_heart/iman_heart_widgets.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/l10n/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _keys = [
  'imanHeartTitle',
  'imanHeartSubtitle',
  'imanHeartFull',
  'imanHeartPreview',
  'imanHeartPreviewHint',
  'imanHeartPrayed',
  'imanHeartQuran',
  'imanHeartTasbeeh',
  'imanHeartSeerah',
  'imanHeartDua',
];

final _heart = ImanHeartService.instance;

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
    home: Scaffold(appBar: AppBar(actions: const [ImanHeartButton()])),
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
    _heart.resetForTest();
  });

  group('iman heart wording', () {
    test('every label is written in every app language', () {
      for (final key in _keys) {
        final seen = <String, String>{};
        for (final option in kCourseLangOptions) {
          final text = t(option.code, key);
          expect(text.trim(), isNotEmpty, reason: '$key ${option.code}');
          expect(text, isNot(key), reason: '$key ${option.code}');
          if (option.code != 'en') {
            expect(text, isNot(t('en', key)), reason: '$key ${option.code}');
          }
          final other = seen[text];
          // Indonesian and Malay often share a spelling.
          final idMs = other == 'id' && option.code == 'ms';
          expect(
            other == null || idMs,
            isTrue,
            reason: '$key: ${option.code} repeats $other',
          );
          seen[text] = option.code;
        }
      }
    });
  });

  group('how the heart fills', () {
    test('it starts empty', () async {
      await _heart.load();
      expect(_heart.today.points, 0);
      expect(_heart.today.isFull, isFalse);
    });

    test(
      'each prayer is one ninth, so five prayers are not the whole heart',
      () async {
        for (final prayer in SalahPrayer.values) {
          await _heart.setPrayer(prayer.name, true);
        }
        expect(_heart.today.points, 5);
        expect(_heart.today.fill, 5 / 9);
        expect(_heart.today.isFull, isFalse);
        // Marking the same prayer again adds nothing.
        await _heart.setPrayer('fajr', true);
        expect(_heart.today.points, 5);
      },
    );

    test('the other four parts finish the heart', () async {
      for (final prayer in SalahPrayer.values) {
        await _heart.setPrayer(prayer.name, true);
      }
      await _heart.addVerse();
      await _heart.addTasbeehRound();
      await _heart.addLesson(15);
      await _heart.addDuaPerson('mama');
      expect(_heart.today.points, 9);
      expect(_heart.today.isFull, isTrue);
    });

    test('each part other than a prayer stops at one ninth', () async {
      for (var i = 0; i < 60; i++) {
        await _heart.addVerse();
      }
      expect(_heart.today.quranPoints, 1);

      for (var i = 0; i < 9; i++) {
        await _heart.addTasbeehRound();
      }
      expect(_heart.today.tasbeehPoints, 1);

      for (var part = 1; part <= 5; part++) {
        await _heart.addLesson(part);
      }
      expect(_heart.today.seerahPoints, 1);

      for (final person in ['a', 'b', 'c', 'd', 'e']) {
        await _heart.addDuaPerson(person);
      }
      expect(_heart.today.duaPoints, 1);

      // Without salah the heart is not full.
      expect(_heart.today.points, 4);
      expect(_heart.today.isFull, isFalse);
    });

    test('the same person and the same lesson count once', () async {
      await _heart.addDuaPerson('bubu');
      await _heart.addDuaPerson('bubu');
      expect(_heart.today.duaCount, 1);
      await _heart.addLesson(15);
      await _heart.addLesson(15);
      expect(_heart.today.lessons, {15});
    });

    test('a prayer marked by mistake can be taken back', () async {
      await _heart.setPrayer('asr', true);
      expect(_heart.today.salahPoints, ImanHeartRules.perPrayer);
      await _heart.setPrayer('asr', false);
      expect(_heart.today.salahPoints, 0);
    });

    test('the heart beats only when it gains', () async {
      await _heart.setPrayer('fajr', true);
      expect(_heart.gains, 1);
      await _heart.setPrayer('fajr', false);
      expect(_heart.gains, 1);
      for (var i = 0; i < 30; i++) {
        await _heart.addVerse();
      }
      expect(_heart.gains, 1 + ImanHeartRules.verseGoal);
    });

    test('it is saved, and is empty again the next day', () async {
      _heart.clock = () => DateTime(2026, 12, 3, 21);
      await _heart.setPrayer('isha', true);
      await _heart.addLesson(15);
      expect(_heart.today.points, 2);

      // Reopening the app the same day keeps it.
      final saved = (await SharedPreferences.getInstance()).getString(
        'iman_heart_day_v1',
      );
      _heart.resetForTest();
      SharedPreferences.setMockInitialValues({'iman_heart_day_v1': saved!});
      _heart.clock = () => DateTime(2026, 12, 3, 23, 59);
      await _heart.load();
      expect(_heart.today.points, 2);
      expect(_heart.untilMidnight, const Duration(minutes: 1));

      // After midnight it is empty.
      _heart.clock = () => DateTime(2026, 12, 4, 0, 0, 5);
      expect(_heart.today.points, 0);
      expect(_heart.today.prayers, isEmpty);

      // And a new day's worship starts from empty.
      await _heart.setPrayer('fajr', true);
      expect(_heart.today.points, ImanHeartRules.perPrayer);
    });

    test('unreadable saved data starts an empty heart', () async {
      SharedPreferences.setMockInitialValues({'iman_heart_day_v1': '{oops'});
      await _heart.load();
      expect(_heart.today.points, 0);
    });
  });

  group('tasbeeh and the heart', () {
    Future<TasbeehNotifier> counter() async {
      final notifier = TasbeehNotifier();
      await Future<void>.delayed(Duration.zero);
      await _heart.load();
      return notifier;
    }

    Future<void> flush() => Future<void>.delayed(Duration.zero);

    test('single taps add nothing, a finished round of 33 adds', () async {
      final notifier = await counter();
      for (var i = 0; i < 32; i++) {
        notifier.tap();
      }
      await flush();
      expect(_heart.today.tasbeehRounds, 0);
      notifier.tap();
      await flush();
      expect(_heart.today.tasbeehRounds, 1);
    });

    test('undoing the finishing tap takes the round back', () async {
      final notifier = await counter();
      for (var i = 0; i < 33; i++) {
        notifier.tap();
      }
      await flush();
      expect(_heart.today.tasbeehRounds, 1);
      // The counter moved on; go back to the finished dhikr to undo it.
      notifier.select(kTasbeehDhikr.first.id);
      notifier.undo();
      await flush();
      expect(_heart.today.tasbeehRounds, 0);
    });

    test('a goal below 33 adds nothing', () async {
      final notifier = await counter();
      notifier.setGoal(3);
      for (var i = 0; i < 9; i++) {
        notifier.tap();
      }
      await flush();
      expect(_heart.today.tasbeehRounds, 0);
    });

    test('with no limit, every 33rd count is a round', () async {
      final notifier = await counter();
      notifier.setGoal(0);
      for (var i = 0; i < 70; i++) {
        notifier.tap();
      }
      await flush();
      expect(_heart.today.tasbeehRounds, 2);
    });
  });

  group('the full-heart celebration', () {
    Future<void> fill() async {
      for (final prayer in SalahPrayer.values) {
        await _heart.setPrayer(prayer.name, true);
      }
      for (var i = 0; i < ImanHeartRules.verseGoal; i++) {
        await _heart.addVerse();
      }
      await _heart.addTasbeehRound();
      await _heart.addLesson(15);
      await _heart.addDuaPerson('mama');
    }

    test('it is ready when the heart fills, once a day', () async {
      _heart.clock = () => DateTime(2026, 12, 4, 20);
      await _heart.setPrayer('fajr', true);
      expect(_heart.celebrationPending, isFalse);
      await fill();
      expect(_heart.celebrationPending, isTrue);

      // Taking a prayer back before it plays cancels it.
      await _heart.setPrayer('isha', false);
      await _heart.setPrayer('maghrib', false);
      expect(_heart.celebrationPending, isFalse);
      await _heart.setPrayer('isha', true);
      await _heart.setPrayer('maghrib', true);
      expect(_heart.celebrationPending, isTrue);

      // Once it has played, filling again the same day stays quiet.
      await _heart.markCelebrated();
      expect(_heart.celebrationPending, isFalse);
      await _heart.setPrayer('isha', false);
      await _heart.setPrayer('maghrib', false);
      expect(_heart.today.isFull, isFalse);
      await _heart.setPrayer('isha', true);
      await _heart.setPrayer('maghrib', true);
      expect(_heart.today.isFull, isTrue);
      expect(_heart.celebrationPending, isFalse);

      // Also after the app is reopened the same day.
      final prefs = await SharedPreferences.getInstance();
      final saved = {for (final key in prefs.getKeys()) key: prefs.get(key)!};
      _heart.resetForTest();
      SharedPreferences.setMockInitialValues(saved);
      _heart.clock = () => DateTime(2026, 12, 4, 22);
      await _heart.load();
      await _heart.setPrayer('isha', false);
      await _heart.setPrayer('maghrib', false);
      expect(_heart.today.isFull, isFalse);
      await _heart.setPrayer('isha', true);
      await _heart.setPrayer('maghrib', true);
      expect(_heart.today.isFull, isTrue);
      expect(_heart.celebrationPending, isFalse);

      // The next day it plays again.
      _heart.clock = () => DateTime(2026, 12, 5, 20);
      await fill();
      expect(_heart.celebrationPending, isTrue);
    });

    for (final option in kCourseLangOptions) {
      testWidgets('${option.code}: it takes over the screen, then leaves', (
        tester,
      ) async {
        final lang = option.code;
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.runAsync(_heart.load);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              courseLangProvider.overrideWith(
                (ref) => CourseLangNotifier.fixed(lang),
              ),
            ],
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 568),
                textScaler: TextScaler.linear(1.3),
              ),
              child: Directionality(
                textDirection: option.rtl
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: const Stack(
                  fit: StackFit.expand,
                  children: [ImanHeartCelebration()],
                ),
              ),
            ),
          ),
        );
        final screen = find.byKey(const ValueKey('iman-heart-celebration'));
        expect(screen, findsNothing);

        await tester.runAsync(fill);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 800)),
        );
        await tester.pump();
        expect(screen, findsOneWidget);
        expect(_heart.celebrationPending, isFalse);

        // Through the spin, the landing, and the words.
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull, reason: '$lang frame $i');
        }
        final words = find.byKey(const ValueKey('iman-heart-celebration-text'));
        expect(tester.widget<Text>(words).data, t(lang, 'imanHeartFull'));
        final box = tester.getRect(words);
        expect(box.left, greaterThanOrEqualTo(0));
        expect(box.right, lessThanOrEqualTo(320));
        expect(box.bottom, lessThanOrEqualTo(568));

        // It ends by itself.
        await tester.pump(const Duration(seconds: 3));
        await tester.pump();
        expect(screen, findsNothing);
      });
    }

    testWidgets('the preview plays it and today still counts', (tester) async {
      await tester.runAsync(_heart.load);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            courseLangProvider.overrideWith(
              (ref) => CourseLangNotifier.fixed('en'),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  ImanHeartPreviewTile(),
                  Expanded(child: ImanHeartCelebration()),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('iman-heart-preview')));
      await tester.pump();
      expect(_heart.celebrationPreview, 1);
      expect(
        find.byKey(const ValueKey('iman-heart-celebration')),
        findsOneWidget,
      );
      expect(find.text(t('en', 'imanHeartPreview')), findsOneWidget);
      expect(_heart.celebrationPending, isFalse);

      await tester.pump(const Duration(seconds: 6));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('iman-heart-celebration')),
        findsNothing,
      );

      await tester.runAsync(fill);
      expect(_heart.celebrationPending, isTrue);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 800)),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));
      await tester.pump();
    });

    testWidgets('a tap closes it early', (tester) async {
      await tester.runAsync(_heart.load);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            courseLangProvider.overrideWith(
              (ref) => CourseLangNotifier.fixed('en'),
            ),
          ],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: Stack(
              fit: StackFit.expand,
              children: [ImanHeartCelebration()],
            ),
          ),
        ),
      );
      await tester.runAsync(fill);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 800)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      final screen = find.byKey(const ValueKey('iman-heart-celebration'));
      expect(screen, findsOneWidget);
      await tester.tap(screen);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(screen, findsNothing);
    });
  });

  group('the heart on screen', () {
    testWidgets('it draws empty, part full, and full on every theme', (
      tester,
    ) async {
      for (final theme in kAppThemeOptions) {
        SharedPreferences.setMockInitialValues({});
        _heart.resetForTest();
        AppColors.applyTheme(theme);
        await tester.runAsync(_heart.load);
        await tester.pumpWidget(
          KeyedSubtree(key: UniqueKey(), child: _app('en')),
        );
        await _settle(tester);
        expect(find.byType(ImanHeart), findsOneWidget);

        await tester.runAsync(() async {
          for (final prayer in SalahPrayer.values) {
            await _heart.setPrayer(prayer.name, true);
          }
        });
        await _settle(tester);
        await tester.runAsync(() async {
          for (var i = 0; i < ImanHeartRules.verseGoal; i++) {
            await _heart.addVerse();
          }
          await _heart.addTasbeehRound();
          await _heart.addLesson(15);
          await _heart.addDuaPerson('mama');
        });
        await _settle(tester);
        expect(_heart.today.isFull, isTrue);
        expect(tester.takeException(), isNull, reason: theme.id);
      }
    });

    for (final option in kCourseLangOptions) {
      testWidgets('${option.code}: the sheet fits and marks prayers', (
        tester,
      ) async {
        final lang = option.code;
        for (final size in const [Size(320, 568), Size(412, 915)]) {
          SharedPreferences.setMockInitialValues({});
          _heart.resetForTest();
          await tester.runAsync(_heart.load);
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

          await tester.tap(find.byKey(const ValueKey('iman-heart-button')));
          await _settle(tester);
          expect(find.text(t(lang, 'imanHeartTitle')), findsOneWidget);
          expect(find.text(t(lang, 'imanHeartSubtitle')), findsOneWidget);
          expect(
            Directionality.of(tester.element(find.byType(ImanHeartSheet))),
            option.rtl ? TextDirection.rtl : TextDirection.ltr,
          );

          // Mark all five prayers.
          for (final prayer in SalahPrayer.values) {
            final chip = find.byKey(
              ValueKey('iman-heart-prayer-${prayer.name}'),
            );
            await tester.ensureVisible(chip);
            await tester.pump();
            await tester.tap(chip);
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)),
            );
            await _settle(tester);
          }
          expect(_heart.today.prayerCount, 5);

          // Take one back.
          await tester.tap(
            find.byKey(const ValueKey('iman-heart-prayer-isha')),
          );
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await _settle(tester);
          expect(_heart.today.prayerCount, 4);

          // Every other row is visible by scrolling.
          for (final key in [
            'imanHeartQuran',
            'imanHeartTasbeeh',
            'imanHeartSeerah',
            'imanHeartDua',
          ]) {
            final row = find.text(t(lang, key));
            await tester.ensureVisible(row);
            await tester.pump();
            expect(row, findsOneWidget);
          }

          // Full heart shows the full message. The other four parts
          // have to join the five prayers.
          await tester.runAsync(() async {
            await _heart.setPrayer('isha', true);
            for (var i = 0; i < ImanHeartRules.verseGoal; i++) {
              await _heart.addVerse();
            }
            await _heart.addTasbeehRound();
            await _heart.addLesson(15);
            await _heart.addDuaPerson('mama');
          });
          await _settle(tester);
          expect(find.text(t(lang, 'imanHeartFull')), findsOneWidget);
          expect(tester.takeException(), isNull, reason: '$lang at $size');
        }
      });
    }
  });
}
