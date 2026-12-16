/// Where the reader is inside the current juz.
///
/// [completed] is how many verses of this juz come before the one on screen.
/// [versesLeft] includes the verse on screen through the end of the juz.
/// The boundaries are the Hafs starts the app already stores in
/// `juz_list.json` (juz 4 begins at 3:93, so Ali 'Imran 1 has 92 left).
class JuzProgress {
  final int number;
  final int completed;
  final int total;

  const JuzProgress({
    required this.number,
    required this.completed,
    required this.total,
  });

  int get versesLeft => total - completed;

  int get percent => total == 0 ? 0 : (completed * 100) ~/ total;
}

/// Standard Hafs verse counts, surah 1 first. Sum is 6236.
const kSurahVerseCounts = <int>[
  7, 286, 200, 176, 120, 165, 206, 75, 129, 109, // 1–10
  123, 111, 43, 52, 99, 128, 111, 110, 98, 135, // 11–20
  112, 78, 118, 64, 77, 227, 93, 88, 69, 60, // 21–30
  34, 30, 73, 54, 45, 83, 182, 88, 75, 85, // 31–40
  54, 53, 89, 59, 37, 35, 38, 29, 18, 45, // 41–50
  60, 49, 62, 55, 78, 96, 29, 22, 24, 13, // 51–60
  14, 11, 11, 18, 12, 12, 30, 52, 52, 44, // 61–70
  28, 28, 20, 56, 40, 31, 50, 40, 46, 42, // 71–80
  29, 19, 36, 25, 22, 17, 19, 26, 30, 20, // 81–90
  15, 21, 11, 8, 8, 19, 5, 8, 8, 11, // 91–100
  11, 8, 3, 9, 5, 4, 7, 3, 6, 3, // 101–110
  5, 4, 5, 6, // 111–114
];

/// First verse of each juz, in order. Matches the AlQuran Cloud meta list.
const kJuzStarts = <(int, int)>[
  (1, 1),
  (2, 142),
  (2, 253),
  (3, 93),
  (4, 24),
  (4, 148),
  (5, 82),
  (6, 111),
  (7, 88),
  (8, 41),
  (9, 93),
  (11, 6),
  (12, 53),
  (15, 1),
  (17, 1),
  (18, 75),
  (21, 1),
  (23, 1),
  (25, 21),
  (27, 56),
  (29, 46),
  (33, 31),
  (36, 28),
  (39, 32),
  (41, 47),
  (46, 1),
  (51, 31),
  (58, 1),
  (67, 1),
  (78, 1),
];

/// Verses from [start] inclusive to [end] exclusive.
int _span(int startSurah, int startVerse, int endSurah, int endVerse) {
  if (startSurah == endSurah) return endVerse - startVerse;
  var count = kSurahVerseCounts[startSurah - 1] - startVerse + 1;
  for (var surah = startSurah + 1; surah < endSurah; surah++) {
    count += kSurahVerseCounts[surah - 1];
  }
  count += endVerse - 1;
  return count;
}

bool _atOrAfter(int surah, int verse, int startSurah, int startVerse) {
  if (surah != startSurah) return surah > startSurah;
  return verse >= startVerse;
}

JuzProgress? juzProgressFor({required int surah, required int verse}) {
  if (surah < 1 || surah > kSurahVerseCounts.length) return null;
  if (verse < 1 || verse > kSurahVerseCounts[surah - 1]) return null;

  var juzIndex = 0;
  for (var i = 0; i < kJuzStarts.length; i++) {
    final start = kJuzStarts[i];
    if (_atOrAfter(surah, verse, start.$1, start.$2)) juzIndex = i;
  }
  final start = kJuzStarts[juzIndex];
  final endSurah = juzIndex + 1 < kJuzStarts.length
      ? kJuzStarts[juzIndex + 1].$1
      : 115;
  final endVerse = juzIndex + 1 < kJuzStarts.length
      ? kJuzStarts[juzIndex + 1].$2
      : 1;
  final total = _span(start.$1, start.$2, endSurah, endVerse);
  final completed = _span(start.$1, start.$2, surah, verse);
  return JuzProgress(number: juzIndex + 1, completed: completed, total: total);
}

/// Verses in the Hafs mushaf. Matches the sum of [kSurahVerseCounts].
const kQuranVerseTotal = 6236;

/// Verses that come strictly before this one. Al-Fatihah 1 is 0.
int versesBefore(int surah, int verse) {
  var count = 0;
  for (var i = 1; i < surah; i++) {
    count += kSurahVerseCounts[i - 1];
  }
  return count + verse - 1;
}

/// Share of the Quran before this verse, one decimal place. Ali 'Imran 1
/// is 4.7 because Al-Fatihah and Al-Baqarah are 293 verses.
String quranPercentLabel({required int surah, required int verse}) {
  if (surah < 1 || surah > kSurahVerseCounts.length) return '0.0';
  if (verse < 1 || verse > kSurahVerseCounts[surah - 1]) return '0.0';
  return (versesBefore(surah, verse) * 100 / kQuranVerseTotal).toStringAsFixed(
    1,
  );
}
