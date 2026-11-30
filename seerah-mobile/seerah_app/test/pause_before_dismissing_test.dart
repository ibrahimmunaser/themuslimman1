import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/models/prayer_alert_mode.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';

void main() {
  test('pause before dismissing is off unless the user turned it on', () {
    expect(const PrayerSettings().pauseBeforeDismissing, isFalse);

    final stored = PrayerSettings.fromJson(const {'callScreenEnabled': true});
    expect(stored.pauseBeforeDismissing, isFalse);

    final saved = PrayerSettings.fromJson(
      const PrayerSettings().copyWith(pauseBeforeDismissing: true).toJson(),
    );
    expect(saved.pauseBeforeDismissing, isTrue);
    expect(saved.callScreenEnabled, isTrue);
  });

  test('old switches are copied onto the rows once', () {
    final legacy = const PrayerSettings(
      callScreenEnabled: false,
      athanEnabled: false,
      duhaReminderEnabled: true,
    );
    final migrated = legacy.migrateAlerts();
    expect(migrated.alertsMigrated, isTrue);
    expect(migrated.alertFor('fajr'), PrayerAlertMode.beep);
    expect(migrated.alertFor('duha'), PrayerAlertMode.beep);
    expect(migrated.alertFor('qiyam'), PrayerAlertMode.silent);
    // A row already chosen is kept.
    final kept = legacy
        .copyWith(
          prayerAlerts: const {'asr': PrayerAlertMode.silent},
        )
        .migrateAlerts();
    expect(kept.alertFor('asr'), PrayerAlertMode.silent);
    expect(kept.migrateAlerts().alertFor('fajr'), PrayerAlertMode.beep);
  });

  test('each symbol says what it does', () {
    expect(PrayerAlertMode.silent.summary, 'Silent');
    expect(PrayerAlertMode.beep.summary, 'Beep');
    expect(PrayerAlertMode.athan.summary, 'Adhan');
    expect(PrayerAlertMode.fullScreenSilent.summary, 'Call Screen');
    expect(
      PrayerAlertMode.fullScreenVibrate.summary,
      'Call Screen + Vibration',
    );
    expect(
      PrayerAlertMode.fullScreenAthan.summary,
      'Call Screen + Vibration + Adhan',
    );
  });
}
