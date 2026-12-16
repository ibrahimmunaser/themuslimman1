import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:seerah_app/core/app_log.dart';
import 'package:seerah_app/core/app_splash.dart';
import 'package:seerah_app/core/constants/app_constants.dart';
import 'package:seerah_app/core/premium/premium_access.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../iman_heart/iman_heart_service.dart';
import '../models/city.dart';
import '../models/dua.dart';
import '../models/prayer_day_times.dart';
import '../models/prayer_response.dart';
import '../models/prayer_settings.dart';
import '../models/salah_prayer.dart';
import '../models/scheduled_reminder.dart';
import '../models/voluntary_prayer_times.dart';
import '../repositories/prayer_settings_repository.dart';
import '../services/app_guard_service.dart';
import '../services/city_database.dart';
import '../services/decline_flow.dart';
import '../services/diagnostics_log.dart';
import '../services/geocoding_service.dart';
import '../services/local_notification_service.dart';
import '../services/location_service.dart';
import '../services/ios_alarmkit_service.dart';
import '../services/ios_app_guard_service.dart';
import '../services/prayer_scheduler_service.dart';
import '../services/prayer_time_service.dart';
import '../services/timezone_service.dart';

/// Central app state: owns settings, today's prayer times, and coordinates
/// recalculation + rescheduling on every relevant trigger:
/// app launch, midnight rollover, location change, timezone change,
/// settings change, and manual "Recalculate".
class AppController extends ChangeNotifier with WidgetsBindingObserver {
  final PrayerSettingsRepository repository;
  final PrayerTimeService prayerTimeService;
  final LocationService locationService;
  final TimezoneService timezoneService;
  final LocalNotificationService notificationService;

  /// The same [NotificationScheduler] passed to [schedulerService] (the
  /// hybrid AlarmKit/local scheduler on iOS 26+, or [notificationService]
  /// itself elsewhere). Cancellation of a primary reminder MUST go through
  /// this rather than [notificationService] directly — a primary occurrence
  /// may be backed by an AlarmKit alarm, which [notificationService] alone
  /// cannot cancel. Defaults to [notificationService] so existing callers
  /// (and every non-iOS platform) are unaffected.
  final NotificationScheduler notificationScheduler;
  final PrayerSchedulerService schedulerService;
  final GeocodingService geocodingService;

  /// iOS 26+ AlarmKit bridge. Null on Android / when unused.
  final IosAlarmKitService? alarmKitService;

  /// Android-only App Guard bridge (no-op elsewhere — see AppGuardService).
  final AppGuardService appGuardService;

  /// iOS-only App Guard (Screen Time) bridge (no-op elsewhere — see
  /// IosAppGuardService).
  final IosAppGuardService iosAppGuardService;

  /// Set by the app shell so notification taps can navigate.
  /// [actionId] is the notification action that was tapped (e.g. "Pray Now"),
  /// or null for a plain body tap.
  void Function(SalahNotificationPayload payload, String? actionId)?
  onOpenReminder;

  /// Set by the app shell when AlarmKit Answer delivers a pending payload
  /// (cold start / resume).
  void Function(AlarmKitAnswer answer)? onAlarmKitAnswer;

  /// Set by the app shell: called when a prayer enters while the app is in
  /// the foreground, so the incoming call screen can be presented with zero
  /// taps. This is the only zero-tap path iOS allows (a notification there
  /// can never auto-open UI); on Android it complements the full-screen
  /// intent, which the OS typically downgrades to a heads-up banner while
  /// the app is already visible.
  void Function(SalahPrayer prayer)? onPrayerEntered;

  /// Set by the app shell: called when a native direct-launch alarm
  /// (Android; see IncomingCallAlarmService) already force-foregrounded the
  /// app before [onPrayerEntered] could fire — e.g. the app was killed or
  /// backgrounded in another app when the prayer entered. Checked at
  /// startup and on every resume; complements [onPrayerEntered], which only
  /// fires while the app is already visible.
  void Function(SalahPrayer prayer)? onPendingIncomingCall;

  /// A guarded app was opened. Show the prayer call for [prayer] in the
  /// main app. [blockedPackage] is returned to if they Decline.
  void Function(SalahPrayer prayer, String blockedPackage)? onGuardScreen;

  /// Set by the app shell: called when a native direct-launch alarm
  /// (Android; see IncomingCallAlarmService) force-foregrounded the app for
  /// a du'a reminder with the full-screen takeover on, before the user
  /// tapped anything — e.g. the app was killed or backgrounded in another
  /// app when the reminder came due. [personId] is null for the general
  /// "loved ones" du'a. Checked at startup and on every resume, same as
  /// [onPendingIncomingCall].
  void Function(String? personId)? onPendingIncomingDua;

  /// Same as [onPendingIncomingDua], for a guided du'a-for-yourself reminder.
  void Function()? onPendingIncomingMyself;

  /// Same path for one individual du'a. The argument is the topic id.
  void Function(String? topicId)? onPendingIncomingIndividual;

  PrayerSettings _settings = const PrayerSettings();
  PrayerDayTimes? _today;
  ScheduledReminder? _nextReminder;
  bool _initialized = false;
  String? _statusMessage;
  LocationResultStatus? _lastLocationStatus;
  bool _notificationsPermitted = false;
  bool _exactAlarmsAvailable = true;
  bool _alarmKitAvailable = false;
  String _alarmKitAuthStatus = 'unavailable';

  /// Cached "Display over other apps" state (Android only) — see
  /// [hasReliableCallScreenPermission] for what it's for. Refreshed at
  /// init and on every app resume so [shouldShowCallScreenOverlayBanner]
  /// stays accurate without every Home rebuild hitting the platform
  /// channel.
  bool _reliableCallScreenPermission = true;

  /// Cached Android 14+ full-screen-intent permission. Separate from
  /// [_reliableCallScreenPermission]: overlay can be on while this is still
  /// off, and then every reminder stays a banner.
  bool _fullScreenIntentPermitted = true;

  /// Memoized next prayer so the per-second countdown never triggers a full
  /// astronomical recalculation. Invalidated when the cached prayer's time
  /// passes or when settings/location/timezone change.
  MapEntry<SalahPrayer, DateTime>? _cachedNextPrayer;

  Timer? _midnightTimer;
  Timer? _prayerWatchTimer;

  /// Whether the app is currently visible. The foreground prayer watch only
  /// presents the call screen while this is true.
  bool _inForeground = true;

  AppController({
    required this.repository,
    required this.prayerTimeService,
    required this.locationService,
    required this.timezoneService,
    required this.notificationService,
    required this.schedulerService,
    required this.geocodingService,
    NotificationScheduler? notificationScheduler,
    this.alarmKitService,
    AppGuardService? appGuardService,
    IosAppGuardService? iosAppGuardService,
  }) : notificationScheduler = notificationScheduler ?? notificationService,
       appGuardService = appGuardService ?? AppGuardService(),
       iosAppGuardService = iosAppGuardService ?? IosAppGuardService();

  PrayerSettings get settings => _settings;
  PrayerDayTimes? get today => _today;
  ScheduledReminder? get nextReminder => _nextReminder;
  bool get initialized => _initialized;
  String? get statusMessage => _statusMessage;
  LocationResultStatus? get lastLocationStatus => _lastLocationStatus;
  bool get notificationsPermitted => _notificationsPermitted;

  /// Android: "Display over other apps" is granted, so the call screen can
  /// pop up by itself. True where it does not apply.
  bool get callScreenOverlayPermitted => _reliableCallScreenPermission;

  /// Android 14+: the system will launch a full-screen reminder. True where
  /// that permission does not exist.
  bool get fullScreenIntentPermitted => _fullScreenIntentPermitted;

