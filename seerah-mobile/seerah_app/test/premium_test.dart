import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/constants/app_constants.dart';
import 'package:seerah_app/core/premium/premium_gate.dart';
import 'package:seerah_app/core/premium/premium_strings.dart';
import 'package:seerah_app/features/salah/models/dua.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/features/salah/models/scheduled_reminder.dart';
import 'package:seerah_app/features/salah/models/voluntary_prayer_times.dart';
import 'package:seerah_app/features/salah/repositories/prayer_settings_repository.dart';
import 'package:seerah_app/features/salah/services/local_notification_service.dart';
import 'package:seerah_app/features/salah/services/notification_budget.dart';
import 'package:seerah_app/features/salah/services/prayer_scheduler_service.dart';
import 'package:seerah_app/features/salah/services/prayer_time_service.dart';
import 'package:seerah_app/features/salah/services/timezone_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class _FakeScheduler implements NotificationScheduler {
  final voluntary = <int>[];
  final myself = <int>[];
  final primaries = <int>[];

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
    primaries.add(id);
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
  }) async {
    voluntary.add(id);
  }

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
  }) async {
    myself.add(id);
  }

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

Future<(PrayerSchedulerService, _FakeScheduler)> _build({
  required bool hasAccess,
}) async {
  // Premium (the App Guard / reminders bundle) is tracked separately from
  // Seerah course access now that Monthly/Yearly/Lifetime each grant the
  // whole bundle independently of `hasAccess` — see premiumFromPrefs.
  SharedPreferences.setMockInitialValues({
    AppConstants.keyHasAccess: hasAccess,
    AppConstants.keyHasPremium: hasAccess,
  });
  final repo = PrayerSettingsRepository(await SharedPreferences.getInstance());
  final fake = _FakeScheduler();
  final service = PrayerSchedulerService(
    prayerTimeService: PrayerTimeService(),
    notificationScheduler: fake,
    repository: repo,
    policy: const SchedulingPolicy.android(),
    now: () => DateTime.utc(2026, 1, 15, 12),
  );
  return (service, fake);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TimezoneService.ensureInitialized();

  setUp(() => PremiumConfig.enforced = true);
  tearDown(() => PremiumConfig.enforced = false);

  group('who has Premium', () {
    test('only people with Premium, once the paywall is on', () async {
      SharedPreferences.setMockInitialValues({});
      expect(premiumFromPrefs(await SharedPreferences.getInstance()), isFalse);
      // Seerah course access alone (hasAccess) no longer implies Premium —
      // Monthly, Yearly and legacy Lifetime are the only doors into the
      // Premium bundle now.
      SharedPreferences.setMockInitialValues({AppConstants.keyHasAccess: true});
      expect(premiumFromPrefs(await SharedPreferences.getInstance()), isFalse);
      SharedPreferences.setMockInitialValues({AppConstants.keyHasPremium: true});
      expect(premiumFromPrefs(await SharedPreferences.getInstance()), isTrue);
      SharedPreferences.setMockInitialValues({
        AppConstants.keyIsLifetimePremium: true,
      });
      expect(premiumFromPrefs(await SharedPreferences.getInstance()), isTrue);
    });

    test('everyone while the paywall is off', () async {
      PremiumConfig.enforced = false;
      SharedPreferences.setMockInitialValues({});
      expect(premiumFromPrefs(await SharedPreferences.getInstance()), isTrue);
    });
  });

  group('reminders', () {
    test('Duha and Qiyam notifications need Premium', () async {
      final (free, freeFake) = await _build(hasAccess: false);
      await free.rescheduleAll(_nyc.copyWith(qiyamReminderEnabled: true));
      expect(freeFake.voluntary, isEmpty);
      // The five prayers are never held back.
      expect(freeFake.primaries, isNotEmpty);

      final (paid, paidFake) = await _build(hasAccess: true);
      await paid.rescheduleAll(_nyc.copyWith(qiyamReminderEnabled: true));
      expect(paidFake.voluntary, isNotEmpty);
    });

    test('du\'a for yourself reminders need Premium', () async {
      final on = _nyc.copyWith(
        notificationsEnabled: true,
        myselfReminderEnabled: true,
        myselfTimes: [DuaTime.clock(21 * 60)],
      );
      final (free, freeFake) = await _build(hasAccess: false);
      await free.rescheduleAll(on);
      expect(freeFake.myself, isEmpty);

      final (paid, paidFake) = await _build(hasAccess: true);
      await paid.rescheduleAll(on);
      expect(paidFake.myself, isNotEmpty);
    });
  });

  group('the Premium sheet', () {
    testWidgets('names the locked feature and says no', (tester) async {
      SharedPreferences.setMockInitialValues({});
      bool? allowed;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [isPremiumProvider.overrideWithValue(false)],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () async => allowed = await ensurePremium(
                    context,
                    PremiumFeature.appGuard,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Pause distracting apps at prayer time'), findsOneWidget);
      expect(
        find.text(
          'Choose which apps to pause at prayer time. '
          'App Guard is included with Premium.',
        ),
        findsOneWidget,
      );
      expect(find.text('View Premium plans'), findsOneWidget);
      expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
      expect(find.textContaining('Duha and Qiyam reminders'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('premium-sheet-later')));
      await tester.pumpAndSettle();
      expect(allowed, isFalse);
    });

    testWidgets('hugs its content above a tall system inset', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  padding: const EdgeInsets.only(bottom: 96),
                  viewPadding: const EdgeInsets.only(bottom: 96),
                ),
                child: const Scaffold(
                  body: Align(
                    alignment: Alignment.bottomCenter,
                    child: PremiumSheet(
                      feature: PremiumFeature.appGuard,
                      lang: 'en',
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
      final sheet = tester.getRect(find.byType(PremiumSheet));
      final later = tester.getRect(
        find.byKey(const ValueKey('premium-sheet-later')),
      );
      expect(sheet.bottom - later.bottom, lessThan(20));
    });

    testWidgets('lets Premium people straight through', (tester) async {
      SharedPreferences.setMockInitialValues({});
      bool? allowed;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [isPremiumProvider.overrideWithValue(true)],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () async => allowed = await ensurePremium(
                    context,
                    PremiumFeature.lovedOnes,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(allowed, isTrue);
      expect(find.byKey(const ValueKey('premium-sheet-title')), findsNothing);
    });
  });

  group('words', () {
    const langs = [
      'en', 'ar', 'fr', 'id', 'ms', 'zh', 'ru', 'sw', 'es', 'de', 'tr', 'hi',
      'ur', 'bn', 'fa', //
    ];

    test('every feature has its line in all 15 languages', () {
      for (final feature in PremiumFeature.values) {
        for (final lang in langs) {
          expect(
            premiumStringLanguages(feature.name),
            contains(lang),
            reason: '${feature.name} / $lang',
          );
        }
      }
      for (final key in premiumStringKeys) {
        for (final lang in langs) {
          expect(
            premiumStringLanguages(key),
            contains(lang),
            reason: '$key / $lang',
          );
        }
      }
    });

    test('non-Latin languages are not left in English', () {
      for (final lang in ['ar', 'zh', 'ru', 'hi', 'ur', 'bn', 'fa']) {
        for (final key in premiumStringKeys) {
          expect(
            premiumT(lang, key),
            isNot(premiumT('en', key)),
            reason: '$key / $lang',
          );
        }
      }
    });
  });
}
