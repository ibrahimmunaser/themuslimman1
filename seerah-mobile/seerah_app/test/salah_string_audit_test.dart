import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/utils/app_strings.dart';
import 'package:seerah_app/l10n/salah_phrases.dart';

/// Reads build/salah_strings.json, written by tool/extract_salah_strings.py,
/// and reports every user-facing English literal in the Salah feature that
/// one of the 14 other languages would still show in English.
const _langs = [
  'ar', 'fr', 'es', 'de', 'tr', 'ur', 'id', 'ms', 'hi', 'bn', 'fa', 'ru', //
  'zh', 'sw',
];

/// Wording that is spelled the same in some languages on purpose.
const _sameOk = {
  'Qibla', 'Duha', 'Qiyam', 'Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha',
  'Sunrise', 'Waze', 'HERE', 'OK', 'AlarmKit', 'Google Maps', 'Apple Maps',
  'HERE WeGo', 'Petal Maps', 'ISNA', 'MWL', 'Hanafi', 'Shafi', 'Standard',
  'Vibration', 'Adhan', 'Latitude', 'Longitude', 'Latitude, longitude',
  'Notifications', 'Karachi', 'Tehran', 'Dubai', 'Kuwait', 'Qatar',
  'Singapore', 'Egyptian', 'Turkey', 'Moonsighting', 'Jafari',
  // Organisation and place names written in Latin script in every language.
  'Umm al-Qura (Makkah)', 'Diyanet (Turkiye)', 'JAKIM (Malaysia)',
  'Kemenag (Indonesia)', 'Dubai (UAE)', 'France (Musulmans de France)',
  'Portugal (Lisbon)',
  // Quran reader font names and blurbs go through quran_strings.dart.
  'Amiri Quran', 'Scheherazade New', 'Lateef',
  'Traditional Uthmani mushaf calligraphy',
  'Classic Naskh style, very readable', 'Simpler, more modern Naskh',
  // "Adhan" is spelled the same in French, Spanish and German.
  'Adhan 1', 'Adhan 2', 'Adhan 3', 'Adhan 4',
  // A sample value; the Latin zone id is meant to stay.
  'e.g. America/New_York',
  'Georgia', // a font family name
};

bool _isLatin(String lang) =>
    const ['fr', 'es', 'de', 'tr', 'id', 'ms', 'sw'].contains(lang);

void main() {
  test('every Salah string is translated into all 14 languages', () {
    final file = File('build/salah_strings.json');
    if (!file.existsSync()) {
      fail('Run: python tool/extract_salah_strings.py');
    }
    final items = (jsonDecode(file.readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    final missing = <String, List<String>>{};
    final seen = <String>{};
    var checked = 0;
    for (final item in items) {
      final text = item['text'] as String;
      if (item['interpolated'] == true) continue;
      if (!seen.add(text)) continue;
      if (_sameOk.contains(text.trim())) continue;
      // Country codes and lowercase country keys are lookup data, not copy.
      if (RegExp(r'^[A-Z]{2,3}$').hasMatch(text)) continue;
      if (RegExp(r'^[a-zü ]+$').hasMatch(text)) continue;
      final where = '${item['file']}:${item['line']}';
      checked++;
      for (final lang in _langs) {
        final out = translateSalah(lang, text);
        if (out == text) {
          (missing['$text   @ $where'] ??= []).add(lang);
        } else if (!_isLatin(lang) &&
            RegExp(r'[A-Za-z]{4,}').hasMatch(
              out
                  .replaceAll(RegExp(r'"[^"]*"'), '')
                  .replaceAll(RegExp(r'\([^)]*\)'), '')
                  .replaceAll(RegExp(r'（[^）]*）'), '')
                  .replaceAll(RegExp(r'\b[A-Z][A-Za-z]*\b'), ''),
            )) {
          // Translated, but a run of English letters remains.
          (missing['LEFTOVER: $text -> $out   @ $where'] ??= []).add(lang);
        }
      }
    }
    final report = StringBuffer()
      ..writeln('checked $checked unique non-interpolated literals')
      ..writeln('gaps: ${missing.length}');
    for (final e in missing.entries) {
      final langs = e.value.length == _langs.length ? 'ALL' : e.value.join(',');
      report.writeln('[$langs] ${e.key.replaceAll('\n', r'\n')}');
    }
    File('build/salah_string_report.txt').writeAsStringSync(report.toString());
    // ignore: avoid_print
    print(report);
    expect(missing, isEmpty);
  });

  test(
    'prayer alert title is "Allah Is Calling You To Salah" in all 15 languages',
    () {
      expect(AppStrings.notificationTitle, 'Allah Is Calling You To Salah');
      expect(AppStrings.incomingCallTitle, AppStrings.notificationTitle);
      const salahWord = {
        'ar': 'الصلاة',
        'fr': 'salat',
        'es': 'salat',
        'de': 'Gebet',
        'tr': 'Namaz',
        'ur': 'نماز',
        'id': 'Salat',
        'ms': 'Solat',
        'hi': 'नमाज़',
        'bn': 'নামাজ',
        'fa': 'نماز',
        'ru': 'намаз',
        'zh': '礼拜',
        'sw': 'Swala',
      };
      for (final lang in _langs) {
        final out = translateSalah(lang, AppStrings.notificationTitle);
        expect(out, isNot(AppStrings.notificationTitle), reason: lang);
        expect(
          out.toLowerCase(),
          contains(salahWord[lang]!.toLowerCase()),
          reason: '$lang: $out',
        );
      }
    },
  );
}