  /// Whether AlarmKit is present on this device (iOS 26+ SDK / runtime).
  bool get alarmKitAvailable => _alarmKitAvailable;

  /// `authorized` | `denied` | `notDetermined` | `unavailable`
  String get alarmKitAuthStatus => _alarmKitAuthStatus;

  bool get alarmKitAuthorized => _alarmKitAuthStatus == 'authorized';

  /// Whether Android exact alarms are available. When false, reminders use
  /// inexact scheduling and may be delayed by the OS — surfaced honestly in
  /// Settings instead of pretending reminders are precise.
  bool get exactAlarmsAvailable => _exactAlarmsAvailable;

  /// Next prayer of today/tomorrow with its time, or null when the location
  /// is not configured yet. Memoized: recalculated only when the cached
  /// value expires (its time passes) or settings change, so per-second UI
  /// ticks stay cheap.
  MapEntry<SalahPrayer, DateTime>? get nextPrayer {
    if (!_settings.hasLocation || _settings.timezone == null) return null;
    final cached = _cachedNextPrayer;
    if (cached != null && cached.value.isAfter(nowInUserZone())) {
      return cached;
    }
    try {
      _cachedNextPrayer = prayerTimeService.nextPrayer(_settings);
      return _cachedNextPrayer;
    } catch (_) {
      return null;
    }
  }

  PrayerSettings? _voluntarySettings;
  DateTime? _voluntaryDay;
  VoluntaryPrayerTimes? _cachedVoluntary;

  /// Duha (today) and Qiyam (the coming/current night) windows, or null when
  /// no location is set. Memoized like [nextPrayer]: recomputed only when
  /// settings change, the calendar day rolls over, or the cached Qiyam
  /// window has ended — so the per-second countdown rebuilds stay cheap.
  VoluntaryPrayerTimes? get voluntaryTimes {
    if (!_settings.hasLocation || _settings.timezone == null) return null;
    final now = nowInUserZone();
    final day = DateTime(now.year, now.month, now.day);
    final cached = _cachedVoluntary;
    if (cached != null &&
        identical(_voluntarySettings, _settings) &&
        _voluntaryDay == day &&
        (cached.qiyamEnd == null || cached.qiyamEnd!.isAfter(now))) {
      return cached;
    }
    try {
      _cachedVoluntary = prayerTimeService.voluntaryTimes(_settings, now: now);
      _voluntarySettings = _settings;
      _voluntaryDay = day;
      return _cachedVoluntary;
    } catch (_) {
      return null;
    }
  }

  DateTime nowInUserZone() {
    final timezone = _settings.timezone;
    if (timezone == null) return DateTime.now();
    try {
      return tz.TZDateTime.now(tz.getLocation(timezone));
    } catch (_) {
      return DateTime.now();
    }
  }

  // ------------------------------------------------------------------- init

  Future<void> initialize() async {
    WidgetsBinding.instance.addObserver(this);
    TimezoneService.ensureInitialized();

    final loaded = repository.loadSettings();
    _settings = loaded.migrateAlerts();
    if (!loaded.alertsMigrated) {
      await repository.saveSettings(_settings);
    }
    await repository.givePeopleTheirOwnDuaMode(_settings.duaDisplayMode);

    var handledNotificationOpen = false;
    notificationService.onNotificationTap = (payload, actionId) {
      AppLog.info('Notification tapped', {
        'notification_type': payload.type,
        'action_id': actionId,
        'prayer': payload.prayer?.name,
      });
      // Defensive: "Decline" is normally handled in the background
      // isolate, but if the platform routes it here, snooze without any UI.
      if (actionId == LocalNotificationService.actionDecline ||
          actionId == 'remind_later') {
        final prayer = payload.prayer;
        if (prayer != null) snooze(prayer);
        return;
      }
      handledNotificationOpen = true;
      onOpenReminder?.call(payload, actionId);
    };
    await notificationService.initialize();

    // Capture cold-start launch details immediately after plugin init.
    // Waiting until after location/reschedule can lose the response on iOS
    // if the plugin already delivered it via onDidReceiveNotificationResponse,
    // and delays presentation long enough that users only see Home.
    final launch = await notificationService.getLaunchDetails();

    // While the first-run intro is still ahead, only LOOK at the permission:
    // the intro's "Set up your prayers" page asks for each one with an
    // explanation, before the tour. Asking here put a system dialog on top
    // of the language picker.
    final introDone =
        repository.prefs.getBool(AppConstants.keyMajorUpdateIntroSeen) ?? false;
    _notificationsPermitted = introDone
        ? await notificationService.requestPermissions()
        : await notificationService.areNotificationsEnabled();
    _exactAlarmsAvailable = await notificationService.canScheduleExactAlarms();
    // The permissions that decide whether any reminder can reach the user —
    // the first thing to check when someone says "I never got a notification".
    AppLog.info('Notification environment', {
      'notifications_permitted': _notificationsPermitted,
      'exact_alarms_available': _exactAlarmsAvailable,
      'notifications_enabled_setting': _settings.notificationsEnabled,
      'call_screen_enabled': _settings.callScreenEnabled,
      'dua_enabled': _settings.duaReminderEnabled,
      'platform': Platform.operatingSystem,
    });

    final alarmKit = alarmKitService;
    if (alarmKit != null) {
      alarmKit.ensureListening();
      _alarmKitAvailable = await alarmKit.isAvailable();
      _alarmKitAuthStatus = await alarmKit.authorizationStatus();
    }

    if (!kIsWeb && Platform.isAndroid) {
      notificationService.listenForPendingIncomingCall(() {
        unawaited(_checkPendingIncomingCall());
      });
      appGuardService.listenForGuardCall(() {
        unawaited(_checkPendingGuardScreen());
      });
      _reliableCallScreenPermission = await notificationService
          .hasIncomingCallOverlayPermission();
      _fullScreenIntentPermitted = await notificationService
          .canUseFullScreenIntent();
    }

    // Detect timezone (handles first run and timezone changes while closed).
    final detectedTimezone = await timezoneService.detectTimezone();
    final isFirstRun = _settings.timezone == null;
    if (_settings.timezone != detectedTimezone &&
        (_settings.locationSource == LocationSource.device || isFirstRun)) {
      _settings = _settings.copyWith(timezone: detectedTimezone);
      await repository.saveSettings(_settings);
    }

    // Try device location if that is the chosen source. Lifecycle paths are
    // passive: they never show a permission prompt. Prompts happen only on
    // explicit user actions ("Use current location" buttons).
    if (_settings.locationSource == LocationSource.device) {
      await _refreshDeviceLocation(
        silent: true,
        mayPrompt: false,
        followPlace: false,
      );
    }
    // A location already saved picks up its place's method, Asr rule, and
    // high-latitude rule. A choice made in Settings is left as it is.
    await _applyCountryMethod();

    if (AppSplash.playing) {
      // The opening animation is on screen. Work out today's times now so
      // the screens are ready, and write the reminders once the animation
      // has left: rewriting them is the slowest part of startup and made
      // the animation stutter. The reminders written on the previous run
      // stay in place until then, so nothing is missed in between.
      _calculateToday();
      unawaited(AppSplash.settled.then((_) => recalculateAndReschedule()));
    } else {
      await recalculateAndReschedule();
    }

    // Must run before the first read of `guardEnabled` below: grandfathers
    // this install into App Guard if it was already switched on for free,
    // before Premium gating existed.
    await repository.ensureGuardGrandfatherMigration();

    // Re-mirror the persisted guard selection to the native side on every
    // launch — cheap, and guards against the native-only prefs file ever
    // drifting from what Settings shows (e.g. after a backup restore that
    // only restored the Dart-side SharedPreferences file).
    if (appGuardService.isSupported) {
      unawaited(appGuardService.setGuardEnabled(guardEnabled));
      unawaited(appGuardService.setGuardedPackages(repository.guardedPackages));
    }
    if (iosAppGuardService.isPlatformIOS) {
      unawaited(iosAppGuardService.setGuardEnabled(guardEnabled));
    }

    // Cold-start from a notification tap. Skip if the plugin already
    // delivered the same response through onDidReceiveNotificationResponse
    // during initialize() (common on iOS).
    if (launch != null && !handledNotificationOpen) {
      onOpenReminder?.call(launch.payload, launch.actionId);
    }

    _scheduleMidnightRecalculation();
    _schedulePrayerWatch();
    _initialized = true;
    notifyListeners();

    // Android: a prayer may have entered (and force-launched the app — see
    // IncomingCallAlarmService) while this cold start was already underway.
    unawaited(_checkPendingIncomingCall());
    unawaited(_checkPendingGuardScreen());
  }

