import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    hide ChangeNotifierProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/hijri/hijri_dates.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/features/salah/mosques/mosque_search.dart';
import 'package:seerah_app/features/salah/mosques/nearby_mosque.dart';
import 'package:seerah_app/features/salah/screens/hijri_calendar_screen.dart';
import 'package:seerah_app/features/salah/screens/month_export.dart';
import 'package:seerah_app/features/salah/screens/month_share.dart';
import 'package:seerah_app/features/salah/screens/mosques_screen.dart';
import 'package:seerah_app/features/salah/services/prayer_time_service.dart';
import 'package:seerah_app/features/salah/services/timezone_service.dart';
import 'package:seerah_app/features/salah/state/app_controller.dart';
import 'package:seerah_app/features/salah/utils/localized_format.dart';
import 'package:seerah_app/l10n/app_strings.dart';
import 'package:seerah_app/l10n/salah_phrases.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _langs = [for (final o in kCourseLangOptions) o.code];

/// Wording the four tools add.
final _keys = [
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
  for (var m = 1; m <= 12; m++) 'hijriMonth$m',
  'mosquesNearby',
  'mosquesOnMap',
  'mosquesNone',
  'mosquesNeedLocation',
  'mosquesFailed',
  'mosquesRetry',
  'mosquesWalk',
  'mosquesNext',
  'mosquesWhichApp',
  'mosquesRemember',
  'mosquesAutomatic',
  'mosquesOpenFailed',
  'mosquesSetLocation',
  'mosquesUnnamed',
  'unitMeters',
  'unitKm',
  'monthGlance',
  'monthShareHint',
  'monthTimes',
  'monthHolidays',
  'monthHolyNights',
  'monthHolyHint',
  'monthShareImage',
  'monthSharePdf',
  'monthShareFailed',
  'monthSunrise',
  'monthNext',
  'monthInDays',
  'monthToday',
  'monthTomorrow',
  'monthEvening',
];

/// Names and units that are spelled the same as in English in some
/// languages, so a match with English is not a missing translation.
const _sameAsEnglishOk = {
  'hijriAshura',
  'hijriEidAdha',
  'hijriEidFitr',
  'hijriQadr',
  'hijriMiraj',
  'hijriBaraah',
  'unitMeters',
  'unitKm',
  'monthTimes',
  'monthSunrise',
  'hijriMonth1',
  'hijriMonth2',
  'hijriMonth3',
  'hijriMonth4',
  'hijriMonth5',
  'hijriMonth6',
  'hijriMonth7',
  'hijriMonth8',
  'hijriMonth9',
  'hijriMonth10',
  'hijriMonth11',
  'hijriMonth12',
  'mosquesWalk',
  'monthSharePdf',
};

bool _hasLatin(String s) => RegExp(r'[A-Za-z]').hasMatch(s);
bool _hasArabicScript(String s) => RegExp(r'[\u0600-\u06FF]').hasMatch(s);
// The danda (U+0964, U+0965) is shared by Hindi and Bengali.
bool _hasDevanagari(String s) =>
    RegExp(r'[\u0900-\u0963\u0966-\u097F]').hasMatch(s);
bool _hasBengali(String s) => RegExp(r'[\u0980-\u09FF]').hasMatch(s);
bool _hasCyrillic(String s) => RegExp(r'[\u0400-\u04FF]').hasMatch(s);
bool _hasHan(String s) => RegExp(r'[\u4E00-\u9FFF]').hasMatch(s);

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// [top] drawn over [base] at [alpha].
Color _over(Color base, Color top, double alpha) =>
    Color.alphaBlend(top.withValues(alpha: alpha), base);

class _FakeController extends ChangeNotifier implements AppController {
  _FakeController(this._settings);

  PrayerSettings _settings;
  final _service = PrayerTimeService();

  @override
  PrayerSettings get settings => _settings;

  @override
  PrayerTimeService get prayerTimeService => _service;

  @override
  DateTime nowInUserZone() => DateTime.now();

  @override
  MapEntry<SalahPrayer, DateTime>? get nextPrayer => settings.hasLocation
      ? MapEntry(SalahPrayer.dhuhr, DateTime(2026, 12, 7, 12, 15))
      : null;

