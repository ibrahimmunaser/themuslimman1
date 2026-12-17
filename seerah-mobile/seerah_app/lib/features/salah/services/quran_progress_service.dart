import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../iman_heart/iman_heart_service.dart';

/// Statistics period for the hub dashboard.
enum QuranStatsPeriod { today, week, allTime }

/// Where a verse mark lives. The full mushaf and the up-and-down chapter
/// each keep their own marks, so clearing one leaves the other alone.
enum QuranSelectionSurface { full, scroll }

class QuranStats {
  final int versesRead;
  final int hasanat;
  final int secondsReading;
  final int pages;
  final int surahsFinished;
  final int sessions;

  const QuranStats({
    this.versesRead = 0,
    this.hasanat = 0,
    this.secondsReading = 0,
    this.pages = 0,
    this.surahsFinished = 0,
    this.sessions = 0,
  });
}

class QuranPosition {
  final int surah;
  final int verse;
  final String surahName;

  const QuranPosition({
    required this.surah,
    required this.verse,
    required this.surahName,
  });

  Map<String, dynamic> toJson() => {
    'surah': surah,
    'verse': verse,
    'name': surahName,
  };

  factory QuranPosition.fromJson(Map<String, dynamic> json) => QuranPosition(
    surah: json['surah'] as int,
    verse: json['verse'] as int,
    surahName: json['name'] as String? ?? '',
  );
}

/// Persists all Quran reading progress in SharedPreferences:
/// daily goal, per-day reading records (verses, hasanat, time, pages,
/// sessions), finished surahs, bookmarks, favorites, recently read and
/// the last reading position.
///
/// Hasanat follows the teaching that every letter recited earns ten
/// rewards: Arabic letters are counted per verse and multiplied by 10.
class QuranProgressService {
  QuranProgressService._();

  static final QuranProgressService instance = QuranProgressService._();

  static const _keyGoal = 'quran_daily_goal';
  static const _keyDaily = 'quran_daily_records';

  /// Verses, hasanat, seconds and sessions from days older than the sixty
  /// kept in [_keyDaily].
  static const _keyArchive = 'quran_archived_totals';

  /// Highest verse count of any one day, including days dropped from
  /// [_keyDaily]. The sixty-day window alone would forget an older best day.
  static const _keyBestDay = 'quran_best_day_verses';

  /// Reading days that were pruned but still continue the streak into the
  /// oldest day kept in [_keyDaily].
  static const _keyStreakCarry = 'quran_streak_carry';
  static const _keyReadToday = 'quran_read_today';
  static const _keySelectedFull = 'quran_selected_full';
  static const _keySelectedScroll = 'quran_selected_scroll';
  static const _keySelectionMigrated = 'quran_selection_migrated';
  static const _keyPages = 'quran_pages';
  static const _keySurahsDone = 'quran_surahs_done';
  static const _keyVersesEver = 'quran_verses_ever';
  static const _keyLastRead = 'quran_last_read';
  static const _keyFullQuran = 'quran_full_position';
  static const _keyBookmarks = 'quran_bookmarks';
  static const _keyFavorites = 'quran_favorites';
  static const _keyRecent = 'quran_recent';
  static const _keyNotes = 'quran_verse_notes';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _p async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// Tests only: forget the cached preferences, so a test that seeds new
  /// mock values starts from them.
  @visibleForTesting
  void debugReset() {
    _prefs = null;
    _queue = Future.value();
  }

  /// Serializes mutating operations. Verse-read events fire rapidly while
  /// scrolling; without this, concurrent read-modify-write cycles on the
  /// daily-records blob overwrite each other and lose counts.
  Future<void> _queue = Future.value();

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// The Arabic letters, plus alef wasla (U+0671), which the Uthmani text
  /// writes for the alif that opens "Allah", "ar-Rahman" and "ar-Rahim".
  /// Leaving it out dropped three letters from every Bismillah.
  static final RegExp _arabicLetter = RegExp(r'[\u0621-\u064A\u0671]');

  /// Hasanat for one verse: Arabic letter count x 10.
  static int hasanatForText(String arabicText) =>
      _arabicLetter.allMatches(arabicText).length * 10;

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String get _todayKey => _dateKey(DateTime.now());

  // ---------------------------------------------------------------- Goal

  Future<int> getDailyGoal() async => (await _p).getInt(_keyGoal) ?? 10;

  Future<void> setDailyGoal(int goal) async =>
      (await _p).setInt(_keyGoal, goal.clamp(1, 1000));

  // ------------------------------------------------------- Daily records