  Future<void> _checkPendingGuardScreen() async {
    try {
      final pending = await appGuardService.consumeGuardScreen();
      if (pending == null) return;
      onGuardScreen?.call(pending.prayer, pending.blockedPackage);
    } catch (e) {
      debugPrint('_checkPendingGuardScreen failed: $e');
    }
  }

  /// Decline on a guard call returns to the app that was covered.
  Future<void> returnFromGuard(String package) =>
      appGuardService.returnToGuardedApp(package);

  /// Checks for a call recorded by the native direct-launch alarm — a
  /// prayer, or a du'a reminder with the full-screen takeover on — and, if
  /// found, hands it to [onPendingIncomingCall] / [onPendingIncomingDua]. A
  /// no-op (and cheap) on every platform/build where nothing is pending.
  /// Called at startup and on every app resume — see [_onAppResumed].
  Future<void> _checkPendingIncomingCall() async {
    try {
      final pending = await notificationService.consumePendingIncomingCall();
      if (pending == null) return;
      if (pending.isIndividual) {
        onPendingIncomingIndividual?.call(pending.topicId);
      } else if (pending.isMyself) {
        onPendingIncomingMyself?.call();
      } else if (pending.isDua) {
        onPendingIncomingDua?.call(pending.personId);
      } else if (pending.prayer != null) {
        onPendingIncomingCall?.call(pending.prayer!);
      }
    } catch (e) {
      debugPrint('_checkPendingIncomingCall failed: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _inForeground = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.resumed) {
      _onAppResumed();
    }
  }

  Future<void> _onAppResumed() async {
    // The direct-launch alarm (Android) may be exactly why the app just
    // resumed — check before anything else so the call screen appears
    // immediately rather than after the recalculation work below.
    unawaited(_checkPendingIncomingCall());
    unawaited(_checkPendingGuardScreen());

    // Picks up a grant/revoke of "Display over other apps" made while the
    // app was backgrounded (e.g. the user just came back from Settings),
    // so the Home banner below clears itself without needing a restart.
    unawaited(refreshReliableCallScreenPermission());
    unawaited(refreshFullScreenIntentPermission());
    unawaited(_refreshNotificationPermission());

    // Timezone may have changed while the app was backgrounded (travel/DST
    // zone updates), and the day may have rolled over.
    var needsReschedule = false;

    final detected = await timezoneService.detectTimezone();
    if (_settings.locationSource == LocationSource.device &&
        detected != _settings.timezone) {
      _settings = _settings.copyWith(timezone: detected);
      await repository.saveSettings(_settings);
      needsReschedule = true;
    } else if (_settings.locationSource != LocationSource.device &&
        detected != _settings.timezone) {
      // Device timezone differs from the selected city's timezone (e.g. the
      // user travelled). Keep the city timezone -- prayer times belong to the
      // city -- but recalculate so schedules and countdowns stay correct.
      needsReschedule = true;
    }

    if (schedulerService.isRecalculationDue(_settings)) {
      needsReschedule = true;
    }

    if (_settings.locationSource == LocationSource.device) {
      // Passive: refreshes only when permission is already granted. Never
      // launches a permission prompt from the resume lifecycle.
      final result = await locationService.getCurrentLocationIfPermitted();
      if (result.isSuccess &&
          schedulerService.hasLocationChangedSignificantly(
            result.latitude!,
            result.longitude!,
          )) {
        final nearest = await _nearestCity(result.latitude!, result.longitude!);
        _settings = _conventionForPlace(
          _settings.copyWith(
            latitude: result.latitude,
            longitude: result.longitude,
            locationLabel: nearest == null
                ? _coordinatesLabel(result.latitude!, result.longitude!)
                : 'Near ${nearest.shortLabel}',
          ),
          country: nearest?.country,
          countryCode: nearest?.countryCode,
          onlyIfAutomatic: false,
        );
        await repository.saveSettings(_settings);
        needsReschedule = true;
      }
    }

    if (needsReschedule) {
      await recalculateAndReschedule();
    }
    await refreshAlarmKitAuthorization();
    final pendingAnswer = await alarmKitService?.getPendingAnswer();
    if (pendingAnswer != null) {
      onAlarmKitAnswer?.call(pendingAnswer);
    }
    _scheduleMidnightRecalculation();
    _schedulePrayerWatch();
  }

  void _scheduleMidnightRecalculation() {
    _midnightTimer?.cancel();
    final now = nowInUserZone();
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 0, 1);
    _midnightTimer = Timer(tomorrow.difference(now), () async {
      await recalculateAndReschedule();
      _scheduleMidnightRecalculation();
    });
  }

  /// How long after the calculated prayer time the foreground call waits,
  /// so it lines up with the notification instead of racing ahead of it.
  static const Duration prayerWatchGrace = Duration(seconds: 2);

  /// Delay until the foreground call for a prayer at [prayerAt]. Negative
  /// when that moment has already passed by more than [prayerWatchGrace].
  static Duration prayerWatchDelay({
    required DateTime prayerAt,
    required DateTime now,
  }) => prayerAt.difference(now) + prayerWatchGrace;

  /// True once this prayer's call is finished for today: the user answered,
  /// or the prayer is already marked complete. A second call must not open.
  bool callAlreadySettled(SalahPrayer prayer) {
    if (_settings.periodMode) return true;
    final now = nowInUserZone();
    if (_settledToday(prayer, now)) return true;
    if (repository.isPrayerCompleted(now, prayer)) return true;
    return repository.prayerResponse(now, prayer) ==
        PrayerResponseState.answered;
  }

  final Set<String> _settledCalls = {};

  String _dayKey(DateTime now) =>
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';

  bool _settledToday(SalahPrayer prayer, DateTime now) =>
      _settledCalls.contains('${_dayKey(now)}|${prayer.name}');

  void _rememberSettled(SalahPrayer prayer) {
    _settledCalls.add('${_dayKey(nowInUserZone())}|${prayer.name}');
  }

