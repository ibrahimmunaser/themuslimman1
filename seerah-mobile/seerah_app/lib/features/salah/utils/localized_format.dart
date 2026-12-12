import 'package:intl/intl.dart';

import '../../../l10n/app_strings.dart';
import '../../../l10n/course_numbers.dart';
import '../../../l10n/salah_phrases.dart';
import 'formatting.dart';

/// Digits in the language's own numerals. Chinese keeps standard digits, as
/// the rest of the app does.
String nativeDigits(String lang, String text) =>
    lang == 'zh' ? text : localizeNumerals(lang, text);

/// "6:33 PM" the way the language writes a clock (24-hour where that is the
/// norm, a local AM/PM marker elsewhere), in the language's digits.
String clockText(String lang, DateTime? time) {
  if (time == null) return '—';
  return nativeDigits(lang, translateSalah(lang, formatTime(time)));
}

/// "Sun, Jan 26" in the language, with the year when it is not this year.
String dateText(String lang, DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  DateFormat format(String? locale) => date.year == today.year
      ? DateFormat.MMMEd(locale)
      : DateFormat.yMMMEd(locale);
  String text;
  try {
    text = format(lang).format(date);
  } catch (_) {
    text = format(null).format(date);
  }
  return nativeDigits(lang, text);
}

/// "Month Year" in the language, e.g. "décembre 2026".
String monthYearText(String lang, DateTime month) {
  String text;
  try {
    text = DateFormat.yMMMM(lang).format(month);
  } catch (_) {
    text = DateFormat.yMMMM().format(month);
  }
  return nativeDigits(lang, text);
}

/// "250 m" or "1.4 km" in the language's units, digits and decimal mark.
String distanceText(String lang, int meters) {
  if (meters < 1000) {
    return '${nativeDigits(lang, '$meters')} ${t(lang, 'unitMeters')}';
  }
  final km = meters / 1000;
  String number;
  try {
    number = NumberFormat('0.0', lang).format(km);
  } catch (_) {
    number = km.toStringAsFixed(1);
  }
  return '${nativeDigits(lang, number)} ${t(lang, 'unitKm')}';
}

/// "3 min walk" in the language.
String walkText(String lang, int minutes) =>
    t(lang, 'mosquesWalk').replaceAll('{n}', nativeDigits(lang, '$minutes'));

/// How far off a date is: "Today", "Tomorrow" or "in 5 days". Arabic uses
/// the number forms its grammar needs (two days, 3 to 10 days, 11 and up).
String daysUntilText(String lang, int days) {
  if (days <= 0) return t(lang, 'monthToday');
  if (days == 1) return t(lang, 'monthTomorrow');
  if (lang == 'ar') {
    if (days == 2) return 'بعد يومين';
    if (days <= 10) return 'بعد ${nativeDigits(lang, '$days')} أيام';
  }
  return t(lang, 'monthInDays').replaceAll('{n}', nativeDigits(lang, '$days'));
}
