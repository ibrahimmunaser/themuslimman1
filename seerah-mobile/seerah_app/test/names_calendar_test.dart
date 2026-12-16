import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/dua_library/data/allah_name_meanings.dart';
import 'package:seerah_app/features/dua_library/data/allah_name_meanings_id.dart';
import 'package:seerah_app/features/dua_library/data/allah_name_meanings_sw_hi.dart';
import 'package:seerah_app/features/dua_library/data/allah_names.dart';
import 'package:seerah_app/features/dua_library/screens/allah_names_screen.dart';
import 'package:seerah_app/features/salah/hijri/hijri_dates.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:seerah_app/l10n/app_strings.dart';

final _keys = [
  'namesOfAllah',
  'namesOfAllahSubtitle',
  'namesSearch',
  'namesListed',
  'namesAlsoIn',
  'namesInThisDua',
  'namesUsedIn',
  'namesNone',
  'hijriCalendarTitle',
  'hijriUpcoming',
  'hijriComingDays',
  'hijriAdjust',
  'hijriNewYear',
  'hijriAshura',
  'hijriRamadan',
  'hijriLastTen',
  'hijriEidFitr',
  'hijriArafah',
  'hijriEidAdha',
  'hijriThreeHolyMonths',
  'hijriMiraj',
  'hijriBaraah',
  'hijriQadr',
  'hijriSeekQadr',
  'hijriSeekQadrHint',
  'hijriAdjustDay',
  'hijriAdjustDays',
  'hijriEidEve',
  'mosquesNearby',
  'monthGlance',
  'monthHolyNights',
  for (var month = 1; month <= 12; month++) 'hijriMonth$month',
];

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
    home: const AllahNamesScreen(),
  ),
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() => AppColors.applyTheme(kAppThemeOptions.first));

  test('every new label is written in every app language', () {
    for (final key in _keys) {
      for (final option in kCourseLangOptions) {
        final text = t(option.code, key);
        expect(text.trim(), isNotEmpty, reason: '$key ${option.code}');
        expect(text, isNot(key), reason: '$key ${option.code}');
      }
    }
  });

  test('name meanings follow the selected language', () {
    expect(kAllahNameMeaningsId, hasLength(99));
    expect(allahNameMeaning('id', kAllahNames.first), 'Yang Maha Pengasih');
    expect(allahNameMeaning('en', kAllahNames.first), 'The Most Gracious');
    expect(allahNameMeaning('en', kAllahNames[1]), 'The Most Merciful');
    expect(allahNameMeaning('fr', kAllahNames.first), 'Le Tout-Miséricordieux');
    expect(allahNameMeaning('fr', kAllahNames[1]), 'Le Très-Miséricordieux');
    expect(allahNameMeaning('de', kAllahNames.first), 'der Erbarmer');
    expect(
      allahNameMeaning('es', kAllahNames.first),
      'El Compasivo con toda la creación',
    );
    expect(allahNameMeaning('bn', kAllahNames.first), 'পরম দয়ালু');
    expect(allahNameMeaning('bn', kAllahNames[66]), 'এক');
    expect(allahNameMeaning('ru', kAllahNames.first), 'Милостивый');
    expect(allahNameMeaning('ur', kAllahNames.first), 'نہایت مہربان');
    expect(allahNameMeaning('fa', kAllahNames.first), 'بخشاینده');
    expect(allahNameMeaning('ms', kAllahNames.first), startsWith('Yang Maha'));
    expect(allahNameMeaning('zh', kAllahNames.first), '至慈者');
    expect(
      allahNameMeaning('tr', kAllahNames[66]),
      'Bir olan, bölünüp parçalara ayrılmayan',
    );
    expect(
      allahNameMeaning('ar', kAllahNames.first).startsWith('كثير الرحمة'),
      isTrue,
    );
    // Hindi and Swahili have their own lists now (allah_name_meanings_sw_hi).
    for (final code in kAllahNameMeaningsSwHi.keys) {
      final list = kAllahNameMeaningsSwHi[code]!;
      expect(list, hasLength(99), reason: code);
      expect(list.every((s) => s.trim().isNotEmpty), isTrue, reason: code);
      expect(allahNameMeaning(code, kAllahNames.first), list.first);
      expect(list.first, isNot(kAllahNames.first.meaning), reason: code);
    }
    expect(kAllahNameMeaningsSwHi.keys.toSet(), {'sw', 'hi'});
    for (final code in kAllahNameMeanings.keys) {
      final list = kAllahNameMeanings[code]!;
      expect(list, hasLength(99), reason: code);
      expect(list.every((s) => s.trim().isNotEmpty), isTrue, reason: code);
      expect(list.first, isNot(kAllahNames.first.meaning), reason: code);
    }
  });

  test('there are ninety-nine names, in order', () {
    expect(kAllahNames, hasLength(99));
    expect(kAllahNames.map((n) => n.number).toList(), [
      for (var n = 1; n <= 99; n++) n,
    ]);
    expect(kAllahNames.map((n) => n.arabic).toSet(), hasLength(99));
  });

  test('a name matches a whole word, including one written with marks', () {
    expect(namesInArabic('بسم الله الرحمن الرحيم').map((n) => n.number), [
      1,
      2,
    ]);
    // Vowel marks do not hide the name.
    expect(namesInArabic('الرَّحْمَٰنِ').map((n) => n.number), [1]);
    // A longer word is not a shorter name.
    expect(arabicContainsName('الوالي', 'الولي'), isFalse);
    expect(arabicContainsName('المالك', 'الملك'), isFalse);
    expect(namesInArabic('قال الملك').single.number, 3);
  });

  test('the calendar uses the moon-sighting adjustment', () {
    final today = DateTime(2026, 12, 3);
    final shown = hijriOn(today, 0);
    expect(shown.hYear, 1448);
    expect(shown.hMonth, 6);
    expect(shown.hDay, 23);

    final shifted = hijriOn(today, 1);
    expect(shifted.hDay, 24);

    final back = gregorianForHijri(shown.hYear, shown.hMonth, shown.hDay, 0);
    expect(back, today);

    final adjusted = gregorianForHijri(
      shown.hYear,
      shown.hMonth,
      shown.hDay,
      1,
    );
    expect(adjusted, DateTime(2026, 12, 2));
  });

  test('coming dates stay on or after today', () {
    final today = DateTime(2026, 12, 3);
    for (final occasion in kHijriOccasions) {
      final when = nextHijriOccasion(today, occasion, 0).when;
      expect(when.isBefore(today), isFalse, reason: occasion.nameKey);
      // A night starts the evening before the day it is named for.
      final named = occasion.evening
          ? DateTime(when.year, when.month, when.day + 1)
          : when;
      final shown = hijriOn(named, 0);
      expect(shown.hMonth, occasion.month);
      expect(shown.hDay, occasion.day);
    }
  });

  test('period mode is saved and comes back off by default', () {
    const settings = PrayerSettings(periodMode: true, hijriAdjustmentDays: -1);
    final back = PrayerSettings.fromJson(settings.toJson());
    expect(back.periodMode, isTrue);
    expect(back.hijriAdjustmentDays, -1);
    expect(PrayerSettings.fromJson(const {}).periodMode, isFalse);
  });

  testWidgets('the names list fits, searches, and opens a name', (
    tester,
  ) async {
    for (final lang in ['en', 'ar']) {
      for (final size in const [Size(320, 568), Size(412, 915)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: const TextScaler.linear(1.3),
            ),
            child: KeyedSubtree(key: UniqueKey(), child: _app(lang)),
          ),
        );
        await _settle(tester);
        expect(find.text(t(lang, 'namesOfAllah')), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('names-search')),
          'rahman',
        );
        await _settle(tester);
        expect(find.byKey(const ValueKey('allah-name-1')), findsOneWidget);
        expect(find.byKey(const ValueKey('allah-name-3')), findsNothing);

        await tester.ensureVisible(find.byKey(const ValueKey('allah-name-1')));
        await _settle(tester);
        await tester.tap(find.byKey(const ValueKey('allah-name-1')));
        await _settle(tester);
        // English readers get the Latin reading; Arabic readers read the
        // Arabic itself (allahNameLabel hides the reading for them).
        expect(
          find.text(lang == 'en' ? 'Ar-Rahman' : kAllahNames.first.arabic),
          findsWidgets,
        );
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('allah-name-verse')),
          120,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.textContaining('59:22'), findsOneWidget);
        expect(find.text(t(lang, 'namesListed')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$lang at $size');

        navigatorKey() => tester.state<NavigatorState>(find.byType(Navigator));
        navigatorKey().pop();
        await _settle(tester);
      }
    }
  });
}
