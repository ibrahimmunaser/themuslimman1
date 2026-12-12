// QA audit: every Salah screen state rendered in every language x theme.
//
// Per combination it records: framework exceptions (incl. RenderFlex
// overflow), text drawn outside the screen, RTL list alignment, WCAG
// contrast, and English wording left in a non-English render. Results land
// in build/audit_results/<case>.json and PNGs in build/audit_shots/<case>/.
//
// Narrow a run with environment variables:
//   AUDIT_CASE=home_normal  AUDIT_LANGS=en,ar  AUDIT_THEMES=0,3  AUDIT_SHOTS=0
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:flutter/services.dart';
import 'package:seerah_app/features/salah/models/prayer_alert_mode.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/features/salah/screens/incoming_salah_screen.dart';
import 'package:flutter/widgets.dart' as raw;
import 'package:seerah_app/features/salah/mosques/mosque_search.dart';
import 'package:seerah_app/features/salah/mosques/nearby_mosque.dart';
import 'package:seerah_app/features/salah/screens/app_guard_screen.dart';
import 'package:seerah_app/features/salah/screens/mosques_screen.dart';
import 'package:seerah_app/features/salah/screens/qibla_screen.dart';
import 'package:seerah_app/features/salah/utils/athan_sound_picker.dart';
import 'package:seerah_app/features/salah/screens/hijri_calendar_screen.dart';
import 'package:seerah_app/features/salah/screens/home_screen.dart';
import 'package:seerah_app/features/salah/screens/manual_location_screen.dart';
import 'package:seerah_app/features/salah/screens/privacy_policy_screen.dart';
import 'package:seerah_app/features/salah/screens/settings_screen.dart';
import 'package:seerah_app/features/salah/services/timezone_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/salah_audit_harness.dart';

class AuditCase {
  AuditCase(
    this.name,
    this.build, {
    this.size = const Size(412, 915),
    FakeSalahController Function()? controller,
    this.interact,
    this.textScale = 1,
    this.platform,
  }) : controller = controller ?? (() => FakeSalahController(makkahSettings));

  /// Pretend to be this platform, so the rows that only exist on Android or
  /// iOS (the host running these tests is neither) are built too.
  final TargetPlatform? platform;

  final String name;
  final Widget Function() build;
  final Size size;
  final FakeSalahController Function() controller;
  final Future<void> Function(WidgetTester tester)? interact;
  final double textScale;
}

final _env = Platform.environment;

List<String> _langsToRun() => _env['AUDIT_LANGS']?.split(',') ?? auditLangs;

List<int> _themesToRun() =>
    _env['AUDIT_THEMES']?.split(',').map(int.parse).toList() ??
    [for (var i = 0; i < kAppThemeOptions.length; i++) i];

bool get _shots => _env['AUDIT_SHOTS'] != '0';

/// Whole-page height, so a lazily built ListView builds every row.
const _tall = Size(412, 4200);

const _mosques = [
  NearbyMosque(
    name: 'Masjid Al-Noor',
    latitude: 21.4231,
    longitude: 39.8269,
    meters: 240,
  ),
  NearbyMosque(name: '', latitude: 21.4251, longitude: 39.8301, meters: 1180),
  NearbyMosque(
    name: 'مسجد الرحمة',
    latitude: 21.4301,
    longitude: 39.8201,
    meters: 4210,
  ),
];

/// `null` means every map server failed.
class _FakeMosques implements MosqueSearch {
  _FakeMosques(this.result);
  final List<NearbyMosque>? result;

  @override
  Future<List<NearbyMosque>> nearby(double latitude, double longitude) async {
    final r = result;
    if (r == null) throw StateError('Overpass unavailable');
    return r;
  }
}

