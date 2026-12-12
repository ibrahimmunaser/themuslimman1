import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What one day's worship adds to the heart. The heart is full at
/// [ImanHeartRules.full], which is nine equal parts.
///
/// Each part is one of: Fajr, Dhuhr, Asr, Maghrib, Isha, reading Qur'an,
/// one finished tasbeeh round, one finished Seerah lesson, and du'a for
/// loved ones. Doing the same part again does not fill any more.
class ImanHeartRules {
  static const full = 9;

  /// One ninth each, so the five prayers are five of the nine parts.
  static const perPrayer = 1;
  static const prayers = 5;

  /// The first verse read today is the Qur'an part.
  static const perVerse = 1;
  static const verseGoal = 1;

  /// The first finished round today is the tasbeeh part.
  static const perTasbeehRound = 1;
  static const tasbeehRoundGoal = 1;

  /// A tasbeeh round counts once it is at least this many.
  static const tasbeehRoundSize = 33;

  static const perLesson = 1;
  static const lessonGoal = 1;

  /// The first loved one prayed for today is the du'a part.
  static const perDuaPerson = 1;
  static const duaPeopleGoal = 1;

  /// Each part other than a single prayer is worth one ninth, and no more.
  static const sourceLimit = 1;
}

/// Everything counted toward the heart on one calendar day.
@immutable
class ImanHeartDay {
  final String date;
  final Set<String> prayers;
  final int verses;
  final int tasbeehRounds;
  final Set<int> lessons;
  final Set<String> duaPeople;

  const ImanHeartDay({
    required this.date,
    this.prayers = const {},
    this.verses = 0,
    this.tasbeehRounds = 0,
    this.lessons = const {},
    this.duaPeople = const {},
  });

  int get prayerCount => prayers.length.clamp(0, ImanHeartRules.prayers);
  int get verseCount => verses.clamp(0, ImanHeartRules.verseGoal);
  int get roundCount => tasbeehRounds.clamp(0, ImanHeartRules.tasbeehRoundGoal);
  int get lessonCount => lessons.length.clamp(0, ImanHeartRules.lessonGoal);
  int get duaCount => duaPeople.length.clamp(0, ImanHeartRules.duaPeopleGoal);

  int get salahPoints => prayerCount * ImanHeartRules.perPrayer;
  int get quranPoints => _limited(verseCount * ImanHeartRules.perVerse);
  int get tasbeehPoints =>
      _limited(roundCount * ImanHeartRules.perTasbeehRound);
  int get seerahPoints => _limited(lessonCount * ImanHeartRules.perLesson);
  int get duaPoints => _limited(duaCount * ImanHeartRules.perDuaPerson);

  static int _limited(int points) =>
      points > ImanHeartRules.sourceLimit ? ImanHeartRules.sourceLimit : points;

  int get points {
    final sum =
        salahPoints + quranPoints + tasbeehPoints + seerahPoints + duaPoints;
    return sum > ImanHeartRules.full ? ImanHeartRules.full : sum;
  }

  /// How full the heart is, 0 to 1.
  double get fill => points / ImanHeartRules.full;

  bool get isFull => points >= ImanHeartRules.full;

  ImanHeartDay copyWith({
    Set<String>? prayers,
    int? verses,
    int? tasbeehRounds,
    Set<int>? lessons,
    Set<String>? duaPeople,
  }) => ImanHeartDay(
    date: date,
    prayers: prayers ?? this.prayers,
    verses: verses ?? this.verses,
    tasbeehRounds: tasbeehRounds ?? this.tasbeehRounds,
    lessons: lessons ?? this.lessons,
    duaPeople: duaPeople ?? this.duaPeople,
  );

  Map<String, dynamic> toJson() => {
    'date': date,
    'prayers': prayers.toList(),
    'verses': verses,
    'tasbeeh': tasbeehRounds,
    'lessons': lessons.toList(),
    'dua': duaPeople.toList(),
  };

  factory ImanHeartDay.fromJson(Map<String, dynamic> json) => ImanHeartDay(
    date: json['date'] as String? ?? '',
    prayers: ((json['prayers'] as List?) ?? const [])
        .whereType<String>()
        .toSet(),
    verses: (json['verses'] as num?)?.toInt() ?? 0,
    tasbeehRounds: (json['tasbeeh'] as num?)?.toInt() ?? 0,
    lessons: ((json['lessons'] as List?) ?? const [])
        .whereType<num>()
        .map((n) => n.toInt())
        .toSet(),
    duaPeople: ((json['dua'] as List?) ?? const []).whereType<String>().toSet(),
  );
}

/// The daily iman heart. It starts empty each day and fills as the user
/// prays, reads Qur'an, completes tasbeeh rounds, finishes a Seerah
/// lesson, and makes du'a for loved ones. Kept on this device only.
///
/// A plain singleton, like the Qur'an progress service, so the prayer
/// controller, the readers, and the Riverpod screens can all report to it.
class ImanHeartService extends ChangeNotifier {
  ImanHeartService._();

