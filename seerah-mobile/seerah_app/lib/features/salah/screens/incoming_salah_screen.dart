import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/app_log.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

import '../models/prayer_alert_mode.dart';
import '../models/salah_prayer.dart';
import '../services/athan_player.dart';
import '../state/app_controller.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';
import '../utils/system_ui.dart';
import '../widgets/prayer_call_scene.dart';

/// How the user left the incoming reminder screen. A null route result
/// (backing out without choosing) is a distinct third outcome — "dismissed"
/// — which the caller records separately and never treats as Decline.
enum IncomingSalahResult {
  /// "Answer" — the user is going to pray; the caller records the answered
  /// state and asks about completion later.
  prayNow,

  /// "Decline" — the configured snooze was scheduled and the declined state
  /// recorded before the screen popped.
  declined,
}

/// Incoming-call style reminder screen.
///
/// The visuals (vector arch scene, stars, rising aura, text, and the
/// Answer/Decline buttons) live in [PrayerCallScene], which the Android
/// App Guard block screen also uses — so both screens are always identical.
/// This widget adds the behavior: ringing vibration/haptics, system UI
/// handling, and what Answer/Decline do.
///
/// The screen always presents exactly two actions — Answer and Decline —
/// creating a real, conscious decision at every prayer. This dichotomy is
/// the core philosophy of the app and must not be softened with alternative
/// wording or optional modes. (Declining is still respectful in behavior:
/// it schedules the configured snooze, never a rejection.)
class IncomingSalahScreen extends StatefulWidget {
  final SalahPrayer prayer;

  /// Optional scheduled fire time (AlarmKit / notification payload).
  final DateTime? scheduledAt;

  /// Optional AlarmKit alarm identifier for diagnostics / cancel.
  final String? alarmId;

  /// The app controller, when the caller has it in hand. Falls back to a
  /// Provider lookup when null (Settings preview). Passing it matters for
  /// auto-presented calls: they're pushed on the root navigator, possibly
  /// before main.dart has mounted the AppController provider, and a lookup
  /// there throws ProviderNotFoundException.
  final AppController? controller;

  /// `duha` or `qiyam` when this screen is for a voluntary prayer. Answer
  /// and Decline only close the screen. They do not record one of the
  /// five prayers.
  final String? voluntaryKey;

  /// Settings preview: Answer and Decline only close the screen. They do
  /// not record a prayer or schedule a snooze. The five-second wait still
  /// runs, the same as a real call.
  final bool preview;

  /// Set when App Guard opened this call over another app. Decline returns
  /// to that app instead of snoozing. The scene is still this prayer's.
  final String? guardPackage;

  /// When set, this screen uses this alert instead of the prayer's saved
  /// symbol. Settings uses it to try one full-screen symbol on its own.
  final PrayerAlertMode? forcedMode;

  const IncomingSalahScreen({
    super.key,
    required this.prayer,
    this.scheduledAt,
    this.alarmId,
    this.controller,
    this.voluntaryKey,
    this.preview = false,
    this.guardPackage,
    this.forcedMode,
  });

  @override
  State<IncomingSalahScreen> createState() => _IncomingSalahScreenState();
}

