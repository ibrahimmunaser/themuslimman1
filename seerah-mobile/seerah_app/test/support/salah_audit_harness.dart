// Shared harness for the Salah QA audit tests: a configurable fake
// AppController, a host that applies one of the real 8 themes and one of
// the 15 languages, and tree checks (overflow, RTL, English leakage,
// contrast) that run on whatever is on screen.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    hide ChangeNotifierProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/app_theme.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/models/prayer_day_times.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/features/salah/models/scheduled_reminder.dart';
import 'package:seerah_app/features/salah/services/app_guard_service.dart';
import 'package:seerah_app/features/salah/models/voluntary_prayer_times.dart';
import 'package:seerah_app/features/salah/services/prayer_time_service.dart';
import 'package:seerah_app/features/salah/state/app_controller.dart';
import 'package:seerah_app/l10n/salah_phrases.dart';

final auditLangs = [for (final o in kCourseLangOptions) o.code];
const rtlLangs = {'ar', 'ur', 'fa'};

/// Makkah, with a fixed IANA zone, so the countdown and list always render.
const makkahSettings = PrayerSettings(
  latitude: 21.4225,
  longitude: 39.8262,
  timezone: 'Asia/Riyadh',
  locationLabel: 'Makkah, Saudi Arabia',
);

class FakeSalahController extends ChangeNotifier implements AppController {
  FakeSalahController(
    this._settings, {
    this.notifications = true,
    this.overlayBanner = false,
    this.fullScreenBanner = false,
    this.alarmKit = false,
    this.alarmKitStatus = 'unavailable',
    this.exactAlarms = true,
    this.guard = false,
    this.hasNextReminder = false,
  });

  /// Shows a scheduled next reminder in Settings instead of
  /// "No reminder scheduled".
  final bool hasNextReminder;

  PrayerSettings _settings;
  final bool notifications;
  final bool overlayBanner;
  final bool fullScreenBanner;
  final bool alarmKit;
  final String alarmKitStatus;
  final bool exactAlarms;
  final bool guard;
  final _service = PrayerTimeService();
  final List<PrayerSettings> saved = [];

  @override
  PrayerSettings get settings => _settings;

  @override
  PrayerTimeService get prayerTimeService => _service;

  @override
  bool get initialized => true;

  @override
  DateTime nowInUserZone() => DateTime.now();

  @override
  PrayerDayTimes? get today {
    if (!_settings.hasLocation) return null;
    return _service.calculateForDate(_settings, DateTime.now());
  }

  @override
  MapEntry<SalahPrayer, DateTime>? get nextPrayer =>
      _settings.hasLocation ? _service.nextPrayer(_settings) : null;

  @override
  VoluntaryPrayerTimes? get voluntaryTimes => _settings.hasLocation
      ? _service.voluntaryTimes(_settings, now: DateTime.now())
      : null;

  @override
  ScheduledReminder? get nextReminder => hasNextReminder
      ? ScheduledReminder(
          notificationId: 1,
          prayer: SalahPrayer.maghrib,
          scheduledAtMillis: DateTime.now()
              .add(const Duration(hours: 5))
              .millisecondsSinceEpoch,
        )
      : null;

  @override
  bool get notificationsPermitted => notifications;

  @override
  bool get shouldShowCallScreenOverlayBanner => overlayBanner;

  @override
  bool get shouldShowFullScreenIntentBanner => fullScreenBanner;

  @override
  bool get shouldShowAlarmKitBanner =>
      alarmKit && alarmKitStatus != 'authorized';

  @override
  bool get alarmKitAvailable => alarmKit;

  @override
  String get alarmKitAuthStatus => alarmKitStatus;

  @override
  bool get alarmKitAuthorized => alarmKitStatus == 'authorized';

  @override
  bool get exactAlarmsAvailable => exactAlarms;

  @override
  bool get guardSupported => guard;

  @override
  bool get guardEnabled => guard && _settings.hasLocation;

  @override
  List<String> get guardedPackages =>
      guardEnabled ? const ['com.example.one', 'com.example.two'] : const [];

  /// What the call screen asked the controller to record.
  final List<SalahPrayer> answered = [];
  final List<SalahPrayer> snoozed = [];

  /// Makes the two calls above fail, as a storage or scheduling error would.
  bool failAnswer = false;
  bool failSnooze = false;

  @override
  Future<void> markPrayerAnswered(SalahPrayer prayer) async {
    if (failAnswer) throw StateError('could not record the answer');
    answered.add(prayer);
  }

  @override
  Future<void> snooze(SalahPrayer prayer) async {
    if (failSnooze) throw StateError('could not set the snooze');
    snoozed.add(prayer);
  }

