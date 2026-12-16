import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/course_numbers.dart';
import '../services/quran_progress_service.dart';
import '../utils/juz_progress.dart';
import '../utils/quran_l10n.dart';
import '../utils/reading_streak.dart';
import 'hijri_calendar_screen.dart';
import 'quran_challenges_screen.dart';
import 'quran_leaderboard_screen.dart';

/// Week, streak, reading stats, challenges, and this phone's records.
/// The home screen only links here.
class QuranProgressScreen extends StatefulWidget {
  const QuranProgressScreen({super.key});

  @override
  State<QuranProgressScreen> createState() => _QuranProgressScreenState();
}

class _QuranProgressScreenState extends State<QuranProgressScreen> {
  final _progress = QuranProgressService.instance;

  int _statsTab = 0;
  int _streak = 0;
  int _bestDay = 0;
  List<bool> _weeklyActivity = List.filled(7, false);
  QuranStats _statsToday = const QuranStats();
  QuranStats _statsWeek = const QuranStats();
  QuranStats _statsAll = const QuranStats();
  QuranPosition? _lastRead;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final today = await _progress.statsFor(QuranStatsPeriod.today);
    final week = await _progress.statsFor(QuranStatsPeriod.week);
    final all = await _progress.statsFor(QuranStatsPeriod.allTime);
    final weekly = await _progress.weeklyActivity();
    final last = await _progress.getLastRead();
    final days = await _progress.readingDays();
    final best = await _progress.bestDayVerses();
    final streak = currentReadingStreak(
      [for (final day in days) (date: day.date, verses: day.verses)],
      DateTime.now(),
      earlierDays: await _progress.streakCarry(),
    );
    if (!mounted) return;
    setState(() {
      _statsToday = today;
      _statsWeek = week;
      _statsAll = all;
      _weeklyActivity = weekly;
      _lastRead = last;
      _bestDay = best;
      _streak = streak;
    });
  }

  void _explainStreak() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(qc(context, 'streakTitle')),
        content: SingleChildScrollView(child: Text(qc(context, 'streakBody'))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(qc(context, 'quranProgress'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          _streakRow(),
          const SizedBox(height: 10),
          _week(),
          const SizedBox(height: 14),
          _stats(),
          const SizedBox(height: 10),
          _challenges(),
          const SizedBox(height: 10),
          _leaderboard(),
        ],
      ),
    );
  }

  QuranPosition? _validLast() {
    final saved = _lastRead;
    if (saved == null) return null;
    if (saved.surah < 1 || saved.surah > kSurahVerseCounts.length) return null;
    if (saved.verse < 1 || saved.verse > kSurahVerseCounts[saved.surah - 1]) {
      return null;
    }
    return saved;
  }

  Widget _streakRow() {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const ValueKey('quran-streak'),
              onPressed: _explainStreak,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                visualDensity: VisualDensity.compact,
              ),
              child: Text(
                qc(context, 'streakDays', {'n': _streak}),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: qc(context, 'openCalendar'),
          visualDensity: VisualDensity.compact,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HijriCalendarScreen()),
            );
          },
          icon: const Icon(Icons.calendar_month_outlined),
        ),
      ],
    );
  }

  Widget _week() {
    final now = DateTime.now();
    final dayLetters = quranWeekdayLetters(quranLang(context));
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (i) {
            final date = now.subtract(Duration(days: 6 - i));
            final isToday = i == 6;
            final read = _weeklyActivity[i];
            final Color fill;
            final Widget child;
            if (read) {
              fill = AppColors.gold;
              child = Icon(Icons.check, size: 18, color: AppColors.onGold);
            } else if (isToday) {
              fill = AppColors.gold.withValues(alpha: 0.18);
              child = Text(
                localizeNumerals(quranLang(context), '${date.day}'),
                style: TextStyle(
                  color: AppColors.readableOn(
                    Color.alphaBlend(fill, AppColors.card),
                    AppColors.gold,
                  ),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              );
            } else {
              fill = AppColors.border;
              child = Text(
                localizeNumerals(quranLang(context), '${date.day}'),
                style: TextStyle(
                  color: AppColors.readableOn(
                    Color.alphaBlend(fill, AppColors.card),
                  ),
                  fontSize: 13,
                ),
              );
            }
            return Column(
              children: [
                Text(
                  dayLetters[date.weekday - 1],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isToday ? AppColors.gold : AppColors.textReadable,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fill,
                    border: isToday && !read
                        ? Border.all(color: AppColors.gold, width: 2)
                        : null,
                  ),
                  child: child,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _stats() {
    final stats = switch (_statsTab) {
      0 => _statsToday,
      1 => _statsWeek,
      _ => _statsAll,
    };
    final last = _validLast();
    final juz = last == null
        ? null
        : juzProgressFor(surah: last.surah, verse: last.verse);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (juz != null && last != null) ...[
              Text(
                qc(context, 'currentlyInJuz', {'n': juz.number}),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                qc(context, 'quranReadPercent', {
                  'n': quranPercentLabel(surah: last.surah, verse: last.verse),
                }),
                style: TextStyle(fontSize: 14, color: AppColors.textReadable),
              ),
              const SizedBox(height: 14),
            ],
            SegmentedButton<int>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                selectedBackgroundColor: AppColors.gold,
                selectedForegroundColor: AppColors.onGold,
              ),
              segments: [
                ButtonSegment(value: 0, label: _fit(qc(context, 'today'))),
                ButtonSegment(value: 1, label: _fit(qc(context, 'week'))),
                ButtonSegment(value: 2, label: _fit(qc(context, 'allTime'))),
              ],
              selected: {_statsTab},
              onSelectionChanged: (selection) =>
                  setState(() => _statsTab = selection.first),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _tile(Icons.menu_book_outlined, '${stats.versesRead}', 'verses'),
                _tile(
                  Icons.auto_awesome_outlined,
                  _formatCount(stats.hasanat),
                  'hasanat',
                ),
                _tile(
                  Icons.timer_outlined,
                  _formatDuration(stats.secondsReading),
                  'time',
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _tile(Icons.description_outlined, '${stats.pages}', 'pages'),
                _tile(
                  Icons.task_alt_outlined,
                  '${stats.surahsFinished}',
                  'surahs',
                ),
                _tile(Icons.replay_outlined, '${stats.sessions}', 'sessions'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _fit(String text) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, softWrap: false),
    );
  }

  static String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 10000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  static String _formatDuration(int seconds) {
    if (seconds >= 3600) return '${(seconds / 3600).toStringAsFixed(1)}h';
    return '${(seconds / 60).ceil()}m';
  }

  Widget _tile(IconData icon, String value, String labelKey) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.gold),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            qc(context, labelKey),
            style: TextStyle(fontSize: 11, color: AppColors.textReadable),
          ),
        ],
      ),
    );
  }

  Widget _challenges() {
    return Card(
      key: const ValueKey('quran-challenges'),
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const QuranChallengesScreen()),
          );
        },
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE53935),
          child: Icon(Icons.emoji_events, color: Colors.white),
        ),
        title: Text(
          qc(context, 'quranChallenges'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Text(qc(context, 'challengesUnlock')),
        trailing: Icon(Icons.chevron_right, color: AppColors.gold),
      ),
    );
  }

  Widget _leaderboard() {
    return Card(
      key: const ValueKey('quran-leaderboard'),
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const QuranLeaderboardScreen()),
          );
        },
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE25555),
          child: Icon(Icons.favorite, color: Colors.white),
        ),
        title: Text(
          qc(context, 'personalRecords'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Row(
          children: [
            Expanded(
              child: Text(
                qc(context, 'bestDay'),
                key: const ValueKey('quran-best-day'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              localizeNumerals(quranLang(context), '$_bestDay'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ],
        ),
        trailing: Icon(Icons.chevron_right, color: AppColors.gold),
      ),
    );
  }
}
