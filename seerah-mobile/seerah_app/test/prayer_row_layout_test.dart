import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/models/prayer_alert_mode.dart';
import 'package:seerah_app/features/salah/models/prayer_day_times.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/features/salah/models/voluntary_prayer_times.dart';
import 'package:seerah_app/features/salah/widgets/prayer_times_list.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('en');
    AppColors.applyTheme(kAppThemeOptions.first);
  });

  testWidgets('Qiyam sits before Fajr and the clocks share one column', (
    tester,
  ) async {
    final day = DateTime(2026, 12, 14);
    final times = PrayerDayTimes(
      date: day,
      times: {
        SalahPrayer.fajr: DateTime(2026, 12, 14, 5, 11),
        SalahPrayer.dhuhr: DateTime(2026, 12, 14, 12, 22),
        SalahPrayer.asr: DateTime(2026, 12, 14, 15, 33),
        SalahPrayer.maghrib: DateTime(2026, 12, 14, 17, 44),
        SalahPrayer.isha: DateTime(2026, 12, 14, 19, 55),
      },
    );
    final voluntary = VoluntaryPrayerTimes(
      duhaStart: DateTime(2026, 12, 14, 9, 1),
      duhaEnd: DateTime(2026, 12, 14, 11, 2),
      qiyamBeforeFajrStart: DateTime(2026, 12, 14, 1, 15),
      qiyamBeforeFajrEnd: DateTime(2026, 12, 14, 4, 45),
    );
    tester.view.physicalSize = const Size(360, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          courseLangProvider.overrideWith(
            (ref) => CourseLangNotifier.fixed('en'),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: PrayerTimesList(
              day: times,
              voluntaryTimes: voluntary,
              now: DateTime(2026, 12, 14, 20),
              settings: const PrayerSettings(),
              onCycleAlert: (_) {},
              slotHeight: 48,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Tomorrow'), findsNothing);
    final qiyam = tester.getRect(find.text('Qiyam'));
    final fajr = tester.getRect(find.text('Fajr'));
    expect(qiyam.bottom, lessThanOrEqualTo(fajr.top));
    expect((qiyam.height - fajr.height).abs(), lessThan(2));

    final fajrTime = tester.getRect(find.text('5:11 AM'));
    final duhaEnd = tester.getRect(find.text('11:02 AM'));
    final qiyamEnd = tester.getRect(find.text('4:45 AM'));
    expect((fajrTime.right - duhaEnd.right).abs(), lessThan(2));
    expect((fajrTime.right - qiyamEnd.right).abs(), lessThan(2));

    final icons = tester.getRect(find.byType(IconButton).at(0));
    for (var i = 1; i < 7; i++) {
      final icon = tester.getRect(find.byType(IconButton).at(i));
      expect(
        (icon.right - icons.right).abs(),
        lessThan(2),
        reason: 'alert $i',
      );
    }
    expect(tester.takeException(), isNull);
  });
}
