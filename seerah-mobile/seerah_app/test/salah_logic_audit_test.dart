// QA audit: logic behind the Salah page and Salah Settings, without UI.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:seerah_app/features/salah/models/prayer_alert_mode.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/features/salah/services/prayer_time_service.dart';
import 'package:seerah_app/features/salah/services/timezone_service.dart';
import 'package:seerah_app/features/salah/utils/formatting.dart';
import 'package:seerah_app/l10n/salah_phrases.dart';

const _langs = [
  'ar', 'fr', 'es', 'de', 'tr', 'ur', 'id', 'ms', 'hi', 'bn', 'fa', 'ru', //
  'zh', 'sw',
];

PrayerSettings _place(
  double lat,
  double lng,
  String zone, {
  CalculationMethodOption method = CalculationMethodOption.muslimWorldLeague,
  AsrMethod asr = AsrMethod.standard,
  Map<SalahPrayer, int> adjustments = const {},
  HighLatitudeRuleOption high = HighLatitudeRuleOption.middleOfTheNight,
}) => PrayerSettings(
  latitude: lat,
  longitude: lng,
  timezone: zone,
  calculationMethod: method,
  asrMethod: asr,
  manualAdjustments: adjustments,
  highLatitudeRule: high,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TimezoneService.ensureInitialized();
  setUpAll(() async => initializeDateFormatting());

  group('prayer alert symbol (tap cycles)', () {
    test('cycle has six modes and wraps to the start', () {
      expect(PrayerAlertMode.cycle.length, 6);
      var m = PrayerAlertMode.silent;
      final seen = <PrayerAlertMode>[];
      for (var i = 0; i < 6; i++) {
        seen.add(m);
        m = m.next;
      }
      expect(m, PrayerAlertMode.silent);
      expect(seen.toSet().length, 6);
    });

    test('withCycledAlert changes only the tapped row', () {
      var s = const PrayerSettings().migrateAlerts();
      final before = {
        for (final k in PrayerSettings.alertKeys) k: s.alertFor(k),
      };
      s = s.withCycledAlert('asr');
      for (final k in PrayerSettings.alertKeys) {
        if (k == 'asr') {
          expect(s.alertFor(k), before[k]!.next);
        } else {
          expect(s.alertFor(k), before[k], reason: k);
        }
      }
    });

    test('six taps on any row return it to where it started', () {
      var s = const PrayerSettings().migrateAlerts();
      for (final k in PrayerSettings.alertKeys) {
        final start = s.alertFor(k);
        var t = s;
        for (var i = 0; i < 6; i++) {
          t = t.withCycledAlert(k);
        }
        expect(t.alertFor(k), start, reason: k);
      }
    });

    test('alert flags are consistent with the label/summary shown', () {
      for (final m in PrayerAlertMode.cycle) {
        expect(m.label, isNotEmpty);
        expect(m.summary, isNotEmpty);
        expect(
          m.usesFullScreen,
          m.summary.contains('Call Screen'),
          reason: '${m.name} summary',
        );
        expect(
          m.playsAthan,
          m.summary.contains('Adhan'),
          reason: '${m.name} summary',
        );
        expect(
          m.vibrates,
          m.summary.contains('Vibration'),
          reason: '${m.name} summary',
        );
        // Only Beep uses the notification's own sound.
        expect(m.audibleNotification, m == PrayerAlertMode.beep);
        // Adhan alone and the full-screen adhan both play the recording.
        expect(m.playsAthanOnly, m == PrayerAlertMode.athan);
      }
    });

    test(
      'every alert label and summary part translates in all 14 languages',
      () {
        // Words that are legitimately spelled the same as English.
        const sameOk = {
          'Adhan': {'fr', 'es', 'de'},
          'Vibration': {'fr', 'de'},
        };
        final untranslated = <String>[];
        for (final m in PrayerAlertMode.cycle) {
          for (final lang in _langs) {
            final texts = [m.label, ...m.summary.split(' + ')];
            for (final s in texts) {
              if (sameOk[s]?.contains(lang) ?? false) continue;
              if (translateSalah(lang, s) == s) untranslated.add('"$s" $lang');
            }
          }
        }
        expect(untranslated, isEmpty);
      },
    );

    test(
      'migrateAlerts is idempotent and keeps a row the user already set',
      () {
        final tapped = const PrayerSettings().copyWith(
          prayerAlerts: {'fajr': PrayerAlertMode.beep},
        );
        final once = tapped.migrateAlerts();
        expect(once.alertFor('fajr'), PrayerAlertMode.beep);
        expect(once.alertsMigrated, isTrue);
        expect(once.notificationsEnabled, isTrue);
        final twice = once.migrateAlerts();
        expect(identical(once, twice), isTrue);
      },
    );

    test('legacy switches map onto the new modes before migration', () {
      expect(
        const PrayerSettings().alertFor('dhuhr'),
        PrayerAlertMode.fullScreenAthan,
      );
      expect(
        const PrayerSettings(athanEnabled: false).alertFor('dhuhr'),
        PrayerAlertMode.fullScreenVibrate,
      );
      expect(
        const PrayerSettings(callScreenEnabled: false).alertFor('dhuhr'),
        PrayerAlertMode.beep,
      );
      expect(
        const PrayerSettings(notificationsEnabled: false).alertFor('dhuhr'),
        PrayerAlertMode.silent,
      );
      expect(const PrayerSettings().alertFor('duha'), PrayerAlertMode.silent);
      expect(
        const PrayerSettings(duhaReminderEnabled: true).alertFor('duha'),
        PrayerAlertMode.beep,
      );
    });
  });

  group('settings persistence', () {
    test('default settings round-trip through JSON unchanged', () {
      final a = const PrayerSettings();
      final b = PrayerSettings.fromJson(
        jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>,
      );
      expect(jsonEncode(b.toJson()), jsonEncode(a.toJson()));
    });

    test('every changed Settings control survives a save/load', () {
      final changed = const PrayerSettings().copyWith(
        latitude: 51.5,
        longitude: -0.12,
        locationLabel: 'London, UK',
        locationSource: LocationSource.manualCity,
        timezone: 'Europe/London',
        calculationMethod: CalculationMethodOption.moonsightingCommittee,
        calculationMethodChosenManually: true,
        asrMethod: AsrMethod.hanafi,
        asrMethodChosenManually: true,
        highLatitudeRule: HighLatitudeRuleOption.seventhOfTheNight,
        highLatitudeRuleChosenManually: true,
        manualAdjustments: {SalahPrayer.fajr: 3, SalahPrayer.isha: -2},
        athanSound: AthanSound.aaqibAzeez,
        hijriAdjustmentDays: -1,
        periodMode: true,
        prayerAlerts: {
          'fajr': PrayerAlertMode.athan,
          'qiyam': PrayerAlertMode.beep,
        },
        alertsMigrated: true,
      );
      final back = PrayerSettings.fromJson(
        jsonDecode(jsonEncode(changed.toJson())) as Map<String, dynamic>,
      );
      expect(back.latitude, 51.5);
      expect(back.longitude, -0.12);
      expect(back.locationLabel, 'London, UK');
      expect(back.locationSource, LocationSource.manualCity);
      expect(back.timezone, 'Europe/London');
      expect(
        back.calculationMethod,
        CalculationMethodOption.moonsightingCommittee,
      );
      expect(back.calculationMethodChosenManually, isTrue);
      expect(back.asrMethod, AsrMethod.hanafi);
      expect(back.asrMethodChosenManually, isTrue);
      expect(back.highLatitudeRule, HighLatitudeRuleOption.seventhOfTheNight);
      expect(back.highLatitudeRuleChosenManually, isTrue);
      expect(back.adjustmentFor(SalahPrayer.fajr), 3);
      expect(back.adjustmentFor(SalahPrayer.isha), -2);
      expect(back.adjustmentFor(SalahPrayer.asr), 0);
      expect(back.athanSound, AthanSound.aaqibAzeez);
      expect(back.hijriAdjustmentDays, -1);
      expect(back.periodMode, isTrue);
      expect(back.alertFor('fajr'), PrayerAlertMode.athan);
      expect(back.alertFor('qiyam'), PrayerAlertMode.beep);
      expect(back.alertsMigrated, isTrue);
    });

    test(
      'every calculation method / Asr rule / high-latitude rule name loads back',
      () {
        for (final m in CalculationMethodOption.values) {
          final s = PrayerSettings.fromJson(
            const PrayerSettings().copyWith(calculationMethod: m).toJson(),
          );
          expect(s.calculationMethod, m);
        }
        for (final a in AsrMethod.values) {
          expect(
            PrayerSettings.fromJson(
              const PrayerSettings().copyWith(asrMethod: a).toJson(),
            ).asrMethod,
            a,
          );
        }
        for (final h in HighLatitudeRuleOption.values) {
          expect(
            PrayerSettings.fromJson(
              const PrayerSettings().copyWith(highLatitudeRule: h).toJson(),
            ).highLatitudeRule,
            h,
          );
        }
      },
    );

    test('a corrupt or empty save never throws and gives sane values', () {
      final s = PrayerSettings.fromJson(const {});
      expect(s.hasLocation, isFalse);
      expect(s.hijriAdjustmentDays, 0);
      final bad = PrayerSettings.fromJson({
        'calculationMethod': 'nope',
        'asrMethod': 42,
        'athanSound': 'gone',
        'hijriAdjustmentDays': 99,
        'locationSource': null,
        'prayerAlerts': {'fajr': 'bogus', 'asr': 'beep'},
      });
      expect(
        bad.hijriAdjustmentDays,
        2,
        reason: 'clamped to the +2 the stepper allows',
      );
      expect(
        bad.athanSound,
        AthanSound.cambridge,
        reason: 'unknown sound falls back to the default',
      );
      expect(bad.alertFor('asr'), PrayerAlertMode.beep);
    });

    test(
      'Period mode toggle changes nothing else (the copy keeps every other setting)',
      () {
        final base = const PrayerSettings().copyWith(
          latitude: 1,
          longitude: 2,
          timezone: 'Asia/Jakarta',
          hijriAdjustmentDays: 1,
          prayerAlerts: {'fajr': PrayerAlertMode.athan},
        );
        final on = base.copyWith(periodMode: true);
        final off = on.copyWith(periodMode: false);
        expect(jsonEncode(off.toJson()), jsonEncode(base.toJson()));
      },
    );

    test(
      'copyWith can not clear a value back to null (documented limitation)',
      () {
        // A saved place label can only be replaced, never cleared.
        final s = const PrayerSettings().copyWith(locationLabel: 'X');
        expect(s.copyWith(locationLabel: null).locationLabel, 'X');
      },
    );
  });

  group('prayer time calculation', () {
    final svc = PrayerTimeService();
    final day = DateTime(2026, 12, 8);

    test(
      'five prayers are strictly ordered for every method at five cities',
      () {
        final cities = <(String, double, double, String)>[
          ('Makkah', 21.4225, 39.8262, 'Asia/Riyadh'),
          ('Jakarta', -6.2, 106.8, 'Asia/Jakarta'),
          ('London', 51.5074, -0.1278, 'Europe/London'),
          ('Istanbul', 41.0082, 28.9784, 'Europe/Istanbul'),
          ('Toronto', 43.65, -79.38, 'America/Toronto'),
        ];
        for (final city in cities) {
          for (final m in CalculationMethodOption.values) {
            final t = svc.calculateForDate(
              _place(city.$2, city.$3, city.$4, method: m),
              day,
            );
            final e = t.orderedEntries.map((x) => x.value).toList();
            for (var i = 1; i < e.length; i++) {
              expect(
                e[i].isAfter(e[i - 1]),
                isTrue,
                reason: '${city.$1} ${m.name} #$i',
              );
            }
          }
        }
      },
    );

    test(
      'a manual adjustment moves only that prayer, by exactly that many minutes',
      () {
        final base = svc.calculateForDate(
          _place(21.4225, 39.8262, 'Asia/Riyadh'),
          day,
        );
        for (final p in SalahPrayer.values) {
          for (final delta in [-60, -1, 1, 5, 60]) {
            final adj = svc.calculateForDate(
              _place(21.4225, 39.8262, 'Asia/Riyadh', adjustments: {p: delta}),
              day,
            );
            for (final q in SalahPrayer.values) {
              final diff = adj.timeFor(q).difference(base.timeFor(q)).inMinutes;
              expect(
                diff,
                q == p ? delta : 0,
                reason: '${p.name} $delta on ${q.name}',
              );
            }
          }
        }
      },
    );

    test('Hanafi Asr is later than the standard Asr', () {
      final std = svc.calculateForDate(_place(21.4, 39.8, 'Asia/Riyadh'), day);
      final han = svc.calculateForDate(
        _place(21.4, 39.8, 'Asia/Riyadh', asr: AsrMethod.hanafi),
        day,
      );
      expect(
        han.timeFor(SalahPrayer.asr).isAfter(std.timeFor(SalahPrayer.asr)),
        isTrue,
      );
      expect(han.timeFor(SalahPrayer.dhuhr), std.timeFor(SalahPrayer.dhuhr));
    });

    test(
      'midnight-sun day at Tromso still gives an ordered, in-window day',
      () {
        for (final rule in HighLatitudeRuleOption.values) {
          final t = svc.calculateForDate(
            _place(69.65, 18.96, 'Europe/Oslo', high: rule),
            DateTime(2026, 6, 21),
          );
          final e = t.orderedEntries.map((x) => x.value).toList();
          for (var i = 1; i < e.length; i++) {
            expect(e[i].isAfter(e[i - 1]), isTrue, reason: '${rule.name} #$i');
          }
        }
      },
    );

    test('DST change days (New York) keep five ordered local times', () {
      for (final d in [DateTime(2026, 3, 8), DateTime(2026, 11, 1)]) {
        final t = svc.calculateForDate(
          _place(40.7128, -74.006, 'America/New_York'),
          d,
        );
        final e = t.orderedEntries.map((x) => x.value).toList();
        for (var i = 1; i < e.length; i++) {
          expect(e[i].isAfter(e[i - 1]), isTrue, reason: '$d #$i');
        }
        // Local clock time for Dhuhr is around 12:00-13:30 both sides of DST.
        expect(e[1].hour, inInclusiveRange(11, 13));
      }
    });

    test(
      'next prayer after Isha is tomorrow\'s Fajr; previous before Fajr is Isha',
      () {
        final s = _place(21.4225, 39.8262, 'Asia/Riyadh');
        final today = svc.calculateForDate(s, day);
        final lateNight = today
            .timeFor(SalahPrayer.isha)
            .add(const Duration(minutes: 30));
        final next = svc.nextPrayer(s, now: lateNight)!;
        expect(next.key, SalahPrayer.fajr);
        expect(next.value.day, day.day + 1);
        final before = svc.previousPrayer(
          s,
          before: today
              .timeFor(SalahPrayer.fajr)
              .subtract(const Duration(minutes: 1)),
        )!;
        expect(before.key, SalahPrayer.isha);
      },
    );

    test('exactly at a prayer time, that prayer is no longer "next"', () {
      final s = _place(21.4225, 39.8262, 'Asia/Riyadh');
      final today = svc.calculateForDate(s, day);
      final dhuhr = today.timeFor(SalahPrayer.dhuhr);
      expect(svc.nextPrayer(s, now: dhuhr)!.key, SalahPrayer.asr);
      expect(
        svc.nextPrayer(s, now: dhuhr.subtract(const Duration(seconds: 1)))!.key,
        SalahPrayer.dhuhr,
      );
    });

    test('custom angles change Fajr and Isha and nothing else', () {
      final base = svc.calculateForDate(
        _place(
          21.4225,
          39.8262,
          'Asia/Riyadh',
          method: CalculationMethodOption.custom,
        ),
        day,
      );
      final steeper = svc.calculateForDate(
        _place(
          21.4225,
          39.8262,
          'Asia/Riyadh',
          method: CalculationMethodOption.custom,
        ).copyWith(customFajrAngle: 15, customIshaAngle: 15),
        day,
      );
      expect(
        steeper
            .timeFor(SalahPrayer.fajr)
            .isAfter(base.timeFor(SalahPrayer.fajr)),
        isTrue,
      );
      expect(
        steeper
            .timeFor(SalahPrayer.isha)
            .isBefore(base.timeFor(SalahPrayer.isha)),
        isTrue,
      );
      expect(
        steeper.timeFor(SalahPrayer.dhuhr),
        base.timeFor(SalahPrayer.dhuhr),
      );
    });

    test(
      'missing location or timezone throws a clear error, not a crash later',
      () {
        expect(
          () => svc.calculateForDate(const PrayerSettings(), day),
          throwsStateError,
        );
        expect(
          () => svc.calculateForDate(
            const PrayerSettings(latitude: 1, longitude: 1),
            day,
          ),
          throwsStateError,
        );
      },
    );
  });

  group('formatting', () {
    test('countdown text', () {
      expect(formatCountdown(const Duration(hours: 2, minutes: 5)), '2h 5m');
      expect(formatCountdown(const Duration(minutes: 7, seconds: 59)), '7m');
      expect(formatCountdown(const Duration(seconds: 42)), '42s');
      expect(formatCountdown(const Duration(seconds: -1)), 'now');
    });

    test(
      'ring fraction is 1 at the previous prayer, 0 at the next, clamped between',
      () {
        final a = DateTime(2026, 1, 1, 12);
        final b = DateTime(2026, 1, 1, 15);
        expect(countdownRingFraction(now: a, previous: a, next: b), 1);
        expect(countdownRingFraction(now: b, previous: a, next: b), 0);
        expect(
          countdownRingFraction(
            now: DateTime(2026, 1, 1, 13, 30),
            previous: a,
            next: b,
          ),
          closeTo(0.5, 1e-9),
        );
        expect(
          countdownRingFraction(
            now: a.subtract(const Duration(hours: 1)),
            previous: a,
            next: b,
          ),
          1,
        );
        expect(
          countdownRingFraction(
            now: b.add(const Duration(hours: 1)),
            previous: a,
            next: b,
          ),
          0,
        );
        expect(
          countdownRingFraction(now: a, previous: b, next: a),
          0,
          reason: 'inverted window must not divide by zero',
        );
      },
    );
  });

  group('dynamic Salah strings in all 14 languages', () {
    const dynamic = <String>[
      'Did you complete Fajr?',
      'in 1h 14m',
      'in 42s',
      'Qibla is 56° NE of true North',
      '10832 km to the Kaaba, Makkah',
      '6:33 PM',
      '3 Jumada Al-Thani 1448 AH  •  Fri, Nov 13',
      'Adhan 1 — used when a prayer is set to adhan',
      '3 apps guarded',
      '1 app guarded',
      'No apps chosen yet',
      'We will remind you again in 10 minutes, in shaa Allah.',
      'Dhuhr time is still open.',
      'Return for Asr.',
      'Fajr has entered',
    ];

    for (final text in dynamic) {
      test('"$text" is localized everywhere', () {
        for (final lang in _langs) {
          final out = translateSalah(lang, text);
          expect(out, isNot(text), reason: '$lang left it in English');
          expect(out, isNotEmpty);
          expect(
            out.contains('{'),
            isFalse,
            reason: '$lang left a placeholder: $out',
          );
        }
      });
    }

    test('the battery-guidance line with a manufacturer name is localized', () {
      const text =
          'samsung devices may silence scheduled reminders to save battery. '
          'Look for "Battery" or "Background activity" in this app\'s system '
          'settings and remove restrictions.';
      final missing = [
        for (final lang in _langs)
          if (translateSalah(lang, text) == text) lang,
      ];
      expect(missing, isEmpty, reason: 'still English in: $missing');
    });

    test(
      'the Gregorian weekday in the Home date line matches the date, also across New Year',
      () {
        // English line for 1 Jan of next year. Whatever year the phone clock is
        // in, the weekday printed in another language must be that date's.
        final y = DateTime.now().year + 1;
        final target = DateTime(y, 1, 1);
        const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final line = '5 Rajab 1448 AH  •  ${en[target.weekday - 1]}, Jan 1';
        final out = translateSalah('fr', line);
        // French abbreviation for the real weekday of that date.
        final expected = _frenchWeekday(target.weekday);
        expect(out.toLowerCase(), contains(expected), reason: out);
      },
    );
  });
}

String _frenchWeekday(int weekday) =>
    const ['lun', 'mar', 'mer', 'jeu', 'ven', 'sam', 'dim'][weekday - 1];
