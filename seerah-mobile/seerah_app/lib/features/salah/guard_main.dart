import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/widgets.dart' as w;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/providers/part_provider.dart';
import '../../l10n/salah_phrases.dart';
import 'package:flutter/services.dart';

import 'package:vibration/vibration.dart';

import 'models/prayer_alert_mode.dart';
import 'models/prayer_settings.dart';
import 'models/salah_prayer.dart';
import 'repositories/prayer_settings_repository.dart';
import 'services/athan_player.dart';
import 'utils/app_strings.dart';
import 'utils/app_theme.dart';
import 'widgets/prayer_call_scene.dart';

/// Separate, lightweight Flutter entrypoint for the App Guard block screen
/// (Android only — see `GuardBlockActivity.kt`).
///
/// Deliberately NOT the app's normal `main()`: this runs in its own engine,
/// launched the instant a guarded app is opened during the 15-minute
/// window after a prayer enters, so it must never depend on
/// `AppController`/`PrayerSettingsRepository`/the rest of the app's state —
/// only on what the native side hands it over [_channel].
@pragma('vm:entry-point')
void guardMain() {
  // Own Flutter engine (not the main app's) — bind before runApp so plugins
  // / MethodChannel are ready the moment GuardBlockActivity attaches.
  WidgetsFlutterBinding.ensureInitialized();

  // This isolate has no crash reporting of its own, and a silent exception
  // here previously meant the window just sat on its native splash forever
  // — which looked like a plain black screen in dark mode. Catch anything
  // that escapes the widget tree and at least log it; in release, also make
  // build-time errors visible so a regression is never mistaken for "just
  // black".
  FlutterError.onError = (details) {
    debugPrint('GuardApp FlutterError: ${details.exceptionAsString()}');
    debugPrintStack(stackTrace: details.stack);
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (details) {
      debugPrint('GuardApp ErrorWidget: ${details.exceptionAsString()}');
      return Container(
        color: AppTheme.deepGreen,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: const w.Text(
          'Allah Is Calling\n(guard screen error — see logs)',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.ivory, fontSize: 16),
        ),
      );
    };
  }
  runZonedGuarded(
    () async {
      // The guard runs in its own engine: read the user's chosen language
      // straight from preferences (no CoursePacks / network).
      var lang = 'en';
      try {
        final prefs = await SharedPreferences.getInstance();
        final saved = prefs.getString('seerah_course_lang');
        if (saved != null && kSupportedCourseLangs.contains(saved)) {
          lang = saved;
        }
      } catch (_) {}
      salahLang = lang;
      runApp(
        ProviderScope(
          overrides: [
            courseLangProvider.overrideWith(
              (ref) => CourseLangNotifier.fixed(lang),
            ),
          ],
          child: const GuardApp(),
        ),
      );
    },
    (error, stack) {
      debugPrint('GuardApp uncaught zone error: $error');
      debugPrintStack(stackTrace: stack);
    },
  );
}

const MethodChannel _channel = MethodChannel(
  'com.themuslimman.seerah/app_guard_screen',
);

class GuardApp extends StatelessWidget {
  const GuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) => Consumer(
        builder: (context, ref, _) => Directionality(
          textDirection: isRtlCourseLang(ref.watch(courseLangProvider))
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child!,
        ),
      ),
      theme: AppTheme.light(),
      home: const GuardShieldScreen(),
    );
  }
}

/// Fetches the current prayer/blocked-app config from the native host
/// (pulled via `getConfig` so it works even on a freshly created, not yet
/// warm, engine) and re-reads it on every subsequent `configure` push (a
/// later guard window reusing the same cached engine).
class GuardShieldScreen extends StatefulWidget {
  const GuardShieldScreen({super.key});

  @override
  State<GuardShieldScreen> createState() => _GuardShieldScreenState();
}

class _GuardShieldScreenState extends State<GuardShieldScreen> {
  SalahPrayer? _prayer;
  bool _loading = true;
  bool _dismissReady = false;
  bool _pauseActive = false;
  int _pauseDone = 0;
  bool _alertingStopped = false;
  bool _actionChosen = false;

