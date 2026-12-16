import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:seerah_app/core/app_log.dart';
import 'package:seerah_app/core/premium/premium_access.dart';
import 'package:seerah_app/l10n/app_strings.dart';
import 'package:seerah_app/l10n/salah_phrases.dart';

import '../../dua_library/data/dua_myself_topics.dart';

import '../models/dua.dart';
import '../models/prayer_alert_mode.dart';
import '../models/prayer_day_times.dart';
import '../models/prayer_response.dart';
import '../models/prayer_settings.dart';
import '../models/salah_prayer.dart';
import '../models/scheduled_reminder.dart';
import '../models/voluntary_prayer_times.dart';
import '../repositories/prayer_settings_repository.dart';
import 'diagnostics_log.dart';
import 'ios_app_guard_service.dart';
import 'local_notification_service.dart';
import 'notification_reconciliation.dart';
import 'ios_hybrid_notification_scheduler.dart';
import 'prayer_time_service.dart';

/// Aggregated outcome of one [PrayerSchedulerService.rescheduleAll] call:
/// which channel ended up carrying each primary prayer reminder. Exposed via
/// [PrayerSchedulerService.lastRescheduleReport] rather than changing
/// `rescheduleAll`'s return type, so every existing caller (including
/// Android, where every primary is always [notificationCount]) is
/// unaffected.
class RescheduleReport {
  /// Primaries delivered via native AlarmKit alarms.
  final int alarmKitCount;

  /// Primaries delivered via ordinary local notifications — every primary
  /// on Android/pre-iOS-26, plus any iOS 26+ AlarmKit fallback.
  final int notificationCount;

  /// Primaries for which BOTH AlarmKit and the local-notification fallback
  /// failed. Should be exceedingly rare; each is also recorded in
  /// [DiagnosticsLog].
  final List<SalahPrayer> failedPrayers;

  /// Calendar days skipped entirely because [PrayerTimeService] could not
  /// establish a chronologically valid five-prayer sequence (see
  /// [PrayerCalculationException]). Should never happen for real Earth
  /// coordinates; each is also recorded in [DiagnosticsLog].
  final List<DateTime> invalidCalculationDays;

  const RescheduleReport({
    required this.alarmKitCount,
    required this.notificationCount,
    required this.failedPrayers,
    required this.invalidCalculationDays,
  });

  const RescheduleReport.empty()
    : alarmKitCount = 0,
      notificationCount = 0,
      failedPrayers = const [],
      invalidCalculationDays = const [];

  bool get hasFailures =>
      failedPrayers.isNotEmpty || invalidCalculationDays.isNotEmpty;
}

/// Platform-specific scheduling limits.
///
/// iOS keeps only the 64 soonest pending local notifications and silently
/// discards the rest, so the app must own a hard cap well under that. Android
/// has no comparable limit.
class SchedulingPolicy {
  /// Maximum days of primary prayer reminders considered for scheduling.
  /// On capped platforms the coverage is dynamic: after the guaranteed
  /// [baselineDays] of primaries and the reserved snooze/follow-up/refresh
  /// slots, every remaining slot is filled with further primaries,
  /// chronologically, up to this horizon.
  final int daysToSchedule;

  /// Days of primary reminders that are guaranteed: within this window a
  /// primary is NEVER removed to make room for an automatic follow-up
  /// (follow-ups are trimmed furthest-out first instead).
  final int baselineDays;

  /// How far ahead automatic missed-prayer follow-ups may be scheduled.
  /// Null means the full [daysToSchedule] window (Android).
  final Duration? followUpHorizon;

  /// Hard cap on pending notifications owned by this app. Null means no cap
  /// (Android).
  final int? maxPending;

  /// How many days ahead the opt-in Duha/Qiyam reminders are scheduled
  /// (each at most one per day, so two per day when both are on).
  final int voluntaryDays;

  /// How many days ahead the opt-in du'a-for-loved-ones reminders are
  /// scheduled (one per selected window per day), and the most of them that
  /// may be pending at once. [maxDuaReminders] null means uncapped.
  final int duaDays;
  final int? maxDuaReminders;

  /// Most "du'a for yourself" reminders that may be pending at once.
  /// Null means uncapped. They share the [duaDays] horizon.
  final int? maxMyselfReminders;

  /// Most individual-du'a reminders that may be pending at once.
  /// Null means uncapped. They share the [duaDays] horizon.
  final int? maxIndividualDuaReminders;

  const SchedulingPolicy({
    required this.daysToSchedule,
    int? baselineDays,
    this.followUpHorizon,
    this.maxPending,
    int? voluntaryDays,
    int? duaDays,
    this.maxDuaReminders,
    this.maxMyselfReminders,
    this.maxIndividualDuaReminders,
  }) : baselineDays = baselineDays ?? daysToSchedule,
       voluntaryDays = voluntaryDays ?? daysToSchedule,
       duaDays = duaDays ?? daysToSchedule;

  /// Android: no OS pending limit; schedule the full week of everything.
  const SchedulingPolicy.android() : this(daysToSchedule: 7);

  /// iOS: stay safely under the OS limit of 64 pending notifications.
  /// 7 guaranteed baseline days (~34 primaries) + 48 h of follow-ups (~10)
  /// + active snoozes + one refresh warning ≈ 45; the ~15 remaining slots
  /// are filled with days 8+ primaries, giving roughly 9–10 days of real
  /// coverage instead of a hardcoded 7 — never exceeding the cap of 60.
  const SchedulingPolicy.ios()
    : this(
        daysToSchedule: 12,
        baselineDays: 7,
        followUpHorizon: const Duration(hours: 48),
        maxPending: 60,
        // Up to 6-8 slots reserved for Duha/Qiyam (3 days x 2 prayers, plus
        // the early-night one); baseline primaries are never displaced.
        voluntaryDays: 3,
        // Du'a reminders: at most 6 pending (e.g. 3 windows x 2 days), so
        // together with Duha/Qiyam the reserved slots stay small and the
        // baseline primaries are never displaced. The schedule refreshes on
        // every launch/resume, so the horizon keeps rolling forward.
        duaDays: 2,
        maxDuaReminders: 6,
        maxMyselfReminders: 4,
        maxIndividualDuaReminders: 4,
      );

  /// The policy for the current platform.
  factory SchedulingPolicy.forPlatform() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return const SchedulingPolicy.ios();
    }
    return const SchedulingPolicy.android();
  }
}