  Future<Map<String, dynamic>> _dailyRecords() async {
    final raw = (await _p).getString(_keyDaily);
    if (raw == null) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _saveDailyRecords(Map<String, dynamic> records) async {
    // Prune to the most recent 60 days to keep the blob small. A day that
    // falls off is folded into one running total first, so "All" keeps
    // counting it. (Pages and finished surahs have their own sets.)
    // The best day and the streak also remember what fell off, or a long
    // run would shrink to 60 the moment the oldest day is deleted.
    final keys = records.keys.toList()..sort();
    final dropped = <Map<String, dynamic>>[];
    final prefs = await _p;
    var best = prefs.getInt(_keyBestDay) ?? 0;
    var carry = prefs.getInt(_keyStreakCarry) ?? 0;
    while (keys.length > 60) {
      final droppedKey = keys.removeAt(0);
      final old = records.remove(droppedKey);
      final verses = old is Map<String, dynamic>
          ? (old['v'] as int? ?? 0)
          : 0;
      if (old is Map<String, dynamic>) dropped.add(old);
      if (verses > best) best = verses;
      final nextKey = keys.isEmpty ? null : keys.first;
      final nextVerses = nextKey == null
          ? 0
          : ((records[nextKey] as Map<String, dynamic>?)?['v'] as int? ?? 0);
      final continues =
          nextKey != null &&
          _nextDateKey(droppedKey) == nextKey &&
          verses > 0 &&
          nextVerses > 0;
      carry = continues ? carry + 1 : 0;
    }
    for (final value in records.values) {
      if (value is! Map<String, dynamic>) continue;
      final verses = value['v'] as int? ?? 0;
      if (verses > best) best = verses;
    }
    await prefs.setInt(_keyBestDay, best);
    await prefs.setInt(_keyStreakCarry, carry);
    if (dropped.isNotEmpty) {
      final raw = prefs.getString(_keyArchive);
      final total = raw == null
          ? <String, dynamic>{}
          : jsonDecode(raw) as Map<String, dynamic>;
      for (final day in dropped) {
        for (final field in const ['v', 'h', 's', 'n']) {
          total[field] =
              (total[field] as int? ?? 0) + (day[field] as int? ?? 0);
        }
      }
      await prefs.setString(_keyArchive, jsonEncode(total));
    }
    await prefs.setString(_keyDaily, jsonEncode(records));
  }

  /// The calendar day after [key], or null when [key] is not `yyyy-mm-dd`.
  String? _nextDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    return _dateKey(DateTime(year, month, day + 1));
  }

  /// Most verses read on any single day, including days older than the
  /// sixty that are still stored one by one.
  Future<int> bestDayVerses() async {
    var best = (await _p).getInt(_keyBestDay) ?? 0;
    for (final day in await readingDays()) {
      if (day.verses > best) best = day.verses;
    }
    return best;
  }

  /// Reading days pruned from the daily log that still attach to its
  /// oldest kept day. Zero when that day does not continue the run.
  Future<int> streakCarry() async => (await _p).getInt(_keyStreakCarry) ?? 0;

  Future<Map<String, dynamic>> _recordFor(
    Map<String, dynamic> records,
    String dateKey,
  ) async {
    return (records[dateKey] as Map<String, dynamic>?) ??
        {'v': 0, 'h': 0, 's': 0, 'n': 0, 'p': 0, 'f': 0};
  }

  // ---------------------------------------------------- Read verse dedupe

  /// "surah:verse" keys already counted today. Empty after midnight.
  Future<Set<String>> versesCountedToday() => _readToday();

  /// Set of "surah:verse" keys already counted today.
  Future<Set<String>> _readToday() async {
    final raw = (await _p).getString(_keyReadToday);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    if (decoded['date'] != _todayKey) return {};
    return ((decoded['keys'] as List<dynamic>).cast<String>()).toSet();
  }

  Future<void> _saveReadToday(Set<String> keys) async {
    await (await _p).setString(
      _keyReadToday,
      jsonEncode({'date': _todayKey, 'keys': keys.toList()}),
    );
  }

  // ------------------------------------------------------------- Recording

  /// Records one verse as read. Returns true if it was new for today
  /// (i.e. counted toward the goal).
  Future<bool> recordVerseRead({
    required int surah,
    required int verse,
    required String arabicText,
    required int page,
  }) {
    return _synchronized(
      () => _recordVerseRead(
        surah: surah,
        verse: verse,
        arabicText: arabicText,
        page: page,
      ),
    );
  }

