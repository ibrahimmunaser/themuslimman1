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
  _FakeScheduler(
    this.pending, {
    this.failRefresh = false,
    this.failFollowUps = false,
  });

  final List<int> pending;
  final bool failRefresh;
  final bool failFollowUps;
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
  }) async {
    if (failFollowUps) throw StateError('follow-up failed');
  }

  @override
  Future<void> scheduleRefreshReminder({
    required int id,
    required tz.TZDateTime scheduledAt,
  }) async {
    // What a release phone did: the beep sound resource had been stripped.
    if (failRefresh) throw StateError('invalid_sound: seerah_beep');
  }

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

  // Settings > Today > "Next reminder" read "None scheduled" on a phone in
  // Michigan even though the alarms were set.
  for (final tzName in ['America/Detroit', 'Europe/London', 'Asia/Jakarta']) {
    test('next reminder is found after a reschedule ($tzName)', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = PrayerSettingsRepository(
        await SharedPreferences.getInstance(),
      );
      final service = PrayerSchedulerService(
        prayerTimeService: PrayerTimeService(),
        notificationScheduler: _FakeScheduler(const []),
        repository: repo,
        policy: const SchedulingPolicy.android(),
        now: () => DateTime.utc(2026, 12, 9, 6, 51),
      );
      await service.rescheduleAll(
        PrayerSettings(
          latitude: 42.3314,
          longitude: -83.0458,
          timezone: tzName,
        ),
      );
      expect(repo.loadScheduledReminders(), isNotEmpty);
      expect(service.nextScheduledReminder(), isNotNull);
    });
  }

  // On a release phone the optional safety-net reminder threw, the exception
  // skipped the save, and Settings read "None scheduled" while the alarms
  // were set. An optional reminder failing must not lose the schedule.
  for (final (label, refresh, followUps) in [
    ('the refresh reminder fails', true, false),
    ('follow-up reminders fail', false, true),
  ]) {
    test('the schedule is still saved when $label', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = PrayerSettingsRepository(
        await SharedPreferences.getInstance(),
      );
      final service = PrayerSchedulerService(
        prayerTimeService: PrayerTimeService(),
        notificationScheduler: _FakeScheduler(
          const [],
          failRefresh: refresh,
          failFollowUps: followUps,
        ),
        repository: repo,
        policy: const SchedulingPolicy.android(),
        now: () => DateTime.utc(2026, 12, 9, 6, 51),
      );
      await service.rescheduleAll(
        PrayerSettings(
          latitude: 42.3314,
          longitude: -83.0458,
          timezone: 'America/Detroit',
        ),
      );
      expect(service.nextScheduledReminder(), isNotNull);
      final kinds = repo.loadScheduledReminders().map((r) => r.kind).toSet();
      expect(kinds, contains(ReminderKind.prayer));
      if (refresh) expect(kinds, isNot(contains(ReminderKind.refresh)));
      if (followUps) expect(kinds, isNot(contains(ReminderKind.followUp)));
    });
  }
}