/// Every moment a prayer reminder should leave the shade: the five prayers,
/// the start of Duha, and the start of Qiyam. Fajr's reminder leaves when
/// Duha begins, even when the Duha reminder itself is turned off.
List<DateTime> shadeClearTimes(
  PrayerTimeService service,
  PrayerSettings settings,
  List<PrayerDayTimes> days,
) {
  final times = <DateTime>[];
  for (final day in days) {
    times.addAll(day.times.values);
    final duha = service.duhaFor(settings, day);
    if (duha != null) times.add(duha.start);
    final night = service.qiyamForNight(settings, day.date);
    if (night != null) times.add(night.start);
  }
  times.sort((a, b) => a.compareTo(b));
  return times;
}

/// The next window start after [shownAt], or null when none is known.
DateTime? shadeVisibleUntil(List<DateTime> clearTimes, DateTime shownAt) {
  for (final time in clearTimes) {
    if (time.isAfter(shownAt)) return time;
  }
  return null;
}

/// Coordinates prayer time calculation and notification scheduling.
///
/// Guarantees:
/// - Schedules the next [SchedulingPolicy.daysToSchedule] days of reminders.
/// - Skips prayer times that have already passed.
/// - Never schedules duplicates (deterministic IDs + cancellation of all
///   previously persisted reminders before rescheduling).
/// - Scheduling priority: primary prayer reminders, then user-requested
///   snoozes, then automatic follow-ups. Primaries are never dropped to make
///   room for lower-priority notifications.
/// - Persists scheduled IDs and calculation bookkeeping.
/// - Schedules a safety notification after the last primary reminder so the
///   schedule never runs out silently; it is cancelled and pushed forward on
///   every successful reschedule.
/// - On capped platforms (iOS), reconciles against the OS's actual pending
///   notifications before recomputing the batch, so an untracked leftover
///   can never silently occupy a slot the budget math doesn't know about.
///   Single-notification operations between reschedules (Decline snoozes)
///   go through [NotificationBudgetCoordinator] instead, which enforces the
///   same cap incrementally — see notification_budget.dart.
class PrayerSchedulerService {
  /// How long after a prayer enters the missed-prayer follow-up fires,
  /// provided the prayer window is still open at that point.
  static const Duration followUpDelay = Duration(minutes: 20);

  /// True when the user already answered, declined, or completed [prayer]
  /// on the day of [prayerTime]. That call must not be scheduled again.
  bool _callAlreadySettled(SalahPrayer prayer, DateTime prayerTime) {
    if (repository.isPrayerCompleted(prayerTime, prayer)) return true;
    final response = repository.prayerResponse(prayerTime, prayer);
    return response == PrayerResponseState.answered ||
        response == PrayerResponseState.declined;
  }

  /// How long after the final scheduled prayer the refresh safety
  /// notification fires (only if no reschedule happened by then).
  static const Duration refreshReminderDelay = Duration(minutes: 30);

  final PrayerTimeService prayerTimeService;
  final NotificationScheduler notificationScheduler;
  final PrayerSettingsRepository repository;
  final SchedulingPolicy policy;

  /// Duha, Qiyam and du'a reminders are Premium. Read when each schedule is
  /// built, so a change in Premium takes effect on the next reschedule.
  bool get _hasPremium => premiumFromPrefs(repository.prefs);

  /// iOS App Guard (Screen Time) bridge — kept in sync with today's prayer
  /// times on every reschedule. Null/no-op on Android and in tests that
  /// don't care about it.
  final IosAppGuardService? iosAppGuardService;

  /// Overridable clock for tests.
  final DateTime Function() now;

  PrayerSchedulerService({
    required this.prayerTimeService,
    required this.notificationScheduler,
    required this.repository,
    SchedulingPolicy? policy,
    this.iosAppGuardService,
    DateTime Function()? now,
  }) : policy = policy ?? SchedulingPolicy.forPlatform(),
       now = now ?? DateTime.now;

  /// Aggregated channel/failure breakdown from the most recent
  /// [rescheduleAll] call. Null until the first call completes.
  RescheduleReport? lastRescheduleReport;

