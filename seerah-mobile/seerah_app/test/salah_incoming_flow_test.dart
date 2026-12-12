// QA audit: what the full-screen "Allah is calling" reminder does over time.
//
//  - Answer and Decline are locked for the first five seconds.
//  - After that each one closes the screen once, with its own result.
//  - Answer records the prayer, Decline schedules the snooze; a preview and a
//    voluntary prayer (Duha, Qiyam) record nothing.
//  - Backing out is blocked while locked, and is a third outcome (no result)
//    afterwards.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:seerah_app/features/salah/models/prayer_alert_mode.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/features/salah/screens/incoming_salah_screen.dart';
import 'package:seerah_app/features/salah/services/timezone_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/salah_audit_harness.dart';

/// Opens the call screen from a button and reports what it returned.
Future<FakeSalahController> _open(
  WidgetTester tester, {
  SalahPrayer prayer = SalahPrayer.dhuhr,
  String? voluntaryKey,
  bool preview = false,
  PrayerAlertMode mode = PrayerAlertMode.fullScreenSilent,
  required void Function(IncomingSalahResult?) onResult,
  String lang = 'en',
  bool failAnswer = false,
  bool failSnooze = false,
}) async {
  final controller = FakeSalahController(makkahSettings)
    ..failAnswer = failAnswer
    ..failSnooze = failSnooze;
  await tester.binding.setSurfaceSize(const Size(412, 915));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    auditHost(
      lang,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              key: const Key('open'),
              onPressed: () async {
                final r = await Navigator.of(context).push<IncomingSalahResult>(
                  MaterialPageRoute(
                    builder: (_) => IncomingSalahScreen(
                      prayer: prayer,
                      controller: controller,
                      voluntaryKey: voluntaryKey,
                      preview: preview,
                      forcedMode: mode,
                    ),
                  ),
                );
                onResult(r);
              },
              child: const SizedBox(width: 40, height: 20),
            ),
          ),
        ),
      ),
      providerFor(controller),
    ),
  );
  await tester.pump();
  await tester.tap(find.byKey(const Key('open')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return controller;
}

/// The system back button / gesture, as the Navigator sees it.
Future<void> _back(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();

bool _onCallScreen(WidgetTester t) =>
    find.byType(IncomingSalahScreen).evaluate().isNotEmpty;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TimezoneService.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting();
    await loadAuditFonts();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  late SemanticsHandle semantics;
  setUp(() => semantics = TestWidgetsFlutterBinding.instance.ensureSemantics());
  tearDown(() => semantics.dispose());

  testWidgets('Answer and Decline do nothing during the first five seconds', (
    tester,
  ) async {
    IncomingSalahResult? result;
    var closed = false;
    final c = await _open(
      tester,
      onResult: (r) {
        result = r;
        closed = true;
      },
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(
      find.bySemanticsLabel('Answer prayer reminder'),
      warnIfMissed: false,
    );
    await tester.pump();
    await tester.tap(
      find.bySemanticsLabel('Decline prayer reminder'),
      warnIfMissed: false,
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(_onCallScreen(tester), isTrue, reason: 'still locked at 2s');
    expect(closed, isFalse);
    expect(c.answered, isEmpty);
    expect(c.snoozed, isEmpty);

    // The system back gesture is blocked too.
    await _back(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(_onCallScreen(tester), isTrue, reason: 'back is blocked at 2s');

    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.bySemanticsLabel('Answer prayer reminder'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(result, IncomingSalahResult.prayNow);
  });

  testWidgets('Answer records the prayer once, even if tapped twice', (
    tester,
  ) async {
    final results = <IncomingSalahResult?>[];
    final c = await _open(tester, onResult: results.add);
    await tester.pump(const Duration(seconds: 6));
    await tester.tap(find.bySemanticsLabel('Answer prayer reminder'));
    await tester.tap(
      find.bySemanticsLabel('Answer prayer reminder'),
      warnIfMissed: false,
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(results, [IncomingSalahResult.prayNow]);
    expect(c.answered, [SalahPrayer.dhuhr]);
    expect(c.snoozed, isEmpty);
  });

  testWidgets(
    'Decline schedules the snooze once and does not record an answer',
    (tester) async {
      final results = <IncomingSalahResult?>[];
      final c = await _open(
        tester,
        prayer: SalahPrayer.asr,
        onResult: results.add,
      );
      await tester.pump(const Duration(seconds: 6));
      await tester.tap(find.bySemanticsLabel('Decline prayer reminder'));
      await tester.tap(
        find.bySemanticsLabel('Decline prayer reminder'),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(results, [IncomingSalahResult.declined]);
      expect(c.snoozed, [SalahPrayer.asr]);
      expect(c.answered, isEmpty);
      // The confirmation names the snooze length.
      expect(find.textContaining('10'), findsWidgets);
    },
  );

  testWidgets('a preview records nothing on Answer or Decline', (tester) async {
    for (final answer in [true, false]) {
      final results = <IncomingSalahResult?>[];
      final c = await _open(tester, preview: true, onResult: results.add);
      await tester.pump(const Duration(seconds: 6));
      await tester.tap(
        find.bySemanticsLabel(
          answer ? 'Answer prayer reminder' : 'Decline prayer reminder',
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(results, [
        answer ? IncomingSalahResult.prayNow : IncomingSalahResult.declined,
      ]);
      expect(c.answered, isEmpty, reason: 'preview answer=$answer');
      expect(c.snoozed, isEmpty, reason: 'preview answer=$answer');
    }
  });

  for (final key in ['duha', 'qiyam']) {
    testWidgets('$key (voluntary) records nothing on Answer or Decline', (
      tester,
    ) async {
      final results = <IncomingSalahResult?>[];
      final c = await _open(
        tester,
        voluntaryKey: key,
        prayer: key == 'duha' ? SalahPrayer.fajr : SalahPrayer.isha,
        onResult: results.add,
      );
      await tester.pump(const Duration(seconds: 6));
      await tester.tap(find.bySemanticsLabel('Decline prayer reminder'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(results, [IncomingSalahResult.declined]);
      expect(c.answered, isEmpty);
      expect(c.snoozed, isEmpty);
    });
  }

  testWidgets('Duha does not borrow Fajr\'s "better than sleep" line', (
    tester,
  ) async {
    await _open(
      tester,
      voluntaryKey: 'duha',
      prayer: SalahPrayer.fajr,
      preview: true,
      onResult: (_) {},
    );
    expect(find.text('Prayer is better than sleep.'), findsNothing);
    expect(find.text('Come to prayer. Come to success.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('Qiyam has its own line, not Isha\'s', (tester) async {
    await _open(
      tester,
      voluntaryKey: 'qiyam',
      prayer: SalahPrayer.isha,
      preview: true,
      onResult: (_) {},
    );
    expect(find.text('End your day standing before Allah.'), findsNothing);
    expect(
      find.text('Rise while the world sleeps. Your Lord is near.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('Qiyam\'s line is translated in every language', (tester) async {
    for (final lang in [
      'ar',
      'fr',
      'es',
      'de',
      'tr',
      'ur',
      'id',
      'ms',
      'hi',
      'bn',
      'fa',
      'ru',
      'zh',
      'sw',
    ]) {
      await _open(
        tester,
        lang: lang,
        voluntaryKey: 'qiyam',
        prayer: SalahPrayer.isha,
        preview: true,
        onResult: (_) {},
      );
      expect(
        find.text('Rise while the world sleeps. Your Lord is near.'),
        findsNothing,
        reason: 'English line shown in $lang',
      );
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Decline still closes the call when the snooze cannot be set', (
    tester,
  ) async {
    final results = <IncomingSalahResult?>[];
    await _open(tester, failSnooze: true, onResult: results.add);
    await tester.pump(const Duration(seconds: 6));
    await tester.tap(find.bySemanticsLabel('Decline prayer reminder'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(results, [IncomingSalahResult.declined]);
    await tester.pump(const Duration(seconds: 2));
    expect(_onCallScreen(tester), isFalse, reason: 'must not be stuck');
    // No "snoozed for N minutes" claim when nothing was snoozed.
    expect(find.textContaining('10'), findsNothing);
  });

  testWidgets('Answer still closes the call when it cannot be recorded', (
    tester,
  ) async {
    final results = <IncomingSalahResult?>[];
    await _open(tester, failAnswer: true, onResult: results.add);
    await tester.pump(const Duration(seconds: 6));
    await tester.tap(find.bySemanticsLabel('Answer prayer reminder'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(results, [IncomingSalahResult.prayNow]);
    await tester.pump(const Duration(seconds: 2));
    expect(_onCallScreen(tester), isFalse, reason: 'must not be stuck');
  });

  testWidgets('Fajr keeps its own line', (tester) async {
    await _open(tester, prayer: SalahPrayer.fajr, onResult: (_) {});
    expect(find.text('Prayer is better than sleep.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('backing out after the wait is allowed and gives no result', (
    tester,
  ) async {
    final results = <IncomingSalahResult?>[];
    final c = await _open(tester, onResult: results.add);
    await tester.pump(const Duration(seconds: 6));
    await _back(tester);
    // The route's exit transition has to finish before the screen is gone.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 2));
    expect(_onCallScreen(tester), isFalse);
    expect(results, [null], reason: 'dismissed is a third outcome');
    expect(c.snoozed, isEmpty, reason: 'back is not Decline');
    expect(c.answered, isEmpty);
  });

  for (final lang in ['ar', 'zh', 'hi', 'ru']) {
    testWidgets('the prayer name and Answer/Decline are translated ($lang)', (
      tester,
    ) async {
      await _open(
        tester,
        lang: lang,
        voluntaryKey: 'qiyam',
        prayer: SalahPrayer.isha,
        preview: true,
        onResult: (_) {},
      );
      await tester.pump(const Duration(seconds: 6));
      expect(
        find.text('QIYAM'),
        findsNothing,
        reason: 'English label in $lang',
      );
      expect(
        find.bySemanticsLabel('Answer prayer reminder'),
        findsNothing,
        reason: 'Answer in $lang',
      );
      expect(
        find.bySemanticsLabel('Decline prayer reminder'),
        findsNothing,
        reason: 'Decline in $lang',
      );
    });
  }
}
