import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../models/prayer_settings.dart';
import '../models/quran_models.dart';
import '../services/quran_api_service.dart';
import '../services/quran_progress_service.dart';
import '../utils/quran_fonts.dart';
import '../utils/quran_l10n.dart';
import '../widgets/go_to_ayah_dialog.dart';
import '../../../core/theme/app_colors.dart';

/// The entire Quran as one continuous vertical scroll, from Al-Fatihah
/// (1) to An-Nas (114).
///
/// Arabic-only mushaf-style reading: each surah gets a header (Arabic +
/// English name), the Bismillah where applicable (never before At-Tawbah),
/// and its verses as flowing right-to-left text with inline verse markers.
///
/// Text is the Uthmani edition from api.alquran.cloud (already cached on
/// disk by QuranApiService) — never typed or generated locally. Even the
/// Bismillah line is taken verbatim from the API (Al-Fatihah, verse 1).
///
/// Rendering stays smooth by flattening the whole Quran into a lazy list:
/// one header item per surah plus its verses grouped into small text
/// chunks, so only what is on screen is built. Surah content is fetched
/// on demand as the user scrolls into it.
///
/// The topmost visible surah/verse is tracked while scrolling, shown in
/// the app bar, and saved so reopening the screen resumes at the same
/// spot. A surah selector in the app bar jumps directly to any surah.
class FullQuranScreen extends StatefulWidget {
  /// Tour playback. The first verse number turns into a count, and nothing
  /// is saved: no selection, no hasanat, no resume position.
  final bool glance;

  const FullQuranScreen({super.key, this.glance = false});

  @override
  State<FullQuranScreen> createState() => _FullQuranScreenState();
}

/// One entry in the flattened scroll list.
class _QuranItem {
  final int surah;
  final bool isHeader;

  /// For verse chunks: index of the first verse (0-based) in the surah.
  final int chunkStart;

  const _QuranItem.header(this.surah) : isHeader = true, chunkStart = 0;

  const _QuranItem.chunk(this.surah, this.chunkStart) : isHeader = false;
}

class _FullQuranScreenState extends State<FullQuranScreen> {
  /// Exact words the user types to unselect every selected verse.
  static const _clearAllPhrase =
      'clear all selected verses from whole quran';
  /// Verses per rendered paragraph block. Small enough that each list item
  /// lays out quickly, large enough to read as continuous text.
  static const int _chunkSize = 15;

  static const int _atTawbah = 9;

  Future<void>? _initFuture;
  List<SurahMeta>? _metas;
  List<_QuranItem>? _items;

  /// List index of each surah's header, for direct jumps.
  final Map<int, int> _headerIndex = {};

  final Map<int, SurahContent> _loaded = {};
  final Set<int> _loading = {};
  final Set<int> _failed = {};

  /// Exact Uthmani Bismillah, sourced from the API (Al-Fatihah verse 1).
  String? _bismillah;

  final ItemScrollController _scrollController = ItemScrollController();
  final ItemPositionsListener _positionsListener =
      ItemPositionsListener.create();

  int _initialIndex = 0;
  int _currentSurah = 1;
  int _currentVerse = 1;
  Timer? _saveDebounce;

  /// The ayah just jumped to. Its words stay lit for a moment.
  int? _highlightSurah;
  int? _highlightVerse;
  Timer? _highlightTimer;
  final GlobalKey _highlightKey = GlobalKey();

  /// One long-press recognizer per verse ("surah:verse"), reused across
  /// rebuilds and disposed with the screen.
  final Map<String, LongPressGestureRecognizer> _verseRecognizers = {};

  /// Verses already counted today, as "surah:verse". Tapping the gold
  /// verse marker adds to this set. Scrolling does not.
  final Set<String> _countedToday = {};

  /// Tour only. Verse 1 of Al-Fatihah shows as counted, without saving.
  var _glanceCounted = false;
  int _versesToday = 0;
  int _dailyGoal = 10;
  bool _goalCelebrated = false;

