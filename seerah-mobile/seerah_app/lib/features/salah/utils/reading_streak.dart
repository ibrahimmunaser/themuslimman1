/// Consecutive days with at least one verse, ending today.
///
/// If today is still empty, yesterday's run still counts: the day is not
/// missed until it ends. A gap before that returns 0.
///
/// [earlierDays] is a run of reading days that sits immediately before the
/// oldest day in [days]. It is added only when this streak reaches that
/// oldest day, so a miss inside the saved window does not borrow it.
int currentReadingStreak(
  Iterable<({String date, int verses})> days,
  DateTime today, {
  int earlierDays = 0,
}) {
  final read = <DateTime>{};
  DateTime? oldest;
  for (final day in days) {
    if (day.verses <= 0) continue;
    final parts = day.date.split('-');
    if (parts.length != 3) continue;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final date = int.tryParse(parts[2]);
    if (year == null || month == null || date == null) continue;
    final parsed = DateTime(year, month, date);
    read.add(parsed);
    if (oldest == null || parsed.isBefore(oldest)) oldest = parsed;
  }
  var cursor = DateTime(today.year, today.month, today.day);
  if (!read.contains(cursor)) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  var streak = 0;
  var reachedOldest = false;
  while (read.contains(cursor)) {
    if (cursor == oldest) reachedOldest = true;
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  if (reachedOldest && earlierDays > 0) streak += earlierDays;
  return streak;
}