  /// Cancels all previously scheduled reminders (except still-pending
  /// user-requested snoozes, which survive a reschedule) and schedules the
  /// next [SchedulingPolicy.daysToSchedule] days of prayers. Returns the
  /// newly persisted reminders.
  Future<List<ScheduledReminder>> rescheduleAll(PrayerSettings settings) async {
    final enabled =
        settings.notificationsEnabled &&
        settings.hasLocation &&
        settings.timezone != null;

    // Cross-restart bookkeeping: the hybrid scheduler's notificationId →
    // AlarmKit UUID map is in-memory only, so a fresh process must rebuild
    // it from the persisted schedule BEFORE anything below queries
    // pendingIds() or cancels by id — otherwise a still-active AlarmKit
    // primary from a previous session would look stale/orphaned.
    final hybrid = notificationScheduler;
    if (hybrid is IosHybridNotificationScheduler) {
      hybrid.restoreTrackedAlarmIds(repository.loadScheduledReminders());
    }

    // On capped platforms, cancel any OS-pending notification unknown to
    // our persistence FIRST, before deciding what to cancel/keep below.
    // Ground truth is the OS: an untracked leftover (an old code path, a
    // race) would otherwise silently consume a slot under iOS's own limit
    // without the budget math ever seeing it.
    if (policy.maxPending != null) {
      await _cancelOrphans();
    }

    // On iOS 26+, primary prayer alerts live in AlarmKit (not the 64-cap
    // notification pool). Clear them before rebuilding so outdated prayer
    // times never fire after a location/settings/day change.
    if (hybrid is IosHybridNotificationScheduler) {
      await hybrid.cancelAllAlarmKitAlarms();
    }

    // Cancel old reminders first, so stale times never fire even if
    // notifications get disabled or the location changes. Pending snoozes
    // are user-requested and carry over — unless reminders were disabled.
    // A snoozed prayer is still a prayer reminder, so it pauses too.
    final shownIds = notificationScheduler is LocalNotificationService
        ? await (notificationScheduler as LocalNotificationService)
              .shownNotificationIds()
        : const <int>{};
    final previouslyShown = repository.loadScheduledReminders();
    final carriedSnoozes = await _cancelPersisted(
      keepFutureSnoozes: enabled && !settings.periodMode,
    );

    if (!enabled) {
      await repository.saveScheduledReminders([]);
      unawaited(iosAppGuardService?.cancelAllGuardWindows());
      return [];
    }

    final location = tz.getLocation(settings.timezone!);
    final current = tz.TZDateTime.from(now(), location);

    final invalidCalculationDays = <DateTime>[];
    final days = prayerTimeService.calculateRange(
      settings,
      from: current,
      days: policy.daysToSchedule,
      onInvalidDay: (date, error) {
        invalidCalculationDays.add(date);
        debugPrint(
          'Skipping $date: no valid prayer sequence could be calculated '
          '($error).',
        );
        // Fire-and-forget: this callback is synchronous, but recordError
        // is safe to run detached — never blocks scheduling on I/O.
        unawaited(
          DiagnosticsLog.recordError(
            repository.prefs,
            'scheduling',
            'no valid prayer sequence for $date: $error',
          ),
        );
      },
    );

    // Flatten to a chronological list so each prayer knows when the next one
    // enters (the follow-up must never fire after the window closes).
    final allPrayers = <(SalahPrayer, DateTime)>[
      for (final day in days)
        for (final entry in day.orderedEntries) (entry.key, entry.value),
    ];

    // iOS App Guard: each prayer's soonest upcoming local time becomes that
    // prayer's daily-repeating DeviceActivitySchedule. No-op unless
    // guarding is both supported and enabled (checked natively — see
    // IosAppGuardService/AppGuardManager.swift).
    if (iosAppGuardService != null && repository.guardEnabled) {
      if (settings.periodMode ||
          (!_hasPremium && !repository.guardGrandfathered)) {
        unawaited(iosAppGuardService!.cancelAllGuardWindows());
      } else {
        final nextByPrayer = <SalahPrayer, DateTime>{};
        for (final (prayer, time) in allPrayers) {
          nextByPrayer.putIfAbsent(prayer, () => time);
        }
        if (nextByPrayer.isNotEmpty) {
          unawaited(iosAppGuardService!.syncSchedule(nextByPrayer));
        }
      }
    }

    final usedIds = <int>{for (final s in carriedSnoozes) s.notificationId};

    // ---- Priority 1: primary prayer reminders (never trimmed). ----
    final primaries = <ScheduledReminder>[];
    for (final (prayer, prayerTime) in allPrayers) {
      if (!prayerTime.isAfter(current)) continue;
      final id = LocalNotificationService.notificationIdFor(prayer, prayerTime);
      // Deterministic IDs make duplicates impossible; the guard below is a
      // safety net in case two computed times collide on the same minute.
      if (!usedIds.add(id)) continue;
      primaries.add(
        ScheduledReminder(
          notificationId: id,
          prayer: prayer,
          scheduledAtMillis: prayerTime.millisecondsSinceEpoch,
        ),
      );
    }

    // ---- Priority 3: automatic follow-ups (short horizon, capped). ----
    final followUpLimit = policy.followUpHorizon == null
        ? null
        : current.add(policy.followUpHorizon!);
    final followUps = <ScheduledReminder>[];
    for (var i = 0; i < allPrayers.length; i++) {
      final (prayer, prayerTime) = allPrayers[i];
      final nextPrayerTime = i + 1 < allPrayers.length
          ? allPrayers[i + 1].$2
          : null;
      if (settings.alertFor(prayer.name) == PrayerAlertMode.silent) {
        continue;
      }
      // Answer and Decline already settled this prayer. A later reschedule
      // must not put the "you have not answered" call back on the clock.
      if (_callAlreadySettled(prayer, prayerTime)) continue;
      final followUpAt = prayerTime.add(followUpDelay);
      if (nextPrayerTime == null ||
          !followUpAt.isAfter(current) ||
          !followUpAt.isBefore(nextPrayerTime)) {
        continue;
      }
      if (followUpLimit != null && followUpAt.isAfter(followUpLimit)) {
        continue;
      }
      final followUpId = LocalNotificationService.notificationIdFor(
        prayer,
        prayerTime,
        followUp: true,
      );
      if (!usedIds.add(followUpId)) continue;
      followUps.add(
        ScheduledReminder(
          notificationId: followUpId,
          prayer: prayer,
          scheduledAtMillis: followUpAt.millisecondsSinceEpoch,
          kind: ReminderKind.followUp,
        ),
      );
    }

    // ---- Opt-in voluntary-prayer reminders (Duha / Qiyam). ----
    // Plain notifications only. Their slots are reserved up front below, so
    // they can never displace a baseline primary.
    final voluntary = _voluntaryReminders(
      settings,
      days: days,
      current: current,
      location: location,
      usedIds: usedIds,
    );

    // ---- Opt-in du'a-for-loved-ones reminders. ----
    // Plain notifications; slots reserved up front like the voluntary ones.
    // Period mode pauses salah only. Du'a reminders below still go out.
    if (settings.periodMode) {
      primaries.clear();
      followUps.clear();
      voluntary.clear();
    }

    final dua = _duaReminders(
      settings,
      days: days,
      current: current,
      location: location,
      usedIds: usedIds,
    );

    final myself = _myselfReminders(
      settings,
      days: days,
      current: current,
      location: location,
      usedIds: usedIds,
    );

    final individual = _individualDuaReminders(
      settings,
      days: days,
      current: current,
      location: location,
      usedIds: usedIds,
    );

    // Enforce the pending cap dynamically:
    //   reserved slots = carried snoozes (actual count) + one refresh
    //   warning + voluntary reminders + the short-horizon follow-ups;
    //   guaranteed     = baseline primaries (policy.baselineDays);
    //   remainder      = filled with further primaries, chronologically.
    // Coverage is therefore as many days as safely fit under the cap, not a
    // hardcoded week. If the guaranteed set itself does not fit, follow-ups
    // are trimmed furthest-out first — a baseline primary is NEVER removed
    // to make room for an automatic follow-up.
    if (policy.maxPending != null) {
      const refreshSlot = 1;
      final slots =
          policy.maxPending! -
          carriedSnoozes.length -
          refreshSlot -
          voluntary.length -
          dua.length -
          myself.length -
          individual.length;

      final baselineCutoffMillis = current
          .add(Duration(days: policy.baselineDays))
          .millisecondsSinceEpoch;
      final extension = <ScheduledReminder>[];
      primaries.removeWhere((r) {
        if (r.scheduledAtMillis >= baselineCutoffMillis) {
          extension.add(r);
          return true;
        }
        return false;
      });

      // 1. Fit baseline primaries + follow-ups; follow-ups yield first.
      var overflow = primaries.length + followUps.length - slots;
      if (overflow > 0) {
        final followUpCut = overflow < followUps.length
            ? overflow
            : followUps.length;
        followUps.removeRange(followUps.length - followUpCut, followUps.length);
        overflow -= followUpCut;
        if (overflow > 0) {
          // Degenerate cap smaller than one week of primaries: cap the
          // horizon itself (furthest-out first).
          primaries.removeRange(primaries.length - overflow, primaries.length);
        }
      }

      // 2. Fill every remaining slot with extension primaries.
      final remaining = slots - primaries.length - followUps.length;
      if (remaining > 0 && extension.isNotEmpty) {
        primaries.addAll(extension.take(remaining));
      }
    }

    // Schedule in priority order. Each primary is scheduled independently
    // — a single failure (AlarmKit AND its local fallback both failing) is
    // recorded and skipped, but must never abort the remaining primaries in
    // this batch.
    var alarmKitCount = 0;
    var notificationCount = 0;
    final failedPrayers = <SalahPrayer>[];
    final failedIds = <int>{};
    // Schedule every primary concurrently (see _cancelPersisted above for
    // why this is safe: the cancel phase has already fully completed by
    // this point, so no same-id cancel/schedule race is possible here —
    // only cross-phase ordering mattered). Sequencing ~30+ of these one at
    // a time, each paying for its own awaited native round-trips, is what
    // made a single settings tweak visibly slow to apply.
    final clearTimes = shadeClearTimes(prayerTimeService, settings, days);
    final outcomes = await Future.wait(
      primaries.map((r) async {
        try {
          final mode = settings.alertFor(r.prayer.name);
          return await notificationScheduler.schedulePrayerReminder(
            id: r.notificationId,
            prayer: r.prayer,
            scheduledAt: tz.TZDateTime.from(r.scheduledAt, location),
            callStyle: mode.usesFullScreen,
            audible: mode.audibleNotification,
            vibrate: mode.vibrates,
            playsAthan: mode.playsAthanOnly,
            visibleUntil: shadeVisibleUntil(clearTimes, r.scheduledAt),
          );
        } catch (e) {
          // Defensive: NotificationScheduler implementations are
          // contracted not to throw (see its docs), but a single bad
          // primary must never be able to abort the rest of the batch
          // regardless.
          return PrimaryReminderOutcome.failed(e);
        }
      }),
    );
    for (var i = 0; i < primaries.length; i++) {
      final r = primaries[i];
      final outcome = outcomes[i];
      switch (outcome.channel) {
        case PrimaryReminderChannel.alarmKit:
          alarmKitCount++;
          primaries[i] = r.copyWith(alarmKitId: outcome.alarmKitId);
        case PrimaryReminderChannel.notification:
          notificationCount++;
          if (r.alarmKitId != null) {
            primaries[i] = r.copyWith(clearAlarmKitId: true);
          }
        case PrimaryReminderChannel.failed:
          failedPrayers.add(r.prayer);
          failedIds.add(r.notificationId);
          await DiagnosticsLog.recordError(
            repository.prefs,
            'scheduling',
            'primary reminder failed for ${r.prayer.name} at '
                '${r.scheduledAt}: ${outcome.error}',
          );
      }
    }
    lastRescheduleReport = RescheduleReport(
      alarmKitCount: alarmKitCount,
      notificationCount: notificationCount,
      failedPrayers: failedPrayers,
      invalidCalculationDays: invalidCalculationDays,
    );
    // Exclude failed primaries from persistence/stats — neither channel
    // actually carries an alert for them, so recording one would falsely
    // suggest the prayer has a pending reminder.
    final persistedPrimaries = failedIds.isEmpty
        ? primaries
        : primaries
              .where((r) => !failedIds.contains(r.notificationId))
              .toList();
    // Concurrent for the same reason as the primaries loop above.
    // Best-effort like the other optional reminders: one that cannot be
    // scheduled is dropped from the list, and must never stop the primaries
    // that are already set from being saved (an unsaved schedule leaves the
    // alarms running but invisible to the app).
    final followUpResults = await Future.wait(
      followUps.map((r) async {
        try {
          await notificationScheduler.scheduleFollowUpReminder(
            id: r.notificationId,
            prayer: r.prayer,
            scheduledAt: tz.TZDateTime.from(r.scheduledAt, location),
            callStyle: settings.alertFor(r.prayer.name).usesFullScreen,
            audible: settings.alertFor(r.prayer.name).audibleNotification,
            vibrate: settings.alertFor(r.prayer.name).vibrates,
            visibleUntil: shadeVisibleUntil(clearTimes, r.scheduledAt),
          );
          return true;
        } catch (e) {
          await DiagnosticsLog.recordError(
            repository.prefs,
            'scheduling',
            'follow-up reminder failed for ${r.prayer.name}: $e',
          );
          return false;
        }
      }),
    );
    final persistedFollowUps = <ScheduledReminder>[
      for (var i = 0; i < followUps.length; i++)
        if (followUpResults[i]) followUps[i],
    ];

    // Voluntary reminders: each independent and best-effort — a failure is
    // logged and that one reminder is simply not persisted/claimed.
    final persistedVoluntary = <ScheduledReminder>[];
    final voluntaryResults = await Future.wait(
      voluntary.map((r) async {
        try {
          await notificationScheduler.scheduleVoluntaryReminder(
            id: r.notificationId,
            prayer: r.voluntary!,
            scheduledAt: tz.TZDateTime.from(r.scheduledAt, location),
            callStyle: settings.alertFor(r.voluntary!.name).usesFullScreen,
            audible: settings.alertFor(r.voluntary!.name).audibleNotification,
            vibrate: settings.alertFor(r.voluntary!.name).vibrates,
            visibleUntil: shadeVisibleUntil(clearTimes, r.scheduledAt),
          );
          return true;
        } catch (e) {
          debugPrint('Voluntary reminder ${r.voluntary} failed: $e');
          return false;
        }
      }),
    );
    for (var i = 0; i < voluntary.length; i++) {
      if (voluntaryResults[i]) persistedVoluntary.add(voluntary[i]);
    }

    // Du'a reminders: same best-effort handling. The person (and so the
    // notification wording) is chosen here at schedule time; the card the
    // tap opens looks the person up again by id.
    final people = repository.loadDuaPeople();
    final persistedDua = <ScheduledReminder>[];
    final duaResults = await Future.wait(
      dua.map((entry) async {
        final r = entry.reminder;
        try {
          final person = entry.personId == null
              ? null
              : people.where((p) => p.id == entry.personId).firstOrNull;
          await notificationScheduler.scheduleDuaReminder(
            id: r.notificationId,
            scheduledAt: tz.TZDateTime.from(r.scheduledAt, location),
            title: translateSalah(salahLang, "Du'a for your loved ones"),
            body: translateSalah(
              salahLang,
              person == null
                  ? "Take a moment to make du'a for the people you love."
                  : "Take a moment to make du'a for ${person.displayName}.",
            ),
            personId: person?.id,
            fullScreen: settings.duaFullScreenEnabled,
          );
          return true;
        } catch (e) {
          debugPrint('Dua reminder failed: $e');
          AppLog.error('Du\'a reminder scheduling failed', {
            'error_type': e.runtimeType.toString(),
            'error': e.toString(),
            'full_screen': settings.duaFullScreenEnabled,
          });
          return false;
        }
      }),
    );
    for (var i = 0; i < dua.length; i++) {
      if (duaResults[i]) persistedDua.add(dua[i].reminder);
    }

    final persistedMyself = <ScheduledReminder>[];
    final myselfResults = await Future.wait(
      myself.map((r) async {
        try {
          await notificationScheduler.scheduleMyselfReminder(
            id: r.notificationId,
            scheduledAt: tz.TZDateTime.from(r.scheduledAt, location),
            title: translateSalah(salahLang, "Make du'a for yourself"),
            body: translateSalah(
              salahLang,
              "Take a moment to make du'a for yourself.",
            ),
            fullScreen: settings.myselfFullScreenEnabled,
          );
          return true;
        } catch (e) {
          debugPrint('Myself reminder failed: $e');
          AppLog.error('Du\'a-for-yourself reminder scheduling failed', {
            'error_type': e.runtimeType.toString(),
            'error': e.toString(),
            'full_screen': settings.myselfFullScreenEnabled,
          });
          return false;
        }
      }),
    );
    for (var i = 0; i < myself.length; i++) {
      if (myselfResults[i]) persistedMyself.add(myself[i]);
    }

    final persistedIndividual = <ScheduledReminder>[];
    final individualResults = await Future.wait(
      individual.map((entry) async {
        final topic = kDuaMyselfTopics
            .where((item) => item.id == entry.topicId)
            .firstOrNull;
        try {
          await notificationScheduler.scheduleIndividualDuaReminder(
            id: entry.reminder.notificationId,
            scheduledAt: tz.TZDateTime.from(
              entry.reminder.scheduledAt,
              location,
            ),
            title: topic == null
                ? translateSalah(salahLang, "Make du'a for yourself")
                : t(salahLang, topic.titleKey),
            body: translateSalah(
              salahLang,
              "Take a moment to make du'a for yourself.",
            ),
            topicId: entry.topicId,
            fullScreen: settings.individualDuaFullScreenEnabled,
          );
          return true;
        } catch (e) {
          debugPrint('Individual dua reminder failed: $e');
          AppLog.error('Individual du\'a reminder scheduling failed', {
            'error_type': e.runtimeType.toString(),
            'error': e.toString(),
            'full_screen': settings.individualDuaFullScreenEnabled,
          });
          return false;
        }
      }),
    );
    for (var i = 0; i < individual.length; i++) {
      if (individualResults[i]) persistedIndividual.add(individual[i].reminder);
    }

    // Safety net: if the user never opens the app again, tell them the
    // schedule is about to run out instead of going silent. Rescheduling
    // (which happens on every launch/resume/settings change) pushes this
    // notification forward, so it only ever fires when it is truly needed.
    final scheduled = <ScheduledReminder>[
      ...persistedPrimaries,
      ...carriedSnoozes,
      ...persistedVoluntary,
      ...persistedDua,
      ...persistedMyself,
      ...persistedIndividual,
      ...persistedFollowUps,
    ];
    if (persistedPrimaries.isNotEmpty) {
      final lastPrimary = persistedPrimaries.last;
      final refreshAt = lastPrimary.scheduledAt.add(refreshReminderDelay);
      try {
        await notificationScheduler.scheduleRefreshReminder(
          id: LocalNotificationService.refreshReminderId,
          scheduledAt: tz.TZDateTime.from(refreshAt, location),
        );
        scheduled.add(
          ScheduledReminder(
            notificationId: LocalNotificationService.refreshReminderId,
            prayer: lastPrimary.prayer,
            scheduledAtMillis: refreshAt.millisecondsSinceEpoch,
            kind: ReminderKind.refresh,
          ),
        );
      } catch (e) {
        // The safety-net reminder is optional. Losing it must not lose the
        // schedule: on a release phone a missing sound resource made this
        // throw, nothing was saved, and Settings said "None scheduled"
        // while the alarms were in fact set.
        await DiagnosticsLog.recordError(
          repository.prefs,
          'scheduling',
          'refresh reminder failed: $e',
        );
      }
    }

    assert(
      policy.maxPending == null || scheduled.length <= policy.maxPending!,
      'Scheduled ${scheduled.length} notifications, exceeding the platform '
      'cap of ${policy.maxPending}.',
    );
    if (kDebugMode && policy.maxPending != null) {
      debugPrint(
        'Scheduler: ${scheduled.length}/${policy.maxPending} pending '
        '(${primaries.length} primary, ${carriedSnoozes.length} snooze, '
        '${followUps.length} follow-up, '
        '${primaries.isEmpty ? 0 : 1} refresh).',
      );
    }

    // One wide log per reschedule: everything needed to answer "was a
    // reminder actually queued, and for when?" without the user's phone.
    // Counts and enums only — no people, names or coordinates.
    final nextDua = persistedDua.isEmpty
        ? null
        : persistedDua
              .map((r) => r.scheduledAt)
              .reduce((a, b) => a.isBefore(b) ? a : b);
    AppLog.info('Reminders rescheduled', {
      'total_scheduled': scheduled.length,
      'primary_count': persistedPrimaries.length,
      'snooze_count': carriedSnoozes.length,
      'follow_up_count': followUps.length,
      'voluntary_requested': voluntary.length,
      'voluntary_scheduled': persistedVoluntary.length,
      'dua_enabled': settings.duaReminderEnabled,
      'dua_requested': dua.length,
      'dua_scheduled': persistedDua.length,
      'dua_full_screen': settings.duaFullScreenEnabled,
      'dua_times': settings.duaTimes.length,
      'myself_enabled': settings.myselfReminderEnabled,
      'myself_requested': myself.length,
      'myself_scheduled': persistedMyself.length,
      'myself_full_screen': settings.myselfFullScreenEnabled,
      'individual_enabled': settings.individualDuaReminderEnabled,
      'individual_requested': individual.length,
      'individual_scheduled': persistedIndividual.length,
      'individual_full_screen': settings.individualDuaFullScreenEnabled,
      'dua_anchor': settings.duaAnchor.name,
      'dua_lead_minutes': settings.duaLeadMinutes,
      'dua_custom_minute': settings.duaCustomMinuteOfDay,
      'next_dua_minutes_from_now': nextDua?.difference(now()).inMinutes,
      'pending_cap': policy.maxPending,
    });

    await repository.saveScheduledReminders(scheduled);
    await repository.saveLastCalculationDate(now());
    await repository.saveLastKnownTimezone(settings.timezone!);
    await repository.saveLastKnownCoordinates(
      settings.latitude!,
      settings.longitude!,
    );

    if (notificationScheduler is LocalNotificationService) {
      await _reshowCurrentPrayer(
        notificationScheduler as LocalNotificationService,
        previouslyShown,
        shownIds,
        clearTimes,
      );
    }

    return scheduled;
  }