  /// Arms a timer for the next prayer so the incoming call screen can be
  /// auto-presented (zero taps) if the app is still in the foreground when
  /// the prayer enters. Re-armed after every reschedule and after each fire.
  ///
  /// The scheduled OS notification for the same prayer still fires — it is
  /// the only path that works when the app is backgrounded, locked, or
  /// closed. When the user responds on the auto-presented screen, the
  /// now-redundant delivered notification is cancelled (see
  /// [_cancelDeliveredPrimary]).
  void _schedulePrayerWatch() {
    _prayerWatchTimer?.cancel();
    final next = nextPrayer;
    if (next == null) return;
    // Slightly after the minute so the OS notification (exact alarm) and
    // persisted bookkeeping agree the prayer has entered.
    final delay = prayerWatchDelay(prayerAt: next.value, now: nowInUserZone());
    if (delay.isNegative) return;
    _prayerWatchTimer = Timer(delay, () {
      final prayer = next.key;
      // Only while visible, and only if this occurrence has no response yet
      // (e.g. answered already from the notification banner).
      if (_inForeground &&
          !callAlreadySettled(prayer) &&
          repository.prayerResponse(nowInUserZone(), prayer) == null) {
        onPrayerEntered?.call(prayer);
      }
      _cachedNextPrayer = null;
      _schedulePrayerWatch();
    });
  }

  /// Cancels the already-delivered primary notification for [prayer]'s
  /// current occurrence. Called after the user responds on the
  /// auto-presented (foreground) call screen, where the OS notification for
  /// the same prayer is still sitting in the shade; notification-originated
  /// responses clean themselves up via the platform's auto-cancel instead.
  Future<void> _cancelDeliveredPrimary(SalahPrayer prayer) async {
    final nowMillis = DateTime.now().millisecondsSinceEpoch;
    for (final r in repository.loadScheduledReminders()) {
      if (r.kind == ReminderKind.prayer &&
          r.prayer == prayer &&
          r.scheduledAtMillis <= nowMillis &&
          nowMillis - r.scheduledAtMillis < Duration.millisecondsPerDay) {
        // Goes through the hybrid scheduler (not notificationService
        // directly): on iOS 26+ this occurrence may be an AlarmKit alarm,
        // not a local notification, and only the hybrid scheduler knows
        // which — and can cancel — the right one.
        await notificationScheduler.cancel(r.notificationId);
      }
    }
  }

  // ------------------------------------------------------------ calculation

  /// Lightweight refresh when a prayer enters while the app is open:
  /// invalidates the memoized next prayer and repaints. No notification
  /// rescheduling (the schedule already covers the coming days).
  void refreshNextPrayer() {
    _cachedNextPrayer = null;
    notifyListeners();
  }

  /// Guards [recalculateAndReschedule] against overlapping executions.
  ///
  /// `rescheduleAll` is read-cancel-recompute-schedule: it loads the
  /// currently persisted reminders, cancels them, then schedules a fresh
  /// batch and persists it. Nothing serialized concurrent calls to it, so
  /// e.g. rapidly tapping the Settings -> "Match my local masjid" +/-
  /// stepper (each tap calls [setManualAdjustment] -> [updateSettings] ->
  /// this method, fire-and-forget from the UI) fired N overlapping
  /// `rescheduleAll` calls. Each one computed a *different* prayer time (one
  /// per intermediate minute value, since the adjustment changed on every
  /// tap) and raced to cancel/persist against the others — a later call's
  /// `_cancelPersisted` could read a snapshot that didn't yet include an
  /// earlier call's not-yet-saved notification, so that earlier call's OS
  /// notification was scheduled but never cancelled. Net effect: one real,
  /// live notification left behind for every intermediate minute between
  /// the start and end adjustment, each firing at its own scheduled time —
  /// reported as "a notification every 1 minute" leading up to the prayer.
  ///
  /// Serializing calls (and coalescing bursts into a single trailing run
  /// against the latest settings, rather than queueing every call) makes
  /// each `rescheduleAll` run to completion — including its cancellations —
  /// before the next one starts, so no intermediate schedule can survive.
  bool _rescheduling = false;
  bool _rescheduleAgain = false;

  /// Recalculates today's times and reschedules the reminder window.
  Future<void> recalculateAndReschedule() async {
    if (_rescheduling) {
      _rescheduleAgain = true;
      return;
    }
    _rescheduling = true;
    try {
      do {
        _rescheduleAgain = false;
        await _recalculateAndRescheduleOnce();
      } while (_rescheduleAgain);
    } finally {
      _rescheduling = false;
    }
  }

  /// Works out today's prayer times. Returns whether a location is set.
  bool _calculateToday() {
    _cachedNextPrayer = null;
    if (!(_settings.hasLocation && _settings.timezone != null)) {
      _today = null;
      _statusMessage = 'Set your location to see prayer times.';
      return false;
    }
    try {
      _today = prayerTimeService.calculateForDate(_settings, nowInUserZone());
      _statusMessage = null;
    } catch (e) {
      _today = null;
      _statusMessage = 'Could not calculate prayer times: $e';
    }
    return true;
  }

  Future<void> _recalculateAndRescheduleOnce() async {
    if (_calculateToday()) {
      try {
        await schedulerService.rescheduleAll(_settings);
      } catch (e) {
        debugPrint('Scheduling failed: $e');
        // Surface in the diagnostics report (no user data in entry).
        await DiagnosticsLog.recordError(
          repository.prefs,
          'scheduling',
          'rescheduleAll failed: $e',
        );
      }
      _nextReminder = schedulerService.nextScheduledReminder();
      await _rememberGuardPrayerTimes();
    } else {
      _nextReminder = null;
    }
    _schedulePrayerWatch();
    notifyListeners();
  }

  // --------------------------------------------------------------- location

  /// Explicit user action: may show the OS permission prompt.
  Future<LocationResultStatus> useCurrentLocation() async {
    final status = await _refreshDeviceLocation(
      silent: false,
      mayPrompt: true,
      followPlace: true,
    );
    await recalculateAndReschedule();
    return status;
  }

  Future<LocationResultStatus> _refreshDeviceLocation({
    required bool silent,
    required bool mayPrompt,
    required bool followPlace,
  }) async {
    final result = mayPrompt
        ? await locationService.getCurrentLocation()
        : await locationService.getCurrentLocationIfPermitted();
    _lastLocationStatus = result.status;
    if (result.isSuccess) {
      // GPS is the top priority source. The device timezone is authoritative
      // when the user is physically at the location.
      final detectedTimezone = await timezoneService.detectTimezone();
      final nearest = await _nearestCity(result.latitude!, result.longitude!);
      _settings = _conventionForPlace(
        _settings.copyWith(
          latitude: result.latitude,
          longitude: result.longitude,
          locationLabel: nearest == null
              ? _coordinatesLabel(result.latitude!, result.longitude!)
              : 'Near ${nearest.shortLabel}',
          locationSource: LocationSource.device,
          timezone: detectedTimezone,
        ),
        country: nearest?.country,
        countryCode: nearest?.countryCode,
        onlyIfAutomatic: !followPlace,
      );
      await repository.saveSettings(_settings);
    }
    if (!silent) notifyListeners();
    return result.status;
  }

  /// Sets location from a searched city. The city only provides coordinates;
  /// timezone comes from GeoNames when valid, else is resolved from the
  /// coordinates themselves. Prayer times are always computed from lat/lng.
  Future<void> setCityLocation(City city) async {
    final timezone =
        city.timezone.isNotEmpty &&
            timezoneService.isValidTimezone(city.timezone)
        ? city.timezone
        : timezoneService.timezoneForCoordinates(city.latitude, city.longitude);
    _settings = _conventionForPlace(
      _settings.copyWith(
        latitude: city.latitude,
        longitude: city.longitude,
        locationLabel: city.label,
        locationSource: LocationSource.manualCity,
        timezone: timezone,
      ),
      country: city.country,
      countryCode: city.countryCode,
      onlyIfAutomatic: false,
    );
    await repository.saveSettings(_settings);
    await recalculateAndReschedule();
  }

