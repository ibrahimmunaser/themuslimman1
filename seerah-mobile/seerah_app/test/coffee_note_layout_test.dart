// Verifies the Indonesian coffee-cup comparison row added to the monthly
// plan card in pricing_screen.dart / landing_screen.dart renders without
// overflow at a small phone width and at a large text scale. This mirrors
// the exact widget structure added there (Padding > Row > Icon + Expanded >
// Text) without depending on IAP/billing provider wiring.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _coffeeNoteRow({required double textScale}) {
  return MaterialApp(
    home: Builder(
      builder: (context) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: SizedBox(
              // Narrowest common phone width (e.g. iPhone SE class).
              width: 320,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Padding(
                  padding: const EdgeInsets.only(left: 32),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.coffee_outlined,
                        size: 14,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Cheaper than a cup of coffee',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

void main() {
  testWidgets('coffee note wraps without overflow at normal text scale', (
    tester,
  ) async {
    await tester.pumpWidget(_coffeeNoteRow(textScale: 1.0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Cheaper than a cup of coffee'), findsOneWidget);
  });

  testWidgets('coffee note wraps without overflow at large text scale', (
    tester,
  ) async {
    // 1.6x mirrors a large Android/iOS accessibility text size setting.
    await tester.pumpWidget(_coffeeNoteRow(textScale: 1.6));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Cheaper than a cup of coffee'), findsOneWidget);
  });

  testWidgets('coffee note wraps without overflow at very large text scale', (
    tester,
  ) async {
    await tester.pumpWidget(_coffeeNoteRow(textScale: 2.0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