final cases = <AuditCase>[
  AuditCase('home_normal', () => const HomeScreen()),
  AuditCase(
    'home_no_location',
    () => const HomeScreen(),
    controller: () => FakeSalahController(const PrayerSettings()),
  ),
  AuditCase(
    'home_banners',
    () => const HomeScreen(),
    controller: () => FakeSalahController(
      makkahSettings,
      notifications: false,
      overlayBanner: true,
      fullScreenBanner: true,
      alarmKit: true,
      alarmKitStatus: 'notDetermined',
    ),
    size: const Size(412, 1400),
  ),
  AuditCase(
    'home_small_phone',
    () => const HomeScreen(),
    size: const Size(320, 568),
  ),
  AuditCase(
    'home_big_text',
    () => const HomeScreen(),
    size: const Size(360, 740),
    textScale: 1.6,
  ),
  AuditCase('settings_default', () => const SettingsScreen(), size: _tall),
  AuditCase(
    'settings_all_off',
    () => const SettingsScreen(),
    size: _tall,
    // AlarmKit only exists on iOS; the flag is meaningless on Android (and
    // would reuse a GlobalKey with the Android rows).
    platform: TargetPlatform.iOS,
    controller: () => FakeSalahController(
      const PrayerSettings(),
      notifications: false,
      exactAlarms: false,
      alarmKit: true,
      alarmKitStatus: 'denied',
      guard: true,
    ),
  ),
  // The Android-only rows: Display over other apps, Full screen
  // notifications, and App Guard. On = permission granted, Off = not.
  AuditCase(
    'settings_android_on',
    () => const SettingsScreen(),
    size: _tall,
    platform: TargetPlatform.android,
    controller: () =>
        FakeSalahController(makkahSettings, guard: true, hasNextReminder: true),
  ),
  AuditCase(
    'settings_android_off',
    () => const SettingsScreen(),
    size: _tall,
    platform: TargetPlatform.android,
    controller: () => FakeSalahController(
      makkahSettings,
      notifications: false,
      overlayBanner: true,
      fullScreenBanner: true,
      exactAlarms: false,
      guard: true,
    ),
  ),
  // iOS: the AlarmKit row in each state, and the Screen Time section.
  for (final status in ['authorized', 'notDetermined', 'denied'])
    AuditCase(
      'settings_ios_$status',
      () => const SettingsScreen(),
      size: _tall,
      platform: TargetPlatform.iOS,
      controller: () => FakeSalahController(
        makkahSettings,
        alarmKit: true,
        alarmKitStatus: status,
        hasNextReminder: true,
      ),
    ),
  AuditCase(
    'hijri_calendar',
    () => const HijriCalendarScreen(),
    size: const Size(412, 1500),
  ),
  AuditCase(
    'privacy_policy',
    () => const PrivacyPolicyScreen(),
    size: const Size(412, 1800),
  ),
  AuditCase('qibla', () => const QiblaScreen()),
  AuditCase(
    'qibla_no_location',
    () => const QiblaScreen(),
    controller: () => FakeSalahController(const PrayerSettings()),
  ),
  AuditCase(
    'mosques_results',
    () => MosquesScreen(search: _FakeMosques(_mosques)),
  ),
  AuditCase(
    'mosques_empty',
    () => MosquesScreen(search: _FakeMosques(const [])),
  ),
  AuditCase('mosques_error', () => MosquesScreen(search: _FakeMosques(null))),
  AuditCase(
    'mosques_no_location',
    () => MosquesScreen(search: _FakeMosques(_mosques)),
    controller: () => FakeSalahController(const PrayerSettings()),
  ),
  AuditCase(
    'app_guard',
    () => const AppGuardScreen(),
    controller: () => FakeSalahController(makkahSettings, guard: true),
  ),
  AuditCase(
    'athan_picker',
    () => Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            key: const Key('open-athan'),
            onPressed: () => showAthanSoundPicker(context),
            child: const raw.Text('\u2022'),
          ),
        ),
      ),
    ),
    interact: (tester) async {
      await tester.tap(find.byKey(const Key('open-athan')));
      await settle(tester);
    },
  ),
  for (final prayer in SalahPrayer.values)
    AuditCase(
      'incoming_${prayer.name}',
      () => IncomingSalahScreen(
        prayer: prayer,
        preview: true,
        forcedMode: PrayerAlertMode.fullScreenSilent,
      ),
    ),
  AuditCase(
    'incoming_duha',
    () => const IncomingSalahScreen(
      prayer: SalahPrayer.fajr,
      voluntaryKey: 'duha',
      preview: true,
      forcedMode: PrayerAlertMode.fullScreenSilent,
    ),
  ),
  AuditCase(
    'incoming_qiyam',
    () => const IncomingSalahScreen(
      prayer: SalahPrayer.isha,
      voluntaryKey: 'qiyam',
      preview: true,
      forcedMode: PrayerAlertMode.fullScreenSilent,
    ),
  ),
  AuditCase('manual_city', () => const ManualLocationScreen()),
  AuditCase(
    'manual_coordinates',
    () => const ManualLocationScreen(initialTab: 1),
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TimezoneService.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting();
    await loadAuditFonts();
    // A phone held at 30 degrees, so the Qibla dial draws its pointer.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('hemanthraj/flutter_compass'),
          MockStreamHandler.inline(
            onListen: (arguments, events) =>
                events.success(<double>[30, 30, 15]),
          ),
        );
    // The map's tile cache asks path_provider for a folder.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
    // audioplayers (Athan preview) has no host in a widget test.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockStreamHandler(
      const EventChannel('xyz.luan/audioplayers.global/events'),
      MockStreamHandler.inline(onListen: (arguments, events) {}),
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (call) async {
        // Each player listens on its own event channel.
        final id = (call.arguments as Map?)?['playerId'];
        if (call.method == 'create' && id != null) {
          messenger.setMockStreamHandler(
            EventChannel('xyz.luan/audioplayers/events/$id'),
            MockStreamHandler.inline(onListen: (arguments, events) {}),
          );
        }
        return null;
      },
    );
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final only = _env['AUDIT_CASE'];
  for (final c in cases) {
    if (only != null && !only.split(',').contains(c.name)) continue;
    testWidgets('audit ${c.name}', (tester) async {
      final dir = Directory('build/audit_results')..createSync(recursive: true);
      final shotDir = Directory('build/audit_shots/${c.name}')
        ..createSync(recursive: true);
      final rows = <Map<String, dynamic>>[];
      debugDefaultTargetPlatformOverride = c.platform;

      Future<List<String>> render(
        String lang,
        int theme, {
        bool shot = false,
      }) async {
        applyThemeIndex(theme);
        final controller = c.controller();
        await pumpAudit(
          tester,
          auditHost(
            lang,
            c.build(),
            providerFor(controller),
            textScale: c.textScale,
          ),
          c.size,
        );
        if (c.interact != null) await c.interact!(tester);
        if (shot && _shots) {
          final png = await screenshotPng(tester);
          if (png != null) {
            File('${shotDir.path}/${lang}_$theme.png').writeAsBytesSync(png);
          }
        }
        return visibleStrings(tester);
      }

      // English baseline for the leak check.
      final english = await render('en', 0);
      tester.takeException();

      for (final theme in _themesToRun()) {
        for (final lang in _langsToRun()) {
          final problems = <String>[];
          List<String> strings = const [];
          try {
            strings = await render(lang, theme, shot: true);
            final ex = tester.takeException();
            if (ex != null) {
              problems.add('EXC ${ex.toString().split('\n').first}');
            }
            problems.addAll(checkTree(tester, lang: lang, screen: c.size));
            if (lang != 'en') {
              for (final s in leakedEnglish(strings, english, lang: lang)) {
                problems.add('LEAK "$s"');
              }
            }
          } catch (e) {
            problems.add('THROW ${e.toString().split('\n').first}');
          }
          rows.add({
            'case': c.name,
            'lang': lang,
            'theme': theme,
            'problems': problems,
          });
        }
      }
      // Let timers the screen started (the call screen's five-second wait)
      // run out, so the test ends with none pending.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
      debugDefaultTargetPlatformOverride = null;
      File(
        '${dir.path}/${c.name}.json',
      ).writeAsStringSync(const JsonEncoder.withIndent(' ').convert(rows));
      final bad = rows.where((r) => (r['problems'] as List).isNotEmpty).length;
      // ignore: avoid_print
      print('${c.name}: ${rows.length} combinations, $bad with findings');
    });
  }
}
