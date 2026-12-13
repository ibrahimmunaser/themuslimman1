// Regression tests for defects found by the Salah QA audit. Each one failed
// before its fix; see the audit report for the reproduction steps.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:seerah_app/features/salah/screens/home_screen.dart';
import 'package:seerah_app/features/salah/screens/incoming_salah_screen.dart';
import 'package:seerah_app/features/salah/screens/manual_location_screen.dart';
import 'package:seerah_app/features/salah/screens/settings_screen.dart';
import 'package:seerah_app/features/salah/services/timezone_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/salah_audit_harness.dart';

Future<List<String>> _contrastProblems(
  WidgetTester tester,
  Widget screen, {
  required FakeSalahController controller,
  required int theme,
  String lang = 'en',
  Size size = const Size(412, 915),
}) async {
  applyThemeIndex(theme);
  await pumpAudit(
    tester,
    auditHost(lang, screen, providerFor(controller)),
    size,
  );
  tester.takeException();
  return checkTree(
    tester,
    lang: lang,
    screen: size,
  ).where((p) => p.startsWith('CONTRAST')).toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TimezoneService.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting();
    await loadAuditFonts();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final allThemes = [for (var i = 0; i < kAppThemeOptions.length; i++) i];

  testWidgets(
    'Settings: the "Preview reminder screen" prayer buttons are readable in every theme',
    (tester) async {
      const prayers = {
        'Fajr',
        'Dhuhr',
        'Asr',
        'Maghrib',
        'Isha',
        'Duha',
        'Qiyam',
      };
      for (final theme in allThemes) {
        final problems = await _contrastProblems(
          tester,
          const TestRemindersScreen(),
          controller: FakeSalahController(makkahSettings),
          theme: theme,
          size: const Size(412, 1400),
        );
        final bad = problems
            .where((p) => prayers.any((n) => p.contains('"$n"')))
            .toList();
        expect(bad, isEmpty, reason: 'theme $theme: $bad');
      }
    },
  );

  testWidgets('Home: secondary captions and banner buttons meet 4.5:1', (
    tester,
  ) async {
    for (final theme in allThemes) {
      final none = await _contrastProblems(
        tester,
        const HomeScreen(),
        controller: FakeSalahController(const PrayerSettings()),
        theme: theme,
      );
      expect(none, isEmpty, reason: 'no-location, theme $theme: $none');

      final normal = await _contrastProblems(
        tester,
        const HomeScreen(),
        controller: FakeSalahController(makkahSettings),
        theme: theme,
      );
      expect(
        normal.where((p) => p.contains('"remaining"')),
        isEmpty,
        reason: 'ring caption, theme $theme',
      );

      final banners = await _contrastProblems(
        tester,
        const HomeScreen(),
        controller: FakeSalahController(
          makkahSettings,
          notifications: false,
          overlayBanner: true,
          fullScreenBanner: true,
        ),
        theme: theme,
        size: const Size(412, 1400),
      );
      expect(banners, isEmpty, reason: 'banners, theme $theme: $banners');
    }
  });

  testWidgets('Home: no overflow stripe at any phone height (Qiyam row)', (
    tester,
  ) async {
    // Found on a Pixel 9 (411 x 923 dp): the Today card overflowed by 6px
    // and drew the stripe across the Qiyam row. Every height from a short
    // phone to a tall one has to lay out without a framework exception.
    for (var h = 500.0; h <= 940; h += 7) {
      applyThemeIndex(0);
      await pumpAudit(
        tester,
        auditHost(
          'en',
          const HomeScreen(),
          providerFor(FakeSalahController(makkahSettings)),
        ),
        Size(411, h),
      );
      final error = tester.takeException();
      expect(error, isNull, reason: 'height $h: $error');
    }
  });

  testWidgets(
    'Settings: "Try each alert" buttons and location tabs are readable',
    (tester) async {
      const labels = {
        'Silent',
        'Beep only',
        'Adhan only',
        'Full screen, silent',
        'Full screen, vibrate',
        'Full screen, adhan',
      };
      for (final theme in allThemes) {
        final settings = await _contrastProblems(
          tester,
          const TestRemindersScreen(),
          controller: FakeSalahController(makkahSettings),
          theme: theme,
          size: const Size(412, 1400),
        );
        expect(
          settings.where((p) => labels.any((n) => p.contains('"$n"'))),
          isEmpty,
          reason: 'theme $theme: $settings',
        );
        final tabs = await _contrastProblems(
          tester,
          const ManualLocationScreen(),
          controller: FakeSalahController(makkahSettings),
          theme: theme,
        );
        expect(tabs, isEmpty, reason: 'location tabs, theme $theme: $tabs');
      }
      // The location screen starts a 20 s city-database timeout.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 25));
    },
  );

  testWidgets('Settings: "Next reminder" label and value keep a gap', (
    tester,
  ) async {
    // On a Galaxy S24 in Indonesian the two ran together:
    // "Pengingat berikutnyaTidak ada yang dijadwalkan".
    applyThemeIndex(0);
    await pumpAudit(
      tester,
      auditHost(
        'id',
        const SettingsScreen(),
        providerFor(FakeSalahController(makkahSettings)),
      ),
      const Size(300, 4200),
    );
    tester.takeException();
    final label = tester.getRect(find.text('Pengingat berikutnya'));
    final value = tester.getRect(find.text('Tidak ada pengingat terjadwal'));
    // Title and detail stack, so a long translation cannot run into the
    // value on the same line.
    expect(
      value.top,
      greaterThanOrEqualTo(label.bottom - 2),
      reason: 'label $label, value $value',
    );
  });

  testWidgets(
    'Home: the countdown ring text fits at 160% text size (all languages)',
    (tester) async {
      // Chinese ("N时 / N分") overflowed the 58px ring by 2px.
      applyThemeIndex(0);
      for (final lang in auditLangs) {
        await pumpAudit(
          tester,
          auditHost(
            lang,
            const HomeScreen(),
            providerFor(FakeSalahController(makkahSettings)),
            textScale: 1.6,
          ),
          const Size(360, 740),
        );
        expect(tester.takeException(), isNull, reason: lang);
      }
    },
  );

  testWidgets(
    'Home: the countdown ring text fits at 160% text size (all languages)',
    (tester) async {
      // Chinese ("N时 / N分") overflowed the 58px ring by 2px.
      applyThemeIndex(0);
      for (final lang in auditLangs) {
        await pumpAudit(
          tester,
          auditHost(
            lang,
            const HomeScreen(),
            providerFor(FakeSalahController(makkahSettings)),
            textScale: 1.6,
          ),
          const Size(360, 740),
        );
        expect(tester.takeException(), isNull, reason: lang);
      }
    },
  );

  testWidgets(
    'Settings: the Hijri subtitle is as bright as the other subtitles',
    (tester) async {
      Color? colorOf(String text) {
        final element = tester.element(find.text(text));
        final own = tester.widget<Text>(find.text(text)).style?.color;
        return own ?? DefaultTextStyle.of(element).style.color;
      }

      for (final theme in allThemes) {
        applyThemeIndex(theme);
        await pumpAudit(
          tester,
          auditHost(
            'en',
            const SettingsScreen(),
            providerFor(FakeSalahController(makkahSettings)),
          ),
          const Size(412, 4200),
        );
        tester.takeException();
        final hijri = colorOf(
          'Adjust the displayed Hijri date to match your local moon-sighting authority.',
        );
        final period = colorOf(
          'Prayer reminders pause. Qur\'an, du\'a, and Seerah stay open.',
        );
        expect(hijri, period, reason: 'theme $theme');
      }
    },
  );

  testWidgets(
    'Settings: the call preview covers the tab bar and the whole screen',
    (tester) async {
      // On a phone the preview opened on the tab's own navigator, so the bottom
      // tab bar and a blank strip stayed under the call.
      applyThemeIndex(0);
      final controller = FakeSalahController(makkahSettings);
      await pumpAudit(
        tester,
        auditHost(
          'en',
          Scaffold(
            body: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => const SettingsScreen(),
              ),
            ),
            bottomNavigationBar: const SizedBox(
              key: Key('tab-bar'),
              height: 56,
            ),
          ),
          providerFor(controller),
        ),
        const Size(412, 4200),
      );
      tester.takeException();
      expect(find.byKey(const Key('tab-bar')), findsOneWidget);
      final duha = find.widgetWithText(FilledButton, 'Duha');
      expect(duha, findsOneWidget);
      await tester.ensureVisible(duha);
      tester.widget<FilledButton>(duha).onPressed!();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(seconds: 1));
      final error = tester.takeException();
      expect(error, isNull);
      expect(find.byType(IncomingSalahScreen), findsOneWidget);
      expect(
        find.byKey(const Key('tab-bar')),
        findsNothing,
        reason: 'the preview must sit above the tab bar',
      );
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('RTL: Settings section headers start on the right edge', (
    tester,
  ) async {
    applyThemeIndex(0);
    await pumpAudit(
      tester,
      auditHost(
        'ar',
        const SettingsScreen(),
        providerFor(FakeSalahController(makkahSettings)),
      ),
      const Size(412, 4200),
    );
    tester.takeException();
    // The header and the card under it share one inset from the right.
    final header = tester.getTopRight(find.text('الموقع').first);
    final card = tester.getTopRight(find.byType(Card).first);
    // The header is inset 4px from its start edge, which in Arabic is the
    // right. (It used to be inset from the left, so it sat flush right.)
    expect(
      card.dx - header.dx,
      closeTo(4, 0.5),
      reason: 'header ${header.dx} vs card ${card.dx}',
    );
  });
}