  /// The reminder already on screen stays, quietly, until the next prayer
  /// begins. One the user already cleared stays cleared.
  Future<void> _reshowCurrentPrayer(
    LocalNotificationService notifications,
    List<ScheduledReminder> previous,
    Set<int> shownIds,
    List<DateTime> clearTimes,
  ) async {
    final nowMillis = now().millisecondsSinceEpoch;
    for (final reminder in previous) {
      if (!shownIds.contains(reminder.notificationId)) continue;
      if (reminder.scheduledAtMillis > nowMillis) continue;
      const kept = {
        ReminderKind.prayer,
        ReminderKind.followUp,
        ReminderKind.voluntary,
        ReminderKind.snooze,
      };
      if (!kept.contains(reminder.kind)) continue;
      final until = shadeVisibleUntil(clearTimes, reminder.scheduledAt);
      if (until == null || !until.isAfter(now())) continue;
      try {
        await notifications.reshowQuietReminder(
          id: reminder.notificationId,
          kind: reminder.kind,
          prayer: reminder.prayer,
          voluntary: reminder.voluntary,
          visibleUntil: until,
        );
      } catch (e) {
        debugPrint('Could not keep the current reminder up: $e');
      }
    }
  }

  /// Builds the upcoming Duha and Qiyam reminders for the opted-in prayers.
  ///
  /// Duha fires when its window opens ([PrayerTimeService.duhaFor]); Qiyam
  /// when the last third of the night begins
  /// ([PrayerTimeService.qiyamForNight]). Anything unavailable at this
  /// latitude/date, or already past, is skipped — never a guessed time.
  /// Limited to [SchedulingPolicy.voluntaryDays] days so capped platforms
  /// keep their budget.
  List<ScheduledReminder> _voluntaryReminders(
    PrayerSettings settings, {
    required List<PrayerDayTimes> days,
    required tz.TZDateTime current,
    required tz.Location location,
    required Set<int> usedIds,
  }) {
    // Duha and Qiyam reminders are Premium.
    if (!_hasPremium) return <ScheduledReminder>[];
    final horizon = current.add(Duration(days: policy.voluntaryDays));
    final out = <ScheduledReminder>[];

    void add(VoluntaryPrayer prayer, DateTime at) {
      final time = tz.TZDateTime.from(at, location);
      if (!time.isAfter(current) || time.isAfter(horizon)) return;
      final id = LocalNotificationService.voluntaryNotificationIdFor(
        prayer,
        time,
      );
      if (!usedIds.add(id)) return;
      out.add(
        ScheduledReminder(
          notificationId: id,
          // Placeholder — a voluntary reminder has no obligatory prayer.
          prayer: SalahPrayer.fajr,
          scheduledAtMillis: time.millisecondsSinceEpoch,
          kind: ReminderKind.voluntary,
          voluntary: prayer,
        ),
      );
    }

    for (final day in days) {
      final duha = prayerTimeService.duhaFor(settings, day);
      if (duha != null) add(VoluntaryPrayer.duha, duha.start);
    }
    {
      // Start one night early: last night's final third may still be ahead
      // (e.g. it is 00:30 now and the last third begins at 01:10).
      final firstDay = DateTime(current.year, current.month, current.day - 1);
      for (var i = 0; i <= policy.voluntaryDays; i++) {
        final night = prayerTimeService.qiyamForNight(
          settings,
          DateTime(firstDay.year, firstDay.month, firstDay.day + i),
        );
        if (night != null) add(VoluntaryPrayer.qiyam, night.start);
      }
    }
    out.sort((a, b) => a.scheduledAtMillis.compareTo(b.scheduledAtMillis));
    return out;
  }

