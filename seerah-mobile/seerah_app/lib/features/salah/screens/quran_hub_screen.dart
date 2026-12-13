import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../iman_heart/iman_heart_widgets.dart';
import '../models/quran_models.dart';
import '../services/quran_api_service.dart';
import '../services/quran_progress_service.dart';
import '../utils/quran_fonts.dart';
import '../utils/quran_l10n.dart';
import '../../../l10n/course_numbers.dart';
import '../../../core/theme/app_colors.dart';
import '../../tour/app_tour.dart';
import 'full_quran_screen.dart';
import 'juz_reader_screen.dart';
import 'surah_reader_screen.dart';

/// Central Quran hub: continue reading, daily goal, weekly streak,
/// progress on request, quick-access surah chips, and browse by surah or juz.
class QuranHubScreen extends StatefulWidget {
  const QuranHubScreen({super.key});

  @override
  State<QuranHubScreen> createState() => _QuranHubScreenState();
}

class _QuranHubScreenState extends State<QuranHubScreen> {
  final _progress = QuranProgressService.instance;

  // Commonly-read surahs for quick access chips.
  static const _quickAccess = [
    (2, 'Al-Baqarah'),
    (18, 'Al-Kahf'),
    (36, 'Ya-Sin'),
    (55, 'Ar-Rahman'),
    (56, "Al-Waqi'ah"),
    (67, 'Al-Mulk'),
    (112, 'Al-Ikhlas'),
  ];

