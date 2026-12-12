import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/models/prayer_response.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/features/salah/models/scheduled_reminder.dart';
import 'package:seerah_app/features/salah/models/voluntary_prayer_times.dart';
import 'package:seerah_app/features/salah/repositories/prayer_settings_repository.dart';
import 'package:seerah_app/features/salah/services/local_notification_service.dart';
import 'package:seerah_app/features/salah/services/prayer_scheduler_service.dart';
import 'package:seerah_app/features/salah/services/prayer_time_service.dart';
import 'package:seerah_app/features/salah/services/timezone_service.dart';
import 'package:seerah_app/features/salah/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

/// Records the alerts a reschedule would hand to the phone.
class _FakeScheduler implements NotificationScheduler {
  final primaries = <({SalahPrayer prayer, DateTime at, bool callStyle})>[];
  final followUps = <({SalahPrayer prayer, DateTime at, bool callStyle})>[];

  @override
  Future<PrimaryReminderOutcome> schedulePrayerReminder({
    required int id,
    required SalahPrayer prayer,
    required tz.TZDateTime scheduledAt,
    required bool callStyle,
    bool audible = true,
    bool vibrate = false,
    bool playsAthan = false,
    DateTime? visibleUntil,
  }) async {
    primaries.add((prayer: prayer, at: scheduledAt, callStyle: callStyle));
    return const PrimaryReminderOutcome.notification();
  }

  @override
  Future<void> scheduleFollowUpReminder({
    required int id,
    required SalahPrayer prayer,
    required tz.TZDateTime scheduledAt,
    required bool callStyle,
    bool audible = true,
    bool vibrate = false,
    DateTime? visibleUntil,
  }) async {
    followUps.add((prayer: prayer, at: scheduledAt, callStyle: callStyle));
  }

  @override
  Future<void> scheduleRefreshReminder({
    required int id,
    required tz.TZDateTime scheduledAt,
  }) async {}

  @override
  Future<void> scheduleVoluntaryReminder({
    required int id,
    required VoluntaryPrayer prayer,
    required tz.TZDateTime scheduledAt,
    bool callStyle = false,
    bool audible = true,
    bool vibrate = false,
    DateTime? visibleUntil,
  }) async {}

  @override
  Future<void> scheduleDuaReminder({
    required int id,
    required tz.TZDateTime scheduledAt,
    required String title,
    required String body,
    String? personId,
    bool fullScreen = false,
  }) async {}

  @override
  Future<void> scheduleMyselfReminder({
    required int id,
    required tz.TZDateTime scheduledAt,
    required String title,
    required String body,
    bool fullScreen = false,
  }) async {}

  @override
  Future<void> scheduleIndividualDuaReminder({
    required int id,
    required tz.TZDateTime scheduledAt,
    required String title,
    required String body,
    required String topicId,
    bool fullScreen = false,
  }) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<List<int>> pendingIds() async => const [];
}

const _nyc = PrayerSettings(
  latitude: 40.7128,
  longitude: -74.0060,
  timezone: 'America/New_York',
  locationLabel: 'New York',
);

const _dearborn = PrayerSettings(
  latitude: 42.3223,
  longitude: -83.1763,
  timezone: 'America/Detroit',
  locationLabel: 'Dearborn',
);