  /// Builds the upcoming du'a-for-loved-ones reminders: the minutes-before
  /// prayer, and a set time of day when one is chosen, for [SchedulingPolicy.duaDays] days (and at most
  /// [SchedulingPolicy.maxDuaReminders] in total on capped platforms,
  /// earliest first).
  ///
  /// Each reminder is assigned a person by rotating through the user's list
  /// (deterministic per day + window, so the same person is not always
  /// first). Anything already past, or unavailable at this latitude/date, is
  /// skipped — never a guessed time.
  List<({ScheduledReminder reminder, String? personId})> _duaReminders(
    PrayerSettings settings, {
    required List<PrayerDayTimes> days,
    required tz.TZDateTime current,
    required tz.Location location,
    required Set<int> usedIds,
  }) {
    if (!_hasPremium ||
        !settings.duaReminderEnabled ||
        settings.duaTimes.isEmpty) {
      return const [];
    }
    final people = repository.loadDuaPeople();
    final horizon = current.add(Duration(days: policy.duaDays));
    final out = <({ScheduledReminder reminder, String? personId})>[];

    void add(DateTime at, DateTime dayDate, int windowIndex) {
      final time = tz.TZDateTime.from(at, location);
      if (!time.isAfter(current) || time.isAfter(horizon)) return;
      final id = LocalNotificationService.duaNotificationIdFor(time);
      if (!usedIds.add(id)) return;
      final epochDay =
          DateTime.utc(
            dayDate.year,
            dayDate.month,
            dayDate.day,
          ).millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay;
      final String? personId = people.isEmpty
          ? null
          : people[(epochDay + windowIndex) % people.length].id;
      out.add((
        reminder: ScheduledReminder(
          notificationId: id,
          // Placeholder — a du'a reminder has no obligatory prayer.
          prayer: SalahPrayer.fajr,
          scheduledAtMillis: time.millisecondsSinceEpoch,
          kind: ReminderKind.dua,
        ),
        personId: personId,
      ));
    }

    SalahPrayer? anchorPrayer(DuaAnchor anchor) => switch (anchor) {
      DuaAnchor.fajr => SalahPrayer.fajr,
      DuaAnchor.dhuhr => SalahPrayer.dhuhr,
      DuaAnchor.asr => SalahPrayer.asr,
      DuaAnchor.maghrib => SalahPrayer.maghrib,
      DuaAnchor.isha => SalahPrayer.isha,
      DuaAnchor.lastThird => null,
    };

    for (var slot = 0; slot < settings.duaTimes.length; slot++) {
      final choice = settings.duaTimes[slot];
      if (choice.isClock) {
        for (final day in days) {
          final clock = day.timeFor(SalahPrayer.dhuhr);
          add(
            DateTime(
              clock.year,
              clock.month,
              clock.day,
              choice.minuteOfDay ~/ 60,
              choice.minuteOfDay % 60,
            ),
            day.date,
            slot,
          );
        }
        continue;
      }
      if (choice.anchor.isLastThird) {
        // Start one night early: last night's final third may still be
        // ahead (e.g. it is 00:30 now and the last third begins 01:10).
        final firstDay = DateTime(current.year, current.month, current.day - 1);
        for (var i = 0; i <= policy.duaDays; i++) {
          final date = DateTime(
            firstDay.year,
            firstDay.month,
            firstDay.day + i,
          );
          final night = prayerTimeService.qiyamForNight(settings, date);
          if (night != null) add(night.start, date, slot);
        }
        continue;
      }
      final prayer = anchorPrayer(choice.anchor)!;
      final lead = Duration(minutes: choice.leadMinutes);
      for (final day in days) {
        add(day.timeFor(prayer).subtract(lead), day.date, slot);
      }
    }

    out.sort(
      (a, b) =>
          a.reminder.scheduledAtMillis.compareTo(b.reminder.scheduledAtMillis),
    );
    final cap = policy.maxDuaReminders;
    if (cap != null && out.length > cap) {
      out.removeRange(cap, out.length);
    }
    return out;
  }