  @override
  void initState() {
    super.initState();
    _initFuture = _init();
    _positionsListener.itemPositions.addListener(_onPositionsChanged);
    // Al-Fatihah provides the Bismillah string and is the top of the scroll.
    _ensureSurahLoaded(1);
    if (widget.glance) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 1100));
        if (!mounted) return;
        setState(() => _glanceCounted = true);
      });
    }
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _positionsListener.itemPositions.removeListener(_onPositionsChanged);
    for (final recognizer in _verseRecognizers.values) {
      recognizer.dispose();
    }
    _saveDebounce?.cancel();
    if (!widget.glance) {
      QuranProgressService.instance.setFullQuranPosition(
        _currentSurah,
        _currentVerse,
      );
    }
    super.dispose();
  }

  Future<void> _init() async {
    final metas = await QuranApiService.instance.fetchSurahList();
    _metas = metas;
    _items = _buildItems(metas);

    final saved = widget.glance
        ? null
        : await QuranProgressService.instance.getFullQuranPosition();
    if (saved != null) {
      _currentSurah = saved.$1.clamp(1, 114);
      _currentVerse = saved.$2;
      _initialIndex = _indexFor(_currentSurah, _currentVerse);
    }
    _dailyGoal = await QuranProgressService.instance.getDailyGoal();
    final today = await QuranProgressService.instance.statsFor(
      QuranStatsPeriod.today,
    );
    _versesToday = today.versesRead;
    _goalCelebrated = _versesToday >= _dailyGoal;
    _countedToday
      ..clear()
      ..addAll(
        await QuranProgressService.instance.selectedVerses(
          QuranSelectionSurface.full,
        ),
      );
  }

  List<_QuranItem> _buildItems(List<SurahMeta> metas) {
    final items = <_QuranItem>[];
    _headerIndex.clear();
    for (final meta in metas) {
      _headerIndex[meta.number] = items.length;
      items.add(_QuranItem.header(meta.number));
      for (var start = 0; start < meta.verseCount; start += _chunkSize) {
        items.add(_QuranItem.chunk(meta.number, start));
      }
    }
    return items;
  }

  int _indexFor(int surah, int verse) {
    final header = _headerIndex[surah];
    if (header == null) return 0;
    if (verse <= 1) return header;
    return header + 1 + (verse - 1) ~/ _chunkSize;
  }

  // ------------------------------------------------------ Position tracking

  void _onPositionsChanged() {
    final items = _items;
    if (items == null) return;
    final positions = _positionsListener.itemPositions.value;
    if (positions.isEmpty) return;
    // While a jump highlight is showing, keep the ayah the user asked for.
    if (_highlightVerse != null) return;

    // Topmost item still visible on screen.
    ItemPosition? top;
    for (final p in positions) {
      if (p.itemTrailingEdge <= 0) continue;
      if (top == null || p.index < top.index) top = p;
    }
    if (top == null || top.index >= items.length) return;

    final item = items[top.index];
    final verse = item.isHeader ? 1 : item.chunkStart + 1;
    if (item.surah == _currentSurah && verse == _currentVerse) return;

    setState(() {
      _currentSurah = item.surah;
      _currentVerse = verse;
    });
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(seconds: 1), () {
      QuranProgressService.instance.setFullQuranPosition(
        _currentSurah,
        _currentVerse,
      );
    });
  }

  // -------------------------------------------------------- Surah selector

  void _openSurahSelector() {
    final metas = _metas;
    if (metas == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.textPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (sheetContext) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.75,
            minChildSize: 0.4,
            maxChildSize: 0.95,
            builder:
                (context, scrollController) => Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Text(
                        qc(context, 'jumpToSurah'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.surface,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: metas.length,
                        itemBuilder: (context, index) {
                          final meta = metas[index];
                          final isCurrent = meta.number == _currentSurah;
                          return ListTile(
                            dense: true,
                            selected: isCurrent,
                            // This sheet is light, but ListTile takes its
                            // default text colour from the dark app theme —
                            // near-white, i.e. invisible here. Use the same
                            // dark colour as the Arabic name on the right.
                            textColor: AppColors.surface,
                            selectedTileColor: AppColors.gold.withValues(
                              alpha: 0.12,
                            ),
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor:
                                  isCurrent
                                      ? AppColors.gold
                                      : AppColors.surface,
                              child: Text(
                                '${meta.number}',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            title: Text(
                              surahTitle(meta, quranLang(context)),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              [surahMeaning(meta, quranLang(context)), qc(context, 'versesCount', {'n': meta.verseCount})].where((s) => s.isNotEmpty).join(' \u2022 '),
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Text(
                              meta.arabicName,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 18,
                                color: AppColors.surface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              _jumpToSurah(meta.number);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
          ),
    );
  }

  void _jumpToSurah(int surah) {
    final index = _headerIndex[surah];
    if (index == null || !_scrollController.isAttached) return;
    _scrollController.jumpTo(index: index);
    setState(() {
      _currentSurah = surah;
      _currentVerse = 1;
    });
    QuranProgressService.instance.setFullQuranPosition(surah, 1);
  }

  /// Asks for an ayah in [surah], then jumps to it. The range is that
  /// surah's own ayah count, so it changes when the surah changes.
  Future<void> _askForAyah(int surah) async {
    final metas = _metas;
    if (metas == null || surah < 1 || surah > metas.length) return;
    final count = metas[surah - 1].verseCount;
    final picked = await showDialog<int>(
      context: context,
      builder: (dialogContext) => GoToAyahDialog(count: count),
    );
    if (picked == null || !mounted) return;
    _jumpToAyah(surah, picked);
  }

  /// Scrolls to [verse] even when that part of the surah is not on screen
  /// yet, and lights the words for a moment.
  void _jumpToAyah(int surah, int verse) {
    _highlightTimer?.cancel();
    setState(() {
      _highlightSurah = surah;
      _highlightVerse = verse;
      _currentSurah = surah;
      _currentVerse = verse;
    });
    _highlightTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      setState(() {
        _highlightSurah = null;
        _highlightVerse = null;
      });
    });
    _ensureSurahLoaded(surah);
    final index = _indexFor(surah, verse);
    if (!_scrollController.isAttached) return;
    _scrollController.jumpTo(index: index);
    // The first jump builds the paragraph. A second jump, then a scroll to
    // the verse marker, lands on that ayah even inside a tall paragraph.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.isAttached) return;
      _scrollController.jumpTo(index: index);
      final marker = _highlightKey.currentContext;
      if (marker != null) {
        Scrollable.ensureVisible(
          marker,
          alignment: 0.3,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
  }

  // ----------------------------------------------------------- Verse popup

  /// Hold a verse for 1.5 seconds to open the verse-by-verse popup.
  LongPressGestureRecognizer _recognizerFor(
    SurahContent content,
    QuranVerse verse,
  ) {
    final key = '${content.meta.number}:${verse.numberInSurah}';
    return _verseRecognizers.putIfAbsent(
      key,
      () => LongPressGestureRecognizer(
        duration: const Duration(milliseconds: 1500),
      )..onLongPress = () => _showVersePopup(content, verse.numberInSurah),
    );
  }

  /// Tap counts the verse. Tap the check again and it comes back off.
  Future<void> _toggleVerse(SurahContent content, QuranVerse verse) async {
    final key = '${content.meta.number}:${verse.numberInSurah}';
    if (_countedToday.contains(key)) {
      await _uncountVerse(content, verse);
    } else {
      await _countVerse(content, verse);
    }
  }

  Future<void> _uncountVerse(SurahContent content, QuranVerse verse) async {
    final key = '${content.meta.number}:${verse.numberInSurah}';
    if (!_countedToday.contains(key)) return;
    setState(() => _countedToday.remove(key));
    final removed = await QuranProgressService.instance.deselectVerse(
      surface: QuranSelectionSurface.full,
      surah: content.meta.number,
      verse: verse.numberInSurah,
    );
    if (!mounted) return;
    if (!removed) setState(() => _countedToday.add(key));
  }

  bool _chapterHasSelections(int surah) =>
      _countedToday.any((key) => key.startsWith('$surah:'));

  Future<void> _confirmClearChapter(SurahMeta meta) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(qc(context, 'clearChapter')),
        content: Text(qc(context, 'clearChapterBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(qc(context, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(qc(context, 'clearChapter')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _clearChapter(meta.number);
  }

  Future<void> _clearChapter(int surah) async {
    final keys = [
      for (final key in _countedToday)
        if (key.startsWith('$surah:')) key,
    ];
    if (keys.isEmpty) return;
    await QuranProgressService.instance.clearSelection(
      surface: QuranSelectionSurface.full,
      surah: surah,
    );
    if (!mounted) return;
    setState(() {
      _countedToday.removeWhere((key) => key.startsWith('$surah:'));
    });
  }

  bool _phraseMatches(String value) {
    String norm(String raw) => raw
        .trim()
        .toLowerCase()
        .replaceAll('versus', 'verses')
        .replaceAll(RegExp(r'''[.!?,'"]+$'''), '')
        .replaceAll(RegExp(r'\s+'), ' ');
    return norm(value) == _clearAllPhrase;
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _ClearAllDialog(
        phrase: _clearAllPhrase,
        matches: _phraseMatches,
      ),
    );
    if (confirmed == true && mounted) await _clearAll();
  }

  Future<void> _clearAll() async {
    await QuranProgressService.instance.clearSelection(
      surface: QuranSelectionSurface.full,
    );
    if (!mounted) return;
    setState(() => _countedToday.clear());
  }

  /// Tapping the gold verse marker counts that verse, the same way tapping
  /// the verse number does in the up-and-down chapter view.
  Future<void> _countVerse(SurahContent content, QuranVerse verse) async {
    final key = '${content.meta.number}:${verse.numberInSurah}';
    if (_countedToday.contains(key)) return;
    setState(() => _countedToday.add(key));
    unawaited(
      QuranProgressService.instance.selectVerse(
        surface: QuranSelectionSurface.full,
        surah: content.meta.number,
        verse: verse.numberInSurah,
      ),
    );

    final position = QuranPosition(
      surah: content.meta.number,
      verse: verse.numberInSurah,
      surahName: surahTitle(content.meta, quranLang(context)),
    );
    unawaited(QuranProgressService.instance.setLastRead(position));
    unawaited(QuranProgressService.instance.addRecent(position));

    final counted = await QuranProgressService.instance.recordVerseRead(
      surah: content.meta.number,
      verse: verse.numberInSurah,
      arabicText: verse.arabic,
      page: verse.page,
    );
    if (!mounted) return;
    if (counted) {
      _versesToday += 1;
      if (_versesToday >= _dailyGoal && !_goalCelebrated) {
        _goalCelebrated = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(qc(context, 'goalReached'))),
        );
      }
    }
    if (verse.numberInSurah == content.meta.verseCount) {
      unawaited(
        QuranProgressService.instance.markSurahFinished(content.meta.number),
      );
    }
  }

  void _showVersePopup(SurahContent content, int verseNumber) {
    showDialog<void>(
      context: context,
      builder: (_) => _VersePopup(content: content, initialVerse: verseNumber),
    );
  }

  // ---------------------------------------------------------- Data loading

  Future<void> _ensureSurahLoaded(int surah) async {
    if (_loaded.containsKey(surah) || _loading.contains(surah)) return;
    _loading.add(surah);
    try {
      final content = await QuranApiService.instance.fetchSurah(surah, lang: quranLang(context));
      if (!mounted) return;
      setState(() {
        _loaded[surah] = content;
        _failed.remove(surah);
        if (surah == 1 && content.verses.isNotEmpty) {
          _bismillah = content.verses.first.arabic.trim();
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed.add(surah));
    } finally {
      _loading.remove(surah);
    }
  }

  static const String _arabicDigits =
      '\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669';

  String _arabicNumber(int n) =>
      n.toString().split('').map((d) => _arabicDigits[int.parse(d)]).join();

  /// The API embeds the Bismillah at the start of verse 1 for every surah
  /// except Al-Fatihah (where it IS verse 1) and At-Tawbah. Since we render
  /// it as its own centered line, strip that exact prefix from the verse.
  String _verseText(int surah, QuranVerse verse) {
    var text = verse.arabic;
    if (verse.numberInSurah == 1 && surah != 1 && surah != _atTawbah) {
      final bismillah = _bismillah;
      if (bismillah != null && text.startsWith(bismillah)) {
        text = text.substring(bismillah.length).trimLeft();
      }
    }
    return text;
  }

  // ------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final metas = _metas;
    final currentName =
        metas != null && _currentSurah <= metas.length
            ? surahTitle(metas[_currentSurah - 1], quranLang(context))
            : '';
    // Resolved here (inside this widget's real build) and passed down to
    // _buildHeader/_buildChunk, since they run from ScrollablePositionedList's
    // lazy itemBuilder using this State's context — calling context.select
    // from inside them directly trips Provider's "outside of build" assertion.
    final quranFont = watchQuranFont(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(qc(context, 'fullTitle')),
            ),
            if (currentName.isNotEmpty)
              Text(
                '$currentName \u2022 ${qc(context, 'verse')} $_currentVerse',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textPrimary.withValues(alpha: 0.85),
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_fields),
            tooltip: qc(context, 'fontTitle'),
            onPressed: () => showQuranFontPicker(context),
          ),
          if (_countedToday.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.deselect),
              tooltip: qc(context, 'clearAllTitle'),
              onPressed: _confirmClearAll,
            ),
          IconButton(
            icon: const Icon(Icons.format_list_numbered),
            tooltip: qc(context, 'jumpToSurah'),
            onPressed: _openSurahSelector,
          ),
        ],
        bottom: widget.glance || metas == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(40),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: const ValueKey('go-to-ayah'),
                    onPressed: () => _askForAyah(_currentSurah),
                    icon: const Icon(Icons.tag, size: 18),
                    label: Text(qc(context, 'goToAyah')),
                  ),
                ),
              ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = _items;
          if (snapshot.hasError || items == null || metas == null) {
            return _LoadErrorView(
              onRetry:
                  () => setState(() {
                    _initFuture = _init();
                  }),
            );
          }
          return ScrollablePositionedList.builder(
            itemScrollController: _scrollController,
            itemPositionsListener: _positionsListener,
            initialScrollIndex: _initialIndex,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return item.isHeader
                  ? _buildHeader(metas[item.surah - 1], quranFont)
                  : _buildChunk(item, quranFont);
            },
          );
        },
      ),
      ),
    );
  }

  Widget _buildHeader(SurahMeta meta, QuranFontOption quranFont) {
    final showBismillah = meta.number != 1 && meta.number != _atTawbah;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.surface, AppColors.gold],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  meta.arabicName,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${meta.number}. ${[surahTitle(meta, quranLang(context)), surahMeaning(meta, quranLang(context))].where((s) => s.isNotEmpty).join(' \u2022 ')}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
                if (!widget.glance)
                  TextButton.icon(
                    key: ValueKey('go-to-ayah-header-${meta.number}'),
                    onPressed: () => _askForAyah(meta.number),
                    icon: const Icon(Icons.tag, size: 18),
                    label: Text(qc(context, 'goToAyah')),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      minimumSize: const Size(48, 40),
                    ),
                  ),
                if (_chapterHasSelections(meta.number))
                  TextButton(
                    onPressed: () => _confirmClearChapter(meta),
                    child: Text(qc(context, 'clearChapter')),
                  ),
              ],
            ),
          ),
          if (showBismillah && _bismillah != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _bismillah!,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: quranTextStyle(
                  quranFont,
                  TextStyle(
                    fontSize: 24,
                    height: 1.8,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChunk(_QuranItem item, QuranFontOption quranFont) {
    final content = _loaded[item.surah];
    if (content == null) {
      if (_failed.contains(item.surah)) {
        // One retry tile per surah; only show it on the first chunk.
        if (item.chunkStart > 0) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                qc(context, 'loadError'),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () {
                  setState(() => _failed.remove(item.surah));
                  _ensureSurahLoaded(item.surah);
                },
                child: Text(qc(context, 'retry')),
              ),
            ],
          ),
        );
      }
      _ensureSurahLoaded(item.surah);
      // Lightweight placeholder keeps scrolling responsive while loading.
      if (item.chunkStart > 0) return const SizedBox(height: 120);
      return const SizedBox(
        height: 120,
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    final verses = content.verses;
    final end = (item.chunkStart + _chunkSize).clamp(0, verses.length);
    final chunk = verses.sublist(item.chunkStart, end);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Text.rich(
          TextSpan(
            children: [
              for (final verse in chunk) ...[
                TextSpan(
                  text: _verseText(item.surah, verse),
                  recognizer: _recognizerFor(content, verse),
                  style: _highlightSurah == item.surah &&
                          _highlightVerse == verse.numberInSurah
                      ? TextStyle(
                          backgroundColor: AppColors.gold.withValues(alpha: 0.45),
                        )
                      : null,
                ),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: _VerseMarker(
                    key: _highlightSurah == item.surah &&
                            _highlightVerse == verse.numberInSurah
                        ? _highlightKey
                        : null,
                    number: _arabicNumber(verse.numberInSurah),
                    counted: _countedToday.contains(
                          '${item.surah}:${verse.numberInSurah}',
                        ) ||
                        (widget.glance &&
                            _glanceCounted &&
                            item.surah == 1 &&
                            verse.numberInSurah == 1),
                    highlighted: (_highlightSurah == item.surah &&
                            _highlightVerse == verse.numberInSurah) ||
                        (widget.glance &&
                            !_glanceCounted &&
                            item.surah == 1 &&
                            verse.numberInSurah == 1),
                    onTap: widget.glance
                        ? () {}
                        : () => _toggleVerse(content, verse),
                    onLongPress: () =>
                        _showVersePopup(content, verse.numberInSurah),
                  ),
                ),
              ],
            ],
          ),
          textAlign: TextAlign.justify,
          style: quranTextStyle(
            quranFont,
            TextStyle(
              fontSize: 26,
              height: 2.0,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks the user to type [phrase] before every selected verse is cleared.
///
/// The field owns its controller and drops focus before the route closes.
/// Closing the keyboard in the same turn as the route used to leave an
/// inherited widget with dependents still attached.
class _ClearAllDialog extends StatefulWidget {
  final String phrase;
  final bool Function(String value) matches;

  const _ClearAllDialog({required this.phrase, required this.matches});

  @override
  State<_ClearAllDialog> createState() => _ClearAllDialogState();
}

class _ClearAllDialogState extends State<_ClearAllDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _closing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close(bool result) {
    if (_closing) return;
    _closing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final matches = widget.matches(_controller.text);
    return AlertDialog(
      title: Text(qc(context, 'clearAllTitle')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(qc(context, 'clearAllBody')),
          const SizedBox(height: 12),
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF000000),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Text.rich(
                TextSpan(
                  text: widget.phrase,
                  style: const TextStyle(
                    color: Color(0xFFFFFFFF),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 2,
            maxLines: 3,
            onChanged: (_) {
              if (_closing || !mounted) return;
              setState(() {});
            },
            decoration: InputDecoration(hintText: widget.phrase),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => _close(false),
          child: Text(qc(context, 'cancel')),
        ),
        FilledButton(
          onPressed: matches ? () => _close(true) : null,
          child: Text(qc(context, 'clearAllAction')),
        ),
      ],
    );
  }
}

/// Gold verse number inside the flowing text. Tap it to count the verse.
/// Tap the check to take it back off. Hold it to open the verse card.
class _VerseMarker extends StatelessWidget {
  final String number;
  final bool counted;
  final bool highlighted;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _VerseMarker({
    super.key,
    required this.number,
    required this.counted,
    this.highlighted = false,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: counted
            ? Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold,
                ),
                child: Icon(Icons.check, size: 14, color: AppColors.onGold),
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: highlighted
                      ? [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.85),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  '\uFD3F$number\uFD3E',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                    fontSize: highlighted ? 22 : 16,
                  ),
                ),
              ),
      ),
    );
  }
}