  @override
  Future<List<GuardableApp>> guardableApps() async => const [
    GuardableApp(
      package: 'com.example.one',
      label: 'Instagram',
      category: 'social',
    ),
    GuardableApp(
      package: 'com.example.two',
      label: 'YouTube',
      category: 'video',
    ),
    GuardableApp(
      package: 'com.example.three',
      label: 'Clash Royale',
      category: 'game',
    ),
    GuardableApp(
      package: 'com.example.four',
      label: 'Spotify',
      category: 'audio',
    ),
  ];

  @override
  Future<void> setGuardedPackages(List<String> packages) async {}

  @override
  Future<bool> guardHasUsageAccess() async => false;

  @override
  Future<bool> guardHasOverlayPermission() async => false;

  @override
  Future<bool> needsFullScreenGuidance() async => false;

  @override
  Future<bool> needsOverlayGuidance() async => false;

  @override
  Future<bool> needsAlarmKitGuidance() async => false;

  @override
  Future<String?> pendingBatteryGuidance() async => null;

  @override
  Future<void> markBatteryGuidanceShown() async {}

  @override
  Future<void> refreshReliableCallScreenPermission() async {}

  @override
  Future<void> refreshFullScreenIntentPermission() async {}

  @override
  Future<void> refreshAlarmKitAuthorization() async {}

  @override
  Future<void> refreshSetupPermissions() async {}

  @override
  Future<bool> hasReliableCallScreenPermission() async => !overlayBanner;

  @override
  Future<bool> hasFullScreenIntentPermission() async => !fullScreenBanner;

  @override
  Future<bool> iosGuardSupported() async => false;

  @override
  Future<void> recalculateAndReschedule() async {}

  @override
  void refreshNextPrayer() {}

  @override
  bool isPrayerCompletedToday(SalahPrayer prayer) => false;

  @override
  bool hasPrayerEnteredToday(SalahPrayer prayer) => false;

  @override
  SalahPrayer? get pendingCompletionPrayer => null;

  @override
  Future<void> updateSettings(PrayerSettings updated) async {
    _settings = updated;
    saved.add(updated);
    notifyListeners();
  }

  @override
  Future<void> saveAppearance(PrayerSettings updated) =>
      updateSettings(updated);

  @override
  Future<void> setManualAdjustment(SalahPrayer prayer, int minutes) =>
      updateSettings(
        _settings.copyWith(
          manualAdjustments: {..._settings.manualAdjustments, prayer: minutes},
        ),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The host: real [AppTheme.dark] built from the current [AppColors], the
/// chosen language, and a fixed device size.
Widget auditHost(
  String lang,
  Widget child,
  ChangeNotifierProvider<AppController> Function(Widget) wrap, {
  double textScale = 1,
  Widget Function(BuildContext, Widget?)? extraBuilder,
  List<Override> overrides = const [],
}) {
  salahLang = lang;
  return ProviderScope(
    key: UniqueKey(),
    overrides: [
      courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed(lang)),
      ...overrides,
    ],
    child: wrap(
      RepaintBoundary(
        key: auditBoundaryKey,
        child: MaterialApp(
          theme: auditTheme(),
          locale: Locale(lang),
          supportedLocales: [
            for (final o in kCourseLangOptions) Locale(o.code),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                fontFamily: 'AuditSegoe',
                fontFamilyFallback: auditFontFallback,
              ),
              child: child!,
            ),
          ),
          home: child,
        ),
      ),
    ),
  );
}

final auditBoundaryKey = GlobalKey();

/// The real [AppTheme.dark] for the currently applied [AppColors] theme.
/// google_fonts tries to download Inter on first use; there is no network
/// in tests, so its async failure is swallowed here and the Windows system
/// fonts in [auditFontFallback] draw the glyphs instead.
ThemeData auditTheme() {
  late ThemeData theme;
  runZonedGuarded(
    () {
      theme = AppTheme.dark;
    },
    (error, stack) {},
    zoneSpecification: ZoneSpecification(print: (self, parent, zone, line) {}),
  );
  return theme.copyWith(
    textTheme: theme.textTheme.apply(
      fontFamily: 'AuditSegoe',
      fontFamilyFallback: auditFontFallback,
    ),
    primaryTextTheme: theme.primaryTextTheme.apply(
      fontFamilyFallback: auditFontFallback,
    ),
  );
}

ChangeNotifierProvider<AppController> Function(Widget) providerFor(
  AppController c,
) =>
    (child) =>
        ChangeNotifierProvider<AppController>.value(value: c, child: child);

const auditFontFallback = <String>[
  'AuditSegoe',
  'AuditArial',
  'AuditNirmala',
  'AuditYaHei',
  'AuditSymbols',
];

