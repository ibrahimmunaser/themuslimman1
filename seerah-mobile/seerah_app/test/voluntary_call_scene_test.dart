import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/features/salah/utils/app_theme.dart';
import 'package:seerah_app/features/salah/widgets/prayer_call_scene.dart';

/// The Duha and Qiyam call screens each paint their own scene, at phone
/// and small-phone sizes, without overflow. Set SCENE_SHOTS to a folder to
/// also save a picture of each.
void main() {
  final shots = Platform.environment['SCENE_SHOTS'];

  for (final (name, duha, size) in [
    ('duha', true, const Size(412, 892)),
    ('qiyam', false, const Size(412, 892)),
    ('duha-small', true, const Size(360, 780)),
    ('qiyam-small', false, const Size(360, 780)),
  ]) {
    testWidgets('$name call scene paints', (tester) async {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            courseLangProvider.overrideWith(
              (ref) => CourseLangNotifier.fixed('en'),
            ),
          ],
          child: MaterialApp(
            home: RepaintBoundary(
              key: key,
              child: Scaffold(
                body: PrayerCallScene(
                  prayerLabel: duha ? 'Duha' : 'Qiyam',
                  supportingLine: 'Come to prayer.',
                  palette: duha ? PrayerPalette.duha : PrayerPalette.qiyam,
                  duha: duha,
                  qiyam: !duha,
                  onAnswer: () {},
                  onDecline: () {},
                ),
              ),
            ),
          ),
        ),
      );
      // Let the sun finish coming up.
      await tester.pump(const Duration(seconds: 10));
      expect(tester.takeException(), isNull);
      expect(find.text(duha ? 'DUHA' : 'QIYAM'), findsOneWidget);

      if (shots != null) {
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