  @override
  Future<void> updateSettings(PrayerSettings settings) async {
    _settings = settings;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _makkah = PrayerSettings(
  latitude: 21.4225,
  longitude: 39.8262,
  timezone: 'Asia/Riyadh',
  locationLabel: 'Makkah',
);

class _FakeSearch extends MosqueSearch {
  _FakeSearch(this.result, {this.fail = false});

  final List<NearbyMosque> result;
  final bool fail;

  @override
  Future<List<NearbyMosque>> nearby(double latitude, double longitude) async {
    if (fail) throw StateError('offline');
    return result;
  }
}

final _mosques = [
  const NearbyMosque(
    name: 'Masjid al-Noor',
    latitude: 21.4230,
    longitude: 39.8270,
    meters: 90,
    localNames: {'ar': 'مسجد النور', 'fr': 'Mosquée de la Lumière'},
  ),
  const NearbyMosque(
    name: '',
    latitude: 21.4260,
    longitude: 39.8300,
    meters: 640,
  ),
  const NearbyMosque(
    name: 'مسجد الرحمة',
    latitude: 21.4300,
    longitude: 39.8400,
    meters: 1840,
  ),
];

Widget _host(
  String lang,
  Widget child,
  _FakeController controller, {
  double textScale = 1,
}) {
  salahLang = lang;
  return ProviderScope(
    // A fresh tree each time, so one language's screen state never leaks
    // into the next.
    key: UniqueKey(),
    overrides: [
      courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed(lang)),
    ],
    child: ChangeNotifierProvider<AppController>.value(
      value: controller,
      child: MaterialApp(
        locale: Locale(lang),
        supportedLocales: [for (final o in kCourseLangOptions) Locale(o.code)],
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
        home: child,
      ),
    ),
  );
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TimezoneService.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting();
  });
  setUp(() {
    AppColors.applyTheme(kAppThemeOptions.first);
    SharedPreferences.setMockInitialValues({});
  });

  group('translations', () {
    test('every label exists in all 15 languages and is not the key', () {
      for (final key in _keys) {
        for (final lang in _langs) {
          final text = t(lang, key);
          expect(text.trim(), isNotEmpty, reason: '$key $lang');
          expect(text, isNot(key), reason: '$key $lang');
        }
      }
    });

    test('a language that is not English is not just the English text', () {
      for (final key in _keys) {
        if (_sameAsEnglishOk.contains(key)) continue;
        final english = t('en', key);
        for (final lang in _langs) {
          if (lang == 'en') continue;
          expect(t(lang, key), isNot(english), reason: '$key in $lang');
        }
      }
    });

    test('the right script is used in each language', () {
      const proper = ['PDF', 'HERE', 'Waze'];
      for (final key in _keys) {
        for (final lang in _langs) {
          var text = t(lang, key);
          for (final word in proper) {
            text = text.replaceAll(word, '');
          }
          text = text.replaceAll('{n}', '');
          final reason = '$key in $lang: "$text"';
          switch (lang) {
            case 'ar' || 'ur' || 'fa':
              expect(_hasLatin(text), isFalse, reason: reason);
              expect(_hasDevanagari(text), isFalse, reason: reason);
              expect(_hasHan(text), isFalse, reason: reason);
            case 'hi':
              expect(_hasLatin(text), isFalse, reason: reason);
              expect(_hasArabicScript(text), isFalse, reason: reason);
              expect(_hasBengali(text), isFalse, reason: reason);
            case 'bn':
              expect(_hasLatin(text), isFalse, reason: reason);
              expect(_hasArabicScript(text), isFalse, reason: reason);
              expect(_hasDevanagari(text), isFalse, reason: reason);
            case 'zh':
              expect(_hasLatin(text), isFalse, reason: reason);
              expect(_hasArabicScript(text), isFalse, reason: reason);
            case 'ru':
              expect(_hasLatin(text), isFalse, reason: reason);
              expect(_hasArabicScript(text), isFalse, reason: reason);
              expect(_hasCyrillic(text), isTrue, reason: reason);
            default:
              expect(_hasArabicScript(text), isFalse, reason: reason);
              expect(_hasDevanagari(text), isFalse, reason: reason);
              expect(_hasBengali(text), isFalse, reason: reason);
              expect(_hasCyrillic(text), isFalse, reason: reason);
              expect(_hasHan(text), isFalse, reason: reason);
          }
        }
      }
    });

    test('placeholders survive in every language', () {
      for (final key in ['mosquesWalk', 'monthInDays']) {
        for (final lang in _langs) {
          expect(t(lang, key), contains('{n}'), reason: '$key $lang');
        }
      }
    });
  });

  group('formatting in every language', () {
    final when = DateTime(2026, 12, 7, 17, 5);
    test('times, dates, distances and counts use the language', () {
      for (final lang in _langs) {
        final clock = clockText(lang, when);
        final date = dateText(lang, DateTime(2027, 1, 26), now: when);
        final month = monthYearText(lang, when);
        final near = distanceText(lang, 250);
        final far = distanceText(lang, 1840);
        final walk = walkText(lang, 3);
        final days = daysUntilText(lang, 12);
        for (final text in [clock, date, month, near, far, walk, days]) {
          expect(text.trim(), isNotEmpty, reason: lang);
          expect(text, isNot(contains('{')), reason: '$text $lang');
        }
        if (const ['ar', 'fa', 'ur', 'bn', 'hi'].contains(lang)) {
          for (final text in [clock, date, month, near, far, walk, days]) {
            expect(
              RegExp(r'[0-9]').hasMatch(text),
              isFalse,
              reason: 'Western digits left in "$text" for $lang',
            );
          }
        }
        if (lang == 'zh') {
          // Chinese keeps ordinary digits, as the rest of the app does.
          expect(clock, matches(RegExp(r'\d')), reason: clock);
          expect(walk, contains('3'), reason: walk);
        }
        if (const ['fr', 'de', 'es', 'ru', 'tr', 'id'].contains(lang)) {
          // These write a decimal comma.
          expect(far, contains('1,8'), reason: '$lang $far');
        }
      }
    });

    test('a 12-hour clock gets a local marker, a 24-hour one drops it', () {
      expect(clockText('en', when), '5:05 PM');
      for (final lang in ['fr', 'de', 'id', 'sw', 'ru', 'tr', 'es']) {
        expect(clockText(lang, when), '17:05', reason: lang);
      }
      expect(clockText('ar', when), isNot(contains('PM')));
      expect(clockText('hi', when), isNot(contains('PM')));
    });

    test('Arabic day counts use the right number form', () {
      expect(daysUntilText('ar', 0), t('ar', 'monthToday'));
      expect(daysUntilText('ar', 1), t('ar', 'monthTomorrow'));
      expect(daysUntilText('ar', 2), 'بعد يومين');
      expect(daysUntilText('ar', 5), 'بعد ٥ أيام');
      expect(daysUntilText('ar', 40), 'بعد ٤٠ يومًا');
      expect(daysUntilText('en', 1), 'Tomorrow');
      expect(daysUntilText('en', 5), 'in 5 days');
    });

    test('distances switch to kilometres at 1000 m', () {
      expect(distanceText('en', 999), '999 m');
      expect(distanceText('en', 1000), '1.0 km');
      expect(distanceText('fr', 1840), '1,8 km');
      expect(distanceText('ar', 250), '٢٥٠ م');
    });
  });

  group('holy nights and Eids', () {
    test('every date is today or later, for every shift and every day', () {
      for (final adjust in [-2, -1, 0, 1, 2]) {
        var day = DateTime(2026, 1, 1);
        for (var i = 0; i < 800; i += 3) {
          day = DateTime(2026, 1, 1 + i);
          for (final occasion in kHijriOccasions) {
            final next = nextHijriOccasion(day, occasion, adjust);
            expect(
              next.when.isBefore(day),
              isFalse,
              reason: '${occasion.nameKey} from $day shift $adjust',
            );
            // The named Hijri day falls on that date, or the day after for
            // a night that starts the evening before.
            final named = occasion.evening
                ? DateTime(next.when.year, next.when.month, next.when.day + 1)
                : next.when;
            final shown = hijriOn(named, adjust);
            expect(shown.hMonth, occasion.month, reason: occasion.nameKey);
            expect(shown.hDay, occasion.day, reason: occasion.nameKey);
            expect(shown.hYear, next.hijriYear, reason: occasion.nameKey);
          }
        }
      }
    });

    test('a night begins the evening before its named day', () {
      final today = DateTime(2026, 12, 7);
      final qadr = kHijriOccasions.firstWhere((o) => o.nameKey == 'hijriQadr');
      final next = nextHijriOccasion(today, qadr, 0);
      final named = hijriOn(
        DateTime(next.when.year, next.when.month, next.when.day + 1),
        0,
      );
      expect(named.hMonth, 9);
      expect(named.hDay, 27);
      expect(qadr.evening, isTrue);
      final eid = kHijriOccasions.firstWhere(
        (o) => o.nameKey == 'hijriEidFitr',
      );
      expect(eid.evening, isFalse);
    });

    test(
      'Eid eve is the evening right before Eid, whatever Ramadan\'s length',
      () {
        final today = DateTime(2026, 12, 7);
        for (final adjust in [-2, 0, 2]) {
          final eve = nextHijriOccasion(
            today,
            kHijriOccasions.firstWhere((o) => o.nameKey == 'hijriEidEve'),
            adjust,
          );
          final eid = nextHijriOccasion(
            today,
            kHijriOccasions.firstWhere((o) => o.nameKey == 'hijriEidFitr'),
            adjust,
          );
          expect(
            DateTime(eve.when.year, eve.when.month, eve.when.day + 1),
            eid.when,
          );
        }
      },
    );
  });

  group('colour themes', () {
    for (final option in kAppThemeOptions) {
      test('${option.id} keeps every text and control readable', () {
        AppColors.applyTheme(option);
        final bg = AppColors.background;
        final card = AppColors.card;
        final surface = AppColors.surface;
        final today = _over(bg, AppColors.gold, 0.18);
        final selected = _over(bg, AppColors.gold, 0.12);
        final failures = <String>[];
        void check(String name, Color fg, Color back, double min) {
          final ratio = _contrast(fg, back);
          if (ratio < min) {
            failures.add('$name ${ratio.toStringAsFixed(2)} < $min');
          }
        }

        check('primary on page', AppColors.textPrimary, bg, 7);
        check('primary on card', AppColors.textPrimary, card, 7);
        check('primary on sheet', AppColors.textPrimary, surface, 7);
        check('secondary on page', AppColors.textSecondary, bg, 4.5);
        check('secondary on card', AppColors.textSecondary, card, 4.5);
        check(
          'secondary on selected row',
          AppColors.textSecondary,
          selected,
          4.5,
        );
        check('muted on page', AppColors.textMuted, bg, 3);
        check('accent text on page', AppColors.gold, bg, 4.5);
        check('accent text on card', AppColors.gold, card, 4.5);
        check('accent text on selected row', AppColors.gold, selected, 4.5);
        check('accent text on today row', AppColors.gold, today, 3);
        check('primary on today row', AppColors.textPrimary, today, 7);
        check('label on accent button', AppColors.onGold, AppColors.gold, 4.5);
        check('card edge against page', AppColors.border, bg, 1.1);
        expect(failures, isEmpty, reason: '${option.id}: $failures');
      });
    }
  });

  group('screens', () {
    Future<void> pumpMonth(
      WidgetTester tester,
      String lang,
      AppThemeOption theme, {
      Size size = const Size(412, 915),
      double scale = 1,
      PrayerSettings settings = _makkah,
    }) async {
      AppColors.applyTheme(theme);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          lang,
          const HijriCalendarScreen(),
          _FakeController(settings),
          textScale: scale,
        ),
      );
      await _settle(tester);
    }

    testWidgets('month at a glance and holidays in every language', (
      tester,
    ) async {
      for (final lang in _langs) {
        for (final theme in [
          kAppThemeOptions.first,
          kAppThemeOptions.firstWhere((o) => o.id == 'ivoryForest'),
        ]) {
          await pumpMonth(tester, lang, theme);
          final reason = '$lang ${theme.id}';
          expect(tester.takeException(), isNull, reason: 'times $reason');
          expect(
            find.text(t(lang, 'monthGlance')),
            findsOneWidget,
            reason: reason,
          );
          expect(
            find.text(t(lang, 'monthSunrise')),
            findsOneWidget,
            reason: reason,
          );

          await tester.tap(find.text(t(lang, 'monthHolidays')));
          await _settle(tester);
          expect(tester.takeException(), isNull, reason: 'holidays $reason');
          expect(
            find.text(t(lang, 'hijriCalendarTitle')),
            findsOneWidget,
            reason: reason,
          );
          expect(
            find.text(t(lang, 'monthNext')),
            findsOneWidget,
            reason: reason,
          );
          expect(
            find.text(t(lang, 'hijriAdjust')),
            findsOneWidget,
            reason: reason,
          );
        }
      }
    });

    testWidgets('every theme, small phone and big text', (tester) async {
      for (final theme in kAppThemeOptions) {
        for (final lang in ['en', 'ar', 'hi']) {
          await pumpMonth(
            tester,
            lang,
            theme,
            size: const Size(320, 640),
            scale: 1.6,
          );
          expect(tester.takeException(), isNull, reason: '$lang ${theme.id}');
          await tester.tap(find.text(t(lang, 'monthHolidays')));
          await _settle(tester);
          expect(tester.takeException(), isNull, reason: '$lang ${theme.id}');
        }
      }
    });

    testWidgets('months can be paged and the moon shift changes the dates', (
      tester,
    ) async {
      await pumpMonth(tester, 'en', kAppThemeOptions.first);
      for (var i = 0; i < 14; i++) {
        await tester.tap(find.byIcon(Icons.chevron_right));
        await _settle(tester);
        expect(tester.takeException(), isNull, reason: 'month +$i');
      }
      for (var i = 0; i < 30; i++) {
        await tester.tap(find.byIcon(Icons.chevron_left));
        await _settle(tester);
        expect(tester.takeException(), isNull, reason: 'month -$i');
      }
      await tester.tap(find.text(t('en', 'monthHolidays')));
      await _settle(tester);
      final before = tester
          .widgetList<Text>(find.byType(Text))
          .map((w) => w.data)
          .toList();
      final plusButton = find.byKey(const ValueKey('hijri-adjust-plus'));
      await tester.ensureVisible(plusButton);
      await _settle(tester);
      await tester.tap(plusButton);
      await _settle(tester);
      await tester.tap(plusButton);
      await _settle(tester);
      expect(find.text('+2 days'), findsOneWidget);
      // At the limit the button is off.
      final plus = tester.widget<IconButton>(
        find.byKey(const ValueKey('hijri-adjust-plus')),
      );
      expect(plus.onPressed, isNull);
      final after = tester
          .widgetList<Text>(find.byType(Text))
          .map((w) => w.data)
          .toList();
      expect(after, isNot(before));
      expect(tester.takeException(), isNull);
    });

    testWidgets('month without a location asks for one, in the language', (
      tester,
    ) async {
      for (final lang in _langs) {
        await pumpMonth(
          tester,
          lang,
          kAppThemeOptions.first,
          settings: const PrayerSettings(),
        );
        expect(
          find.text(t(lang, 'mosquesNeedLocation')),
          findsOneWidget,
          reason: lang,
        );
        expect(tester.takeException(), isNull, reason: lang);
      }
    });

    testWidgets('mosques list, directions sheet, every language', (
      tester,
    ) async {
      for (final lang in _langs) {
        AppColors.applyTheme(kAppThemeOptions.first);
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _host(
            lang,
            MosquesScreen(search: _FakeSearch(_mosques)),
            _FakeController(_makkah),
          ),
        );
        await _settle(tester);
        final reason = lang;
        expect(
          find.text(t(lang, 'mosquesNearby')),
          findsOneWidget,
          reason: reason,
        );
        expect(
          find.text(t(lang, 'mosquesOnMap')),
          findsOneWidget,
          reason: reason,
        );
        // The unnamed mosque has a plain name in the language.
        expect(
          find.text(t(lang, 'mosquesUnnamed')),
          findsOneWidget,
          reason: reason,
        );
        // Distances and walking times in the language.
        expect(
          find.text(distanceText(lang, 90)),
          findsOneWidget,
          reason: reason,
        );
        expect(
          find.text(distanceText(lang, 1840)),
          findsOneWidget,
          reason: reason,
        );
        expect(
          find.textContaining(walkText(lang, 1)),
          findsWidgets,
          reason: reason,
        );
        if (lang == 'ar') {
          expect(find.text('مسجد النور'), findsOneWidget);
        } else if (lang == 'fr') {
          expect(find.text('Mosquée de la Lumière'), findsOneWidget);
        } else if (lang == 'en') {
          expect(find.text('Masjid al-Noor'), findsOneWidget);
        }
        expect(tester.takeException(), isNull, reason: reason);

        await tester.tap(find.text(distanceText(lang, 90)));
        await _settle(tester);
        expect(
          find.text(t(lang, 'mosquesWhichApp')),
          findsOneWidget,
          reason: reason,
        );
        expect(
          find.text(t(lang, 'mosquesRemember')),
          findsOneWidget,
          reason: reason,
        );
        expect(
          find.text(t(lang, 'mosquesAutomatic')),
          findsOneWidget,
          reason: reason,
        );
        expect(find.text('Google Maps'), findsOneWidget, reason: reason);
        expect(tester.takeException(), isNull, reason: 'sheet $reason');
      }
    });

    testWidgets('mosques: no location, offline, nothing nearby', (
      tester,
    ) async {
      for (final lang in _langs) {
        AppColors.applyTheme(kAppThemeOptions.first);
        for (final (settings, search, text) in [
          (
            const PrayerSettings(),
            _FakeSearch(const []),
            'mosquesNeedLocation',
          ),
          (_makkah, _FakeSearch(const [], fail: true), 'mosquesFailed'),
          (_makkah, _FakeSearch(const []), 'mosquesNone'),
        ]) {
          await tester.pumpWidget(
            _host(
              lang,
              MosquesScreen(search: search),
              _FakeController(settings),
            ),
          );
          await _settle(tester);
          expect(
            find.text(t(lang, text)),
            findsOneWidget,
            reason: '$text $lang',
          );
          expect(tester.takeException(), isNull, reason: '$text $lang');
        }
      }
    });

    testWidgets('mosques in every theme and big text', (tester) async {
      for (final theme in kAppThemeOptions) {
        for (final lang in ['en', 'ar']) {
          AppColors.applyTheme(theme);
          tester.view.physicalSize = const Size(320, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _host(
              lang,
              MosquesScreen(search: _FakeSearch(_mosques)),
              _FakeController(_makkah),
              textScale: 1.6,
            ),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull, reason: '$lang ${theme.id}');
          await tester.tap(find.text(distanceText(lang, 90)));
          await _settle(tester);
          expect(
            tester.takeException(),
            isNull,
            reason: 'sheet $lang ${theme.id}',
          );
        }
      }
    });
  });

  group('sharing', () {
    testWidgets('the shared page draws whole, in every language and theme', (
      tester,
    ) async {
      for (final lang in _langs) {
        final theme =
            kAppThemeOptions[_langs.indexOf(lang) % kAppThemeOptions.length];
        AppColors.applyTheme(theme);
        final rows = [
          for (var d = 1; d <= 31; d++)
            [
              nativeDigits(lang, '$d'),
              for (var c = 0; c < 6; c++)
                clockText(lang, DateTime(2026, 12, d, 5 + c, 7)),
            ],
        ];
        final page = MonthExportPage(
          title: monthYearText(lang, DateTime(2026, 12)),
          subtitle: t(lang, 'monthGlance'),
          rtl: isRtlCourseLang(lang),
          footer: 'The Muslim Man',
          headers: ['', for (var c = 0; c < 6; c++) t(lang, 'monthSunrise')],
          rows: rows,
          highlight: 6,
        );
        tester.view.physicalSize = const Size(800, 915);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: SingleChildScrollView(child: page)),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$lang ${theme.id}');
        final size = tester.getSize(find.byType(MonthExportPage));
        expect(size.width, 760, reason: lang);
        // 31 rows are all in the page, not just what fits a phone screen.
        expect(
          size.height,
          greaterThan(915),
          reason: '$lang height ${size.height}',
        );
      }
    });

    testWidgets('the whole month is captured, not just what is on screen', (
      tester,
    ) async {
      for (final lang in ['en', 'ar']) {
        AppColors.applyTheme(kAppThemeOptions.first);
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        late BuildContext captured;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                captured = context;
                return const SizedBox();
              },
            ),
          ),
        );
        final page = MonthExportPage(
          title: monthYearText(lang, DateTime(2026, 12)),
          subtitle: t(lang, 'monthGlance'),
          rtl: isRtlCourseLang(lang),
          footer: 'The Muslim Man',
          headers: ['', for (var c = 0; c < 6; c++) t(lang, 'monthSunrise')],
          rows: [
            for (var d = 1; d <= 31; d++)
              [
                nativeDigits(lang, '$d'),
                for (var c = 0; c < 6; c++)
                  clockText(lang, DateTime(2026, 12, d, 5 + c, 7)),
              ],
          ],
        );
        await tester.runAsync(() async {
          final png = await ScreenshotController().captureFromLongWidget(
            page,
            context: captured,
            pixelRatio: 2.5,
            delay: const Duration(milliseconds: 50),
          );
          final codec = await ui.instantiateImageCodec(png);
          final frame = await codec.getNextFrame();
          // 760 logical pixels wide at 2.5x, and far taller than the phone.
          expect(frame.image.width, 1900, reason: lang);
          expect(frame.image.height, greaterThan(915 * 2.5), reason: lang);
          frame.image.dispose();
        });
      }
    });

    testWidgets('a month PDF is built from the picture', (tester) async {
      await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawRect(
          const Rect.fromLTWH(0, 0, 40, 90),
          Paint()..color = const Color(0xFF123456),
        );
        final image = await recorder.endRecording().toImage(40, 90);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final png = data!.buffer.asUint8List();
        final pdf = await monthPdfBytes(png);
        expect(pdf.take(4).toList(), [0x25, 0x50, 0x44, 0x46]);
      });
    });
  });
}
