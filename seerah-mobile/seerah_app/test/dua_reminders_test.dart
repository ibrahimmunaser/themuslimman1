import 'package:flutter_test/flutter_test.dart';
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
  final dua =
      <
        ({
          int id,
          DateTime at,
          String title,
          String body,
          String? personId,
          bool fullScreen,
        })
      >[];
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
  }) async {}

  @override
  Future<void> scheduleDuaReminder({
    required int id,
    required tz.TZDateTime scheduledAt,
    required String title,
    required String body,
    String? personId,
    bool fullScreen = false,
  }) async {
    dua.add((
      id: id,
      at: scheduledAt,
      title: title,
      body: body,
      personId: personId,
      fullScreen: fullScreen,
    ));
  }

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

const _mom = DuaPerson(
  id: 'mom',
  name: 'Mama',
  relation: DuaRelation.mother,
  isFemale: true,
  deceased: false,
);
const _dad = DuaPerson(
  id: 'dad',
  name: 'Baba',
  relation: DuaRelation.father,
  isFemale: false,
  deceased: true,
);

Future<(PrayerSchedulerService, _FakeScheduler)> _build(
  SchedulingPolicy policy, {
  List<DuaPerson> people = const [],
}) async {
  SharedPreferences.setMockInitialValues({});
  final repo = PrayerSettingsRepository(await SharedPreferences.getInstance());
  await repo.saveDuaPeople(people);
  final fake = _FakeScheduler();
  final service = PrayerSchedulerService(
    prayerTimeService: PrayerTimeService(),
    notificationScheduler: fake,
    repository: repo,
    policy: policy,
    // 2026-01-15 07:00 in New York.
    now: () => DateTime.utc(2026, 1, 15, 12),
  );
  return (service, fake);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TimezoneService.ensureInitialized();

  test('du\'a for yourself is off until the reminder is turned on', () async {
    final (offService, _) = await _build(const SchedulingPolicy.android());
    final off = await offService.rescheduleAll(_nyc);
    expect(off.where((r) => r.kind == ReminderKind.myself), isEmpty);

    final (onService, _) = await _build(const SchedulingPolicy.android());
    final on = await onService.rescheduleAll(
      _nyc.copyWith(myselfReminderEnabled: true),
    );
    final mine = on.where((r) => r.kind == ReminderKind.myself).toList();
    expect(mine, isNotEmpty);
    expect(mine.every((r) => r.notificationId % 20 == 18), isTrue);
    expect(on.where((r) => r.kind == ReminderKind.individual), isEmpty);
    final ids = on.map((r) => r.notificationId).toList();
    expect(ids.toSet().length, ids.length);
  });

  test(
    'an individual du\'a reminder is separate from the guided one',
    () async {
      final (service, _) = await _build(const SchedulingPolicy.android());
      final scheduled = await service.rescheduleAll(
        _nyc.copyWith(individualDuaReminderEnabled: true),
      );
      final mine = scheduled.where((r) => r.kind == ReminderKind.individual);
      expect(mine, isNotEmpty);
      expect(mine.every((r) => r.notificationId % 20 == 19), isTrue);
      expect(scheduled.where((r) => r.kind == ReminderKind.myself), isEmpty);
      final ids = scheduled.map((r) => r.notificationId).toList();
      expect(ids.toSet().length, ids.length);
    },
  );

  test('off by default: no du\'a reminders are scheduled', () async {
    final (service, fake) = await _build(const SchedulingPolicy.android());
    final scheduled = await service.rescheduleAll(_nyc);
    expect(fake.dua, isEmpty);
    expect(scheduled.where((r) => r.kind == ReminderKind.dua), isEmpty);
    expect(fake.primaries, isNotEmpty);
  });

  test(
    'period mode pauses salah reminders and keeps du\'a reminders',
    () async {
      final (service, fake) = await _build(
        const SchedulingPolicy.android(),
        people: [_mom],
      );
      final scheduled = await service.rescheduleAll(
        _nyc.copyWith(periodMode: true, duaReminderEnabled: true),
      );
      expect(fake.primaries, isEmpty);
      expect(scheduled.where((r) => r.kind == ReminderKind.prayer), isEmpty);
      expect(scheduled.where((r) => r.kind == ReminderKind.followUp), isEmpty);
      expect(scheduled.where((r) => r.kind == ReminderKind.voluntary), isEmpty);
      expect(fake.dua, isNotEmpty);
    },
  );

  test(
    'Android: one reminder per selected window per day, persisted',
    () async {
      final (service, fake) = await _build(
        const SchedulingPolicy.android(),
        people: [_mom, _dad],
      );
      final settings = _nyc.copyWith(
        duaReminderEnabled: true,
        duaAnchor: DuaAnchor.dhuhr,
        duaLeadMinutes: 40,
        duaCustomMinuteOfDay: 21 * 60,
      );
      final scheduled = await service.rescheduleAll(settings);
      final persisted = scheduled
          .where((r) => r.kind == ReminderKind.dua)
          .toList();

      // Before Dhuhr, plus 9:00 PM, across ~7 days. Today's Dhuhr offset
      // may already be past.
      expect(fake.dua.length, inInclusiveRange(12, 14));
      expect(persisted.length, fake.dua.length);

      final now = DateTime.utc(2026, 1, 15, 12);
      for (final d in fake.dua) {
        expect(d.at.isAfter(now), isTrue);
        // Slot 17 never collides with prayer/snooze/follow-up/voluntary ids.
        expect(d.id % 20, 17);
        expect(d.title, isNotEmpty);
      }
      // No duplicate ids anywhere in the persisted schedule.
      final ids = scheduled.map((r) => r.notificationId).toList();
      expect(ids.toSet().length, ids.length);
    },
  );

  test(
    'full-screen toggle is off by default and flows through when on',
    () async {
      final (service, fakeOff) = await _build(
        const SchedulingPolicy.android(),
        people: [_mom],
      );
      await service.rescheduleAll(
        _nyc.copyWith(
          duaReminderEnabled: true,
          duaWindows: [DuaWindow.morning],
        ),
      );
      expect(fakeOff.dua, isNotEmpty);
      expect(fakeOff.dua.every((d) => d.fullScreen == false), isTrue);

      final (service2, fakeOn) = await _build(
        const SchedulingPolicy.android(),
        people: [_mom],
      );
      await service2.rescheduleAll(
        _nyc.copyWith(
          duaReminderEnabled: true,
          duaWindows: [DuaWindow.morning],
          duaFullScreenEnabled: true,
        ),
      );
      expect(fakeOn.dua, isNotEmpty);
      expect(fakeOn.dua.every((d) => d.fullScreen == true), isTrue);
    },
  );

  test('people rotate and their names appear in the notification', () async {
    final (service, fake) = await _build(
      const SchedulingPolicy.android(),
      people: [_mom, _dad],
    );
    await service.rescheduleAll(
      _nyc.copyWith(
        duaReminderEnabled: true,
        duaWindows: [DuaWindow.beforeMaghrib],
      ),
    );
    final named = fake.dua.map((d) => d.personId).toSet();
    expect(named, {'mom', 'dad'});
    for (final d in fake.dua) {
      final name = d.personId == 'mom' ? 'Mother' : 'Father';
      expect(d.body, contains(name));
    }
  });

  test('no people yet: a general reminder still goes out', () async {
    final (service, fake) = await _build(const SchedulingPolicy.android());
    await service.rescheduleAll(_nyc.copyWith(duaReminderEnabled: true));
    expect(fake.dua, isNotEmpty);
    expect(fake.dua.every((d) => d.personId == null), isTrue);
  });

  test('prayer reminders off: du\'a reminders are off too', () async {
    final (service, fake) = await _build(
      const SchedulingPolicy.android(),
      people: [_mom],
    );
    final scheduled = await service.rescheduleAll(
      _nyc.copyWith(notificationsEnabled: false, duaReminderEnabled: true),
    );
    expect(fake.dua, isEmpty);
    expect(scheduled, isEmpty);
  });

  test(
    'iOS cap: du\'a is limited, cap respected, baseline primaries kept',
    () async {
      const ios = SchedulingPolicy.ios();
      final (baseService, baseFake) = await _build(ios);
      await baseService.rescheduleAll(_nyc);
      final (service, fake) = await _build(ios, people: [_mom, _dad]);
      final scheduled = await service.rescheduleAll(
        _nyc.copyWith(
          duaReminderEnabled: true,
          duaWindows: DuaWindow.values,
          duaCardSeconds: 60,
        ),
      );

      expect(fake.dua.length, lessThanOrEqualTo(ios.maxDuaReminders!));
      expect(fake.dua, isNotEmpty);
      expect(scheduled.length, lessThanOrEqualTo(ios.maxPending!));
      // The 7 guaranteed baseline days (35 primaries) are all still there.
      expect(fake.primaries.length, greaterThanOrEqualTo(35));
      expect(
        fake.primaries.length,
        lessThanOrEqualTo(baseFake.primaries.length),
      );
    },
  );

  test('settings: JSON round-trip, defaults, bad values are repaired', () {
    final s = _nyc.copyWith(
      duaReminderEnabled: true,
      duaAnchor: DuaAnchor.dhuhr,
      duaLeadMinutes: 30,
      duaCustomMinuteOfDay: 21 * 60,
      duaFullScreenEnabled: true,
      duaCardSeconds: 60,
    );
    final back = PrayerSettings.fromJson(s.toJson());
    expect(back.duaReminderEnabled, isTrue);
    expect(back.duaAnchor, DuaAnchor.dhuhr);
    expect(back.duaLeadMinutes, 30);
    expect(back.duaCustomMinuteOfDay, 21 * 60);
    expect(back.duaFullScreenEnabled, isTrue);
    expect(back.duaCardSeconds, 60);

    // Legacy JSON without the keys: off, one sensible window, 30 seconds.
    final legacy = Map<String, dynamic>.from(_nyc.toJson())
      ..remove('duaReminderEnabled')
      ..remove('duaWindows')
      ..remove('duaFullScreenEnabled')
      ..remove('duaCardSeconds');
    final old = PrayerSettings.fromJson(legacy);
    expect(old.duaReminderEnabled, isFalse);
    expect(old.duaAnchor, DuaAnchor.maghrib);
    expect(old.duaLeadMinutes, 40);
    expect(old.duaFullScreenEnabled, isFalse);
    expect(old.duaCardSeconds, 30);

    // Garbage: unknown windows dropped, odd durations fall back to 30.
    final junk = Map<String, dynamic>.from(_nyc.toJson())
      ..['duaWindows'] = ['nonsense']
      ..['duaCardSeconds'] = 45;
    final fixed = PrayerSettings.fromJson(junk);
    expect(fixed.duaAnchor, DuaAnchor.maghrib);
    expect(fixed.duaCardSeconds, 30);
  });

  test('du\'a display mode: defaults to suggested, persists, repairs junk', () {
    expect(const PrayerSettings().duaDisplayMode, DuaDisplayMode.suggested);

    final own = _nyc.copyWith(duaDisplayMode: DuaDisplayMode.ownWords);
    expect(
      PrayerSettings.fromJson(own.toJson()).duaDisplayMode,
      DuaDisplayMode.ownWords,
    );

    // Legacy JSON without the key, and unknown values: suggested.
    final legacy = Map<String, dynamic>.from(_nyc.toJson())
      ..remove('duaDisplayMode');
    expect(
      PrayerSettings.fromJson(legacy).duaDisplayMode,
      DuaDisplayMode.suggested,
    );
    final junk = Map<String, dynamic>.from(_nyc.toJson())
      ..['duaDisplayMode'] = 'nonsense';
    expect(
      PrayerSettings.fromJson(junk).duaDisplayMode,
      DuaDisplayMode.suggested,
    );
  });

  test('people persist, and the payload carries the person id', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = PrayerSettingsRepository(
      await SharedPreferences.getInstance(),
    );
    expect(repo.loadDuaPeople(), isEmpty);
    await repo.saveDuaPeople([_mom, _dad]);
    final back = repo.loadDuaPeople();
    expect(back.map((p) => p.id), ['mom', 'dad']);
    expect(back[1].deceased, isTrue);
    expect(back[0].relation, DuaRelation.mother);
    expect(back[0].displayMode, DuaDisplayMode.suggested);
    await repo.saveDuaPeople([
      _mom.copyWith(displayMode: DuaDisplayMode.ownWords),
      _dad,
    ]);
    final chosen = repo.loadDuaPeople();
    expect(chosen[0].displayMode, DuaDisplayMode.ownWords);
    expect(chosen[1].displayMode, DuaDisplayMode.suggested);

    final payload = SalahNotificationPayload(
      type: SalahNotificationPayload.typeDua,
      duaPersonId: 'dad',
    );
    final decoded = SalahNotificationPayload.decode(payload.encode())!;
    expect(decoded.type, SalahNotificationPayload.typeDua);
    expect(decoded.duaPersonId, 'dad');
    // Older payloads (no person) still decode.
    expect(
      SalahNotificationPayload.decode(
        const SalahNotificationPayload(
          type: SalahNotificationPayload.typePrayer,
          prayer: SalahPrayer.asr,
        ).encode(),
      )!.duaPersonId,
      isNull,
    );
  });

  test('du\'a wording matches the person', () {
    final deceasedMother = _mom.copyWith(deceased: true);
    final texts = duaTextsFor(deceasedMother);
    // Forgiveness du'a, personalized to "my mother" (her) + the Qur'anic
    // du'a for parents.
    expect(texts.length, 2);
    expect(texts.first.arabic, contains('أُمِّي'));
    expect(texts.first.translation, contains('my mother'));
    expect(texts.last.source, contains('17:24'));

    final livingFriend = const DuaPerson(
      id: 'f',
      name: 'Yusuf',
      relation: DuaRelation.friend,
      isFemale: false,
      deceased: false,
    );
    final friendTexts = duaTextsFor(livingFriend);
    expect(friendTexts.length, 1);
    // Composed wording (not a hadith/Qur'an citation) — no Arabic attached,
    // and the relation noun is woven into the English translation.
    expect(friendTexts.first.arabic, isEmpty);
    expect(friendTexts.first.translation, contains('my friend'));
    expect(friendTexts.first.translation, contains('him'));

    expect(duaTextsFor(null), isNotEmpty);
  });

  test('du\'a rotates through 4 distinct options per day, gender-matched', () {
    // Every named relation (mother, father, friend, etc.) now gets a fixed,
    // composed wording (see the dedicated tests below) rather than the
    // day-rotated hadith list, so rotation for a *living* person is only
    // exercised by DuaRelation.other here — the one relation with no
    // natural "my ___" noun to build a composed du'a from.
    final livingOther = const DuaPerson(
      id: 'someone',
      name: 'Someone',
      relation: DuaRelation.other,
      isFemale: false,
      deceased: false,
    );
    final seenLivingOther = <String>{};
    for (var day = 0; day < 4; day++) {
      final texts = duaTextsFor(livingOther, dayIndex: day);
      // Not a parent, so no Qur'an 17:24 du'a is appended.
      expect(texts.length, 1);
      seenLivingOther.add(texts.first.translation);
    }
    expect(seenLivingOther.length, 4); // all 4 days gave a distinct wording
    // Gender-matched male wording (one representative day).
    expect(
      duaTextsFor(livingOther, dayIndex: 1).first.translation,
      contains('him'),
    );

    final deceasedMother = _mom.copyWith(deceased: true);
    final seenDeceased = <String>{};
    for (var day = 0; day < 4; day++) {
      final texts = duaTextsFor(deceasedMother, dayIndex: day);
      seenDeceased.add(texts.first.translation);
      expect(texts.first.translation, contains('her'));
    }
    expect(seenDeceased.length, 4);

    // Rotation wraps around: day 0 and day 4 give the same wording.
    expect(
      duaTextsFor(livingOther, dayIndex: 0).first.translation,
      duaTextsFor(livingOther, dayIndex: 4).first.translation,
    );
  });

  test(
    'living mother gets a fixed composed du\'a, sized to the card duration',
    () {
      final livingMother = _mom.copyWith(deceased: false);

      // Not day-rotated: every day gives the same wording for a given
      // duration.
      final seconds30 = <String>{
        for (var day = 0; day < 4; day++)
          duaTextsFor(
            livingMother,
            dayIndex: day,
            seconds: 30,
          ).first.translation,
      };
      expect(seconds30.length, 1);

      final seconds60 = <String>{
        for (var day = 0; day < 4; day++)
          duaTextsFor(
            livingMother,
            dayIndex: day,
            seconds: 60,
          ).first.translation,
      };
      expect(seconds60.length, 1);

      final text30 = duaTextsFor(livingMother, seconds: 30).first;
      final text60 = duaTextsFor(livingMother, seconds: 60).first;

      // Composed wording, not a hadith/Qur'an citation — no Arabic or
      // source attached.
      expect(text30.arabic, isEmpty);
      expect(text30.transliteration, isEmpty);
      expect(text30.source, isEmpty);

      // 60-second wording is distinct and roughly double the length.
      expect(text60.translation, isNot(equals(text30.translation)));
      expect(
        text60.translation.length,
        greaterThan(text30.translation.length * 1.5),
      );

      // Parent, so the Qur'an 17:24 du'a is still appended after it.
      final texts = duaTextsFor(livingMother, seconds: 30);
      expect(texts.length, 2);
      expect(texts.last.source, contains('17:24'));
    },
  );

  test('every named living relation gets a fixed, gender-matched composed '
      'du\'a sized to the card duration', () {
    // Covers every relation the composed template applies to — every
    // named relationship except DuaRelation.other, which has no natural
    // "my ___" noun and keeps the old day-rotated hadith list instead.
    final cases = <DuaPerson>[
      const DuaPerson(
        id: 'dad',
        name: 'Dad',
        relation: DuaRelation.father,
        isFemale: false,
        deceased: false,
      ),
      const DuaPerson(
        id: 'grandma',
        name: 'Grandma',
        relation: DuaRelation.grandmother,
        isFemale: true,
        deceased: false,
      ),
      const DuaPerson(
        id: 'grandpa',
        name: 'Grandpa',
        relation: DuaRelation.grandfather,
        isFemale: false,
        deceased: false,
      ),
      const DuaPerson(
        id: 'sis',
        name: 'Sis',
        relation: DuaRelation.sister,
        isFemale: true,
        deceased: false,
      ),
      const DuaPerson(
        id: 'bro',
        name: 'Bro',
        relation: DuaRelation.brother,
        isFemale: false,
        deceased: false,
      ),
      const DuaPerson(
        id: 'auntie',
        name: 'Auntie',
        relation: DuaRelation.aunt,
        isFemale: true,
        deceased: false,
      ),
      const DuaPerson(
        id: 'unc',
        name: 'Unc',
        relation: DuaRelation.uncle,
        isFemale: false,
        deceased: false,
      ),
      const DuaPerson(
        id: 'niece',
        name: 'Niece',
        relation: DuaRelation.niece,
        isFemale: true,
        deceased: false,
      ),
      const DuaPerson(
        id: 'nephew',
        name: 'Nephew',
        relation: DuaRelation.nephew,
        isFemale: false,
        deceased: false,
      ),
      const DuaPerson(
        id: 'cousinF',
        name: 'Cousin',
        relation: DuaRelation.cousin,
        isFemale: true,
        deceased: false,
      ),
      const DuaPerson(
        id: 'cousinM',
        name: 'Cousin',
        relation: DuaRelation.cousin,
        isFemale: false,
        deceased: false,
      ),
    ];

    for (final person in cases) {
      final text30 = duaTextsFor(person, seconds: 30).first;
      final text60 = duaTextsFor(person, seconds: 60).first;

      // Composed wording — no Arabic/transliteration/source.
      expect(text30.arabic, isEmpty);
      expect(text30.source, isEmpty);

      // The relation noun appears naturally in the English wording, and
      // pronouns match the person's gender.
      expect(
        text30.translation,
        contains('my ${person.relation.label.toLowerCase()}'),
      );
      expect(
        text30.translation,
        contains(person.isFemale == true ? 'her' : 'him'),
      );

      // 60-second wording is distinct and noticeably longer, same as the
      // mother case above.
      expect(text60.translation, isNot(equals(text30.translation)));
      expect(
        text60.translation.length,
        greaterThan(text30.translation.length * 1.5),
      );

      // Not day-rotated: every day gives the same wording for a given
      // duration.
      final seenByDay = <String>{
        for (var day = 0; day < 4; day++)
          duaTextsFor(person, dayIndex: day, seconds: 30).first.translation,
      };
      expect(seenByDay.length, 1);
    }

    // Parents get the Qur'an 17:24 du'a appended; non-parent relations
    // (e.g. a sibling) don't.
    expect(duaTextsFor(cases[0], seconds: 30).length, 2); // father
    expect(duaTextsFor(cases[3], seconds: 30).length, 1); // sister
  });

  test('ids and budget: no collision, du\'a evicted before voluntary', () {
    final at = DateTime.utc(2026, 1, 15, 12, 30);
    final all = <int>{
      for (final p in SalahPrayer.values) ...[
        LocalNotificationService.notificationIdFor(p, at),
        LocalNotificationService.notificationIdFor(p, at, snooze: true),
        LocalNotificationService.notificationIdFor(p, at, followUp: true),
      ],
      for (final v in VoluntaryPrayer.values)
        LocalNotificationService.voluntaryNotificationIdFor(v, at),
      LocalNotificationService.duaNotificationIdFor(at),
    };
    expect(all.length, SalahPrayer.values.length * 3 + 3);

    final reconciled = [
      ScheduledReminder(
        notificationId: 1,
        prayer: SalahPrayer.fajr,
        scheduledAtMillis: 1000,
        kind: ReminderKind.dua,
      ),
      ScheduledReminder(
        notificationId: 2,
        prayer: SalahPrayer.fajr,
        scheduledAtMillis: 2000,
        kind: ReminderKind.voluntary,
        voluntary: VoluntaryPrayer.duha,
      ),
    ];
    final plan = planAdmission(
      reconciled: reconciled,
      candidate: ScheduledReminder(
        notificationId: 3,
        prayer: SalahPrayer.asr,
        scheduledAtMillis: 3000,
        kind: ReminderKind.snooze,
      ),
      maxPending: 2,
    );
    expect(plan.admitted, isTrue);
    expect(plan.idsToEvict, [1]);
  });
}
