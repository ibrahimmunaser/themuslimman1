import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/dua_library/screens/dua_guided_screen.dart';
import 'package:seerah_app/features/iman_heart/iman_heart_celebration.dart';
import 'package:seerah_app/features/iman_heart/iman_heart_widgets.dart';
import 'package:seerah_app/features/salah/models/dua.dart';
import 'package:seerah_app/features/salah/widgets/dua_ameen_heart.dart';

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

  testWidgets('the heart fills as the du\'as go by', (tester) async {
    await _open(tester, 15);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
    var previous = _level(tester);
    final position = _scrollable(tester).position;
    for (var step = 1; step <= 4; step++) {
      position.jumpTo(position.maxScrollExtent * step / 10);
      await _settle(tester);
      final now = _level(tester);
      expect(now, greaterThanOrEqualTo(previous), reason: 'step $step');
      previous = now;
    }
    expect(_level(tester), greaterThan(1 / 15));
    expect(find.byType(DuaGuidedScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tap fills the whole heart', (tester) async {
    await _open(tester, 8);
    expect(_level(tester), closeTo(1 / 8, 0.05));
    await tester.tap(find.byType(DuaAmeenHeart));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(_level(tester), closeTo(1, 0.05));
    expect(find.byType(HeartFullCelebration), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.byType(HeartFullCelebration), findsOneWidget);
  });

  testWidgets('the walk closes once the heart is full', (tester) async {
    await _open(tester, 4);
    final position = _scrollable(tester).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(_level(tester), 1.0);
    expect(find.byType(DuaGuidedScreen), findsOneWidget);
    expect(find.byType(HeartFullCelebration), findsNothing);
    // The full-heart moment plays first.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.byType(HeartFullCelebration), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(DuaGuidedScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(DuaGuidedScreen), findsNothing);
  });

  testWidgets('own words: the heart fills, the moment plays, it closes', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const DuaOwnWordsScreen(seconds: 10),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 5));
    expect(_level(tester), closeTo(0.5, 0.1));
    expect(find.byType(HeartFullCelebration), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    expect(find.byType(HeartFullCelebration), findsOneWidget);
    // A tap ends it early and the screen closes.
    await tester.tap(find.byType(HeartFullCelebration));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byType(DuaOwnWordsScreen), findsNothing);
  });

  testWidgets('scrolling back lowers the heart', (tester) async {
    await _open(tester, 15);
    final position = _scrollable(tester).position;
    position.jumpTo(position.maxScrollExtent * 0.45);
    await _settle(tester);
    final far = position.pixels;
    final high = _level(tester);
    position.jumpTo(position.maxScrollExtent * 0.05);
    await _settle(tester);
    expect(position.pixels, lessThan(far));
    expect(_level(tester), lessThan(high));
  });
}