  /// Upcoming "du'a for yourself" reminders. Same times as the loved-ones
  /// reminders (minutes before a prayer, a set clock time, or the last
  /// third of the night), with no person attached.
  List<ScheduledReminder> _myselfReminders(
    PrayerSettings settings, {
    required List<PrayerDayTimes> days,
    required tz.TZDateTime current,
    required tz.Location location,
    required Set<int> usedIds,
  }) {
    if (!_hasPremium ||
        !settings.myselfReminderEnabled ||
        settings.myselfTimes.isEmpty) {
      return const [];
    }
    final horizon = current.add(Duration(days: policy.duaDays));
    final out = <ScheduledReminder>[];

    void add(DateTime at) {
      final time = tz.TZDateTime.from(at, location);
      if (!time.isAfter(current) || time.isAfter(horizon)) return;
      final id = LocalNotificationService.myselfNotificationIdFor(time);
      if (!usedIds.add(id)) return;
      out.add(
        ScheduledReminder(
          notificationId: id,
          prayer: SalahPrayer.fajr,
          scheduledAtMillis: time.millisecondsSinceEpoch,
          kind: ReminderKind.myself,
        ),
      );
    }

    SalahPrayer? anchorPrayer(DuaAnchor anchor) => switch (anchor) {
      DuaAnchor.fajr => SalahPrayer.fajr,
      DuaAnchor.dhuhr => SalahPrayer.dhuhr,
      DuaAnchor.asr => SalahPrayer.asr,
      DuaAnchor.maghrib => SalahPrayer.maghrib,
      DuaAnchor.isha => SalahPrayer.isha,
      DuaAnchor.lastThird => null,
    };

    for (final choice in settings.myselfTimes) {
      if (choice.isClock) {
        for (final day in days) {
          final clock = day.timeFor(SalahPrayer.dhuhr);
          add(
            DateTime(
              clock.year,
              clock.month,
              clock.day,
              choice.minuteOfDay ~/ 60,
              choice.minuteOfDay % 60,
            ),
          );
        }
        continue;
      }
      if (choice.anchor.isLastThird) {
        final firstDay = DateTime(current.year, current.month, current.day - 1);
        for (var i = 0; i <= policy.duaDays; i++) {
          final date = DateTime(
            firstDay.year,
            firstDay.month,
            firstDay.day + i,
          );
          final night = prayerTimeService.qiyamForNight(settings, date);
          if (night != null) add(night.start);
        }
        continue;
      }
      final prayer = anchorPrayer(choice.anchor)!;
      final lead = Duration(minutes: choice.leadMinutes);
      for (final day in days) {
        add(day.timeFor(prayer).subtract(lead));
      }
    }

    out.sort((a, b) => a.scheduledAtMillis.compareTo(b.scheduledAtMillis));
    final cap = policy.maxMyselfReminders;
    if (cap != null && out.length > cap) {
      out.removeRange(cap, out.length);
    }
    return out;
  }