  Future<void> setManualCoordinates(
    double latitude,
    double longitude,
    String? timezone,
  ) async {
    final resolved =
        timezone ?? timezoneService.timezoneForCoordinates(latitude, longitude);
    final nearest = await _nearestCity(latitude, longitude);
    _settings = _conventionForPlace(
      _settings.copyWith(
        latitude: latitude,
        longitude: longitude,
        locationLabel: nearest == null
            ? _coordinatesLabel(latitude, longitude)
            : 'Near ${nearest.shortLabel}',
        locationSource: LocationSource.manualCoordinates,
        timezone: resolved,
      ),
      country: nearest?.country,
      countryCode: nearest?.countryCode,
      onlyIfAutomatic: false,
    );
    await repository.saveSettings(_settings);
    await recalculateAndReschedule();
  }

  /// Fills in the calculation method, Asr method, and high-latitude rule
  /// for this place.
  ///
  /// [onlyIfAutomatic] leaves a Settings choice alone. Choosing a city or
  /// using the current location passes false, so the place wins.
  PrayerSettings _conventionForPlace(
    PrayerSettings settings, {
    required String? country,
    required String? countryCode,
    required bool onlyIfAutomatic,
  }) {
    final latitude = settings.latitude;
    var method = settings.calculationMethod;
    var methodManual = settings.calculationMethodChosenManually;
    var asr = settings.asrMethod;
    var asrManual = settings.asrMethodChosenManually;
    var high = settings.highLatitudeRule;
    var highManual = settings.highLatitudeRuleChosenManually;

    final suggestedMethod = PrayerSettings.suggestMethodForCountry(
      country,
      countryCode: countryCode,
    );
    if (suggestedMethod != null && (!onlyIfAutomatic || !methodManual)) {
      method = suggestedMethod;
      if (!onlyIfAutomatic) methodManual = false;
    }

    final suggestedAsr = PrayerSettings.suggestAsrMethodForCountry(
      country,
      countryCode: countryCode,
    );
    if (suggestedAsr != null && (!onlyIfAutomatic || !asrManual)) {
      asr = suggestedAsr;
      if (!onlyIfAutomatic) asrManual = false;
    }

    if (latitude != null && (!onlyIfAutomatic || !highManual)) {
      high = PrayerSettings.suggestHighLatitudeRule(latitude);
      if (!onlyIfAutomatic) highManual = false;
    }

    return settings.copyWith(
      calculationMethod: method,
      calculationMethodChosenManually: methodManual,
      asrMethod: asr,
      asrMethodChosenManually: asrManual,
      highLatitudeRule: high,
      highLatitudeRuleChosenManually: highManual,
    );
  }

  /// Applies the saved place's convention where Settings has not overridden it.
  Future<void> _applyCountryMethod() async {
    if (!_settings.hasLocation) return;
    final nearest = await _nearestCity(
      _settings.latitude!,
      _settings.longitude!,
    );
    final next = _conventionForPlace(
      _settings,
      country: nearest?.country,
      countryCode: nearest?.countryCode,
      onlyIfAutomatic: true,
    );
    if (next.calculationMethod == _settings.calculationMethod &&
        next.asrMethod == _settings.asrMethod &&
        next.highLatitudeRule == _settings.highLatitudeRule) {
      return;
    }
    _settings = next;
    await repository.saveSettings(_settings);
  }

  Future<City?> _nearestCity(double latitude, double longitude) async {
    try {
      return await CityDatabase.instance.nearest(latitude, longitude);
    } catch (e) {
      debugPrint('Nearest-city lookup failed: $e');
      return null;
    }
  }

  String _coordinatesLabel(double latitude, double longitude) =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  // --------------------------------------------------------------- settings

  Future<void> updateSettings(PrayerSettings updated) async {
    _settings = updated;
    // Paint the new choice before the reminder reschedule, which can take
    // a moment. The reschedule notifies again when it finishes.
    notifyListeners();
    await repository.saveSettings(_settings);
    await recalculateAndReschedule();
  }

  /// Saves a display-only change, such as Quran text size. Prayer reminders
  /// stay on the schedule they already have.
  Future<void> saveAppearance(PrayerSettings updated) async {
    _settings = updated;
    notifyListeners();
    await repository.saveSettings(_settings);
  }

  // ---------------------------------------------------- du'a for loved ones

  /// The people the user wants to be reminded to make du'a for (stored on
  /// this device only).
  List<DuaPerson> get duaPeople => repository.loadDuaPeople();

  /// Saves the people list, then reschedules so the du'a reminders pick up
  /// the new names straight away.
  Future<void> setDuaPeople(List<DuaPerson> people) async {
    await repository.saveDuaPeople(people);
    await recalculateAndReschedule();
  }

  Future<void> setManualAdjustment(SalahPrayer prayer, int minutes) async {
    final adjustments = Map<SalahPrayer, int>.from(_settings.manualAdjustments)
      ..[prayer] = minutes;
    await updateSettings(_settings.copyWith(manualAdjustments: adjustments));
  }

  // ------------------------------------------------------------ notifications

  /// The Notifications row in Salah settings.
  ///
  /// When reminders are already allowed, the row opens this app's system
  /// notification page. Asking again would return immediately and look like
  /// the tap did nothing. When they are not allowed, ask once; if Android
  /// will not show the prompt, open that same page.
  Future<void> requestNotificationPermission() async {
    final already = await notificationService.areNotificationsEnabled();
    if (already) {
      _notificationsPermitted = true;
      notifyListeners();
      await _openSystemNotificationSettings();
      return;
    }
    _notificationsPermitted = await notificationService.requestPermissions();
    notifyListeners();
    if (!_notificationsPermitted) {
      await _openSystemNotificationSettings();
    }
  }

  /// First-run setup: asks for notifications (and, on Android, exact alarms),
  /// then writes the reminders now that they can be delivered. Unlike
  /// [requestNotificationPermission] this never opens system settings by
  /// itself after a "no" — the setup page shows the row as not allowed.
  Future<void> requestReminderPermissionsForSetup() async {
    _notificationsPermitted = await notificationService.requestPermissions();
    _exactAlarmsAvailable = await notificationService.canScheduleExactAlarms();
    notifyListeners();
    if (_settings.hasLocation) await recalculateAndReschedule();
  }

  /// First-run setup, new installs only: turns the du'a reminders on if
  /// notifications were allowed, and their full-screen takeover on if
  /// "Display over other apps" was allowed too (the same permission the
  /// prayer call screen uses). A switch is never left on without the
  /// permission it needs. Anything the user declined stays off, and can be
  /// switched on later from the du'a reminders page.
  Future<void> applyDuaDefaultsFromPermissions() async {
    await refreshSetupPermissions();
    final notifications = _notificationsPermitted;
    final overlay =
        !kIsWeb && Platform.isAndroid && _reliableCallScreenPermission;
    await updateSettings(
      _settings.copyWith(
        duaReminderEnabled: notifications,
        duaFullScreenEnabled: notifications && overlay,
      ),
    );
  }

  /// Re-reads every permission the setup page shows, for when the user comes
  /// back from system settings.
  Future<void> refreshSetupPermissions() async {
    _notificationsPermitted = await notificationService
        .areNotificationsEnabled();
    _exactAlarmsAvailable = await notificationService.canScheduleExactAlarms();
    await refreshReliableCallScreenPermission();
    await refreshFullScreenIntentPermission();
    notifyListeners();
  }

  Future<void> _refreshNotificationPermission() async {
    final permitted = await notificationService.areNotificationsEnabled();
    if (permitted == _notificationsPermitted) return;
    _notificationsPermitted = permitted;
    notifyListeners();
  }

  Future<void> _openSystemNotificationSettings() async {
    if (!kIsWeb && Platform.isAndroid) {
      await notificationService.openNotificationSettings();
      return;
    }
    await locationService.openAppSettings();
  }

