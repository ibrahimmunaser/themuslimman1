import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/features/salah/models/scheduled_reminder.dart';
import 'package:seerah_app/features/salah/models/voluntary_prayer_times.dart';
import 'package:seerah_app/features/salah/repositories/prayer_settings_repository.dart';
import 'package:seerah_app/features/salah/services/local_notification_service.dart';
import 'package:seerah_app/features/salah/services/prayer_scheduler_service.dart';
import 'package:seerah_app/features/salah/services/prayer_time_service.dart';
import 'package:seerah_app/features/salah/services/timezone_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class _FakeScheduler implements NotificationScheduler {
  _FakeScheduler(this.pending);

  final List<int> pending;
  final cancelled = <int>[];

  @override
  Future<void> cancel(int id) async => cancelled.add(id);

  @override
  Future<List<int>> pendingIds() async => pending;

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
  }) async => const PrimaryReminderOutcome.notification();

  @override
  Future<void> scheduleFollowUpReminder({
    required int id,
    required SalahPrayer prayer,
    required tz.TZDateTime scheduledAt,
    required bool callStyle,
    bool audible = true,
    bool vibrate = false,
    DateTime? visibleUntil,
  }) async {}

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
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TimezoneService.ensureInitialized();

  test('a reschedule clears alarms the saved list no longer names', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = PrayerSettingsRepository(
      await SharedPreferences.getInstance(),
    );
    const snoozeId = 42;
    const orphanId = 999;
    await repo.saveScheduledReminders([
      ScheduledReminder(
        notificationId: snoozeId,
        prayer: SalahPrayer.asr,
        // After the test clock (2026-01-15 12:00 UTC).
        scheduledAtMillis: DateTime.utc(2026, 1, 15, 13).millisecondsSinceEpoch,
        kind: ReminderKind.snooze,
      ),
    ]);
    final fake = _FakeScheduler([snoozeId, orphanId]);
    final service = PrayerSchedulerService(
      prayerTimeService: PrayerTimeService(),
      notificationScheduler: fake,
      repository: repo,
      policy: const SchedulingPolicy.android(),
      now: () => DateTime.utc(2026, 1, 15, 12),
    );

    await service.rescheduleAll(
      const PrayerSettings(
        latitude: 42.3314,
        longitude: -83.0458,
        timezone: 'America/Detroit',
      ),
    );

    expect(fake.cancelled, contains(orphanId));
    expect(fake.cancelled, isNot(contains(snoozeId)));
  });

  test('a reminder leaves the shade when the next prayer begins', () {
    final service = PrayerTimeService();
    const settings = PrayerSettings(
      latitude: 42.3314,
      longitude: -83.0458,
      timezone: 'America/Detroit',
    );
    final days = service.calculateRange(
      settings,
      from: DateTime(2026, 12, 8),
      days: 2,
    );
    final clear = shadeClearTimes(service, settings, days);
    final today = days.first;
    final fajr = today.timeFor(SalahPrayer.fajr);
    final dhuhr = today.timeFor(SalahPrayer.dhuhr);
    final asr = today.timeFor(SalahPrayer.asr);
    final maghrib = today.timeFor(SalahPrayer.maghrib);
    final isha = today.timeFor(SalahPrayer.isha);
    final duha = service.duhaFor(settings, today)!.start;
    final qiyam = service.qiyamForNight(settings, today.date)!.start;
    final nextFajr = days[1].timeFor(SalahPrayer.fajr);

    expect(shadeVisibleUntil(clear, fajr), duha);
    expect(shadeVisibleUntil(clear, duha), dhuhr);
    expect(shadeVisibleUntil(clear, dhuhr), asr);
    expect(shadeVisibleUntil(clear, asr), maghrib);
    expect(shadeVisibleUntil(clear, maghrib), isha);
    expect(shadeVisibleUntil(clear, isha), qiyam);
    expect(shadeVisibleUntil(clear, qiyam), nextFajr);
    // A follow-up during Fajr still leaves when Duha begins.
    expect(
      shadeVisibleUntil(clear, fajr.add(const Duration(minutes: 20))),
      duha,
    );
  });
}