  /// One individual du'a per chosen time. The topic rotates by day so the
  /// same du'a is not always first. Feelings are skipped, because those
  /// need a choice before a du'a can open.
  List<({ScheduledReminder reminder, String topicId})> _individualDuaReminders(
    PrayerSettings settings, {
    required List<PrayerDayTimes> days,
    required tz.TZDateTime current,
    required tz.Location location,
    required Set<int> usedIds,
  }) {
    final topics = [
      for (final topic in kDuaMyselfSessionTopics)
        if (topic.entryId != null) topic,
    ];
    if (!_hasPremium ||
        !settings.individualDuaReminderEnabled ||
        settings.individualDuaTimes.isEmpty ||
        topics.isEmpty) {
      return const [];
    }
    final horizon = current.add(Duration(days: policy.duaDays));
    final out = <({ScheduledReminder reminder, String topicId})>[];

    void add(DateTime at, DateTime dayDate, int slot) {
      final time = tz.TZDateTime.from(at, location);
      if (!time.isAfter(current) || time.isAfter(horizon)) return;
      final id = LocalNotificationService.individualDuaNotificationIdFor(time);
      if (!usedIds.add(id)) return;
      final epochDay =
          DateTime.utc(
            dayDate.year,
            dayDate.month,
            dayDate.day,
          ).millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay;
      out.add((
        reminder: ScheduledReminder(
          notificationId: id,
          prayer: SalahPrayer.fajr,
          scheduledAtMillis: time.millisecondsSinceEpoch,
          kind: ReminderKind.individual,
        ),
        topicId: topics[(epochDay + slot) % topics.length].id,
      ));
    }

    SalahPrayer? anchorPrayer(DuaAnchor anchor) => switch (anchor) {
      DuaAnchor.fajr => SalahPrayer.fajr,
      DuaAnchor.dhuhr => SalahPrayer.dhuhr,
      DuaAnchor.asr => SalahPrayer.asr,
      DuaAnchor.maghrib => SalahPrayer.maghrib,
      DuaAnchor.isha => SalahPrayer.isha,
      DuaAnchor.lastThird => null,
    };

    for (var slot = 0; slot < settings.individualDuaTimes.length; slot++) {
      final choice = settings.individualDuaTimes[slot];
      if (choice.isClock) {
        for (final day in days) {
          final clock = day.timeFor(SalahPrayer.dhuhr);
          add(
            DateTime(
              clock.year,
              clock.month,
              clock.day,
              choice.minuteOfDay ~/ 60,
              choice.minuteOfDay % 60,
            ),
            day.date,
            slot,
          );
        }
        continue;
      }
      if (choice.anchor.isLastThird) {
        final firstDay = DateTime(current.year, current.month, current.day - 1);
        for (var i = 0; i <= policy.duaDays; i++) {
          final date = DateTime(
            firstDay.year,
            firstDay.month,
            firstDay.day + i,
          );
          final night = prayerTimeService.qiyamForNight(settings, date);
          if (night != null) add(night.start, date, slot);
        }
        continue;
      }
      final prayer = anchorPrayer(choice.anchor)!;
      final lead = Duration(minutes: choice.leadMinutes);
      for (final day in days) {
        add(day.timeFor(prayer).subtract(lead), day.date, slot);
      }
    }

    out.sort(
      (a, b) =>
          a.reminder.scheduledAtMillis.compareTo(b.reminder.scheduledAtMillis),
    );
    final cap = policy.maxIndividualDuaReminders;
    if (cap != null && out.length > cap) {
      out.removeRange(cap, out.length);
    }
    return out;
  }

