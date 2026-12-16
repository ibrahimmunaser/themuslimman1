import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/features/dua_library/screens/dua_guided_screen.dart';
import 'package:seerah_app/features/iman_heart/iman_heart_widgets.dart';
import 'package:seerah_app/features/salah/models/dua.dart';
import 'package:seerah_app/features/salah/screens/dua_card_screen.dart';
import 'package:seerah_app/features/salah/widgets/dua_ameen_heart.dart';

DuaText _dua() => DuaText(
  arabic: 'اللَّهُمَّ',
  transliteration: 'Allahumma',
  translation: 'O Allah',
  source: 'Source',
);

Future<void> _openCard(WidgetTester tester, {String? lang}) async {
  tester.view.physicalSize = const Size(900, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (lang != null)
          courseLangProvider.overrideWith(
            (ref) => CourseLangNotifier.fixed(lang),
          ),
      ],
      child: MaterialApp(
        home: DuaCardScreen(
          people: const [],
          seconds: 30,
          vibrationEnabled: false,
          countsForHeart: false,
          forYourself: _dua(),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

double _level(WidgetTester tester) =>
    tester.widget<LivingHeart>(find.byType(LivingHeart)).progress.value;

void main() {
  testWidgets('the Ameen is a word in the heart, not a button', (tester) async {
    await _openCard(tester);
    expect(find.text('Ameen'), findsOneWidget);
    expect(find.byType(DuaAmeenHeart), findsOneWidget);
  });

  testWidgets('the word in the heart follows the app language', (tester) async {
    const words = {
      'en': 'Ameen',
      'ar': 'آمين',
      'fr': 'Amine',
      'id': 'Amin',
      'ms': 'Amin',
      'zh': '阿敏',
      'ru': 'Аминь',
      'sw': 'Amina',
      'es': 'Amén',
      'de': 'Amin',
      'tr': 'Âmin',
      'hi': 'आमीन',
      'ur': 'آمین',
      'bn': 'আমিন',
      'fa': 'آمین',
    };
    for (final entry in words.entries) {
      await _openCard(tester, lang: entry.key);
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
      expect(tester.takeException(), isNull, reason: entry.key);
      // The word stays inside the heart.
      final word = tester.getRect(find.text(entry.value));
      final heart = tester.getRect(find.byType(LivingHeart));
      expect(heart.inflate(1).contains(word.center), isTrue, reason: entry.key);
      expect(word.width, lessThanOrEqualTo(heart.width), reason: entry.key);
    }
  });
  testWidgets('holding the heart fills it three times as fast', (tester) async {
    await _openCard(tester);
    final before = _level(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(DuaAmeenHeart)),
    );
    // Past the moment that makes a press a hold.
    await tester.pump(const Duration(milliseconds: 300));
    final held = _level(tester);
    await tester.pump(const Duration(seconds: 3));
    final gained = _level(tester) - held;
    await gesture.up();
    // 3 seconds of a 30 second du'a is 0.1 at the normal pace, 0.3 held.
    expect(before, lessThan(0.05));
    expect(gained, closeTo(0.3, 0.01));
    // Let go and it is back to the normal pace.
    await tester.pump(const Duration(milliseconds: 16));
    final released = _level(tester);
    await tester.pump(const Duration(seconds: 3));
    expect(_level(tester) - released, closeTo(0.1, 0.02));
  });

  testWidgets('a tap runs the heart to full in 250 ms, then moves on', (
    tester,
  ) async {
    await _openCard(tester);
    await tester.tap(find.byType(DuaAmeenHeart));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 100));
    // On its way, not there yet, and not over.
    expect(_level(tester), inExclusiveRange(0.2, 0.99));
    expect(find.text('Ameen. May Allah accept it.'), findsNothing);
    await tester.pump(const Duration(milliseconds: 160));
    expect(_level(tester), 1.0);
    expect(find.text('Ameen. May Allah accept it.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('letting go after a hold is not a tap', (tester) async {
    await _openCard(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(DuaAmeenHeart)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 16));
    final released = _level(tester);
    await tester.pump(const Duration(seconds: 1));
    // Back at the normal pace, and nothing was finished.
    expect(_level(tester) - released, closeTo(1 / 30, 0.01));
    expect(_level(tester), lessThan(0.5));
    expect(find.text('Ameen. May Allah accept it.'), findsNothing);
    // A cancelled press does the same.
    final second = await tester.startGesture(
      tester.getCenter(find.byType(DuaAmeenHeart)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await second.cancel();
    await tester.pump(const Duration(milliseconds: 16));
    final cancelled = _level(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(_level(tester) - cancelled, closeTo(1 / 30, 0.01));
    expect(find.text('Ameen. May Allah accept it.'), findsNothing);
  });

  testWidgets('holding to the end moves on once, and the next du\'a starts '
      'at the normal pace until there is a fresh press', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: DuaCardScreen(
            people: const [
              DuaPerson(
                id: 'mom',
                name: 'Mama',
                relation: DuaRelation.mother,
                isFemale: true,
                deceased: false,
              ),
              DuaPerson(
                id: 'dad',
                name: 'Baba',
                relation: DuaRelation.father,
                isFemale: false,
                deceased: false,
              ),
            ],
            seconds: 30,
            vibrationEnabled: false,
            countsForHeart: false,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(DuaAmeenHeart)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // 30 seconds at three times the pace: 10 seconds, finger still down.
    for (var i = 0; i < 21; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.text('Ameen. May Allah accept it.'), findsOneWidget);
    // The closing line shows, then the next person comes up.
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('Ameen. May Allah accept it.'), findsNothing);
    await tester.pump(const Duration(milliseconds: 16));
    // A fresh du'a: the heart is empty again.
    expect(_level(tester), lessThan(0.02));
    final start = _level(tester);
    await tester.pump(const Duration(seconds: 3));
    // The finger is still down but it is the normal pace: 0.1, not 0.3.
    expect(_level(tester) - start, closeTo(0.1, 0.01));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 300));
    // Letting go of the old press is not a tap on the new du'a.
    expect(find.text('Ameen. May Allah accept it.'), findsNothing);

    // A fresh press speeds it up again.
    final fresh = await tester.startGesture(
      tester.getCenter(find.byType(DuaAmeenHeart)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    final a = _level(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(_level(tester) - a, closeTo(0.2, 0.01));
    await fresh.up();
    await tester.pump(const Duration(milliseconds: 16));
    // Let it finish and close.
    await tester.pump(const Duration(seconds: 40));
    await tester.pump(const Duration(seconds: 2));
  });
  testWidgets('holding the heart in the guided walk speeds up the glide', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: DuaGuidedScreen(
            pages: [
              for (var i = 0; i < 15; i++)
                DuaGuidedPage(title: 'Topic $i', dua: _dua()),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    ScrollableState scroll() =>
        tester.state<ScrollableState>(find.byType(Scrollable));
    // Past the opening pause, at the normal pace.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    final a = scroll().position.pixels;
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    final normal = scroll().position.pixels - a;

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(DuaAmeenHeart)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    final b = scroll().position.pixels;
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    final fast = scroll().position.pixels - b;
    await gesture.up();
    expect(fast, greaterThan(normal * 4));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('loved ones with more than one person can be skipped', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const people = [
      DuaPerson(
        id: 'a',
        name: 'Amina',
        relation: DuaRelation.sister,
        isFemale: true,
        deceased: false,
      ),
      DuaPerson(
        id: 'b',
        name: 'Yusuf',
        relation: DuaRelation.brother,
        isFemale: false,
        deceased: false,
      ),
    ];
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: DuaCardScreen(
            people: people,
            seconds: 30,
            vibrationEnabled: false,
            countsForHeart: false,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Amina'), findsOneWidget);
    expect(find.byKey(const ValueKey('dua-loved-skip')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dua-loved-skip')));
    await tester.pump();
    expect(find.text('Yusuf'), findsOneWidget);
    expect(find.text('Amina'), findsNothing);
  });
}
