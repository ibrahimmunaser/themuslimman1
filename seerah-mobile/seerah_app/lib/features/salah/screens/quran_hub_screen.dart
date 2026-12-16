import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../iman_heart/iman_heart_widgets.dart';
import '../models/quran_models.dart';
import '../quran_ayah_day.dart';
import '../services/quran_progress_service.dart';
import '../utils/quran_fonts.dart';
import '../utils/quran_l10n.dart';
import '../utils/reading_streak.dart';
import '../../../l10n/course_numbers.dart';
import '../../../core/theme/app_colors.dart';
import '../../tour/app_tour.dart';
import 'quran_browse_screen.dart';
import 'quran_gems_screen.dart';
import 'quran_progress_screen.dart';
import 'surah_reader_screen.dart';

/// Quran home: pick up the last verse, or open Browse Quran to find one.
class QuranHubScreen extends StatefulWidget {
  const QuranHubScreen({super.key});

  @override
  State<QuranHubScreen> createState() => _QuranHubScreenState();
}

class _QuranHubScreenState extends State<QuranHubScreen> {
  final _progress = QuranProgressService.instance;

  // Surah, verse, and the Latin name used before the surah list has loaded.
  // Verse 255 is Ayat al-Kursi, labeled on its own.
  static const _quickAccess = [
    (73, 1, 'Al-Muzzammil'),
    (55, 1, 'Ar-Rahmaan'),
    (67, 1, 'Al-Mulk'),
    (36, 1, 'Yaseen'),
    (2, 255, 'Al-Baqara'),
    (2, 1, 'Al-Baqara'),
    (32, 1, 'As-Sajda'),
    (56, 1, 'Al-Waaqia'),
  ];

  static const _quickAccessAr = {
    2: 'البقرة',
    32: 'السجدة',
    36: 'يس',
    55: 'الرحمن',
    56: 'الواقعة',
    67: 'الملك',
    73: 'المزمل',
  };

  List<SurahMeta>? _surahs;
  List<JuzMeta>? _juzs;
  bool _listsFailed = false;

  int _dailyGoal = 10;
  int _readToday = 0;
  List<bool> _weeklyActivity = List.filled(7, false);
  List<QuranPosition> _recent = [];
  QuranStats _statsToday = const QuranStats();
  QuranStats _statsWeek = const QuranStats();
  QuranStats _statsAll = const QuranStats();
  int _statsTab = 0;
  bool _browseByJuz = false;
  bool _showStats = false;
  bool _progressReady = false;
  QuranPosition? _lastRead;
  int _streak = 0;
  int _bestDay = 0;

  @override
  void initState() {
    super.initState();
    _refreshProgress();
  }