bool _fontsLoaded = false;

/// Loads Windows system fonts so screenshots show real glyphs instead of
/// the test font's boxes. Silent no-op when a font is missing.
Future<void> loadAuditFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    var any = false;
    for (final p in paths) {
      final f = File(p);
      if (f.existsSync()) {
        loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
        any = true;
      }
    }
    if (any) await loader.load();
  }

  const dir = r'C:\Windows\Fonts';
  await load('AuditSegoe', ['$dir\\segoeui.ttf']);
  await load('AuditArial', ['$dir\\arial.ttf']);
  await load('AuditNirmala', ['$dir\\Nirmala.ttc']);
  await load('AuditYaHei', ['$dir\\msyh.ttc']);
  await load('AuditSymbols', ['$dir\\seguisym.ttf']);
  await load('Roboto', ['$dir\\segoeui.ttf']);
  // google_fonts asks for these family names; Segoe UI stands in for Inter.
  for (final w in ['regular', '400', '500']) {
    await load('Inter_$w', ['$dir\\segoeui.ttf']);
  }
  await load('Inter_300', ['$dir\\segoeuil.ttf']);
  await load('Inter_italic', ['$dir\\segoeuii.ttf']);
  for (final w in ['600', '700', '800', '900']) {
    await load('Inter_$w', ['$dir\\segoeuib.ttf']);
  }
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    await load('MaterialIcons', [
      '$flutterRoot\\bin\\cache\\artifacts\\material_fonts\\materialicons-regular.otf',
    ]);
  }
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
}

// ───────────────────────────── tree checks ─────────────────────────────

/// Every visible string, with its color, size and the rect it occupies.
class SeenText {
  SeenText(this.text, this.rect, this.color, this.size, this.bold, this.bg);
  final String text;
  final Rect rect;
  final Color color;
  final double size;
  final bool bold;
  final Color bg;
}

Color _blend(Color over, Color under) => Color.alphaBlend(over, under);

double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Background painted behind [element]: the nearest ancestor that paints a
/// solid-ish color (Material, Container/DecoratedBox, Card), composited
/// upward until opaque. Falls back to the theme's scaffold color.
Color backgroundBehind(Element element) {
  final layers = <Color>[];
  element.visitAncestorElements((a) {
    final w = a.widget;
    Color? c;
    if (w is DecoratedBox) {
      final d = w.decoration;
      if (d is BoxDecoration) c = d.color;
    } else if (w is Material) {
      if (w.type != MaterialType.transparency) c = w.color;
      c ??= w.type == MaterialType.transparency
          ? null
          : Theme.of(a).canvasColor;
    } else if (w is ColoredBox) {
      c = w.color;
    }
    if (c != null && c.a > 0.01) {
      layers.add(c);
      if (c.a >= 0.99) return false;
    }
    return true;
  });
  var base = layers.isNotEmpty && layers.last.a >= 0.99
      ? layers.removeLast()
      : AppColors.background;
  for (final l in layers.reversed) {
    base = _blend(l, base);
  }
  return base;
}

List<SeenText> collectTexts(WidgetTester tester) {
  final out = <SeenText>[];
  for (final e in find.byType(RichText).evaluate()) {
    final w = e.widget as RichText;
    final ro = e.renderObject;
    if (ro is! RenderParagraph) continue;
    final text = w.text.toPlainText(includeSemanticsLabels: false).trim();
    if (text.isEmpty) continue;
    // Icon glyphs (private-use code points) are not text.
    if (text.runes.every((r) => (r >= 0xE000 && r <= 0xF8FF) || r >= 0xF0000)) {
      continue;
    }
    // Skip offstage / invisible.
    if (ro.size.isEmpty) continue;
    // Transform both corners so text scaled down by a FittedBox is
    // measured as drawn.
    final rect = MatrixUtils.transformRect(
      ro.getTransformTo(null),
      Offset.zero & ro.size,
    );
    var style = w.text.style ?? const TextStyle();
    final color = (style.color ?? Colors.black);
    final bg = backgroundBehind(e);
    final fg = color.a < 1 ? _blend(color, bg) : color;
    out.add(
      SeenText(
        text,
        rect,
        fg,
        style.fontSize ?? 14,
        (style.fontWeight?.value ?? 400) >= 600,
        bg,
      ),
    );
  }
  return out;
}

