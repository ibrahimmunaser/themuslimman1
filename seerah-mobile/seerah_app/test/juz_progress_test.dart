import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/utils/juz_progress.dart';
import 'package:seerah_app/l10n/course_langs.dart';
import 'package:seerah_app/l10n/quran_strings.dart';

void main() {
  test('the verse counts are the full Hafs mushaf', () {
    expect(kSurahVerseCounts, hasLength(114));
    expect(kJuzStarts, hasLength(30));
    expect(kSurahVerseCounts.reduce((a, b) => a + b), 6236);
  });

  test('Ali Imran 1 is juz 3 with 92 verses left', () {
    final progress = juzProgressFor(surah: 3, verse: 1);
    expect(progress, isNotNull);
    expect(progress!.number, 3);
    expect(progress.versesLeft, 92);
    expect(progress.completed, 34);
    expect(progress.total, 126);
    expect(progress.percent, 26);
    expect(versesBefore(3, 1), 293);
    expect(quranPercentLabel(surah: 3, verse: 1), '4.7');
  });

  test('the first and last verses of the Quran', () {
    final first = juzProgressFor(surah: 1, verse: 1)!;
    expect(first.number, 1);
    expect(first.completed, 0);
    expect(first.percent, 0);
    expect(first.versesLeft, first.total);

    final last = juzProgressFor(surah: 114, verse: 6)!;
    expect(last.number, 30);
    expect(last.versesLeft, 1);
    expect(last.completed, last.total - 1);
  });

  test('a verse outside a surah has no progress', () {
    expect(juzProgressFor(surah: 112, verse: 5), isNull);
    expect(juzProgressFor(surah: 0, verse: 1), isNull);
  });

  test('the new verse-step labels exist in every language', () {
    const keys = [
      'juzVersesLeft',
      'surahVersesLeft',
      'imDone',
      'repeatVerse',
      'hideVerse',
      'showVerse',
      'verseNoteHint',
      'undo',
      'ayahOfCount',
      'juzReadLine',
    ];
    for (final key in keys) {
      final english = tq('en', key, {
        'n': 3,
        'left': 92,
        'total': 200,
        'read': 22,
      });
      expect(english, isNot(key));
      for (final option in kCourseLangOptions) {
        final text = tq(option.code, key, {
          'n': 3,
          'left': 92,
          'total': 200,
          'read': 22,
        });
        expect(text.trim(), isNotEmpty, reason: '$key ${option.code}');
        expect(text.contains('{'), isFalse, reason: '$key ${option.code}');
        if (option.code != 'en') {
          expect(text, isNot(english), reason: '$key ${option.code}');
        }
      }
    }
  });
}