  Future<bool> _recordVerseRead({
    required int surah,
    required int verse,
    required String arabicText,
    required int page,
  }) async {
    final key = '$surah:$verse';
    final readToday = await _readToday();
    if (readToday.contains(key)) return false;
    readToday.add(key);
    await _saveReadToday(readToday);
    final ever = ((await _p).getStringList(_keyVersesEver) ?? []).toSet();
    if (ever.add(key)) {
      await (await _p).setStringList(_keyVersesEver, ever.toList());
    }

    final records = await _dailyRecords();
    final today = await _recordFor(records, _todayKey);
    ImanHeartService.instance.addVerse();
    today['v'] = (today['v'] as int) + 1;
    today['h'] = (today['h'] as int) + hasanatForText(arabicText);

    // Distinct pages: first time a page is ever touched it counts for
    // that day's record and the all-time set.
    final pages = ((await _p).getStringList(_keyPages) ?? []).toSet();
    if (page > 0 && !pages.contains('$page')) {
      pages.add('$page');
      await (await _p).setStringList(_keyPages, pages.toList());
      today['p'] = (today['p'] as int? ?? 0) + 1;
    }

    records[_todayKey] = today;
    await _saveDailyRecords(records);
    return true;
  }

  // ------------------------------------------------------- Verse marks
  //
  // Hasanat, today's verse total, the week, and all-time stay once a
  // verse is counted. These sets only remember which marks are showing.

  String _selectionKey(QuranSelectionSurface surface) =>
      surface == QuranSelectionSurface.full
      ? _keySelectedFull
      : _keySelectedScroll;

  Future<void> _migrateSelectionsIfNeeded() async {
    final prefs = await _p;
    if (prefs.getBool(_keySelectionMigrated) == true) return;
    if (prefs.getStringList(_keySelectedFull) == null) {
      await prefs.setStringList(
        _keySelectedFull,
        (await _readToday()).toList(),
      );
    }
    await prefs.setBool(_keySelectionMigrated, true);
  }

  Future<Set<String>> _loadSelection(QuranSelectionSurface surface) async {
    await _migrateSelectionsIfNeeded();
    return ((await _p).getStringList(_selectionKey(surface)) ?? []).toSet();
  }

  Future<void> _saveSelection(
    QuranSelectionSurface surface,
    Set<String> keys,
  ) async {
    await (await _p).setStringList(_selectionKey(surface), keys.toList());
  }

  /// Marks currently showing on [surface]. "surah:verse" keys.
  Future<Set<String>> selectedVerses(QuranSelectionSurface surface) {
    return _synchronized(() => _loadSelection(surface));
  }

  /// Shows the mark for one verse. Does not change hasanat.
  Future<void> selectVerse({
    required QuranSelectionSurface surface,
    required int surah,
    required int verse,
  }) {
    return _synchronized(() async {
      final keys = await _loadSelection(surface);
      keys.add('$surah:$verse');
      await _saveSelection(surface, keys);
    });
  }

  /// Hides one verse mark. Hasanat for today, this week, and all time stay.
  Future<bool> deselectVerse({
    required QuranSelectionSurface surface,
    required int surah,
    required int verse,
  }) {
    return _synchronized(() async {
      final keys = await _loadSelection(surface);
      final removed = keys.remove('$surah:$verse');
      if (removed) await _saveSelection(surface, keys);
      return removed;
    });
  }

  /// Hides marks on [surface]. [surah] limits it to one chapter.
  /// Returns how many marks were removed. Hasanat is left as it is.
  Future<int> clearSelection({
    required QuranSelectionSurface surface,
    int? surah,
  }) {
    return _synchronized(() async {
      final keys = await _loadSelection(surface);
      final removing = surah == null
          ? keys.toList()
          : [
              for (final key in keys)
                if (key.startsWith('$surah:')) key,
            ];
      if (removing.isEmpty) return 0;
      keys.removeAll(removing);
      await _saveSelection(surface, keys);
      return removing.length;
    });
  }

  Future<void> addReadingSession(Duration duration) {
    return _synchronized(() async {
      if (duration.inSeconds < 5) return;
      final records = await _dailyRecords();
      final today = await _recordFor(records, _todayKey);
      today['s'] = (today['s'] as int) + duration.inSeconds;
      today['n'] = (today['n'] as int) + 1;
      records[_todayKey] = today;
      await _saveDailyRecords(records);
      // Fire-and-forget: upload totals when a session exists.
      unawaited(_trySyncScoreToServer());
    });
  }