/// Returns problems found in the current tree.
List<String> checkTree(
  WidgetTester tester, {
  required String lang,
  required Size screen,
  bool checkContrast = true,
}) {
  final problems = <String>[];
  final rtl = rtlLangs.contains(lang);
  final seen = collectTexts(tester);
  for (final s in seen) {
    // Clipping off-screen horizontally.
    if (s.rect.left < -1 || s.rect.right > screen.width + 1) {
      problems.add(
        'OFFSCREEN "${_short(s.text)}" x=${s.rect.left.toStringAsFixed(0)}..${s.rect.right.toStringAsFixed(0)}',
      );
    }
    if (checkContrast) {
      final ratio = contrastRatio(s.color, s.bg);
      final large = s.size >= 18 || (s.size >= 14 && s.bold);
      final need = large ? 3.0 : 4.5;
      if (ratio < need) {
        problems.add(
          'CONTRAST ${ratio.toStringAsFixed(2)}<$need "${_short(s.text)}" fg=${_hex(s.color)} bg=${_hex(s.bg)} size=${s.size}',
        );
      }
    }
  }
  // Direction of Material list rows: the title must start on the start side.
  for (final e in find.byType(ListTile).evaluate()) {
    final ro = e.renderObject;
    if (ro is! RenderBox || !ro.hasSize) continue;
    final rect = ro.localToGlobal(Offset.zero) & ro.size;
    final texts = <SeenText>[
      for (final s in seen)
        if (rect.contains(s.rect.center)) s,
    ];
    if (texts.isEmpty) continue;
    final first = texts.reduce((a, b) => a.rect.top <= b.rect.top ? a : b);
    final startsAtStart = rtl
        ? (rect.right - first.rect.right) < rect.width * 0.35
        : (first.rect.left - rect.left) < rect.width * 0.35;
    if (!startsAtStart && first.rect.width < rect.width * 0.8) {
      problems.add(
        'RTL-ALIGN ListTile title "${_short(first.text)}" not at start',
      );
    }
  }
  return problems;
}

String _short(String s) => s.length > 40 ? '${s.substring(0, 40)}…' : s;
String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// Plain strings on screen (for English-leak comparison).
List<String> visibleStrings(WidgetTester tester) => [
  for (final s in collectTexts(tester)) s.text,
];

/// Proper names and user data that are legitimately identical in English
/// and another language (transliterated prayer names, the saved place).
const _sameEverywhere = {
  'Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha', 'Duha', 'Qiyam', 'Qibla',
  'Makkah, Saudi Arabia', 'Makkah', 'Ameen', 'Adhan', 'Vibration',
  'Latitude', 'Longitude', 'Notifications', 'OK', 'Waze', 'Google Maps',
  'Apple Maps', 'HERE WeGo', 'Petal Maps', 'AlarmKit',
  // Fixture data the audit feeds in (names from a map, app labels, zone id).
  'Asia/Riyadh', 'Masjid Al-Noor', 'Instagram', 'YouTube', 'Clash Royale',
  'Spotify', 'com.example.one', 'com.example.two', 'com.example.three',
  'com.example.four',
  // The same word in French.
  'Actions', 'Latitude, longitude',
  // "Adhan" is spelled the same in French, Spanish and German.
  'Adhan 1', 'Adhan 2', 'Adhan 3', 'Adhan 4',
};

/// English strings that survived in a non-English render.
List<String> leakedEnglish(
  List<String> localized,
  List<String> english, {
  required String lang,
  Set<String> allow = const {},
}) {
  final enSet = english.toSet();
  final out = <String>[];
  for (final s in localized) {
    if (allow.contains(s) || _sameEverywhere.contains(s)) continue;
    // The call screen shows the prayer name in capitals.
    if (_sameEverywhere.any((e) => e.toUpperCase() == s)) continue;
    if (!RegExp(r'[A-Za-z]{3,}').hasMatch(s)) continue;
    // Shown only in debug builds, for developers.
    if (s.startsWith('DEV WARNING')) continue;
    if (enSet.contains(s)) out.add(s);
  }
  return out;
}

/// Shorthand to wait for all post-frame callbacks and swallow benign
/// plugin errors that are not part of the audit.
Future<void> pumpAudit(WidgetTester tester, Widget widget, Size size) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(widget);
  await settle(tester);
}

/// A copy of [ui.Image] as PNG bytes of the current frame.
Future<Uint8List?> screenshotPng(WidgetTester tester) async {
  final rb = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(auditBoundaryKey),
  );
  return tester.runAsync<Uint8List?>(() async {
    final image = await rb.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes?.buffer.asUint8List();
  });
}

/// Applies theme [i] of the 8 real themes.
void applyThemeIndex(int i) => AppColors.applyTheme(kAppThemeOptions[i]);

/// Silences debug prints during the audit.
void quietPrint() {
  debugPrint = (String? message, {int? wrapWidth}) {};
}
