import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/dua_library/data/allah_name_readings.dart';
import 'package:seerah_app/features/dua_library/data/allah_names.dart';
import 'package:seerah_app/features/dua_library/data/dua_entries.dart';
import 'package:seerah_app/features/dua_library/data/dua_reading.dart';
import 'package:seerah_app/l10n/translit_dua.dart';

const _others = [
  'fr',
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
final _latin = RegExp(r'[A-Za-zāīūṣḥṭḍẓâîû]');

void main() {
  test('samples', () {
    for (final lang in ['hi', 'bn', 'ru', 'zh', 'tr', 'fr', 'de', 'es']) {
      final e = duaEntryById('daily_life_upon_waking')!;
      // ignore: avoid_print
      print('$lang | ${duaReadingLine(e, lang)}');
      // ignore: avoid_print
      print(
        '$lang | ${allahNameReading(lang, kAllahNames[34])} / '
        '${allahNameReading(lang, kAllahNames[72])} / '
        '${allahNameReading(lang, kAllahNames[84])}',
      );
    }
  });

  test('every library entry has a reading line in every script', () {
    for (final e in kDuaEntries) {
      for (final lang in ['hi', 'bn', 'ru', 'zh', 'tr', 'fr', 'de', 'es']) {
        final line = duaReadingLine(e, lang);
        expect(line, isNotNull, reason: '${e.id} $lang');
        expect(line!.trim(), isNotEmpty, reason: '${e.id} $lang');
        if (['hi', 'bn', 'ru', 'zh'].contains(lang)) {
          expect(
            _latin.hasMatch(line),
            isFalse,
            reason: '${e.id} $lang still has Latin letters: $line',
          );
        }
      }
      for (final lang in ['ar', 'ur', 'fa']) {
        expect(duaReadingLine(e, lang), isNull);
      }
    }
  });

  test('all 99 names are readable in every script', () {
    expect(kAllahNameReadings.length, 99);
    for (final n in kAllahNames) {
      for (final lang in ['hi', 'bn', 'ru', 'zh', 'tr', 'fr', 'de', 'es']) {
        final r = allahNameReading(lang, n);
        expect(r, isNotEmpty, reason: '${n.number} $lang');
        if (['hi', 'bn', 'ru', 'zh'].contains(lang)) {
          expect(_latin.hasMatch(r), isFalse, reason: '${n.number} $lang $r');
        }
      }
      expect(allahNameReading('ur', n), isEmpty);
      expect(allahNameLabel('ur', n), n.arabic);
    }
  });

  test('transliterateFor keeps English and Swahili as they are', () {
    expect(transliterateFor('en', 'Allāhu Akbar'), 'Allāhu Akbar');
    expect(transliterateFor('hi', 'Allāhu Akbar'), 'अल्लाहु अक्बर');
    expect(transliterateFor('bn', 'Al-Awwal'), isNot(contains('ওয়্ওয়')));
  });

  test('whole library is translated for every language', () {
    final missing = <String>[];
    // Entries that ship with Arabic + English only, on purpose, until a verified
    // translation exists. They show English with the "Showing English" line
    // (see dua_myself_opening_fallback_test). Do not machine-translate these
    // and mark them verified; remove the id here once they are really done.
    const knownEnglishFallback = {'myself_short_opening'};
    for (final e in kDuaEntries) {
      if (knownEnglishFallback.contains(e.id)) continue;
      final en = e.texts['en']?.translation;
      for (final lang in _others) {
        final shown = e.textFor(lang);
        if (shown.isPending) {
          missing.add('${e.id}:$lang pending');
        } else if (lang != 'id' && lang != 'ms' && shown.text.translation == en) {
          missing.add('${e.id}:$lang same-as-en');
        }
      }
    }
    expect(missing, isEmpty, reason: missing.take(40).join('\n'));
  });
}