  static final ImanHeartService instance = ImanHeartService._();

  static const _key = 'iman_heart_day_v1';

  /// The clock. Tests replace it to move to another day.
  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  ImanHeartDay _day = const ImanHeartDay(date: '');
  bool _loaded = false;
  Future<void>? _loading;
  int _gains = 0;

  /// Goes up by one each time the heart gains, so widgets can pulse.
  int get gains => _gains;

  static const _celebratedKey = 'iman_heart_celebrated_v1';

  /// The day the full-heart celebration was last shown.
  String _celebrated = '';
  bool _celebrationPending = false;

  /// Goes up each time the Account screen asks to preview the celebration.
  /// A preview does not count as today's celebration.
  int _preview = 0;
  int get celebrationPreview => _preview;

  /// True from the moment the heart fills until the celebration is
  /// shown. It happens once a day.
  bool get celebrationPending => _celebrationPending && today.isFull;

  /// Plays the celebration from the Account screen, without using up
  /// today's real one.
  void previewCelebration() {
    _preview++;
    notifyListeners();
  }

  /// Call when the celebration starts, so it does not repeat today.
  Future<void> markCelebrated() async {
    _celebrationPending = false;
    _celebrated = today.date;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_celebratedKey, _celebrated);
    } catch (_) {
      // Kept in memory for this visit.
    }
  }

  bool get loaded => _loaded;

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Today's heart. A record from an earlier day reads as empty.
  ImanHeartDay get today {
    final key = _dateKey(clock());
    if (_day.date != key) _day = ImanHeartDay(date: key);
    return _day;
  }

  /// Reads the saved day. Safe to call more than once.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _celebrated = prefs.getString(_celebratedKey) ?? '';
      final raw = prefs.getString(_key);
      if (raw != null) {
        final saved = ImanHeartDay.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        if (saved.date == _dateKey(clock())) _day = saved;
      }
    } catch (_) {
      // Unreadable saved data starts an empty heart.
    }
    _loaded = true;
    notifyListeners();
  }

  /// How long until the heart empties for the new day.
  Duration get untilMidnight {
    final now = clock();
    return DateTime(now.year, now.month, now.day + 1).difference(now);
  }

  /// Call when the day may have changed (midnight passed, or the app came
  /// back to the front) so the heart on screen empties.
  void refresh() {
    if (_day.date != _dateKey(clock())) notifyListeners();
  }

  Future<void> _update(ImanHeartDay Function(ImanHeartDay) change) async {
    await load();
    final before = today;
    final after = change(before);
    if (identical(after, before)) return;
    _day = after;
    if (after.points > before.points) _gains++;
    if (!after.isFull) {
      _celebrationPending = false;
    } else if (!before.isFull && _celebrated != after.date) {
      _celebrationPending = true;
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(after.toJson()));
    } catch (_) {
      // The heart stays in memory for this visit.
    }
  }

  /// Marks one of the five prayers as prayed today, or takes that back.
  Future<void> setPrayer(String prayer, bool prayed) => _update((day) {
    if (day.prayers.contains(prayer) == prayed) return day;
    final next = {...day.prayers};
    prayed ? next.add(prayer) : next.remove(prayer);
    return day.copyWith(prayers: next);
  });

  /// One more verse read today.
  Future<void> addVerse() => _update((day) {
    // Past the goal nothing changes, so there is nothing to save.
    if (day.verses >= ImanHeartRules.verseGoal) return day;
    return day.copyWith(verses: day.verses + 1);
  });

  /// One tasbeeh round finished.
  Future<void> addTasbeehRound() =>
      _update((day) => day.copyWith(tasbeehRounds: day.tasbeehRounds + 1));

  /// A finished round was undone.
  Future<void> removeTasbeehRound() => _update((day) {
    if (day.tasbeehRounds <= 0) return day;
    return day.copyWith(tasbeehRounds: day.tasbeehRounds - 1);
  });

  /// A Seerah lesson finished today.
  Future<void> addLesson(int partNumber) => _update((day) {
    if (day.lessons.contains(partNumber)) return day;
    return day.copyWith(lessons: {...day.lessons, partNumber});
  });

  /// Du'a made for one person today. [personId] keeps the same person
  /// from counting twice.
  Future<void> addDuaPerson(String personId) => _update((day) {
    if (day.duaPeople.contains(personId)) return day;
    return day.copyWith(duaPeople: {...day.duaPeople, personId});
  });

  /// Forgets everything. Tests only.
  @visibleForTesting
  void resetForTest() {
    _day = const ImanHeartDay(date: '');
    _loaded = false;
    _loading = null;
    _gains = 0;
    _celebrated = '';
    _celebrationPending = false;
    _preview = 0;
    clock = DateTime.now;
  }
}