  final _athan = AthanPlayer();

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppTheme.deepGreen,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    _channel.setMethodCallHandler(_handleCall);
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'getConfig',
      );
      _applyConfig(result);
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<dynamic> _handleCall(MethodCall call) async {
    if (call.method == 'configure') {
      _applyConfig(call.arguments as Map<dynamic, dynamic>?);
    }
    return null;
  }

  /// The guard engine can be reused across windows, so re-read the user's
  /// language every time a window is configured.
  Future<void> _refreshLang() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final saved = prefs.getString('seerah_course_lang');
      if (saved != null && kSupportedCourseLangs.contains(saved) && mounted) {
        ProviderScope.containerOf(
          context,
          listen: false,
        ).read(courseLangProvider.notifier).setFixed(saved);
      }
    } catch (_) {}
  }

  void _applyConfig(Map<dynamic, dynamic>? data) {
    _refreshLang();
    if (!mounted) return;
    final raw = (data?['prayer'] as String?)?.trim() ?? '';
    final parsed = SalahPrayer.fromName(raw);
    final firstPaint = _loading;
    setState(() {
      _prayer = parsed;
      _loading = false;
    });
    if (firstPaint && parsed != null) {
      unawaited(_runDismissPause(parsed));
    }
  }

  /// Same five-second hold as the in-app prayer call, then the adhan or
  /// vibration that prayer is set to. Duha and Qiyam never reach this screen.
  Future<void> _runDismissPause(SalahPrayer prayer) async {
    final mode = await _alertMode(prayer);
    if (!mounted || _alertingStopped) return;
    final pulse = mode?.vibrates ?? false;
    if (mode?.playsAthan ?? false) {
      unawaited(_maybeRingAthan());
    }
    setState(() => _pauseActive = true);
    const steps = 5;
    for (var i = 1; i <= steps; i++) {
      if (!mounted || _alertingStopped) return;
      if (pulse) unawaited(_shortPulse());
      await Future.delayed(const Duration(seconds: 1));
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
  }

  Future<void> _shortPulse() async {
    try {
      if (await Vibration.hasVibrator()) {
        if (!mounted || _alertingStopped) return;
        Vibration.vibrate(duration: 1000);
      }
    } catch (_) {}
  }

  Future<PrayerAlertMode?> _alertMode(SalahPrayer prayer) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(PrayerSettingsRepository.settingsKey);
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final alerts = json['prayerAlerts'];
      if (alerts is! Map) return null;
      return PrayerAlertMode.fromName(alerts[prayer.name] as String?);
    } catch (_) {
      return null;
    }
  }

  /// Plays the Athan once per guard window, mirroring the in-app incoming
  /// call screen (see AthanPlayer / IncomingSalahScreen). This engine has no
  /// access to AppController (see the class doc), so the setting is read
  /// directly from the same SharedPreferences key the main app writes to.
  /// Returns (athanEnabled, athanSound) read directly from the same
  /// SharedPreferences key the main app writes to.
  Future<(bool, AthanSound)> _athanPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(PrayerSettingsRepository.settingsKey);
      if (raw == null) return (true, AthanSound.cambridge); // default
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final alerts = json['prayerAlerts'];
      final playsAthan = alerts is Map
          ? alerts.values.any(
              (value) => value == 'athan' || value == 'fullScreenAthan',
            )
          : json['athanEnabled'] as bool? ?? true;
      return (playsAthan, AthanSound.fromName(json['athanSound'] as String?));
    } catch (_) {
      return (true, AthanSound.wikimediaCc0);
    }
  }

  Future<void> _maybeRingAthan() async {
    if (!mounted || _alertingStopped) return;
    final (_, sound) = await _athanPrefs();
    if (!mounted || _alertingStopped) return;
    await _athan.play(sound: sound);
  }

  Future<void> _answer() async {
    if (_actionChosen || !_dismissReady) return;
    _actionChosen = true;
    _alertingStopped = true;
    HapticFeedback.selectionClick();
    unawaited(_athan.stop());
    try {
      await _channel.invokeMethod('answer');
    } catch (_) {}
  }

  Future<void> _decline() async {
    if (_actionChosen || !_dismissReady) return;
    _actionChosen = true;
    _alertingStopped = true;
    HapticFeedback.selectionClick();
    unawaited(_athan.stop());
    try {
      await _channel.invokeMethod('decline');
    } catch (_) {}
  }

  @override
  void dispose() {
    unawaited(_athan.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prayer = _prayer;
    if (_loading || prayer == null) {
      return const PopScope(
        canPop: false,
        child: Scaffold(backgroundColor: Color(0xFF0A0A0A)),
      );
    }
    final theme = AppTheme.forPrayer(prayer);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: theme.gradientBottom,
        body: PrayerCallScene(
          prayerLabel: prayer.displayName,
          supportingLine: AppStrings.incomingSupportingLine(prayer),
          palette: theme,
          ringing: !_alertingStopped,
          declineEnabled: _dismissReady,
          showDismissPause: _pauseActive,
          dismissPauseDone: _pauseDone,
          dawn: prayer == SalahPrayer.fajr,
          noon: prayer == SalahPrayer.dhuhr,
          afternoon: prayer == SalahPrayer.asr,
          dusk: prayer == SalahPrayer.maghrib,
          night: prayer == SalahPrayer.isha,
          onAnswer: _answer,
          onDecline: _decline,
        ),
      ),
    );
  }
}
