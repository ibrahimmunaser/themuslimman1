import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/dua_library/screens/dua_guided_screen.dart';
import 'package:seerah_app/features/iman_heart/iman_heart_widgets.dart';
import 'package:seerah_app/features/salah/models/dua.dart';

List<DuaGuidedPage> _pages(int count) => [
  for (var i = 0; i < count; i++)
    DuaGuidedPage(
      title: 'Topic $i',
      dua: DuaText(
        arabic: 'اللَّهُمَّ',
        transliteration: 'Allahumma',
        translation: 'O Allah $i',
        source: 'Source $i',
      ),
    ),
];

Future<void> _open(WidgetTester tester, int count) async {
  tester.view.physicalSize = const Size(900, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(home: DuaGuidedScreen(pages: _pages(count))),
    ),
  );
  await tester.pump();
}

double _level(WidgetTester tester) =>
    tester.widget<LivingHeart>(find.byType(LivingHeart)).progress.value;

ScrollableState _scrollable(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable));

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('every du\'a is in one vertical scroll, not pages', (
    tester,
  ) async {
    await _open(tester, 15);
    expect(find.byType(PageView), findsNothing);
    expect(find.byType(Scrollable), findsOneWidget);
    expect(_scrollable(tester).axisDirection, AxisDirection.down);
    // The first du'a is showing and the later ones are further down the
    // same list.
    expect(find.text('O Allah 0'), findsOneWidget);
    expect(_level(tester), closeTo(1 / 15, 1e-9));
  });

  testWidgets('the words glide up on their own, after a still moment', (
    tester,
  ) async {
    await _open(tester, 15);
    expect(_scrollable(tester).position.pixels, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(_scrollable(tester).position.pixels, 0);
    // Past the opening pause it moves, steadily.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    final a = _scrollable(tester).position.pixels;
    expect(a, greaterThan(0));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(_scrollable(tester).position.pixels, greaterThan(a));
  });

  testWidgets('Pause holds the words and Resume sets them going again', (
    tester,
  ) async {
    await _open(tester, 15);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pump();
    final held = _scrollable(tester).position.pixels;
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(_scrollable(tester).position.pixels, held);
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(_scrollable(tester).position.pixels, greaterThan(held));
  });

  testWidgets('a finger on the screen stops the glide', (tester) async {
    await _open(tester, 15);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    final gesture = await tester.startGesture(const Offset(450, 300));
    await tester.pump();
    final held = _scrollable(tester).position.pixels;
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(_scrollable(tester).position.pixels, held);
    await gesture.up();
    await tester.pump();
  });

  testWidgets('the heart fills as the du\'as go by and is full at the end', (
    tester,
  ) async {
    await _open(tester, 15);
    var previous = _level(tester);
    for (var i = 0; i < 14 && _level(tester) < 1; i++) {
      await tester.tap(find.byType(FilledButton));
      await _settle(tester);
      await tester.pump(const Duration(seconds: 1));
      final now = _level(tester);
      expect(now, greaterThanOrEqualTo(previous), reason: 'step $i');
      previous = now;
    }
    expect(_level(tester), 1.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the last du\'a stops the glide and Done closes', (tester) async {
    await _open(tester, 4);
    final position = _scrollable(tester).position;
    position.jumpTo(position.maxScrollExtent);
    await _settle(tester);
    expect(_level(tester), 1.0);
    // Nothing more to pause once the last du'a is reached.
    expect(find.byIcon(Icons.pause_rounded), findsNothing);
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byType(DuaGuidedScreen), findsNothing);
  });

  testWidgets('Previous goes back up and lowers the heart', (tester) async {
    await _open(tester, 15);
    await tester.tap(find.byType(FilledButton));
    await _settle(tester);
    await tester.tap(find.byType(FilledButton));
    await _settle(tester);
    await tester.pump(const Duration(seconds: 1));
    final far = _scrollable(tester).position.pixels;
    final high = _level(tester);
    await tester.tap(find.byType(OutlinedButton));
    await _settle(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(_scrollable(tester).position.pixels, lessThan(far));
    expect(_level(tester), lessThan(high));
  });

  testWidgets('Own words keeps the place and returns to it', (tester) async {
    await _open(tester, 15);
    await tester.tap(find.byType(FilledButton));
    await _settle(tester);
    final at = _scrollable(tester).position.pixels;
    await tester.tap(find.byType(TextButton).first);
    await tester.pump();
    // The one heart moves to the middle and grows; the small one is gone.
    expect(find.byType(LivingHeart), findsOneWidget);
    expect(
      tester.widget<LivingHeart>(find.byType(LivingHeart)).size,
      greaterThan(150),
    );
    await tester.pump(const Duration(seconds: 1));
    final shown = RegExp(
      r'(\d+) / 15',
    ).firstMatch(find.textContaining(' / 15').evaluate().first.toString());
    expect(shown, isNotNull);
    expect(_level(tester), closeTo(int.parse(shown!.group(1)!) / 15, 1e-9));
    await tester.tap(find.byType(TextButton).first);
    await tester.pump();
    expect(find.byType(LivingHeart), findsOneWidget);
    expect(
      tester.widget<LivingHeart>(find.byType(LivingHeart)).size,
      lessThan(100),
    );
    expect(_scrollable(tester).position.pixels, closeTo(at, 1));
  });
}