  /// Requests AlarmKit authorization from a clear user action. Does not
  /// re-prompt after denial — use [openAlarmKitSettings] instead.
  Future<String> requestAlarmKitPermission() async {
    final alarmKit = alarmKitService;
    if (alarmKit == null) return 'unavailable';
    final current = await alarmKit.authorizationStatus();
    if (current == 'denied') {
      _alarmKitAuthStatus = current;
      notifyListeners();
      return current;
    }
    _alarmKitAuthStatus = await alarmKit.requestAuthorization();
    notifyListeners();
    if (_alarmKitAuthStatus == 'authorized') {
      await recalculateAndReschedule();
    }
    return _alarmKitAuthStatus;
  }

  Future<void> refreshAlarmKitAuthorization() async {
    final alarmKit = alarmKitService;
    if (alarmKit == null) return;
    _alarmKitAvailable = await alarmKit.isAvailable();
    _alarmKitAuthStatus = await alarmKit.authorizationStatus();
    notifyListeners();
  }

  Future<void> openAlarmKitSettings() async {
    await alarmKitService?.openSystemSettings();
  }

  /// Debug-only: schedule an AlarmKit prayer alert ~1 minute ahead.
  Future<bool> scheduleAlarmKitDebugInOneMinute() async {
    final alarmKit = alarmKitService;
    if (alarmKit == null || !_alarmKitAvailable) return false;
    if (_alarmKitAuthStatus != 'authorized') {
      final status = await requestAlarmKitPermission();
      if (status != 'authorized') return false;
    }
    final prayer = nextPrayer?.key ?? SalahPrayer.dhuhr;
    await alarmKit.scheduleDebugAlarm(prayer: prayer);
    return true;
  }

  Future<void> sendTestNotification() =>
      notificationService.showTestNotification();

  /// Full Decline flow for [prayer]: cancels the pending missed-prayer
  /// follow-up and schedules the configured snooze (idempotently).
  ///
  /// Delegates to the same shared implementation the background notification
  /// action uses, so foreground and background Decline cannot drift apart.
  Future<void> snooze(SalahPrayer prayer) async {
    await repository.savePrayerResponse(
      nowInUserZone(),
      prayer,
      PrayerResponseState.declined,
      DateTime.now(),
    );
    await performDecline(
      prefs: repository.prefs,
      notificationService: notificationService,
      notificationScheduler: notificationScheduler,
      prayer: prayer,
    );
    // If this Decline came from the auto-presented (foreground) call screen,
    // the OS notification for the same prayer is still in the shade; remove
    // it. No-op when the response came from the notification itself.
    await _cancelDeliveredPrimary(prayer);
    notifyListeners();
  }

  /// Records that the reminder UI was closed without choosing Answer or
  /// Decline. Deliberately does NOT schedule a snooze (dismissal is not a
  /// Decline) and does NOT cancel the automatic unanswered follow-up (the
  /// user never chose). Only called where the platform genuinely reports
  /// the dismissal (backing out of the full-screen reminder); shade
  /// swipe-aways provide no reliable callback and are never inferred.
  Future<void> markPrayerDismissed(SalahPrayer prayer) async {
    await repository.savePrayerResponse(
      nowInUserZone(),
      prayer,
      PrayerResponseState.dismissed,
      DateTime.now(),
    );
    notifyListeners();
  }

  // ------------------------------------------------------- prayer completion

  /// Records that the user answered the reminder for [prayer] (they intend
  /// to pray). Cancels the pending "You have not answered yet" follow-up —
  /// they did answer. Completion is confirmed later, never immediately.
  Future<void> markPrayerAnswered(SalahPrayer prayer) async {
    // Remember before any await, so a second trigger that arrives while
    // this save is still running cannot open the call again.
    _rememberSettled(prayer);
    await repository.savePrayerResponse(
      nowInUserZone(),
      prayer,
      PrayerResponseState.answered,
      DateTime.now(),
    );
    await cancelCurrentFollowUp(prayer);
    // Remove the delivered notification if the answer came from the
    // auto-presented (foreground) call screen; no-op otherwise.
    await _cancelDeliveredPrimary(prayer);
    // The native alarm may still be holding a "show the call" flag. Drop
    // it so the next resume does not open the same prayer again.
    await notificationService.consumePendingIncomingCall();
    notifyListeners();
  }

  /// Marks [prayer] completed for today and cancels its pending follow-up.
  Future<void> markPrayerCompleted(SalahPrayer prayer) async {
    await repository.savePrayerCompletion(nowInUserZone(), prayer);
    await ImanHeartService.instance.setPrayer(prayer.name, true);
    await cancelCurrentFollowUp(prayer);
    notifyListeners();
  }

  /// Takes back a completion marked by mistake. Reminders stay as they are.
  Future<void> unmarkPrayerCompleted(SalahPrayer prayer) async {
    await repository.removePrayerCompletion(nowInUserZone(), prayer);
    await ImanHeartService.instance.setPrayer(prayer.name, false);
    notifyListeners();
  }

  /// Whether [prayer]'s time has entered today, so it can be marked as
  /// prayed. True when today's times are not known yet.
  bool hasPrayerEnteredToday(SalahPrayer prayer) {
    final time = _today?.times[prayer];
    return time == null || !nowInUserZone().isBefore(time);
  }

  bool isPrayerCompletedToday(SalahPrayer prayer) =>
      repository.isPrayerCompleted(nowInUserZone(), prayer);

  /// How long after answering before the app gently asks about completion.
  static const Duration completionPromptDelay = Duration(minutes: 10);

  /// The prayer whose completion should be gently confirmed now: the user
  /// answered it today, at least [completionPromptDelay] ago, has not marked
  /// it complete, and its window is still open (the next prayer has not
  /// entered). Null when there is nothing to ask about.
  SalahPrayer? get pendingCompletionPrayer {
    if (_settings.periodMode) return null;
    final now = nowInUserZone();
    for (final prayer in SalahPrayer.values) {
      final answeredAt = repository.prayerAnsweredAt(now, prayer);
      if (answeredAt == null) continue;
      if (repository.isPrayerCompleted(now, prayer)) continue;
      if (DateTime.now().difference(answeredAt) < completionPromptDelay) {
        continue;
      }
      // Window check: only ask while this prayer is still the current one.
      final times = _today?.times;
      if (times != null) {
        final prayerTime = times[prayer];
        if (prayerTime == null || now.isBefore(prayerTime)) continue;
        final next = nextPrayer;
        if (next != null && !now.isBefore(next.value)) continue;
        // If another prayer has entered since, the window is closed.
        final entered = times.entries
            .where((e) => !now.isBefore(e.value))
            .map((e) => e.value)
            .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
        if (entered != null && entered.isAfter(prayerTime)) continue;
      }
      return prayer;
    }
    return null;
  }

  /// Cancels this prayer's follow-ups for the next day. Later days stay,
  /// and a reschedule will not put today's follow-up back once the call
  /// has been answered or declined.
  Future<void> cancelCurrentFollowUp(SalahPrayer prayer) async {
    final reminders = repository.loadScheduledReminders();
    final nowMillis = DateTime.now().millisecondsSinceEpoch;
    final horizon = nowMillis + const Duration(hours: 24).inMilliseconds;
    final remaining = <ScheduledReminder>[];
    var changed = false;
    for (final r in reminders) {
      final isPendingFollowUp =
          r.kind == ReminderKind.followUp &&
          r.prayer == prayer &&
          r.scheduledAtMillis >= nowMillis - 5000 &&
          r.scheduledAtMillis <= horizon;
      if (isPendingFollowUp) {
        await notificationService.cancel(r.notificationId);
        changed = true;
      } else {
        remaining.add(r);
      }
    }
    if (changed) await repository.saveScheduledReminders(remaining);
  }

