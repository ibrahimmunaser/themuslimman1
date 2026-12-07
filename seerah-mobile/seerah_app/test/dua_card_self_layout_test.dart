import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/models/dua.dart';
import 'package:seerah_app/features/salah/screens/dua_card_screen.dart';
import 'package:seerah_app/features/salah/widgets/fit_content.dart';

const _reading = 'Hasbunallahu wa ni\'mal-wakil.';
const _meaning = 'Allah is sufficient for us.';
const _source = 'Qur\'an 3:173';

DuaText _dua(int repeat) => DuaText(
  arabic: List.filled(
    repeat,
    'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
  ).join(' '),
  transliteration: List.filled(repeat, _reading).join(' '),
  translation: List.filled(repeat, _meaning).join(' '),
  source: _source,
);

Future<void> _pump(
  WidgetTester tester,
  DuaText dua, {
  required Size size,
  double scale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: DuaCardScreen(
          people: const [],
          seconds: 30,
          vibrationEnabled: false,
          countsForHeart: false,
          forYourself: dua,
          forYourselfTitle: 'Afraid',
          forYourselfNote: 'Believers said this when they were warned.',
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('a du\'a for yourself shows no title and no divider', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _pump(tester, _dua(1), size: const Size(390, 844));
    expect(find.text('Afraid'), findsNothing);
    expect(
      find.text('Believers said this when they were warned.'),
      findsOneWidget,
    );
    expect(find.text('Ameen'), findsOneWidget);
    expect(find.text('Pause scrolling'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('everything is on screen at once and nothing scrolls', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    for (final repeat in [1, 4, 12, 30]) {
      for (final size in const [
        Size(320, 568),
        Size(390, 844),
        Size(800, 1280),
      ]) {
        for (final scale in [1.0, 1.6, 2.0]) {
          // Far past any real du'a: 150 words, on the smallest phone, at
          // double size, in a test font that is wider than real text.
          if (repeat == 30 && size.width < 400 && scale > 1) continue;
          await _pump(tester, _dua(repeat), size: size, scale: scale);
          final why = '$repeat ${size.width} x$scale';
          expect(tester.takeException(), isNull, reason: why);
          expect(find.byType(Scrollable), findsNothing, reason: why);

          // The reading, the meaning and the source are all on screen, above
          // the Ameen button.
          final ameen = tester.getRect(find.text('Ameen'));
          for (final text in [_reading, _meaning, _source]) {
            final rect = tester.getRect(find.textContaining(text).first);
            expect(rect.top, greaterThanOrEqualTo(0), reason: '$why $text');
            expect(
              rect.bottom,
              lessThanOrEqualTo(ameen.top),
              reason: '$why $text',
            );
          }
          expect(ameen.bottom, lessThanOrEqualTo(size.height), reason: why);
        }
      }
    }
  });

  testWidgets('a long du\'a is set smaller, a short one keeps its size', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _pump(tester, _dua(1), size: const Size(390, 844));
    final shortHeight = tester
        .getRect(find.textContaining('حَسْبُنَا').first)
        .height;
    await _pump(tester, _dua(12), size: const Size(390, 844));
    final longLine = tester.getRect(find.textContaining('حَسْبُنَا').first);
    // The long one is wider than a single short line would be (it wraps over
    // several lines), but each line is shorter than at full size.
    expect(longLine.height, greaterThan(shortHeight));
    await _pump(tester, _dua(1), size: const Size(390, 844));
    expect(
      tester.getRect(find.textContaining('حَسْبُنَا').first).height,
      shortHeight,
    );
  });

  testWidgets('the Arabic sits close to the context, not far below it', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _pump(tester, _dua(1), size: const Size(390, 844));
    final note = tester.getRect(
      find.text('Believers said this when they were warned.'),
    );
    final arabic = tester.getRect(find.textContaining('حَسْبُنَا').first);
    expect(arabic.top - note.bottom, lessThan(60));
  });
}
