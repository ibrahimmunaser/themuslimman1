import 'package:hijri/hijri_calendar.dart';

/// The Hijri date the app shows for [day], after the user's moon-sighting
/// adjustment. The adjustment never changes salah times.
HijriCalendar hijriOn(DateTime day, int adjustment) {
  // Calendar arithmetic, not a 24-hour Duration: across a clock change a
  // Duration lands at 23:00 or 01:00 and the date comes out a day off.
  return HijriCalendar.fromDate(
    DateTime(day.year, day.month, day.day + adjustment),
  );
}

/// The Gregorian day whose displayed Hijri date is [year]/[month]/[day]
/// once [adjustment] is applied.
DateTime gregorianForHijri(int year, int month, int day, int adjustment) {
  final civil = HijriCalendar().hijriToGregorian(year, month, day);
  return DateTime(civil.year, civil.month, civil.day - adjustment);
}

/// A date people look for on an Islamic calendar. The day and month are
/// fixed. The year is whichever coming year makes it today or later.
class HijriOccasion {
  final int month;
  final int day;

  /// Key in the app strings.
  final String nameKey;

  /// The Islamic day begins at sunset, so a "night of the 27th" begins on
  /// the evening of the 26th. When true, the occasion starts on the evening
  /// of the day before [day] and the calendar shows that evening.
  final bool evening;

  /// False when the date is only a traditional observance, so it stays in
  /// the list but is not the "Next" countdown.
  final bool countsDown;

  const HijriOccasion(
    this.month,
    this.day,
    this.nameKey, {
    this.evening = false,
    this.countsDown = true,
  });
}

/// Established dates only. Laylat al-Qadr is not given its own night,
/// because which of the last ten it is is not known. The 27th is listed
/// as the 27th night. Al-Isra' wal-Mi'raj stays on the list as a
/// traditional observance and is left out of the countdown.
const kHijriOccasions = <HijriOccasion>[
  HijriOccasion(1, 1, 'hijriNewYear'),
  HijriOccasion(1, 10, 'hijriAshura'),
  HijriOccasion(7, 1, 'hijriThreeHolyMonths'),
  HijriOccasion(7, 27, 'hijriMiraj', evening: true, countsDown: false),
  HijriOccasion(8, 15, 'hijriBaraah', evening: true),
  HijriOccasion(9, 1, 'hijriRamadan'),
  HijriOccasion(9, 21, 'hijriLastTen', evening: true),
  HijriOccasion(9, 27, 'hijriQadr', evening: true),
  HijriOccasion(10, 1, 'hijriEidEve', evening: true),
  HijriOccasion(10, 1, 'hijriEidFitr'),
  HijriOccasion(12, 9, 'hijriArafah'),
  HijriOccasion(12, 10, 'hijriEidAdha'),
];

/// One coming date of an occasion.
class HijriOccurrence {
  final HijriOccasion occasion;

  /// The Gregorian day it starts on (the evening before, for a night).
  final DateTime when;

  /// The Hijri year of the named day.
  final int hijriYear;

  const HijriOccurrence(this.occasion, this.when, this.hijriYear);
}

/// The next time [occasion] falls, on or after [today].
HijriOccurrence nextHijriOccasion(
  DateTime today,
  HijriOccasion occasion,
  int adjustment,
) {
  final start = DateTime(today.year, today.month, today.day);
  final shown = hijriOn(start, adjustment);
  late DateTime when;
  late int year;
  for (year = shown.hYear; year <= shown.hYear + 2; year++) {
    var day = gregorianForHijri(year, occasion.month, occasion.day, adjustment);
    if (occasion.evening) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    when = day;
    if (!when.isBefore(start)) break;
  }
  return HijriOccurrence(occasion, when, year);
}