  /// The next main prayer reminder that has not fired yet, from the
  /// persisted schedule. Follow-ups and snoozes are excluded — they are
  /// supporting reminders, not the "next reminder" the user cares about.
  ScheduledReminder? nextScheduledReminder() {
    final reminders = repository.loadScheduledReminders();
    final nowMillis = now().millisecondsSinceEpoch;
    ScheduledReminder? next;
    for (final r in reminders) {
      if (r.kind != ReminderKind.prayer) continue;
      if (r.scheduledAtMillis <= nowMillis) continue;
      if (next == null || r.scheduledAtMillis < next.scheduledAtMillis) {
        next = r;
      }
    }
    return next;
  }

  /// Whether a recalculation is due because the calendar day rolled over
  /// since the last calculation (in the user's timezone).
  bool isRecalculationDue(PrayerSettings settings) {
    final last = repository.loadLastCalculationDate();
    if (last == null) return true;
    final timezone = settings.timezone;
    if (timezone == null) return true;
    final location = tz.getLocation(timezone);
    final lastLocal = tz.TZDateTime.from(last, location);
    final nowLocal = tz.TZDateTime.from(now(), location);
    return lastLocal.year != nowLocal.year ||
        lastLocal.month != nowLocal.month ||
        lastLocal.day != nowLocal.day;
  }

  /// Whether the device has moved far enough (> ~10 km) that prayer times
  /// should be recalculated.
  bool hasLocationChangedSignificantly(double latitude, double longitude) {
    final last = repository.loadLastKnownCoordinates();
    if (last == null) return true;
    // ~0.1 degrees is roughly 11 km; ample precision for prayer times.
    return (last.latitude - latitude).abs() > 0.1 ||
        (last.longitude - longitude).abs() > 0.1;
  }

  /// Cancels OS-pending notifications with no matching persisted record.
  /// Best-effort: a failed query is logged and skipped rather than blocking
  /// scheduling on a transient platform-channel error.
  Future<void> _cancelOrphans() async {
    List<int> actualIds;
    try {
      actualIds = await notificationScheduler.pendingIds();
    } catch (e) {
      debugPrint('pendingIds query failed during reconciliation: $e');
      return;
    }
    final persisted = repository.loadScheduledReminders();
    final recon = reconcile(
      persisted: persisted,
      actualPendingIds: actualIds.toSet(),
      ignoredIds: const {LocalNotificationService.testNotificationId},
    );
    await Future.wait(recon.orphanedInOs.map(notificationScheduler.cancel));
  }

  /// Cancels persisted reminders and returns the future snoozes that were
  /// kept (when [keepFutureSnoozes] is true) so they can be carried into the
  /// next persisted schedule.
  Future<List<ScheduledReminder>> _cancelPersisted({
    required bool keepFutureSnoozes,
  }) async {
    final old = repository.loadScheduledReminders();
    final nowMillis = now().millisecondsSinceEpoch;
    final kept = <ScheduledReminder>[];
    final toCancel = <int>{};
    for (final reminder in old) {
      if (keepFutureSnoozes &&
          reminder.kind == ReminderKind.snooze &&
          reminder.scheduledAtMillis > nowMillis) {
        kept.add(reminder);
        continue;
      }
      toCancel.add(reminder.notificationId);
    }
    // The saved list is not the whole clock. A reschedule that overlapped
    // another, or an older build, can leave an alarm the list no longer
    // names. Those still fire: an Asr alert at 3 a.m. beside the real
    // afternoon one. Anything pending that is not a snooze the user asked
    // to keep is cleared here, then the fresh schedule is written.
    var untracked = 0;
    try {
      final pending = await notificationScheduler.pendingIds();
      final keepIds = {for (final snooze in kept) snooze.notificationId};
      for (final id in pending) {
        if (keepIds.contains(id) || !toCancel.add(id)) continue;
        untracked++;
      }
    } catch (e) {
      debugPrint('pendingIds failed while clearing old reminders: $e');
    }
    if (untracked > 0) {
      debugPrint(
        'Cleared $untracked reminder(s) that were still set but no longer on the list.',
      );
    }
    // Cancel every id concurrently rather than one-at-a-time. Each
    // individual cancel() already awaits its own native calls internally
    // (guard window + direct-launch alarm + plugin), which is what fixes
    // the same-id cancel/schedule ordering race (see cancel()'s doc). That
    // guarantee only requires THIS WHOLE cancel phase to finish before the
    // schedule phase below starts (enforced by awaiting Future.wait here) —
    // it does not require cancelling id A to finish before cancelling
    // unrelated id B starts. Dispatching them together turns what used to
    // be dozens of sequential native round-trips (very noticeable as UI
    // lag on every single settings change) into one concurrent batch.
    await Future.wait(toCancel.map(notificationScheduler.cancel));
    await repository.saveScheduledReminders(kept);
    return kept;
  }
}