  // --------------------------------------------------------- debug/insight

  /// Persisted schedule, exposed through the controller so screens never
  /// reach into the repository directly.
  List<ScheduledReminder> get scheduledReminders =>
      repository.loadScheduledReminders();

  DateTime? get lastSchedulingTime => repository.loadLastCalculationDate();

  /// Scheduling health snapshot for the debug screen.
  ({
    int primary,
    int followUps,
    int snoozes,
    DateTime? lastPrimaryAt,
    double daysOfCoverage,
  })
  get schedulingStats {
    final reminders = repository.loadScheduledReminders();
    var primary = 0, followUps = 0, snoozes = 0;
    DateTime? lastPrimaryAt;
    for (final r in reminders) {
      switch (r.kind) {
        case ReminderKind.prayer:
          primary++;
          if (lastPrimaryAt == null || r.scheduledAt.isAfter(lastPrimaryAt)) {
            lastPrimaryAt = r.scheduledAt;
          }
        case ReminderKind.followUp:
          followUps++;
        case ReminderKind.snooze:
          snoozes++;
        case ReminderKind.refresh:
        case ReminderKind.voluntary:
        case ReminderKind.dua:
        case ReminderKind.myself:
        case ReminderKind.individual:
          break;
      }
    }
    final coverage = lastPrimaryAt == null
        ? 0.0
        : lastPrimaryAt.difference(DateTime.now()).inMinutes / (60 * 24);
    return (
      primary: primary,
      followUps: followUps,
      snoozes: snoozes,
      lastPrimaryAt: lastPrimaryAt,
      daysOfCoverage: coverage < 0 ? 0.0 : coverage,
    );
  }

  // ------------------------------------------------------ one-time guidance