  Future<void> _refreshProgress() async {
    final goal = await _progress.getDailyGoal();
    final today = await _progress.statsFor(QuranStatsPeriod.today);
    final week = await _progress.statsFor(QuranStatsPeriod.week);
    final all = await _progress.statsFor(QuranStatsPeriod.allTime);
    final weekly = await _progress.weeklyActivity();
    final recent = await _progress.getRecent();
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
      _dailyGoal = goal;
      _statsToday = today;
      _statsWeek = week;
      _statsAll = all;
      _readToday = today.versesRead;
      _weeklyActivity = weekly;
      _recent = recent;
      _lastRead = last;
      _streak = streak;
      _bestDay = best;
      _progressReady = true;
    });
  }


  Future<void> _openReader(int surah, {int verse = 1}) async {
    await openSurahReader(
      context,
      SurahReaderScreen(surahNumber: surah, initialVerse: verse),
    );
    await _refreshProgress();
  }

  Future<void> _editGoal() async {
    final controller = TextEditingController(text: '$_dailyGoal');
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(qc(context, 'editGoal')),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(labelText: qc(context, 'editGoalHint')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(qc(context, 'cancel')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(int.tryParse(controller.text)),
            child: Text(qc(context, 'save')),
          ),
        ],
      ),
    );
    if (result != null && result > 0) {
      await _progress.setDailyGoal(result);
      await _refreshProgress();
    }
  }

  Future<void> _showSavedVerses() async {
    final bookmarks = await _progress.getBookmarks();
    final favorites = await _progress.getFavorites();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              labelColor: AppColors.textPrimary,
              unselectedLabelColor: AppColors.textReadable,
              indicatorColor: AppColors.gold,
              tabs: [
                Tab(text: qc(context, 'bookmarks')),
                Tab(text: qc(context, 'favorites')),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _SavedList(
                    items: bookmarks,
                    emptyText: qc(context, 'noBookmarks'),
                    icon: Icons.bookmark,
                    onTap: (p) {
                      Navigator.of(context).pop();
                      _openReader(p.surah, verse: p.verse);
                    },
                  ),
                  _SavedList(
                    items: favorites,
                    emptyText: qc(context, 'noFavorites'),
                    icon: Icons.favorite,
                    onTap: (p) {
                      Navigator.of(context).pop();
                      _openReader(p.surah, verse: p.verse);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(qc(context, 'title')),
        actions: [
          const ImanHeartButton(),
          IconButton(
            icon: const Icon(Icons.text_fields_rounded),
            tooltip: qc(context, 'textSizeTitle'),
            onPressed: () => showQuranFontPicker(context),
          ),
          IconButton(
            icon: const Icon(Icons.bookmarks_outlined),
            tooltip: qc(context, 'bookmarks'),
            onPressed: _showSavedVerses,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            _buildContinueCard(),
            const SizedBox(height: 12),
            KeyedSubtree(
              key: AppTourTargets.quranLibrary,
              child: _buildBrowseCard(),
            ),
            const SizedBox(height: 12),
            KeyedSubtree(
              key: AppTourTargets.quranGoal,
              child: _buildGoalCard(),
            ),
            const SizedBox(height: 18),
            _sectionTitle(qc(context, 'quickAccess')),
            const SizedBox(height: 8),
            _buildQuickAccessChips(),
            if (_recent.isNotEmpty) ...[
              const SizedBox(height: 18),
              _sectionTitle(qc(context, 'recentlyRead')),
              const SizedBox(height: 8),
              _buildRecentChips(),
            ],
            const SizedBox(height: 18),
            _buildAyahOfDay(),
            const SizedBox(height: 8),
            _buildGemsLink(),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueCard() {
    final last = _lastRead;
    final lang = quranLang(context);
    final ready = _progressReady;
    final title = !ready
        ? ''
        : last == null
        ? qc(context, 'startReading')
        : qc(context, 'continueReading');
    final subtitle = !ready || last == null
        ? null
        : qc(context, 'continuePlace', {
            'name': surahNameFor(last.surah, lang, last.surahName),
            'n': last.verse,
          });
    return Card(
      key: const ValueKey('quran-read'),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.gold),
      ),
      child: ListTile(
        onTap: !ready
            ? null
            : () => last == null
                  ? _openReader(1)
                  : _openReader(last.surah, verse: last.verse),
        leading: CircleAvatar(
          backgroundColor: AppColors.gold,
          child: Icon(Icons.menu_book_rounded, color: AppColors.onGold),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing: Icon(Icons.chevron_right, color: AppColors.gold),
      ),
    );
  }

  Widget _buildBrowseCard() {
    return Card(
      key: const ValueKey('quran-browse'),
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const QuranBrowseScreen()),
          );
          if (mounted) await _refreshProgress();
        },
        leading: CircleAvatar(
          backgroundColor: AppColors.surface,
          child: Icon(Icons.grid_view_rounded, color: AppColors.textPrimary),
        ),
        title: Text(
          qc(context, 'browseQuran'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        subtitle: Text(qc(context, 'browseQuranHint')),
        trailing: Icon(Icons.chevron_right, color: AppColors.gold),
      ),
    );
  }

  Future<void> _openProgress() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const QuranProgressScreen()));
    if (mounted) await _refreshProgress();
  }


  Widget _sectionTitle(String title) => Text(
    title,
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
  );


  Widget _buildGoalCard() {
    final ratio = _dailyGoal == 0
        ? 0.0
        : (_readToday / _dailyGoal).clamp(0.0, 1.0);
    final reached = _readToday >= _dailyGoal;
    final progressLine = reached
        ? '${qc(context, 'versesRead', {'n': _readToday})} · ${qc(context, 'goalReachedShort')}'
        : qc(context, 'versesProgress', {
            'read': _readToday,
            'goal': _dailyGoal,
          });
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: AppColors.bannerGradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flag_outlined, color: AppColors.gold, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  qc(context, 'dailyGoal'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              InkWell(
                onTap: _editGoal,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.edit_outlined,
                    // Top-right of a surface-to-gold gradient: gold on gold
                    // disappeared.
                    color: AppColors.readableOn(
                      AppColors.bannerEnd,
                      AppColors.onGold,
                    ),
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(
                reached ? AppColors.gold : AppColors.goldLight,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            progressLine,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: reached ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const ValueKey('quran-progress'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.gold,
                padding: const EdgeInsets.symmetric(horizontal: 0),
                visualDensity: VisualDensity.compact,
              ),
              onPressed: _openProgress,
              child: Text(qc(context, 'viewProgress')),
            ),
          ),
          if (_progressReady && _readToday == 0) ...[
            const SizedBox(height: 6),
            Text(
              qc(context, 'notReadToday'),
              style: TextStyle(
                color: AppColors.textPrimary.withValues(alpha: 0.85),
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }


  Widget _buildGemsLink() {
    return ListTile(
      key: const ValueKey('quran-gems'),
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const QuranGemsScreen()));
      },
      leading: const Icon(Icons.diamond_outlined, color: Color(0xFFB388FF)),
      title: Text(
        qc(context, 'quranicGems'),
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
      trailing: Icon(Icons.chevron_right, color: AppColors.gold),
    );
  }

  Widget _buildRecentChips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _recent.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final r = _recent[index];
          return ActionChip(
            avatar: Icon(Icons.history, size: 16, color: AppColors.gold),
            label: Text(
              '${surahNameFor(r.surah, quranLang(context), r.surahName)} ${r.verse}',
            ),
            onPressed: () => _openReader(r.surah, verse: r.verse),
          );
        },
      ),
    );
  }

  Widget _buildQuickAccessChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (number, verse, name) in _quickAccess)
          ActionChip(
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: AppColors.gold.withValues(alpha: 0.08),
            side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)),
            label: Text(
              verse == 255
                  ? qc(context, 'ayahKursi')
                  : (quranLangIsRtl(quranLang(context))
                        ? (_quickAccessAr[number] ?? name)
                        : surahNameFor(number, quranLang(context), name)),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: () => _openReader(number, verse: verse),
          ),
      ],
    );
  }

  Widget _buildAyahOfDay() {
    final lang = quranLang(context);
    final ayah = ayahForDate(DateTime.now());
    const background = Color(0xFF143C3A);
    const ink = Color(0xFFE7F4F2);
    return Material(
      key: const ValueKey('ayah-of-day'),
      color: background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openReader(ayah.surah, verse: ayah.verse),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                qc(context, 'ayahOfTheDay'),
                style: TextStyle(color: ink, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                ayah.arabic,
                textDirection: TextDirection.rtl,
                style: TextStyle(color: ink, fontSize: 18, height: 1.7),
              ),
              const SizedBox(height: 6),
              Text(
                ayah.meaningFor(lang),
                textDirection: quranTranslationDirection(lang),
                style: TextStyle(color: ink, height: 1.35),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: [
                  if (SurahMeta.all.length >= ayah.surah)
                    Text(
                      surahNameFor(
                        ayah.surah,
                        lang,
                        SurahMeta.all[ayah.surah - 1].englishName,
                      ),
                      style: TextStyle(color: ink, fontWeight: FontWeight.w700),
                    ),
                  Text(
                    localizeNumerals(lang, '${ayah.surah}:${ayah.verse}'),
                    style: TextStyle(color: ink),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedList extends StatelessWidget {
  final List<QuranPosition> items;
  final String emptyText;
  final IconData icon;
  final void Function(QuranPosition) onTap;

  const _SavedList({
    required this.items,
    required this.emptyText,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Text(emptyText, style: TextStyle(color: AppColors.textReadable)),
      );
    }
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ListTile(
          leading: Icon(icon, color: AppColors.gold, size: 20),
          title: Text(
            '${surahNameFor(item.surah, quranLang(context), item.surahName)} \u2022 ${qc(context, 'verse')} ${item.verse}',
          ),
          onTap: () => onTap(item),
        );
      },
    );
  }
}