  static const _quickAccessAr = {
    2: 'البقرة',
    18: 'الكهف',
    36: 'يس',
    55: 'الرحمن',
    56: 'الواقعة',
    67: 'الملك',
    112: 'الإخلاص',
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

  @override
  void initState() {
    super.initState();
    _loadLists();
    _refreshProgress();
  }

  /// Surah and juz lists are filled in the background. The scroll view
  /// builds only the rows on screen, so arriving at Quick Access does not
  /// lay out all 114 chapters in one frame.
  Future<void> _loadLists() async {
    _listsFailed = false;
    try {
      final surahs = await QuranApiService.instance.fetchSurahList();
      if (mounted) setState(() => _surahs = surahs);
    } catch (_) {
      if (mounted) setState(() => _listsFailed = true);
    }
    try {
      final juzs = await QuranApiService.instance.fetchJuzList();
      if (mounted) setState(() => _juzs = juzs);
    } catch (_) {
      if (mounted) setState(() => _listsFailed = true);
    }
  }

  void _retryLists() {
    setState(() {
      _listsFailed = false;
      _surahs = null;
      _juzs = null;
    });
    _loadLists();
  }

  Future<void> _refreshProgress() async {
    final goal = await _progress.getDailyGoal();
    final today = await _progress.statsFor(QuranStatsPeriod.today);
    final week = await _progress.statsFor(QuranStatsPeriod.week);
    final all = await _progress.statsFor(QuranStatsPeriod.allTime);
    final weekly = await _progress.weeklyActivity();
    final recent = await _progress.getRecent();
    final last = await _progress.getLastRead();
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
      _progressReady = true;
    });
  }

  Future<void> _openJuz(List<JuzMeta> juzs, int index) async {
    final juz = juzs[index];
    final next = index + 1 < juzs.length ? juzs[index + 1] : null;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => JuzReaderScreen(
          number: juz.number,
          startSurah: juz.startSurah,
          startVerse: juz.startVerse,
          nextSurah: next?.startSurah,
          nextVerse: next?.startVerse,
        ),
      ),
    );
    await _refreshProgress();
  }

  Future<void> _openReader(int surah, {int verse = 1}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            SurahReaderScreen(surahNumber: surah, initialVerse: verse),
      ),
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
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildContinueCard(),
                  const SizedBox(height: 14),
                  KeyedSubtree(
                    key: AppTourTargets.quranGoal,
                    child: _buildGoalCard(),
                  ),
                  const SizedBox(height: 14),
                  _buildWeeklyTracker(),
                  const SizedBox(height: 4),
                  _buildProgressToggle(),
                  if (_showStats) ...[
                    const SizedBox(height: 8),
                    _buildStatsCard(),
                  ],
                  const SizedBox(height: 14),
                  KeyedSubtree(
                    key: AppTourTargets.quranLibrary,
                    child: _buildFullQuranCard(),
                  ),
                  if (_recent.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _sectionTitle(qc(context, 'recentlyRead')),
                    const SizedBox(height: 8),
                    _buildRecentChips(),
                  ],
                  const SizedBox(height: 18),
                  _sectionTitle(qc(context, 'quickAccess')),
                  const SizedBox(height: 8),
                  _buildQuickAccessChips(),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      // Takes what the switch leaves and wraps: at 320 px wide
                      // with large text the title used to push the switch off
                      // the edge.
                      Expanded(
                        child: _sectionTitle(qc(context, 'allSurahs')),
                      ),
                      const SizedBox(width: 8),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          selectedBackgroundColor: AppColors.gold,
                          selectedForegroundColor: AppColors.onGold,
                        ),
                        segments: [
                          ButtonSegment(
                            value: false,
                            label: _periodLabel(qc(context, 'bySurah')),
                          ),
                          ButtonSegment(
                            value: true,
                            label: _periodLabel(qc(context, 'byJuz')),
                          ),
                        ],
                        selected: {_browseByJuz},
                        onSelectionChanged: (selection) =>
                            setState(() => _browseByJuz = selection.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ]),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: _browseByJuz ? _juzSliver() : _surahSliver(),
            ),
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

  Widget _buildProgressToggle() {
    return InkWell(
      onTap: () => setState(() => _showStats = !_showStats),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Text(
              qc(context, 'viewProgress'),
              style: TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const Spacer(),
            Icon(
              _showStats ? Icons.expand_less : Icons.expand_more,
              color: AppColors.gold,
            ),
          ],
        ),
      ),
    );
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
    return Container(
      padding: const EdgeInsets.all(18),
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
              Text(
                qc(context, 'dailyGoal'),
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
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
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(
                reached ? AppColors.gold : AppColors.goldLight,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            qc(context, 'versesProgress', {
              'read': _readToday,
              'goal': _dailyGoal,
            }),
            style: TextStyle(
              color: AppColors.textPrimary.withValues(alpha: 0.85),
              fontSize: 13,
            ),
          ),
          if (reached)
            Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                qc(context, 'goalReached'),
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWeeklyTracker() {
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
                SizedBox(height: 6),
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

  /// One line in the Today / Week / All control. Longer words scale
  /// down instead of wrapping into a second crowded line.
  Widget _periodLabel(String text) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, softWrap: false),
    );
  }

  Widget _buildStatsCard() {
    final stats = switch (_statsTab) {
      0 => _statsToday,
      1 => _statsWeek,
      _ => _statsAll,
    };
    return Card(
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          children: [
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
                ButtonSegment(
                  value: 0,
                  label: _periodLabel(qc(context, 'today')),
                ),
                ButtonSegment(
                  value: 1,
                  label: _periodLabel(qc(context, 'week')),
                ),
                ButtonSegment(
                  value: 2,
                  label: _periodLabel(qc(context, 'allTime')),
                ),
              ],
              selected: {_statsTab},
              onSelectionChanged: (selection) =>
                  setState(() => _statsTab = selection.first),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _statTile(
                  Icons.menu_book_outlined,
                  '${stats.versesRead}',
                  qc(context, 'verses'),
                ),
                _statTile(
                  Icons.auto_awesome_outlined,
                  _formatCount(stats.hasanat),
                  qc(context, 'hasanat'),
                ),
                _statTile(
                  Icons.timer_outlined,
                  _formatDuration(stats.secondsReading),
                  qc(context, 'time'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _statTile(
                  Icons.description_outlined,
                  '${stats.pages}',
                  qc(context, 'pages'),
                ),
                _statTile(
                  Icons.task_alt_outlined,
                  '${stats.surahsFinished}',
                  qc(context, 'surahs'),
                ),
                _statTile(
                  Icons.replay_outlined,
                  '${stats.sessions}',
                  qc(context, 'sessions'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 10000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  static String _formatDuration(int seconds) {
    if (seconds >= 3600) {
      return '${(seconds / 3600).toStringAsFixed(1)}h';
    }
    return '${(seconds / 60).ceil()}m';
  }

  Widget _statTile(IconData icon, String value, String label) {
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
            label,
            style: TextStyle(fontSize: 11, color: AppColors.textReadable),
          ),
        ],
      ),
    );
  }

  Widget _buildFullQuranCard() {
    return Card(
      child: ListTile(
        onTap: () async {
          await Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const FullQuranScreen()));
          if (mounted) await _refreshProgress();
        },
        leading: CircleAvatar(
          backgroundColor: AppColors.surface,
          child: Icon(Icons.auto_stories, color: AppColors.textPrimary),
        ),
        title: Text(
          qc(context, 'fullTitle'),
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Text(qc(context, 'fullSubtitle')),
        trailing: Icon(Icons.chevron_right, color: AppColors.gold),
      ),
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
      runSpacing: 4,
      children: [
        for (final (number, name) in _quickAccess)
          ActionChip(
            backgroundColor: AppColors.gold.withValues(alpha: 0.08),
            side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)),
            label: Text(
              // Arabic names for the Arabic-script languages too: before the
              // surah list has loaded (first launch, offline) the shared
              // lookup has nothing to translate from.
              quranLangIsRtl(quranLang(context))
                  ? (_quickAccessAr[number] ?? name)
                  : surahNameFor(number, quranLang(context), name),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: () => _openReader(number),
          ),
      ],
    );
  }

  Widget _listPlaceholder() {
    if (_listsFailed && _surahs == null) {
      return SliverToBoxAdapter(child: _inlineError(_retryLists));
    }
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _surahSliver() {
    final surahs = _surahs;
    if (surahs == null) return _listPlaceholder();
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final surah = surahs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.gold, width: 1),
          ),
          child: ListTile(
            onTap: () => _openReader(surah.number),
            leading: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.gold, width: 1),
              ),
              child: Text(
                '${surah.number}',
                style: TextStyle(
                  color: AppColors.readableOn(
                    Color.alphaBlend(
                      AppColors.gold.withValues(alpha: 0.1),
                      AppColors.card,
                    ),
                    AppColors.gold,
                  ),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            title: Text(
              surahTitle(surah, quranLang(context)),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            subtitle: Text(
              [
                surahMeaning(surah, quranLang(context)),
                qc(context, 'versesCount', {'n': surah.verseCount}),
              ].where((s) => s.isNotEmpty).join(' \u2022 '),
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Text(
              quranLang(context) == 'ar' ? '' : surah.arabicName,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: AppColors.textReadable,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }, childCount: surahs.length),
    );
  }

  Widget _juzSliver() {
    final juzList = _juzs;
    if (juzList == null) return _listPlaceholder();
    final surahs = _surahs;
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final juz = juzList[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.gold, width: 1),
          ),
          child: ListTile(
            onTap: () => _openJuz(juzList, index),
            leading: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.gold, width: 1),
              ),
              child: Text(
                '${juz.number}',
                style: TextStyle(
                  color: AppColors.readableOn(
                    Color.alphaBlend(
                      AppColors.gold.withValues(alpha: 0.15),
                      AppColors.card,
                    ),
                    AppColors.gold,
                  ),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            title: Text(
              '${qc(context, 'juz')} ${juz.number}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            subtitle: Text(
              surahs == null
                  ? qc(context, 'startsAt', {
                      's': '${juz.startSurah}',
                      'v': juz.startVerse,
                    })
                  : qc(context, 'startsAt', {
                      's': surahTitle(
                        surahs[juz.startSurah - 1],
                        quranLang(context),
                      ),
                      'v': juz.startVerse,
                    }),
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Icon(Icons.chevron_right, color: AppColors.gold),
          ),
        );
      }, childCount: juzList.length),
    );
  }

  Widget _inlineError(VoidCallback onRetry) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            qc(context, 'loadError'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: Text(qc(context, 'retry'))),
        ],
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
