// QA audit of the Quran page: wording in all 15 languages, and the reading
// progress rules (goal, daily count, week, all-time, marks, recents).
import 'dart:convert';
import 'dart:io';

import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/features/salah/utils/quran_l10n.dart';
import 'package:seerah_app/features/salah/services/quran_progress_service.dart';
import 'package:seerah_app/l10n/quran_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _key(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime _daysAgo(int n) => DateTime.now().subtract(Duration(days: n));

Map<String, int> _day({int v = 0, int h = 0, int s = 0, int n = 0}) => {
  'v': v,
  'h': h,
  's': s,
  'n': n,
  'p': 0,
  'f': 0,
};

Future<QuranProgressService> _fresh([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  final service = QuranProgressService.instance;
  service.debugReset();
  return service;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('wording, all 15 languages', () {
    final source = File('lib/l10n/quran_strings.dart').readAsStringSync();
    final block = RegExp(
      r'const _keys = \[(.*?)\];',
      dotAll: true,
    ).firstMatch(source)!.group(1)!;
    final keys = [
      for (final m in RegExp(r"'([A-Za-z]+)'").allMatches(block)) m.group(1)!,
    ];
    final langs = [for (final o in kCourseLangOptions) o.code];

    // Words that are the same in English and in that language on purpose.
    const sameOnPurpose = <String, Set<String>>{
      'tafsir': {'fr', 'id', 'ms', 'es', 'de'},
      'hasanat': {'fr', 'id', 'ms', 'es', 'de'},
      'hasanatNote': {'fr'},
      'pages': {'fr'},
      'juz': {'fr', 'id'},
      'byJuz': {'fr', 'id'},
      'bySurah': {'id', 'ms'},
      'verseNote': {'fr'},
    };

    test('the week strip letters exist and follow the language', () async {
      await initializeDateFormatting();
      for (final lang in langs) {
        final letters = quranWeekdayLetters(lang);
        expect(letters.length, 7, reason: lang);
        expect(letters.every((l) => l.trim().isNotEmpty), isTrue, reason: lang);
        expect(
          letters.toSet().length,
          greaterThanOrEqualTo(4), // German initials: M D M D F S S
          reason: '$lang: $letters',
        );
        if (const {'ar', 'ur', 'fa', 'hi', 'bn', 'zh'}.contains(lang)) {
          // Not the English M T W T F S S.
          expect(
            letters.any((l) => RegExp(r'^[A-Za-z]+$').hasMatch(l)),
            isFalse,
            reason: '$lang: $letters',
          );
        }
      }
      expect(quranWeekdayLetters('en'), ['M', 'T', 'W', 'T', 'F', 'S', 'S']);
    });

    test('every key exists and none is blank in any language', () {
      expect(keys.length, greaterThanOrEqualTo(74));
      for (final lang in langs) {
        for (final k in keys) {
          final text = tq(lang, k);
          expect(text.trim(), isNotEmpty, reason: '$lang $k');
          expect(text, isNot(k), reason: 'raw key shown: $lang $k');
        }
      }
    });

    test('every key is written in every language (no silent English)', () {
      final missing = <String>[];
      for (final lang in langs.where((l) => l != 'en')) {
        for (final k in keys) {
          if (tq(lang, k) == tq('en', k) &&
              !(sameOnPurpose[k]?.contains(lang) ?? false)) {
            missing.add('$lang:$k');
          }
        }
      }
      expect(missing, isEmpty);
    });

    test('placeholders survive translation', () {
      final bad = <String>[];
      for (final k in keys) {
        final wanted = RegExp(
          r'\{(\w+)\}',
        ).allMatches(tq('en', k)).map((m) => m.group(1)!).toSet();
        for (final lang in langs) {
          final got = RegExp(
            r'\{(\w+)\}',
          ).allMatches(tq(lang, k)).map((m) => m.group(1)!).toSet();
          if (got.length != wanted.length || !got.containsAll(wanted)) {
            bad.add('$lang:$k $got vs $wanted');
          }
        }
      }
      expect(bad, isEmpty);
    });

    test('numbers in sentences use the language digits', () {
      expect(
        tq('ar', 'versesProgress', {'read': 3, 'goal': 10}),
        contains('٣'),
      );
      expect(tq('ur', 'versesCount', {'n': 7}), contains('۷'));
      expect(tq('hi', 'versesCount', {'n': 7}), contains('७'));
      expect(tq('bn', 'versesCount', {'n': 7}), contains('৭'));
      expect(
        tq('fa', 'goToAyahRange', {'from': 1, 'to': 286}),
        contains('۲۸۶'),
      );
      expect(tq('en', 'versesCount', {'n': 7}), '7 verses');
    });
  });

  group('reading progress', () {
    test(
      'the daily goal starts at 10 and is kept between 1 and 1000',
      () async {
        final p = await _fresh();
        expect(await p.getDailyGoal(), 10);
        await p.setDailyGoal(25);
        expect(await p.getDailyGoal(), 25);
        await p.setDailyGoal(0);
        expect(await p.getDailyGoal(), 1);
        await p.setDailyGoal(-4);
        expect(await p.getDailyGoal(), 1);
        await p.setDailyGoal(100000);
        expect(await p.getDailyGoal(), 1000);
      },
    );

    test('a verse counts once a day, with ten per Arabic letter', () async {
      final p = await _fresh();
      const text = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
      expect(
        await p.recordVerseRead(surah: 1, verse: 1, arabicText: text, page: 1),
        isTrue,
      );
      expect(
        await p.recordVerseRead(surah: 1, verse: 1, arabicText: text, page: 1),
        isFalse,
      );
      final today = await p.statsFor(QuranStatsPeriod.today);
      expect(today.versesRead, 1);
      expect(today.hasanat, QuranProgressService.hasanatForText(text));
      expect(today.pages, 1);
    });

    test('hasanat counts every letter, including alef wasla (ٱ)', () {
      // بسم الله الرحمن الرحيم is nineteen letters when each ٱ is an alif.
      const bismillah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
      expect(QuranProgressService.hasanatForText(bismillah), 190);
      expect(QuranProgressService.hasanatForText(''), 0);
      expect(QuranProgressService.hasanatForText('123 abc ٰ ۚ'), 0);
      expect(QuranProgressService.hasanatForText('ءأإآ'), 40);
    });

    test('the next day the same verse counts again', () async {
      final p = await _fresh({
        'quran_read_today': jsonEncode({
          'date': _key(_daysAgo(1)),
          'keys': ['1:1'],
        }),
      });
      expect(await p.versesCountedToday(), isEmpty);
      expect(
        await p.recordVerseRead(surah: 1, verse: 1, arabicText: 'ب', page: 1),
        isTrue,
      );
    });

    test('a day with a read keeps the verse set across restarts', () async {
      final p = await _fresh();
      await p.recordVerseRead(surah: 2, verse: 5, arabicText: 'ب', page: 2);
      p.debugReset();
      expect(await p.versesCountedToday(), {'2:5'});
    });

    test('Week is the last seven days, Today is only today', () async {
      final p = await _fresh({
        'quran_daily_records': jsonEncode({
          _key(DateTime.now()): _day(v: 3, h: 30, s: 60, n: 1),
          _key(_daysAgo(6)): _day(v: 5, h: 50, s: 120, n: 1),
          _key(_daysAgo(7)): _day(v: 100, h: 1000, s: 600, n: 4),
        }),
      });
      final today = await p.statsFor(QuranStatsPeriod.today);
      final week = await p.statsFor(QuranStatsPeriod.week);
      final all = await p.statsFor(QuranStatsPeriod.allTime);
      expect(today.versesRead, 3);
      expect(week.versesRead, 8, reason: 'day 6 is in the week, day 7 is not');
      expect(week.sessions, 2);
      expect(all.versesRead, 108);
      expect(all.hasanat, 1080);
    });

    test('the week row marks the days that had a read, oldest first', () async {
      final p = await _fresh({
        'quran_daily_records': jsonEncode({
          _key(DateTime.now()): _day(v: 1),
          _key(_daysAgo(2)): _day(v: 2),
          _key(_daysAgo(6)): _day(v: 4),
          _key(_daysAgo(3)): _day(s: 90),
        }),
      });
      expect(await p.weeklyActivity(), [
        true,
        false,
        false,
        false,
        true,
        false,
        true,
      ]);
    });

    test('All keeps counting after sixty days of history', () async {
      // Ninety days, one verse and ten hasanat each, then one more read.
      final records = <String, Object>{
        for (var i = 1; i <= 90; i++)
          _key(_daysAgo(i)): _day(v: 1, h: 10, s: 60, n: 1),
      };
      final p = await _fresh({'quran_daily_records': jsonEncode(records)});
      await p.recordVerseRead(surah: 1, verse: 1, arabicText: 'ب', page: 1);
      final all = await p.statsFor(QuranStatsPeriod.allTime);
      expect(all.versesRead, 91, reason: '90 earlier days + today');
      expect(all.hasanat, 900 + 10);
      expect(all.secondsReading, 90 * 60);
      expect(all.sessions, 90);
      // The week and Today still only look at their own days.
      expect((await p.statsFor(QuranStatsPeriod.week)).versesRead, 7);
      expect((await p.statsFor(QuranStatsPeriod.today)).versesRead, 1);
    });

    test('a visit shorter than five seconds is not a session', () async {
      final p = await _fresh();
      await p.addReadingSession(const Duration(seconds: 4));
      expect((await p.statsFor(QuranStatsPeriod.today)).sessions, 0);
      await p.addReadingSession(const Duration(seconds: 5));
      await p.addReadingSession(const Duration(minutes: 2));
      final today = await p.statsFor(QuranStatsPeriod.today);
      expect(today.sessions, 2);
      expect(today.secondsReading, 125);
    });

    test('a surah is finished once', () async {
      final p = await _fresh();
      await p.markSurahFinished(112);
      await p.markSurahFinished(112);
      await p.markSurahFinished(113);
      expect((await p.statsFor(QuranStatsPeriod.allTime)).surahsFinished, 2);
      expect((await p.statsFor(QuranStatsPeriod.today)).surahsFinished, 2);
    });

    test('pages are counted once, even across surahs', () async {
      final p = await _fresh();
      await p.recordVerseRead(surah: 2, verse: 1, arabicText: 'ب', page: 2);
      await p.recordVerseRead(surah: 2, verse: 2, arabicText: 'ب', page: 2);
      await p.recordVerseRead(surah: 2, verse: 3, arabicText: 'ب', page: 3);
      await p.recordVerseRead(surah: 9, verse: 1, arabicText: 'ب', page: 0);
      expect((await p.statsFor(QuranStatsPeriod.today)).pages, 2);
      expect((await p.statsFor(QuranStatsPeriod.allTime)).pages, 2);
    });

    test('twenty reads at once are all counted', () async {
      final p = await _fresh();
      await Future.wait([
        for (var v = 1; v <= 20; v++)
          p.recordVerseRead(surah: 2, verse: v, arabicText: 'ب', page: 2),
      ]);
      expect((await p.statsFor(QuranStatsPeriod.today)).versesRead, 20);
      expect((await p.versesCountedToday()).length, 20);
    });

    test('the full Quran and the chapter keep separate marks', () async {
      final p = await _fresh();
      await p.selectVerse(
        surface: QuranSelectionSurface.full,
        surah: 1,
        verse: 1,
      );
      await p.selectVerse(
        surface: QuranSelectionSurface.full,
        surah: 1,
        verse: 2,
      );
      await p.selectVerse(
        surface: QuranSelectionSurface.scroll,
        surah: 1,
        verse: 1,
      );
      expect(await p.selectedVerses(QuranSelectionSurface.full), {
        '1:1',
        '1:2',
      });
      expect(await p.selectedVerses(QuranSelectionSurface.scroll), {'1:1'});
      expect(
        await p.deselectVerse(
          surface: QuranSelectionSurface.full,
          surah: 3,
          verse: 1,
        ),
        isFalse,
        reason: 'nothing to remove',
      );
      expect(await p.clearSelection(surface: QuranSelectionSurface.full), 2);
      expect(await p.selectedVerses(QuranSelectionSurface.scroll), {'1:1'});
    });

    test('marks never change what was counted', () async {
      final p = await _fresh();
      await p.recordVerseRead(surah: 1, verse: 1, arabicText: 'ببب', page: 1);
      await p.selectVerse(
        surface: QuranSelectionSurface.scroll,
        surah: 1,
        verse: 1,
      );
      await p.clearSelection(surface: QuranSelectionSurface.scroll);
      final today = await p.statsFor(QuranStatsPeriod.today);
      expect(today.versesRead, 1);
      expect(today.hasanat, 30);
    });

    test(
      'recently read keeps one entry per surah, newest first, ten at most',
      () async {
        final p = await _fresh();
        for (var s = 1; s <= 12; s++) {
          await p.addRecent(
            QuranPosition(surah: s, verse: 1, surahName: 'S$s'),
          );
        }
        await p.addRecent(
          const QuranPosition(surah: 5, verse: 9, surahName: 'S5'),
        );
        final recent = await p.getRecent();
        expect(recent.length, 10);
        expect(recent.first.surah, 5);
        expect(recent.first.verse, 9);
        expect(recent.where((r) => r.surah == 5).length, 1);
        expect(
          recent.any((r) => r.surah == 1),
          isFalse,
          reason: 'oldest dropped',
        );
      },
    );

    test('bookmarks and favorites toggle on and off on their own', () async {
      final p = await _fresh();
      const pos = QuranPosition(surah: 2, verse: 255, surahName: 'Al-Baqarah');
      expect(await p.toggleBookmark(pos), isTrue);
      expect(await p.isBookmarked(2, 255), isTrue);
      expect(await p.isFavorite(2, 255), isFalse);
      expect(await p.toggleFavorite(pos), isTrue);
      expect(await p.toggleBookmark(pos), isFalse);
      expect(await p.isBookmarked(2, 255), isFalse);
      expect(await p.isFavorite(2, 255), isTrue);
      await p.toggleBookmark(
        const QuranPosition(surah: 1, verse: 1, surahName: 'x'),
      );
      await p.toggleBookmark(pos);
      final marks = await p.getBookmarks();
      expect(marks.map((m) => m.surah).toList(), [
        2,
        1,
      ], reason: 'newest first');
    });

    test(
      'the full Quran position survives a restart and ignores a broken save',
      () async {
        final p = await _fresh();
        await p.setFullQuranPosition(18, 60);
        p.debugReset();
        expect(await p.getFullQuranPosition(), (18, 60));
        for (final bad in ['', 'x', '1', '1:2:3', 'a:b']) {
          final q = await _fresh({'quran_full_position': bad});
          expect(await q.getFullQuranPosition(), isNull, reason: bad);
        }
      },
    );

    test('a saved position without a name still loads', () {
      final pos = QuranPosition.fromJson(const {'surah': 3, 'verse': 4});
      expect(pos.surahName, '');
    });
  });

  group('surah banner gradient (every theme)', () {
    double ratio(Color a, Color b) {
      final hi = a.computeLuminance() > b.computeLuminance() ? a : b;
      final lo = identical(hi, a) ? b : a;
      return (hi.computeLuminance() + 0.05) / (lo.computeLuminance() + 0.05);
    }

    tearDown(() => AppColors.applyTheme(kAppThemeOptions.first));

    test('banner text reaches 4.5:1 along the middle of the gradient', () {
      expect(kAppThemeOptions.length, 21);
      for (final theme in kAppThemeOptions) {
        AppColors.applyTheme(theme);
        final gradient = AppColors.bannerGradient;
        final start = gradient.colors.first;
        final end = gradient.colors.last;
        final dim = AppColors.textPrimary.withValues(alpha: 0.8);
        for (final s in const [0.2, 0.35, 0.5, 0.65, 0.8]) {
          final bg = Color.lerp(start, end, s)!;
          expect(
            ratio(Color.alphaBlend(dim, bg), bg),
            greaterThanOrEqualTo(4.5),
            reason: '${theme.id} at $s',
          );
        }
      }
    });

    test(
      'the far end never goes past the accent, and the near end stays the surface',
      () {
        for (final theme in kAppThemeOptions) {
          AppColors.applyTheme(theme);
          final gradient = AppColors.bannerGradient;
          expect(gradient.colors.first, AppColors.surface, reason: theme.id);
          // The end sits on the surface-to-accent line.
          final end = gradient.colors.last;
          final onLine = [
            for (var i = 0; i <= 20; i++)
              Color.lerp(AppColors.surface, AppColors.gold, i / 20)!,
          ];
          expect(onLine.contains(end), isTrue, reason: theme.id);
        }
      },
    );

    test('the icon on the gradient end is readable', () {
      for (final theme in kAppThemeOptions) {
        AppColors.applyTheme(theme);
        final icon = AppColors.readableOn(
          AppColors.bannerEnd,
          AppColors.onGold,
        );
        expect(
          ratio(icon, AppColors.bannerEnd),
          greaterThanOrEqualTo(4.5),
          reason: theme.id,
        );
      }
    });
  });
}
