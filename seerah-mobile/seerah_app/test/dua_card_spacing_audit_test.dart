import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/features/dua_library/data/dua_citation.dart';
import 'package:seerah_app/features/dua_library/data/dua_entries.dart';
import 'package:seerah_app/features/dua_library/data/dua_myself_asides.dart';
import 'package:seerah_app/features/dua_library/data/dua_reading.dart';
import 'package:seerah_app/features/salah/models/dua.dart';
import 'package:seerah_app/features/salah/screens/dua_card_screen.dart';
import 'package:seerah_app/features/salah/widgets/dua_ameen_heart.dart';
import 'package:seerah_app/l10n/app_strings.dart';

/// Every du'a on the Du'a for Myself list.
const _ids = [
  'needs_help_worship',
  'needs_anxiety_yunus',
  'needs_sadness',
  'needs_anger',
  'needs_hardship',
  'needs_healing',
  'needs_pain',
  'needs_sayyid_istighfar',
  'needs_istighfar',
  'needs_relief_debt',
  'needs_guidance',
  'needs_halal_provision',
  'needs_protection_words',
  'needs_thanking_every_state',
  'occasion_between_corners',
];

Future<void> _open(
  WidgetTester tester,
  String id,
  String lang,
  Size size,
  double scale,
) async {
  final entry = duaEntryById(id)!;
  final shown = entry.textFor(lang);
  final aside = duaMyselfAsideFor(id);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        courseLangProvider.overrideWith(
          (ref) => CourseLangNotifier.fixed(lang),
        ),
      ],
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
          forYourself: DuaText(
            arabic: entry.arabic,
            transliteration: duaReadingLine(entry, lang) ?? '',
            translation: shown.text.translation,
            source: localizeDuaSource(lang, entry.source),
          ),
          forYourselfNote: aside?.noteKey == null
              ? null
              : t(lang, aside!.noteKey!),
          forYourselfMore: aside?.moreKey == null
              ? null
              : t(lang, aside!.moreKey!),
          forYourselfMoreLabel: aside?.moreLabelKey == null
              ? null
              : t(lang, aside!.moreLabelKey!),
          forYourselfSteps: id == 'needs_pain'
              ? duaMyselfPainSteps(lang)
              : const [],
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('audit: spacing on every individual du\'a', (tester) async {
    addTearDown(tester.view.reset);
    final rows = <String>[];
    final problems = <String>[];
    for (final lang in kSupportedCourseLangs) {
      for (final size in const [
        Size(320, 568),
        Size(360, 740),
        Size(412, 915),
        Size(800, 1280),
      ]) {
        for (final scale in const [1.0, 1.5, 2.0]) {
          for (final id in _ids) {
            await _open(tester, id, lang, size, scale);
            final why =
                '$id $lang ${size.width.toInt()}x${size.height.toInt()} x$scale';
            if (tester.takeException() != null) {
              problems.add('$why: exception');
              continue;
            }
            final heart = tester.getRect(find.byType(DuaAmeenHeart));
            final hint = tester.getRect(find.byType(DuaHeartHint));
            // The top of the reading: the first text on screen.
            final texts =
                find
                    .byType(Text)
                    .evaluate()
                    .map((e) {
                      final box = e.renderObject! as RenderBox;
                      // Both corners, so a du'a scaled down to fit is measured as drawn.
                      return Rect.fromPoints(
                        box.localToGlobal(Offset.zero),
                        box.localToGlobal(box.size.bottomRight(Offset.zero)),
                      );
                    })
                    .where((r) => r.bottom <= heart.top + 1 && r.height > 0)
                    .toList()
                  ..sort((a, b) => a.top.compareTo(b.top));
            if (texts.isEmpty) {
              problems.add('$why: no reading');
              continue;
            }
            final top = texts.first.top;
            final last = texts.last.bottom;
            final above = top;
            final below = size.height - hint.bottom;
            final toHeart = heart.top - last;
            final hintGap = hint.top - heart.bottom;
            rows.add(
              '$why above=${above.toStringAsFixed(0)} '
              'below=${below.toStringAsFixed(0)} '
              'toHeart=${toHeart.toStringAsFixed(0)} '
              'hintGap=${hintGap.toStringAsFixed(0)}',
            );
            if (hint.bottom > size.height) {
              problems.add('$why: hint off screen');
            }
            if (above < 0) problems.add('$why: reading above the screen');
            if (hintGap > 14) {
              problems.add('$why: hint far from heart $hintGap');
            }
            if (toHeart > 40) {
              problems.add('$why: heart far from reading $toHeart');
            }
            if (toHeart < -2) {
              problems.add('$why: reading overlaps heart $toHeart');
            }
            // Short du'as: the leftover space is shared.
            final spare = above + below;
            if (spare > 160 && (above - below).abs() > spare * 0.35) {
              problems.add('$why: unbalanced above=$above below=$below');
            }
          }
        }
      }
    }
    // ignore: avoid_print
    print(rows.join('\n'));
    // ignore: avoid_print
    print('PROBLEMS (${problems.length}):\n${problems.join('\n')}');
    expect(problems, isEmpty);
  });
}