  /// Uploads the current today + all-time Quran totals to the server.
  /// Called after a reading session ends when the user has a cookie session.
  /// Errors are swallowed — the phone is the source of truth locally.
  Future<void> _trySyncScoreToServer() async {
    try {
      final todayStats = await statsFor(QuranStatsPeriod.today);
      final allStats = await statsFor(QuranStatsPeriod.allTime);
      await ApiClient.instance.dio.post<dynamic>(
        '/api/quran/score',
        data: {
          'todayDate': _todayKey,
          'todayVerses': todayStats.versesRead,
          'todayHasanat': todayStats.hasanat,
          'todaySeconds': todayStats.secondsReading,
          'allVerses': allStats.versesRead,
          'allHasanat': allStats.hasanat,
          'allSeconds': allStats.secondsReading,
        },
        options: Options(
          // Don't let a stale auth redirect cause an exception.
          validateStatus: (status) => status != null && status < 500,
        ),
      );
    } catch (_) {
      // Network offline or no session — scores are safe on-device.
    }
  }

  /// Explicitly uploads the current score (e.g. on sign-in so a user who
  /// read offline gets their data synced immediately).
  Future<void> syncScoreToServer() => _trySyncScoreToServer();

  /// Every verse counted toward a daily goal.
  ///
  /// Verses marked on the scroll or full-mushaf pages are copied in once,
  /// so a challenge for one ayah still sees reading from before this list
  /// existed. Clearing a mark later does not remove it from here.
  Future<Set<String>> versesEverRead() async {
    final prefs = await _p;
    final stored = (prefs.getStringList(_keyVersesEver) ?? []).toSet();
    final before = stored.length;
    stored.addAll(await _readToday());
    stored.addAll(await _loadSelection(QuranSelectionSurface.scroll));
    stored.addAll(await _loadSelection(QuranSelectionSurface.full));
    if (stored.length != before) {
      await prefs.setStringList(_keyVersesEver, stored.toList());
    }
    return stored;
  }

  Future<Set<int>> finishedSurahs() async {
    return {
      for (final raw in (await _p).getStringList(_keySurahsDone) ?? [])
        if (int.tryParse(raw) != null) int.parse(raw),
    };
  }

  /// One row per day that has a saved record. [date] is `yyyy-mm-dd`.
  Future<List<({String date, int verses, int seconds, int pages, int surahs})>>
  readingDays() async {
    final records = await _dailyRecords();
    return [
      for (final entry in records.entries)
        if (entry.value is Map<String, dynamic>)
          (
            date: entry.key,
            verses: (entry.value['v'] as int? ?? 0),
            seconds: (entry.value['s'] as int? ?? 0),
            pages: (entry.value['p'] as int? ?? 0),
            surahs: (entry.value['f'] as int? ?? 0),
          ),
    ];
  }

  /// Marks a surah finished (user reached its last verse).
  Future<void> markSurahFinished(int surah) {
    return _synchronized(() async {
      final done = ((await _p).getStringList(_keySurahsDone) ?? []).toSet();
      if (done.contains('$surah')) return;
      done.add('$surah');
      await (await _p).setStringList(_keySurahsDone, done.toList());
      final records = await _dailyRecords();
      final today = await _recordFor(records, _todayKey);
      today['f'] = (today['f'] as int? ?? 0) + 1;
      records[_todayKey] = today;
      await _saveDailyRecords(records);
    });
  }

  // ---------------------------------------------------------------- Stats

  Future<QuranStats> statsFor(QuranStatsPeriod period) async {
    final records = await _dailyRecords();

    Iterable<Map<String, dynamic>> selected;
    switch (period) {
      case QuranStatsPeriod.today:
        selected = [await _recordFor(records, _todayKey)];
      case QuranStatsPeriod.week:
        final now = DateTime.now();
        selected = [
          for (var i = 0; i < 7; i++)
            (records[_dateKey(now.subtract(Duration(days: i)))]
                    as Map<String, dynamic>?) ??
                const {},
        ];
      case QuranStatsPeriod.allTime:
        selected = records.values.cast<Map<String, dynamic>>();
    }

    var v = 0, h = 0, s = 0, n = 0, p = 0, f = 0;
    for (final r in selected) {
      v += (r['v'] as int? ?? 0);
      h += (r['h'] as int? ?? 0);
      s += (r['s'] as int? ?? 0);
      n += (r['n'] as int? ?? 0);
      p += (r['p'] as int? ?? 0);
      f += (r['f'] as int? ?? 0);
    }

    if (period == QuranStatsPeriod.allTime) {
      final archived = (await _p).getString(_keyArchive);
      if (archived != null) {
        final total = jsonDecode(archived) as Map<String, dynamic>;
        v += total['v'] as int? ?? 0;
        h += total['h'] as int? ?? 0;
        s += total['s'] as int? ?? 0;
        n += total['n'] as int? ?? 0;
      }
      // Sets are authoritative for all-time pages/surah counts (they
      // survive daily record pruning).
      p = ((await _p).getStringList(_keyPages) ?? []).length;
      f = ((await _p).getStringList(_keySurahsDone) ?? []).length;
    }

    return QuranStats(
      versesRead: v,
      hasanat: h,
      secondsReading: s,
      pages: p,
      surahsFinished: f,
      sessions: n,
    );
  }