  /// Whether the Android full-screen intent guidance dialog should be shown.
  /// Only Android 14+ (SDK 34) requires the user-granted special permission;
  /// older versions grant USE_FULL_SCREEN_INTENT at install, so the dialog
  /// would be noise there.
  Future<bool> needsFullScreenGuidance() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    if (repository.flagSet(PrayerSettingsRepository.fullScreenGuidanceFlag)) {
      return false;
    }
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      return info.version.sdkInt >= 34;
    } catch (e) {
      debugPrint('SDK version detection failed: $e');
      // Unknown SDK: show the guidance rather than risk silent breakage.
      return true;
    }
  }

  /// User accepted the guidance: mark shown and route to system settings.
  Future<void> acceptFullScreenGuidance() async {
    await repository.setFlag(PrayerSettingsRepository.fullScreenGuidanceFlag);
    await notificationService.requestFullScreenIntent();
  }

  Future<void> dismissFullScreenGuidance() =>
      repository.setFlag(PrayerSettingsRepository.fullScreenGuidanceFlag);

  /// Whether the one-time AlarmKit ("Prayer Alarms") onboarding dialog
  /// should be shown. iOS 26+ only, and only before the user has ever been
  /// asked — once they've made a real choice (authorized or denied) the
  /// one-time dialog stays gone; [shouldShowAlarmKitBanner] takes over as
  /// the ongoing (non-one-time) nudge until it's actually turned on.
  Future<bool> needsAlarmKitGuidance() async {
    if (kIsWeb || !Platform.isIOS) return false;
    if (repository.flagSet(PrayerSettingsRepository.alarmKitGuidanceFlag)) {
      return false;
    }
    return _alarmKitAvailable && _alarmKitAuthStatus == 'notDetermined';
  }

  /// User accepted the guidance: mark shown and request authorization.
  Future<void> acceptAlarmKitGuidance() async {
    await repository.setFlag(PrayerSettingsRepository.alarmKitGuidanceFlag);
    await requestAlarmKitPermission();
  }

  /// Whether the persistent "Prayer Alarms are off" banner should appear on
  /// Home. Unlike the one-time dialog above, this is intentionally NOT
  /// dismissible and keeps showing on every launch until AlarmKit is
  /// actually authorized: a Time Sensitive banner alone is easy to miss for
  /// something this important, and the whole point of AlarmKit here is to
  /// make salah reminders impossible to sleep through.
  bool get shouldShowAlarmKitBanner =>
      !kIsWeb &&
      Platform.isIOS &&
      _alarmKitAvailable &&
      _alarmKitAuthStatus != 'authorized';

  /// Returns the device manufacturer name if it is one of the aggressive
  /// battery-killer OEMs and the guidance has not been shown yet, else null.
  Future<String?> pendingBatteryGuidance() async {
    if (kIsWeb || !Platform.isAndroid) return null;
    if (repository.flagSet(PrayerSettingsRepository.batteryGuidanceFlag)) {
      return null;
    }
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      final manufacturer = info.manufacturer.toLowerCase();
      const aggressive = {
        'xiaomi', 'redmi', 'poco', // Xiaomi family
        'huawei', 'honor', // Huawei family
        'samsung',
        'oneplus',
        'oppo', 'realme', // Oppo family
        'vivo', 'iqoo', // Vivo family
      };
      if (aggressive.contains(manufacturer)) return info.manufacturer;
    } catch (e) {
      debugPrint('Manufacturer detection failed: $e');
    }
    return null;
  }

  Future<void> markBatteryGuidanceShown() =>
      repository.setFlag(PrayerSettingsRepository.batteryGuidanceFlag);

  // -------------------------------------------------------------- app guard

  /// Whether App Guard is supported on this platform at all (Android only).
  bool get guardSupported => appGuardService.isSupported;

  /// App Guard is Premium: on only when it was switched on and this phone
  /// has Premium, OR this install was grandfathered in because it already
  /// had App Guard switched on for free before App Guard became a Premium
  /// feature (see [PrayerSettingsRepository.ensureGuardGrandfatherMigration],
  /// run once from [_init]). The choice itself is kept either way, so it
  /// comes back the moment Premium is (re)gained.
  bool get guardEnabled =>
      repository.guardEnabled && (hasPremium || repository.guardGrandfathered);

  /// True while this phone has Premium (see premium_access.dart).
  bool get hasPremium => premiumFromPrefs(repository.prefs);

  /// True if this install was grandfathered into App Guard for free (see
  /// [PrayerSettingsRepository.guardGrandfathered]) — used by Settings so a
  /// grandfathered, non-Premium user can still turn the switch back on
  /// after turning it off, without hitting the Premium sheet.
  bool get guardGrandfathered => repository.guardGrandfathered;

  /// Premium was gained or lost. Puts the guard and every reminder back in
  /// line with it. Start-up does the same work, so nothing is needed before
  /// the controller has finished starting.
  Future<void> premiumChanged() async {
    if (!_initialized) return;
    final on =
        repository.guardEnabled && (hasPremium || repository.guardGrandfathered);
    if (appGuardService.isSupported) {
      await appGuardService.setGuardEnabled(on);
    }
    if (iosAppGuardService.isPlatformIOS) {
      await iosAppGuardService.setGuardEnabled(on);
    }
    await recalculateAndReschedule();
    notifyListeners();
  }

  List<String> get guardedPackages => repository.guardedPackages;

  /// Both special permissions the guard feature needs. False (not an error)
  /// on unsupported platforms.
  Future<bool> guardHasAllPermissions() => appGuardService.hasAllPermissions();

  Future<bool> guardHasUsageAccess() => appGuardService.hasUsageAccess();

  Future<bool> guardHasOverlayPermission() =>
      appGuardService.hasOverlayPermission();

  /// Whether "Display over other apps" is granted — independent of whether
  /// App Guard is enabled. Without it, the primary call screen can only
  /// appear via the ordinary notification, which Android only auto-presents
  /// full-screen while the device is locked (otherwise it is a tap-required
  /// heads-up banner). Requested via [requestGuardOverlayPermission] — the
  /// same system permission either feature uses.
  Future<bool> hasReliableCallScreenPermission() =>
      notificationService.hasIncomingCallOverlayPermission();

  /// Re-checks "Display over other apps" and caches the result for
  /// [shouldShowCallScreenOverlayBanner]. Call after the user returns from
  /// granting it in system Settings.
  Future<void> refreshReliableCallScreenPermission() async {
    if (kIsWeb || !Platform.isAndroid) return;
    final granted = await hasReliableCallScreenPermission();
    if (granted == _reliableCallScreenPermission) return;
    _reliableCallScreenPermission = granted;
    notifyListeners();
  }

  Future<bool> hasFullScreenIntentPermission() =>
      notificationService.canUseFullScreenIntent();

  Future<void> refreshFullScreenIntentPermission() async {
    if (kIsWeb || !Platform.isAndroid) return;
    final granted = await hasFullScreenIntentPermission();
    if (granted == _fullScreenIntentPermitted) return;
    _fullScreenIntentPermitted = granted;
    notifyListeners();
  }

  /// Opens the Android 14+ "Full screen notifications" page and re-reads
  /// the result when the user comes back.
  Future<void> requestFullScreenIntentPermission() async {
    await notificationService.requestFullScreenIntent();
    await refreshFullScreenIntentPermission();
  }

  /// Whether the persistent "Prayer alarms need one more permission" banner
  /// should appear on Home. Android only. Without "Display over other
  /// apps", Android only auto-presents the call screen's full-screen
  /// notification while the device is locked — otherwise (unlocked, in
  /// another app) it downgrades to a heads-up banner the user must tap,
  /// which is exactly the confusing behavior this banner heads off. Not
  /// dismissible, for the same reason [shouldShowAlarmKitBanner] isn't:
  /// easy to miss once and then never revisit.
  bool get shouldShowCallScreenOverlayBanner =>
      !kIsWeb &&
      Platform.isAndroid &&
      _settings.hasFullScreenAlert &&
      !_reliableCallScreenPermission;

  /// Android 14+ keeps full-screen reminders as banners until this separate
  /// permission is allowed. Overlay being on does not cover it.
  bool get shouldShowFullScreenIntentBanner =>
      !kIsWeb &&
      Platform.isAndroid &&
      (_settings.hasFullScreenAlert ||
          _settings.duaFullScreenEnabled ||
          _settings.myselfFullScreenEnabled ||
          _settings.individualDuaFullScreenEnabled) &&
      !_fullScreenIntentPermitted;

  /// Whether the one-time "Display over other apps" onboarding dialog
  /// should be shown on this launch — for a new install, and once for
  /// existing installs updating into this feature. Android only, and only
  /// before the user has acted on it once; [shouldShowCallScreenOverlayBanner]
  /// (non-dismissible) keeps nudging afterwards for as long as it's
  /// actually still not granted.
  Future<bool> needsOverlayGuidance() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    if (repository.flagSet(PrayerSettingsRepository.overlayGuidanceFlag)) {
      return false;
    }
    return !_reliableCallScreenPermission;
  }

  /// User accepted the guidance: mark shown and route to system settings.
  Future<void> acceptOverlayGuidance() async {
    await repository.setFlag(PrayerSettingsRepository.overlayGuidanceFlag);
    await requestCallScreenOverlayPermission();
    await refreshReliableCallScreenPermission();
  }

  Future<void> dismissOverlayGuidance() =>
      repository.setFlag(PrayerSettingsRepository.overlayGuidanceFlag);

  Future<void> requestGuardUsageAccess() =>
      appGuardService.requestUsageAccess();

  Future<void> requestGuardOverlayPermission() =>
      appGuardService.requestOverlayPermission();

  /// Opens the "Display over other apps" system settings screen so the
  /// primary prayer alert can force-launch the "Allah is calling" screen
  /// reliably. Distinct from [requestGuardOverlayPermission], which is the
  /// same system permission requested from the App Guard section.
  Future<void> requestCallScreenOverlayPermission() =>
      notificationService.requestIncomingCallOverlayPermission();

  Future<List<GuardableApp>> guardableApps() =>
      appGuardService.getInstalledApps();

  /// Turning the feature on/off only ever changes whether a FUTURE guard
  /// window (armed the next time a primary prayer reminder is scheduled —
  /// i.e. after the next [recalculateAndReschedule]) actually shows the
  /// block screen; the native side re-checks [GuardPrefs.isEnabled] at the
  /// moment each window fires, so toggling this also takes effect for any
  /// window already scheduled for later today.
  Future<void> setGuardEnabled(bool enabled) async {
    await repository.saveGuardEnabled(enabled);
    await appGuardService.setGuardEnabled(enabled);
    notifyListeners();
  }

  Future<void> setGuardedPackages(List<String> packages) async {
    await repository.saveGuardedPackages(packages);
    await appGuardService.setGuardedPackages(packages);
    notifyListeners();
  }

  /// Gives the block screen the five daily times, so it can name the prayer
  /// in progress. Duha and Qiyam are left out on purpose.
  Future<void> _rememberGuardPrayerTimes() async {
    if (!guardSupported || !_settings.hasLocation) return;
    final now = nowInUserZone();
    final days = prayerTimeService.calculateRange(
      _settings,
      from: now.subtract(const Duration(days: 1)),
      days: 3,
    );
    final times = <MapEntry<SalahPrayer, DateTime>>[
      for (final day in days) ...day.orderedEntries,
    ];
    await appGuardService.setDailyPrayerTimes(times);
  }

  // ---------------------------------------------------------- iOS app guard

  /// True only on iOS builds that actually have the Screen Time extensions
  /// compiled in (false until ENABLE_SCREEN_TIME_EXTENSIONS=1 ships — see
  /// IOS_SCREEN_TIME_SETUP.md). Checked live, async, since it can't be
  /// known at compile time of this shared Dart code.
  Future<bool> iosGuardSupported() => iosAppGuardService.isSupported();

  Future<String> iosGuardAuthorizationStatus() =>
      iosAppGuardService.authorizationStatus();

  Future<String> requestIosGuardAuthorization() =>
      iosAppGuardService.requestAuthorization();

  /// Presents Apple's own app/category picker. Returns how many were
  /// selected (never which ones — see IosAppGuardService) so the Settings
  /// UI can show "12 apps guarded" without this app ever learning which 12.
  Future<({int appsCount, int categoriesCount})?> presentIosGuardPicker() =>
      iosAppGuardService.presentPicker();

  /// Shares the same persisted flag as Android's [guardEnabled] — only one
  /// platform's guard implementation is ever compiled into a given build,
  /// so there is no ambiguity in reusing it.
  Future<void> setIosGuardEnabled(bool enabled) async {
    await repository.saveGuardEnabled(enabled);
    await iosAppGuardService.setGuardEnabled(enabled);
    // Schedules (or clears) today's DeviceActivitySchedule immediately
    // rather than waiting for the next full reschedule, so toggling the
    // switch visibly takes effect right away.
    if (enabled) {
      final next = schedulerService.nextScheduledReminder();
      if (next != null) {
        unawaited(
          iosAppGuardService.syncSchedule({next.prayer: next.scheduledAt}),
        );
      }
    } else {
      unawaited(iosAppGuardService.cancelAllGuardWindows());
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _prayerWatchTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