class _IncomingSalahScreenState extends State<IncomingSalahScreen>
    with WidgetsBindingObserver {
  Timer? _hapticTimer;

  /// How long Answer and Decline stay locked after the full call screen
  /// opens, and the length of one vibration during that wait.
  static const _unlockAfter = Duration(seconds: 5);
  static const _pausePulse = Duration(milliseconds: 1000);

  /// Set once all alerting (vibration, haptics, ringing animation) has been
  /// stopped. Guards every async/timer callback so nothing continues after.
  bool _alertingStopped = false;

  /// True once Answer and Decline may be used. Stays false for the first
  /// five seconds of every full call screen.
  bool _dismissReady = false;

  /// How many of the five seconds have finished. Only meaningful while
  /// [_pauseActive].
  int _pauseDone = 0;
  bool _pauseActive = true;

  /// True after any hardware vibration was started, so stopping the screen
  /// can cancel it — including a pause pulse that began before the ringing
  /// pattern.
  bool _usedHardwareVibrator = false;

  /// Set once the user has chosen Answer or Decline, so a second tap (or a
  /// tap racing the pop) can never trigger a duplicate action.
  bool _actionChosen = false;

  bool _usingVibrator = false;

  final _athan = AthanPlayer();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Hide system bars without immersiveSticky — that mode was leaving
    // Settings with unstable insets (scroll jump) after Preview returned.
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: const [],
    );
    // Lock to portrait so the call layout never rotates.
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    final mode =
        widget.forcedMode ??
        _controller?.settings.alertFor(
          widget.voluntaryKey ?? widget.prayer.name,
        );
    // A missing mode must not become a vibration. Full screen + silent
    // stays quiet. Full screen with the adhan vibrates too.
    final vibrate = mode?.vibrates ?? false;
    unawaited(_runDismissPause(thenRing: vibrate, pulse: vibrate));
    if (mode?.playsAthan ?? false) {
      unawaited(_athan.play(sound: _controller?.settings.athanSound));
    }
  }

  /// The explicit controller if given, else the nearest provider, else null
  /// (never throws — see [IncomingSalahScreen.controller]).
  AppController? get _controller =>
      widget.controller ?? context.read<AppController?>();

  /// Prefers a true repeating ring-like vibration pattern (Android); falls
  /// back to the subtle heavyImpact pulses where patterns are unsupported.
  Future<void> _startRinging() async {
    var patternSupported = false;
    if (!kIsWeb && Platform.isAndroid) {
      try {
        patternSupported = await Vibration.hasVibrator();
      } catch (_) {
        patternSupported = false;
      }
    }
    // The permission check above is async: alerting may have been stopped
    // (action taken, screen popped, app backgrounded) in the meantime.
    if (!mounted || _alertingStopped) return;
    if (patternSupported) {
      _usingVibrator = true;
      _usedHardwareVibrator = true;
      // Double buzz, pause, repeat — the cadence of a ringing phone.
      Vibration.vibrate(pattern: [0, 650, 350, 650, 1400], repeat: 0);
    } else {
      _startRingingHaptics();
    }
  }

  void _startRingingHaptics() {
    _buzz();
    _hapticTimer = Timer.periodic(
      const Duration(milliseconds: 2600),
      (_) => _buzz(),
    );
  }

  /// Holds Answer and Decline for five seconds, counted one second at a
  /// time. A vibrate alert buzzes once each second; a silent one only
  /// waits. Ringing starts when the buttons unlock, so the repeating
  /// pattern doesn't cancel these pulses.
  Future<void> _runDismissPause({
    required bool thenRing,
    required bool pulse,
  }) async {
    final steps = _unlockAfter.inSeconds;
    for (var i = 1; i <= steps; i++) {
      if (!mounted || _alertingStopped) return;
      if (pulse) unawaited(_shortPulse());
      await Future.delayed(
        Duration(milliseconds: _unlockAfter.inMilliseconds ~/ steps),
      );
      if (!mounted || _alertingStopped) return;
      final last = i == steps;
      setState(() {
        _pauseDone = i;
        if (last) {
          _dismissReady = true;
          _pauseActive = false;
        }
      });
    }
    if (!mounted || _alertingStopped || !thenRing) return;
    _startRinging();
  }

  /// One long vibration during the five-second wait. Android uses the
  /// vibrator; everywhere else falls back to a haptic pulse. A silent
  /// alert never calls this.
  Future<void> _shortPulse() async {
    if (!kIsWeb && Platform.isAndroid) {
      try {
        if (await Vibration.hasVibrator()) {
          if (!mounted || _alertingStopped) return;
          _usedHardwareVibrator = true;
          Vibration.vibrate(duration: _pausePulse.inMilliseconds);
          return;
        }
      } catch (_) {}
    }
    if (!mounted || _alertingStopped) return;
    HapticFeedback.heavyImpact();
  }

  /// Two short pulses, like a gentle ring vibration. Subtle on purpose.
  Future<void> _buzz() async {
    if (_alertingStopped) return;
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 160));
    if (_alertingStopped) return;
    HapticFeedback.heavyImpact();
  }

  /// Stops ALL alerting immediately: repeating vibration, the haptic loop
  /// timer, and the ringing-specific animations (via [PrayerCallScene]'s
  /// `ringing` flag). Idempotent — safe to call any number of times, from
  /// any exit path (Answer, Decline, back-out, app lifecycle change,
  /// disposal). The ambient scene motion keeps playing — it's atmosphere,
  /// not a ringing signal — until the route actually pops.
  void _stopAlerting({bool rebuild = true}) {
    if (_alertingStopped) return;
    _alertingStopped = true;
    _hapticTimer?.cancel();
    _hapticTimer = null;
    if (_usingVibrator || _usedHardwareVibrator) {
      _usingVibrator = false;
      _usedHardwareVibrator = false;
      Vibration.cancel();
    }
    unawaited(_athan.stop());
    if (rebuild && mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Don't stop the athan on lifecycle changes. Like a real phone call,
    // the athan should continue playing even when the app is backgrounded,
    // the screen locks, or the notification appears. Only explicit user
    // action (Answer/Decline) or disposal should stop it.
    //
    // The old logic stopped alerting on ANY pause/inactive transition, which
    // caused the athan to cut off immediately on devices where showing the
    // full-screen notification triggered a brief lifecycle change.
  }

  @override
  void dispose() {
    // Covers every remaining exit: route popped, notification cancelled
    // externally while the route unwinds, widget tree teardown.
    _stopAlerting(rebuild: false);
    unawaited(_athan.dispose());
    WidgetsBinding.instance.removeObserver(this);
    restoreAppSystemUi();
    super.dispose();
  }

  Future<void> _answer() async {
    if (_actionChosen || !_dismissReady) return;
    _actionChosen = true;
    _stopAlerting();
    // Restore chrome *before* popping so Settings never paints one frame
    // still missing status/nav insets (that was the scroll glitch).
    restoreAppSystemUi();
    HapticFeedback.selectionClick();
    // Record the answer before the screen closes. Closing the screen
    // resumes the app, and that resume must already know this prayer
    // was answered so it cannot open the call a second time.
    if (widget.voluntaryKey == null && !widget.preview) {
      // A failed save must never trap the person on a call they already
      // answered: the screen closes either way.
      try {
        await _controller?.markPrayerAnswered(widget.prayer);
      } catch (e) {
        debugPrint('Could not record the answered prayer: $e');
        AppLog.warn('Answer could not be recorded', {
          'prayer': widget.prayer.name,
          'error_type': e.runtimeType.toString(),
        });
      }
    }
    if (!mounted) return;
    Navigator.of(context).pop(IncomingSalahResult.prayNow);
  }

  /// Decline: dismisses the screen and schedules the configured snooze.
  /// No-op until the dismiss pause (when enabled) has finished.
  Future<void> _decline() async {
    if (_actionChosen || !_dismissReady) return;
    _actionChosen = true;
    _stopAlerting();
    restoreAppSystemUi();
    final controller = _controller;
    final guardPackage = widget.guardPackage;
    if (guardPackage != null && guardPackage.isNotEmpty) {
      try {
        await controller?.returnFromGuard(guardPackage);
      } catch (e) {
        debugPrint('Could not return to the guarded app: $e');
      }
      if (!mounted) return;
      Navigator.of(context).pop(IncomingSalahResult.declined);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final minutes = controller?.settings.snoozeMinutes;
    var snoozed = true;
    if (widget.voluntaryKey == null && !widget.preview) {
      // If the snooze cannot be set the screen still closes (the person
      // chose to decline), and the "snoozed" confirmation is not shown
      // because it would not be true.
      try {
        await controller?.snooze(widget.prayer);
      } catch (e) {
        snoozed = false;
        debugPrint('Could not set the snooze: $e');
        AppLog.warn('Snooze could not be set', {
          'prayer': widget.prayer.name,
          'error_type': e.runtimeType.toString(),
        });
      }
    }
    if (!mounted) return;
    Navigator.of(context).pop(IncomingSalahResult.declined);
    if (snoozed &&
        widget.voluntaryKey == null &&
        !widget.preview &&
        minutes != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.snoozeConfirmation(minutes))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.voluntaryKey == 'duha'
        ? PrayerPalette.duha
        : widget.voluntaryKey == 'qiyam'
        ? PrayerPalette.qiyam
        : AppTheme.forPrayer(widget.prayer);
    // While the pause is running, neither button nor the back gesture
    // can leave the screen. Both unlock when the third vibration ends.
    return PopScope(
      canPop: _dismissReady,
      child: Scaffold(
        backgroundColor: theme.gradientBottom,
        body: PrayerCallScene(
          prayerLabel: widget.voluntaryKey == 'duha'
              ? 'Duha'
              : widget.voluntaryKey == 'qiyam'
              ? 'Qiyam'
              : widget.prayer.displayName,
          // Duha borrows Fajr's palette, so it must not borrow Fajr's line
          // ("Prayer is better than sleep.") in the middle of the morning.
          supportingLine: widget.voluntaryKey == 'duha'
              ? AppStrings.supportingLineFallback
              : widget.voluntaryKey == 'qiyam'
              ? AppStrings.supportingLineQiyam
              : AppStrings.incomingSupportingLine(widget.prayer),
          palette: theme,
          ringing: !_alertingStopped,
          declineEnabled: _dismissReady,
          showDismissPause: _pauseActive,
          dawn:
              widget.voluntaryKey == null && widget.prayer == SalahPrayer.fajr,
          night: widget.prayer == SalahPrayer.isha,
          // The two voluntary prayers have scenes of their own.
          duha: widget.voluntaryKey == 'duha',
          qiyam: widget.voluntaryKey == 'qiyam',
          dusk: widget.prayer == SalahPrayer.maghrib,
          afternoon: widget.prayer == SalahPrayer.asr,
          noon: widget.prayer == SalahPrayer.dhuhr,
          dismissPauseDone: _pauseDone,
          onAnswer: _answer,
          onDecline: _decline,
        ),
      ),
    );
  }
}
