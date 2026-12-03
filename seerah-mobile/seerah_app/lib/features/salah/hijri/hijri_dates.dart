import 'package:hijri/hijri_calendar.dart';

/// The Hijri date the app shows for [day], after the user's moon-sighting
/// adjustment. The adjustment never changes salah times.
HijriCalendar hijriOn(DateTime day, int adjustment) {
  final date = DateTime(day.year, day.month, day.day);
  return HijriCalendar.fromDate(date.add(Duration(days: adjustment)));
}

/// The Gregorian day whose displayed Hijri date is [year]/[month]/[day]
/// once [adjustment] is applied.
DateTime gregorianForHijri(int year, int month, int day, int adjustment) {
  final civil = HijriCalendar().hijriToGregorian(year, month, day);
  final date = DateTime(civil.year, civil.month, civil.day);
  return date.subtract(Duration(days: adjustment));
}

/// A date people look for on an Islamic calendar. The day and month are
/// fixed. The year is whichever coming year makes it today or later.
class HijriOccasion {
  final int month;
  final int day;

  /// Key in the app strings.
  final String nameKey;

  const HijriOccasion(this.month, this.day, this.nameKey);
}

/// Established dates only. The last ten nights are shown as a stretch,
/// because which night is Laylat al-Qadr is not known.
const kHijriOccasions = <HijriOccasion>[
  HijriOccasion(1, 1, 'hijriNewYear'),
  HijriOccasion(1, 10, 'hijriAshura'),
  HijriOccasion(9, 1, 'hijriRamadan'),
  HijriOccasion(9, 21, 'hijriLastTen'),
  HijriOccasion(10, 1, 'hijriEidFitr'),
  HijriOccasion(12, 9, 'hijriArafah'),
  HijriOccasion(12, 10, 'hijriEidAdha'),
];

/// The next time [occasion] falls, on or after [today].
DateTime nextHijriOccasion(
  DateTime today,
  HijriOccasion occasion,
  int adjustment,
) {
  final start = DateTime(today.year, today.month, today.day);
  final shown = hijriOn(start, adjustment);
  var when = gregorianForHijri(
    shown.hYear,
    occasion.month,
    occasion.day,
    adjustment,
  );
  if (when.isBefore(start)) {
    when = gregorianForHijri(
      shown.hYear + 1,
      occasion.month,
      occasion.day,
      adjustment,
    );
  }
  return when;
}
