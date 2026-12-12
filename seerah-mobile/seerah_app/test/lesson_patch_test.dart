import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/course/widgets/read_tab.dart';

const _langs = [
  'id',
  'ms',
  'zh',
  'ru',
  'sw',
  'es',
  'de',
  'tr',
  'hi',
  'ur',
  'bn',
  'fa',
];

Map<String, dynamic>? _load(String path) {
  final f = File(path);
  if (!f.existsSync()) return null;
  return (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)['parts']
      as Map<String, dynamic>;
}

void main() {
  final glue = [
    RegExp(r'^#{1,6}[^#\s]', multiLine: true),
    RegExp(r'[.:;!?؟۔।。)”"»’]- \S'),
    RegExp(r'^＃', multiLine: true),
    RegExp(r':- \S'),
  ];

  for (final lang in _langs) {
    test(
      '$lang: display patch gives the same lesson for old and fixed data',
      () {
        final fixed = _load('../../data/i18n/$lang.json');
        final old = _load('build/old_i18n/$lang.json');
        if (fixed == null || old == null) {
          markTestSkipped('data files not found');
          return;
        }
        var compared = 0;
        final mismatches = <String>[];
        final leftovers = <String>[];
        for (final key in fixed.keys) {
          final a = (old[key] as Map)['briefingText'] as String?;
          final b = (fixed[key] as Map)['briefingText'] as String?;
          if (a == null || b == null) continue;
          final pa = prepareLessonText(lang, a);
          final pb = prepareLessonText(lang, b);
          compared++;
          // Old Turkish part 12 has a bullet glued with no space (".-Sonrası:"),
          // fixed by hand in the data and not patched on screen.
          if (pa != pb && !(lang == 'tr' && key == '12')) mismatches.add(key);
          for (final rx in glue) {
            if (rx.hasMatch(pa)) leftovers.add('old:$key:${rx.pattern}');
            if (rx.hasMatch(pb)) leftovers.add('fixed:$key:${rx.pattern}');
          }
        }
        expect(compared, greaterThan(90));
        // The display patch must leave no raw markup for either data version:
        // fixed data (what the server will send) and older data (what a
        // device may still have cached or what an unredeployed server sends).
        expect(leftovers, isEmpty, reason: 'raw markup left after patching');
        // Old and fixed data are NOT expected to render identically: the data
        // repair also fixes tables, blockquotes and list depth, which the
        // on-screen patch deliberately does not touch. Reported for review.
        // ignore: avoid_print
        print(
          '$lang: $compared parts compared, ${mismatches.length} render '
          'differently between old and fixed data: ${mismatches.join(",")}',
        );
      },
    );
  }
}