Future<(PrayerSchedulerService, _FakeScheduler, PrayerSettingsRepository)>
_build(PrayerSettings settings, DateTime now) async {
  SharedPreferences.setMockInitialValues({});
  final repo = PrayerSettingsRepository(await SharedPreferences.getInstance());
  final fake = _FakeScheduler();
  final service = PrayerSchedulerService(
    prayerTimeService: PrayerTimeService(),
    notificationScheduler: fake,
    repository: repo,
    policy: const SchedulingPolicy.android(),
    now: () => now,
  );
  return (service, fake, repo);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TimezoneService.ensureInitialized();

  test('the call is scheduled at the calculated prayer time', () async {
    final now = DateTime.utc(2026, 6, 15, 10);
    final (service, fake, _) = await _build(_dearborn, now);
    final scheduled = await service.rescheduleAll(_dearborn);
    final times = PrayerTimeService().calculateRange(
      _dearborn,
      from: tz.TZDateTime.from(now, tz.getLocation('America/Detroit')),
      days: 7,
    );
    final calculated = [
      for (final day in times)
        for (final entry in day.orderedEntries) entry.value,
    ];

    expect(fake.primaries, isNotEmpty);
    for (final primary in fake.primaries) {
      final match = calculated.any(
        (time) =>
            time.millisecondsSinceEpoch == primary.at.millisecondsSinceEpoch,
      );
      expect(match, isTrue, reason: '${primary.prayer} at ${primary.at}');
      expect(primary.callStyle, isTrue);
    }

    for (final followUp in fake.followUps) {
      final prayerAt = followUp.at.subtract(
        PrayerSchedulerService.followUpDelay,
      );
      final hasPrayer = calculated.any(
        (time) =>
            time.millisecondsSinceEpoch == prayerAt.millisecondsSinceEpoch,
      );
      expect(hasPrayer, isTrue, reason: '${followUp.prayer} follow-up');
      expect(followUp.callStyle, isTrue);
      expect(
        scheduled.any(
          (r) => r.kind == ReminderKind.followUp && r.prayer == followUp.prayer,
        ),
        isTrue,
      );
    }
  });

  test('the foreground call waits two seconds after the calculated time', () {
    final prayerAt = DateTime(2026, 6, 15, 13, 12);
    expect(
      AppController.prayerWatchDelay(
        prayerAt: prayerAt,
        now: DateTime(2026, 6, 15, 13, 11, 58),
      ),
      const Duration(seconds: 4),
    );
    expect(
      AppController.prayerWatchDelay(prayerAt: prayerAt, now: prayerAt),
      const Duration(seconds: 2),
    );
    expect(
      AppController.prayerWatchDelay(
        prayerAt: prayerAt,
        now: prayerAt.add(const Duration(seconds: 5)),
      ).isNegative,
      isTrue,
    );
  });

  test('answering a prayer keeps a reschedule from calling it again', () async {
    final now = DateTime.utc(2026, 1, 15, 12);
    final (service, fake, repo) = await _build(_nyc, now);
    await service.rescheduleAll(_nyc);
    final before = fake.followUps
        .where((f) => f.prayer == SalahPrayer.dhuhr)
        .length;
    expect(before, greaterThan(0));

    final location = tz.getLocation('America/New_York');
    final day = PrayerTimeService().calculateForDate(
      _nyc,
      tz.TZDateTime.from(now, location),
    );
    await repo.savePrayerResponse(
      day.timeFor(SalahPrayer.dhuhr),
      SalahPrayer.dhuhr,
      PrayerResponseState.answered,
      DateTime.now(),
    );

    for (var i = 0; i < 5; i++) {
      fake.followUps.clear();
      await service.rescheduleAll(_nyc);
      expect(
        fake.followUps.where(
          (f) => f.prayer == SalahPrayer.dhuhr && f.at.day == 15,
        ),
        isEmpty,
        reason: 'reschedule $i',
      );
      expect(
        fake.followUps.where(
          (f) => f.prayer == SalahPrayer.dhuhr && f.at.day == 16,
        ),
        isNotEmpty,
        reason: 'tomorrow is a new call',
      );
    }
  });

  test(
    'declining or completing a prayer also blocks its follow-up call',
    () async {
      final now = DateTime.utc(2026, 1, 15, 12);
      final (service, fake, repo) = await _build(_nyc, now);
      final location = tz.getLocation('America/New_York');
      final day = PrayerTimeService().calculateForDate(
        _nyc,
        tz.TZDateTime.from(now, location),
      );

      await repo.savePrayerResponse(
        day.timeFor(SalahPrayer.asr),
        SalahPrayer.asr,
        PrayerResponseState.declined,
        DateTime.now(),
      );
      await repo.savePrayerCompletion(
        day.timeFor(SalahPrayer.maghrib),
        SalahPrayer.maghrib,
      );
      await service.rescheduleAll(_nyc);

      expect(
        fake.followUps.where(
          (f) => f.prayer == SalahPrayer.asr && f.at.day == 15,
        ),
        isEmpty,
      );
      expect(
        fake.followUps.where(
          (f) => f.prayer == SalahPrayer.maghrib && f.at.day == 15,
        ),
        isEmpty,
      );
      expect(
        fake.followUps.where(
          (f) => f.prayer == SalahPrayer.isha && f.at.day == 15,
        ),
        isNotEmpty,
      );
    },
  );
}