  /// Whether the user read anything on each of the last 7 days
  /// (index 0 = 6 days ago ... index 6 = today).
  Future<List<bool>> weeklyActivity() async {
    final records = await _dailyRecords();
    final now = DateTime.now();
    return [
      for (var i = 6; i >= 0; i--)
        ((records[_dateKey(now.subtract(Duration(days: i)))]
                        as Map<String, dynamic>?)?['v']
                    as int? ??
                0) >
            0,
    ];
  }

  // ------------------------------------------------------------- Position

  Future<QuranPosition?> getLastRead() async {
    final raw = (await _p).getString(_keyLastRead);
    if (raw == null) return null;
    return QuranPosition.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> setLastRead(QuranPosition position) async {
    await (await _p).setString(_keyLastRead, jsonEncode(position.toJson()));
  }

  /// Last visible position in the continuous full-Quran scroll,
  /// as (surah, verse). Tracked separately from the surah reader.
  Future<(int, int)?> getFullQuranPosition() async {
    final raw = (await _p).getString(_keyFullQuran);
    if (raw == null) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final surah = int.tryParse(parts[0]);
    final verse = int.tryParse(parts[1]);
    if (surah == null || verse == null) return null;
    return (surah, verse);
  }

  Future<void> setFullQuranPosition(int surah, int verse) async {
    await (await _p).setString(_keyFullQuran, '$surah:$verse');
  }

  // ------------------------------------------- Bookmarks/favorites/recent

  Future<List<QuranPosition>> _positionList(String key) async {
    final raw = (await _p).getString(key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List<dynamic>)
        .map((e) => QuranPosition.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _savePositionList(String key, List<QuranPosition> list) async {
    await (await _p).setString(
      key,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<QuranPosition>> getBookmarks() => _positionList(_keyBookmarks);

  Future<bool> isBookmarked(int surah, int verse) async =>
      (await getBookmarks()).any((b) => b.surah == surah && b.verse == verse);

  Future<bool> toggleBookmark(QuranPosition position) async {
    final list = await getBookmarks();
    final existing = list.indexWhere(
      (b) => b.surah == position.surah && b.verse == position.verse,
    );
    if (existing >= 0) {
      list.removeAt(existing);
      await _savePositionList(_keyBookmarks, list);
      return false;
    }
    list.insert(0, position);
    await _savePositionList(_keyBookmarks, list);
    return true;
  }

  Future<List<QuranPosition>> getFavorites() => _positionList(_keyFavorites);

  Future<bool> isFavorite(int surah, int verse) async =>
      (await getFavorites()).any((b) => b.surah == surah && b.verse == verse);

  Future<bool> toggleFavorite(QuranPosition position) async {
    final list = await getFavorites();
    final existing = list.indexWhere(
      (b) => b.surah == position.surah && b.verse == position.verse,
    );
    if (existing >= 0) {
      list.removeAt(existing);
      await _savePositionList(_keyFavorites, list);
      return false;
    }
    list.insert(0, position);
    await _savePositionList(_keyFavorites, list);
    return true;
  }

  Future<List<QuranPosition>> getRecent() => _positionList(_keyRecent);

  Future<void> addRecent(QuranPosition position) {
    return _synchronized(() async {
      final list = await getRecent();
      list.removeWhere((r) => r.surah == position.surah);
      list.insert(0, position);
      while (list.length > 10) {
        list.removeLast();
      }
      await _savePositionList(_keyRecent, list);
    });
  }

  // --------------------------------------------------------------- Notes

  Future<Map<String, String>> getVerseNotes() async {
    final raw = (await _p).getString(_keyNotes);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, '$value'));
  }

  /// Empty [note] removes the note for this verse.
  Future<void> setVerseNote(int surah, int verse, String note) async {
    final notes = await getVerseNotes();
    final key = '$surah:$verse';
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      notes.remove(key);
    } else {
      notes[key] = trimmed;
    }
    await (await _p).setString(_keyNotes, jsonEncode(notes));
  }
}