/// Verse-by-verse popup opened by holding a verse in the continuous
/// scroll. Shows one verse at a time (Arabic, transliteration,
/// translation) with instant Previous/Next navigation, without leaving
/// the Full Quran page.
///
/// Navigation continues across surah boundaries: Next on a surah's last
/// verse plays a confetti celebration and moves to the next surah's
/// first verse; Previous on verse 1 moves to the previous surah's last
/// verse. The buttons only disappear at the absolute ends of the Quran.
class _VersePopup extends StatefulWidget {
  final SurahContent content;
  final int initialVerse;

  const _VersePopup({required this.content, required this.initialVerse});

  @override
  State<_VersePopup> createState() => _VersePopupState();
}

class _VersePopupState extends State<_VersePopup> {
  static const int _lastSurah = 114;

  late SurahContent _content;
  late int _index;
  bool _loading = false;
  bool _celebrating = false;
  bool _quranEndCelebrated = false;
  String? _bismillah;

  final ConfettiController _confetti = ConfettiController(
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    _content = widget.content;
    _index = (widget.initialVerse - 1).clamp(
      0,
      widget.content.verses.length - 1,
    );
    QuranApiService.instance
        .fetchBismillah()
        .then((bismillah) {
          if (mounted) setState(() => _bismillah = bismillah);
        })
        .catchError((_) {
          // Offline with no cache: verse 1 keeps its embedded Bismillah.
        });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  /// True when the current verse shows a separate Bismillah line above it
  /// (verse 1 of every surah except Al-Fatihah and At-Tawbah).
  bool get _showsBismillah =>
      _index == 0 &&
      _content.meta.number != 1 &&
      _content.meta.number != 9 &&
      _bismillah != null;

  /// Arabic text with the embedded Bismillah prefix split off verse 1,
  /// since it is rendered as its own centered line.
  String _displayArabic(QuranVerse verse) {
    final bismillah = _bismillah;
    if (_showsBismillah &&
        bismillah != null &&
        verse.arabic.startsWith(bismillah)) {
      final stripped = verse.arabic.substring(bismillah.length).trimLeft();
      if (stripped.isNotEmpty) return stripped;
    }
    return verse.arabic;
  }

  Future<void> _openSurah(int surah, {required bool atEnd}) async {
    setState(() => _loading = true);
    try {
      final content = await QuranApiService.instance.fetchSurah(surah, lang: quranLang(context));
      if (!mounted) return;
      setState(() {
        _content = content;
        _index = atEnd ? content.verses.length - 1 : 0;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _previous() {
    if (_index > 0) {
      setState(() => _index -= 1);
    } else {
      _openSurah(_content.meta.number - 1, atEnd: true);
    }
  }

  void _next() {
    if (_index < _content.verses.length - 1) {
      setState(() => _index += 1);
      return;
    }
    // Finished the surah: celebrate, then move to the next one.
    setState(() => _celebrating = true);
    _confetti.play();
    Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      setState(() => _celebrating = false);
      _openSurah(_content.meta.number + 1, atEnd: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final meta = _content.meta;
    final verse = _content.verses[_index];
    final quranFont = watchQuranFont(context);
    final isQuranStart = meta.number == 1 && _index == 0;
    final isQuranEnd =
        meta.number == _lastSurah && _index == _content.verses.length - 1;

    // Reaching the very last verse of the Quran: celebrate, stay put.
    if (isQuranEnd && !_quranEndCelebrated) {
      _quranEndCelebrated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _confetti.play());
    }

    return Dialog(
      backgroundColor: AppColors.textPrimary,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.surface, AppColors.gold],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            surahTitle(meta, quranLang(context)),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${qc(context, 'verse')} ${verse.numberInSurah} / ${meta.verseCount}',
                            style: TextStyle(
                              color: AppColors.textPrimary.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: AppColors.textPrimary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_showsBismillah) ...[
                        Text(
                          _bismillah!,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: quranTextStyle(
                            quranFont,
                            TextStyle(
                              fontSize: 22,
                              height: 1.8,
                              color: AppColors.surface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        _displayArabic(verse),
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: quranTextStyle(
                          quranFont,
                          TextStyle(
                            fontSize: 24,
                            height: 1.9,
                            color: AppColors.surface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (verse.transliteration.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          verse.transliteration,
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                            color: Colors.black.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        verse.translation,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: AppColors.surface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: Row(
                  children: [
                    if (!isQuranStart)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              _celebrating || _loading ? null : _previous,
                          icon: const Icon(Icons.arrow_back),
                          label: Text(qc(context, 'previous')),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.surface,
                            side: BorderSide(color: AppColors.gold),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    if (!isQuranStart && !isQuranEnd) const SizedBox(width: 12),
                    if (!isQuranEnd)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _celebrating || _loading ? null : _next,
                          icon: const Icon(Icons.arrow_forward),
                          label: Text(qc(context, 'next')),
                          iconAlignment: IconAlignment.end,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 60,
            maxBlastForce: 32,
            minBlastForce: 12,
            emissionFrequency: 0.06,
            gravity: 0.25,
            colors: [
              AppColors.gold,
              AppColors.goldLight,
              AppColors.gold,
              AppColors.surface,
              Colors.white,
            ],
          ),
        ],
      ),
    );
  }
}

class _LoadErrorView extends StatelessWidget {
  final VoidCallback onRetry;

  const _LoadErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_outlined,
              size: 44,
              color: AppColors.gold,
            ),
            const SizedBox(height: 16),
            Text(
              qc(context, 'loadError'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onRetry,
              child: Text(qc(context, 'retry')),
            ),
          ],
        ),
      ),
    );
  }
}
