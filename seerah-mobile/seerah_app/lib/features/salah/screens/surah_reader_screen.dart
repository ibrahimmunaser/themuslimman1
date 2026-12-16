import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prayer_settings.dart';
import '../models/quran_models.dart';
import '../services/quran_api_service.dart';
import '../services/quran_progress_service.dart';
import '../services/tafsir_service.dart';
import '../utils/juz_progress.dart';
import '../utils/quran_fonts.dart';
import '../utils/quran_l10n.dart';
import '../widgets/go_to_ayah_dialog.dart';
import '../../../core/theme/app_colors.dart';

/// Opens the verse reader above the tab bar. Previous, I'm Done, and Next
/// are the only bar at the bottom. The header back arrow returns to the
/// screen that opened it.
Future<void> openSurahReader(BuildContext context, SurahReaderScreen reader) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(builder: (_) => reader),
  );
}

/// Reads one surah: Arabic, English translation and transliteration per
/// verse, with audio, bookmarks, favorites and tafsir.
///
/// Two modes: a scrolling list of all verses, and a verse-by-verse
/// card mode with forward/back buttons (PageView). Verse-by-verse mode
/// continues across surah boundaries: Next on a surah's last verse plays
/// a short confetti celebration and moves to the next surah's first
/// verse; Previous on verse 1 moves to the previous surah's last verse.
class SurahReaderScreen extends StatefulWidget {
  final int surahNumber;
  final int initialVerse;

  /// Tour playback. Nothing is saved or counted. With [glanceVerseByVerse]
  /// it shows one verse and then the next. Otherwise it shows the stacked
  /// layout, then side by side, then the celebration, and closes itself.
  final bool glance;

  /// A separate reading. Nothing is counted toward the daily Quran: no
  /// hasanat, goal, streak, or saved place. Bookmarks and notes still save.
  final bool practice;

  /// Tour only. One verse on screen, then Next moves to the following verse.
  final bool glanceVerseByVerse;

  /// When set, this surah is shown instead of loading it from the network.
  /// Widget tests use it to jump through a long surah.
  final SurahContent? initialContent;

  /// When set, the reader uses these sizes instead of the saved ones.
  /// Widget tests use it to check the largest text still fits.
  final QuranReadingMetrics? readingMetrics;

  /// Opens on the verse-by-verse card, even when the reader last used the
  /// scrolling list. A jump to one ayah uses this.
  final bool verseByVerse;

  const SurahReaderScreen({
    super.key,
    required this.surahNumber,
    this.initialVerse = 1,
    this.glance = false,
    this.practice = false,
    this.glanceVerseByVerse = false,
    this.initialContent,
    this.readingMetrics,
    this.verseByVerse = false,
  });

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  static const int _lastSurah = 114;

  final _progress = QuranProgressService.instance;
  final _player = AudioPlayer();
  final Stopwatch _sessionWatch = Stopwatch()..start();
  final ConfettiController _confetti = ConfettiController(
    duration: const Duration(milliseconds: 1600),
  );

  /// Surah currently shown; changes as verse-by-verse mode crosses
  /// surah boundaries.
  late int _surahNumber;

  Future<SurahContent>? _future;
  PageController? _pageController;
  int _currentPage = 0;

  /// Resolved content for [_future], kept in sync so the audio-completion
  /// listener (which runs outside of build) can look up "the next verse"
  /// without re-awaiting the future itself.
  SurahContent? _loadedContent;

  /// Meaning beside the Arabic, instead of stacked under it.
  bool _sideBySide = false;

  /// Verse-by-verse cards with Next and Previous. This is the way a surah
  /// opens unless the reader has chosen the scrolling list.
  bool _swipeMode = true;

  /// True while a verse's tafsir sheet is open. The book button turns gold.
  bool _tafsirOpen = false;

  /// Saved Arabic and translation sizes. Set at the start of [build] so
  /// the lazy verse list can read it without calling Provider there.
  QuranReadingMetrics _metrics = const QuranReadingMetrics();

  /// App language for this frame, so the translation keeps its own direction.
  String _readingLang = 'en';

  static const _layoutKey = 'quran_verse_layout_side_by_side';
  static const _swipeKey = 'quran_reader_verse_by_verse';

  /// True while verses are being played back-to-back (either "Play Surah"
  /// or a chain started from a single verse tap continuing automatically).
  /// When true, finishing one verse's audio smoothly starts the next.
  bool _continuousPlayback = false;

  /// Replay the verse that just finished instead of moving on.
  bool _repeatVerse = false;

  /// "$surah:$verse" notes written on this device.
  Map<String, String> _notes = {};

  /// Blocks the nav buttons while the confetti celebration runs.
  bool _celebrating = false;

  /// The An-Nas finish celebration only fires once per visit.
  bool _quranEndCelebrated = false;

  /// Uthmani Bismillah (from the API) used to display it separately
  /// instead of glued to verse 1.
  String? _bismillah;

  /// Up-and-down marks for this chapter (numberInSurah).
  final Set<int> _readThisSession = {};

  /// Verses already sent for hasanat during this visit, so swipe mode
  /// does not ask again and does not turn on an up-and-down mark.
  final Set<int> _hasanatRequested = {};

  /// "$surah:$verse:$lang" keys already handed to [_prefetchUpcomingTafsir],
  /// so repeated rebuilds of the same verse (e.g. scroll-mode's
  /// per-item postFrameCallback) don't keep re-kicking off the same
  /// lookups. TafsirService/TafsirTranslator already cache in memory and on
  /// disk too, but this avoids the redundant calls entirely.
  final Set<String> _tafsirPrefetched = {};
  final Set<int> _bookmarked = {};
  final Set<int> _favorited = {};

  int? _playingVerse;

  /// Verse just jumped to. Its card stays lit for a moment so it is easy
  /// to find, then the light goes out.
  int? _highlightVerse;
  Timer? _highlightTimer;

  /// Scroll-mode list. [ItemScrollController.jumpTo] reaches a verse that
  /// has not been built yet.
  final ItemScrollController _itemScroll = ItemScrollController();

  int _dailyGoal = 10;
  int _readToday = 0;
  bool _goalCelebrated = false;

  @override
  void initState() {
    super.initState();
    _surahNumber = widget.surahNumber;
    if (widget.glance) {
      _swipeMode = widget.glanceVerseByVerse;
    } else if (widget.verseByVerse) {
      _swipeMode = true;
    }
    _currentPage = (widget.initialVerse - 1).clamp(0, 9999);
    final ready = widget.initialContent;
    _setFuture(
      ready != null
          ? Future.value(ready)
          : QuranApiService.instance.fetchSurah(
              _surahNumber,
              lang: quranLang(context),
            ),
    );
    if (widget.initialContent == null) _loadBismillah();
    if (widget.glance) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runGlance());
    } else {
      _loadState();
      _loadNotes();
      _loadLayout();
      _loadSwipeMode();
    }
    _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      final finished = _playingVerse;
      setState(() => _playingVerse = null);
      if (finished == null) return;
      if (_repeatVerse) {
        final content = _loadedContent;
        QuranVerse? verse;
        for (final candidate in content?.verses ?? const <QuranVerse>[]) {
          if (candidate.numberInSurah == finished) {
            verse = candidate;
            break;
          }
        }
        if (verse != null) {
          unawaited(_playVerseAudio(verse, continuous: false));
        }
        return;
      }
      if (_continuousPlayback) {
        unawaited(_playNextInSequence(finished));
      }
    });
  }

  /// Assigns [_future] and keeps [_loadedContent] in sync once it
  /// resolves, so audio autoplay always has the current verse list handy.
  void _setFuture(Future<SurahContent> future) {
    _future = future;
    _loadedContent = null;
    future.then(
      (content) {
        if (!mounted) return;
        setState(() => _loadedContent = content);
        if (_swipeMode && content.verses.isNotEmpty) {
          final index = _currentPage.clamp(0, content.verses.length - 1);
          unawaited(_onVerseSeen(content, content.verses[index]));
        }
      },
      onError: (Object _) {
        // A failed load is shown by the FutureBuilder's error view with a Retry
        // button. Without a handler here the same error also surfaced as an
        // unhandled async error (and a crash report) on every offline open.
      },
    );
  }

  Future<void> _loadBismillah() async {
    try {
      final bismillah = await QuranApiService.instance.fetchBismillah();
      if (mounted) setState(() => _bismillah = bismillah);
    } catch (_) {
      // Offline with no cache: verse 1 keeps its embedded Bismillah.
    }
  }

  /// True when this surah shows a separate Bismillah line (all except
  /// Al-Fatihah, where it IS verse 1, and At-Tawbah, which has none).
  bool get _showsBismillah =>
      _surahNumber != 1 && _surahNumber != 9 && _bismillah != null;

  /// Verse text with the embedded Bismillah prefix split off verse 1,
  /// since it is rendered as its own centered line.
  String _displayArabic(QuranVerse verse) {
    final bismillah = _bismillah;
    if (verse.numberInSurah == 1 &&
        _showsBismillah &&
        bismillah != null &&
        verse.arabic.startsWith(bismillah)) {
      final stripped = verse.arabic.substring(bismillah.length).trimLeft();
      if (stripped.isNotEmpty) return stripped;
    }
    return verse.arabic;
  }

  Widget _buildBismillahLine(QuranFontOption quranFont) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        _bismillah!,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: quranTextStyle(
          quranFont,
          TextStyle(
            fontSize: _metrics.arabic(24),
            height: 1.8,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Future<void> _loadState() async {
    _dailyGoal = await _progress.getDailyGoal();
    final todayStats = await _progress.statsFor(QuranStatsPeriod.today);
    _readToday = todayStats.versesRead;
    _goalCelebrated = _readToday >= _dailyGoal;
    final bookmarks = await _progress.getBookmarks();
    final favorites = await _progress.getFavorites();
    final selected = await _progress.selectedVerses(
      QuranSelectionSurface.scroll,
    );
    final selectedHere = <int>[
      for (final key in selected)
        if (key.startsWith('$_surahNumber:'))
          int.tryParse(key.split(':').last) ?? -1,
    ].where((verse) => verse > 0);
    if (!mounted) return;
    setState(() {
      _readThisSession
        ..clear()
        ..addAll(selectedHere);
      _bookmarked
        ..clear()
        ..addAll(
          bookmarks.where((b) => b.surah == _surahNumber).map((b) => b.verse),
        );
      _favorited
        ..clear()
        ..addAll(
          favorites.where((f) => f.surah == _surahNumber).map((f) => f.verse),
        );
    });
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _player.dispose();
    _pageController?.dispose();
    _confetti.dispose();
    _sessionWatch.stop();
    // A tour glance, and a separate reading, must not add reading time.
    if (!widget.glance && !widget.practice) {
      _progress.addReadingSession(_sessionWatch.elapsed);
    }
    super.dispose();
  }

  Future<void> _loadLayout() async {
    final prefs = await SharedPreferences.getInstance();
    final side = prefs.getBool(_layoutKey) ?? false;
    if (!mounted || widget.glance) return;
    setState(() => _sideBySide = side);
  }

  Future<void> _loadSwipeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final swipe = prefs.getBool(_swipeKey) ?? true;
    if (!mounted || widget.glance || widget.verseByVerse) return;
    setState(() => _swipeMode = swipe);
  }

  Future<void> _toggleSwipeMode() async {
    final next = !_swipeMode;
    setState(() {
      _swipeMode = next;
      // Vertical reading opens with the commentary closed.
      if (!next) _tafsirOpen = false;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_swipeKey, next);
  }

  Future<void> _toggleLayout() async {
    final next = !_sideBySide;
    setState(() => _sideBySide = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_layoutKey, next);
  }

  /// Set once the tour has pressed Next, so the button stops glowing.
  var _glanceAdvanced = false;

  /// The first verse number is tapped and counted, then the meaning moves
  /// beside the Arabic, then the celebration. In verse-by-verse playback,
  /// Next moves from verse 1 to verse 2. Nothing is saved.
  Future<void> _runGlance() async {
    if (widget.glanceVerseByVerse) {
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      setState(() => _glanceAdvanced = true);
      _goToPage(1);
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route?.isCurrent ?? false) Navigator.of(context).pop();
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() => _readThisSession.add(1));
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _sideBySide = true);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    _confetti.play();
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route?.isCurrent ?? false) Navigator.of(context).pop();
  }

  /// Quietly warms the tafsir cache for the verse just shown plus the next
  /// couple, in the background, so that by the time the reader actually
  /// taps "Tafsir" — usually a verse or two after they started reading it —
  /// the lookup (network call, or for German/Malay/Swahili, on-device
  /// translation) has often already finished. Never surfaces errors or
  /// blocks the UI; a failed/slow prefetch just means the normal on-tap
  /// lookup happens as before.
  void _prefetchUpcomingTafsir(SurahContent content, QuranVerse verse) {
    final lang = quranLang(context);
    final startIndex = content.verses.indexWhere(
      (v) => v.numberInSurah == verse.numberInSurah,
    );
    if (startIndex < 0) return;
    for (
      var i = startIndex;
      i < startIndex + 3 && i < content.verses.length;
      i++
    ) {
      final v = content.verses[i];
      final key = '$_surahNumber:${v.numberInSurah}:$lang';
      if (!_tafsirPrefetched.add(key)) continue;
      unawaited(
        TafsirService.instance.getTafsir(_surahNumber, v.numberInSurah, lang),
      );
    }
  }

  /// Verse-by-verse mode: landing on a verse counts its hasanat.
  /// The mark buttons on the other two pages are left alone.
  Future<void> _onVerseSeen(SurahContent content, QuranVerse verse) async {
    _prefetchUpcomingTafsir(content, verse);
    await _recordVerseRead(content, verse);
  }

  /// Records a verse as read (hasanat, last-read position, recents, daily
  /// goal, surah-finished). In scroll mode this only runs when the reader
  /// taps the verse number; in swipe mode it runs automatically for the
  /// verse currently shown (see [_onVerseSeen]).
  Future<void> _recordVerseRead(
    SurahContent content,
    QuranVerse verse, {
    bool rememberScrollMark = false,
  }) async {
    // Called un-awaited from audio-sequence callbacks that can resolve after
    // the reader was closed; setState on an unmounted State throws
    // "Null check operator used on a null value" (Sentry SEERAH-MOBILE-4).
    // A separate reading leaves the daily Quran where it was.
    if (!mounted || widget.glance || widget.practice) return;
    if (rememberScrollMark && !_readThisSession.contains(verse.numberInSurah)) {
      setState(() => _readThisSession.add(verse.numberInSurah));
      unawaited(
        _progress.selectVerse(
          surface: QuranSelectionSurface.scroll,
          surah: _surahNumber,
          verse: verse.numberInSurah,
        ),
      );
    }
    if (!_hasanatRequested.add(verse.numberInSurah)) return;

    final position = QuranPosition(
      surah: _surahNumber,
      verse: verse.numberInSurah,
      surahName: surahTitle(content.meta, quranLang(context)),
    );
    unawaited(_progress.setLastRead(position));
    unawaited(_progress.addRecent(position));

    final counted = await _progress.recordVerseRead(
      surah: _surahNumber,
      verse: verse.numberInSurah,
      arabicText: verse.arabic,
      page: verse.page,
    );
    if (counted) {
      _readToday += 1;
      if (_readToday >= _dailyGoal && !_goalCelebrated && mounted) {
        _goalCelebrated = true;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(qc(context, 'goalReached'))));
      }
    }
    if (verse.numberInSurah == content.meta.verseCount) {
      unawaited(_progress.markSurahFinished(_surahNumber));
    }
  }

  /// Tapping a verse's play button starts listening from there and
  /// autoplays smoothly into the following ayat (so playing any verse
  /// doubles as "listen to the rest of the surah from here"). Tapping the
  /// button again while that verse is playing stops playback entirely
  /// rather than just skipping ahead.
  Future<void> _toggleAudio(QuranVerse verse) async {
    if (_playingVerse == verse.numberInSurah) {
      await _player.stop();
      setState(() {
        _playingVerse = null;
        _continuousPlayback = false;
      });
      return;
    }
    await _playVerseAudio(verse, continuous: !_repeatVerse);
  }

  Future<void> _playVerseAudio(
    QuranVerse verse, {
    required bool continuous,
  }) async {
    if (!mounted) return;
    setState(() {
      _playingVerse = verse.numberInSurah;
      _continuousPlayback = continuous;
    });
    try {
      await _player.stop();
      if (!mounted) return;
      await _player.play(UrlSource(verse.audioUrl));
    } catch (_) {
      if (mounted) setState(() => _playingVerse = null);
    }
  }

  /// Called when a verse finishes while [_continuousPlayback] is on: moves
  /// to the next verse with a short, smooth gap (a clean breath between
  /// ayahs rather than an abrupt instant cut), keeps reading progress in
  /// sync, and — in swipe mode — animates the card to follow the narration.
  /// Reaching the surah's last verse simply stops; it doesn't auto-advance
  /// into the next surah, so "listen to the whole surah" ends cleanly.
  Future<void> _playNextInSequence(int finishedVerseNumber) async {
    final content = _loadedContent;
    if (content == null) {
      if (mounted) setState(() => _continuousPlayback = false);
      return;
    }
    final idx = content.verses.indexWhere(
      (v) => v.numberInSurah == finishedVerseNumber,
    );
    if (idx < 0 || idx + 1 >= content.verses.length) {
      if (mounted) setState(() => _continuousPlayback = false);
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted || !_continuousPlayback) return;
    final next = content.verses[idx + 1];
    await _playVerseAudio(next, continuous: true);
    if (!mounted) return;
    unawaited(_recordVerseRead(content, next));
    if (_swipeMode && mounted) {
      final nextPage = content.verses.indexOf(next);
      final controller = _pageController;
      if (nextPage >= 0 && controller != null && controller.hasClients) {
        setState(() => _currentPage = nextPage);
        unawaited(
          controller.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          ),
        );
      }
    }
  }

  /// "Listen to the whole surah": starts (or stops) continuous playback.
  /// In swipe mode it starts from the verse currently on screen; in scroll
  /// mode it starts from the beginning of the surah.
  Future<void> _toggleSurahPlayback(SurahContent content) async {
    if (_continuousPlayback) {
      await _player.stop();
      setState(() {
        _playingVerse = null;
        _continuousPlayback = false;
      });
      return;
    }
    if (content.verses.isEmpty) return;
    setState(() => _repeatVerse = false);
    final startVerse = _swipeMode
        ? content.verses[_currentPage.clamp(0, content.verses.length - 1)]
        : content.verses.first;
    await _playVerseAudio(startVerse, continuous: true);
    unawaited(_recordVerseRead(content, startVerse));
  }

  Future<void> _loadNotes() async {
    final notes = await _progress.getVerseNotes();
    if (!mounted) return;
    setState(() => _notes = notes);
  }

  void _toggleRepeat() {
    setState(() {
      _repeatVerse = !_repeatVerse;
      if (_repeatVerse) _continuousPlayback = false;
    });
  }

  Future<void> _editNote(QuranVerse verse) async {
    final key = '$_surahNumber:${verse.numberInSurah}';
    final saved = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      builder: (sheetContext) => _VerseNoteSheet(
        initial: _notes[key] ?? '',
        title: qc(context, 'verseNote'),
        hint: qc(context, 'verseNoteHint'),
        cancel: qc(context, 'cancel'),
        save: qc(context, 'save'),
      ),
    );
    if (saved == null || !mounted || widget.glance) return;
    await _progress.setVerseNote(_surahNumber, verse.numberInSurah, saved);
    if (!mounted) return;
    setState(() {
      final trimmed = saved.trim();
      if (trimmed.isEmpty) {
        _notes.remove(key);
      } else {
        _notes[key] = trimmed;
      }
    });
  }

  Future<void> _toggleBookmark(SurahContent content, QuranVerse verse) async {
    final added = await _progress.toggleBookmark(
      QuranPosition(
        surah: _surahNumber,
        verse: verse.numberInSurah,
        surahName: surahTitle(content.meta, quranLang(context)),
      ),
    );
    if (!mounted) return;
    setState(() {
      added
          ? _bookmarked.add(verse.numberInSurah)
          : _bookmarked.remove(verse.numberInSurah);
    });
  }

  Future<void> _toggleFavorite(SurahContent content, QuranVerse verse) async {
    final added = await _progress.toggleFavorite(
      QuranPosition(
        surah: _surahNumber,
        verse: verse.numberInSurah,
        surahName: surahTitle(content.meta, quranLang(context)),
      ),
    );
    if (!mounted) return;
    setState(() {
      added
          ? _favorited.add(verse.numberInSurah)
          : _favorited.remove(verse.numberInSurah);
    });
  }

  /// Five app bar buttons (once a verse is counted) left the title about 100 dp
  /// on a 411 dp phone and cut it. With five buttons on a narrow screen they
  /// use compact spacing so the surah name keeps its room.
  List<Widget> _fitActions(BuildContext context, List<Widget> buttons) {
    final narrow = MediaQuery.sizeOf(context).width < 480;
    if (!narrow || buttons.length < 5) return buttons;
    return [
      IconButtonTheme(
        data: IconButtonThemeData(
          style: IconButton.styleFrom(visualDensity: VisualDensity.compact),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: buttons),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Resolved here (this State's real build) and threaded down through
    // _buildScrollMode/_buildSwipeMode/_buildBismillahLine/_buildVerseCard,
    // since those run from ListView/PageView's lazy itemBuilder — calling
    // context.select from inside them directly trips Provider's "outside
    // of build" assertion.
    final quranFont = watchQuranFont(context);
    _metrics = widget.readingMetrics ?? watchQuranReadingMetrics(context);
    _readingLang = quranLang(context);
    return PopScope(
      canPop: !widget.glance,
      child: FutureBuilder<SurahContent>(
        future: _future,
        builder: (context, snapshot) {
          final content = snapshot.data;
          return Scaffold(
            appBar: AppBar(
              title: Text(
                content != null
                    ? surahTitle(content.meta, quranLang(context))
                    : '${qc(context, 'bySurah')} $_surahNumber',
              ),
              actions: _fitActions(context, [
                if (content != null)
                  IconButton(
                    icon: Icon(
                      _continuousPlayback
                          ? Icons.stop_circle_outlined
                          : Icons.headphones_outlined,
                    ),
                    tooltip: qc(context, 'playSurah'),
                    onPressed: () => _toggleSurahPlayback(content),
                  ),
                IconButton(
                  icon: const Icon(Icons.text_fields),
                  tooltip: qc(context, 'textSizeTitle'),
                  onPressed: widget.glance
                      ? null
                      : () => showQuranFontPicker(context),
                ),
                if (!_swipeMode)
                  IconButton(
                    icon: Icon(
                      _sideBySide
                          ? Icons.view_agenda_outlined
                          : Icons.view_column_outlined,
                    ),
                    tooltip: _sideBySide
                        ? qc(context, 'stackedLayout')
                        : qc(context, 'sideBySideLayout'),
                    onPressed: widget.glance ? null : _toggleLayout,
                  ),
                if (!_swipeMode && _readThisSession.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.deselect),
                    tooltip: qc(context, 'clearChapter'),
                    onPressed: _confirmClearScroll,
                  ),
                IconButton(
                  icon: Icon(
                    _swipeMode ? Icons.view_agenda_outlined : Icons.swipe,
                  ),
                  tooltip: _swipeMode
                      ? qc(context, 'scrollMode')
                      : qc(context, 'verseMode'),
                  onPressed: widget.glance
                      ? null
                      : () => unawaited(_toggleSwipeMode()),
                ),
              ]),
            ),
            body: Stack(
              children: [
                switch (snapshot.connectionState) {
                  ConnectionState.waiting => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  _ when snapshot.hasError || content == null => _ErrorView(
                    onRetry: () => setState(() {
                      _setFuture(
                        QuranApiService.instance.fetchSurah(
                          _surahNumber,
                          lang: quranLang(context),
                        ),
                      );
                    }),
                  ),
                  _ =>
                    _swipeMode
                        ? _buildSwipeMode(content, quranFont)
                        : _buildScrollMode(content, quranFont),
                },
                Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: _confetti,
                    blastDirectionality: BlastDirectionality.explosive,
                    numberOfParticles: 70,
                    maxBlastForce: 34,
                    minBlastForce: 14,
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
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// List index of an ayah. The Bismillah line, when shown, is item 0.
  int _ayahListIndex(int number) => (_showsBismillah ? 1 : 0) + number - 1;

  /// Soft white on a dark page so the Arabic leads the English line.
  /// A light page keeps near-black, which is the same role there.
  Color get _arabicInk =>
      AppColors.isDark ? const Color(0xFFF6F3EC) : const Color(0xFF1C1915);

  /// Go to ayah sits under the app-bar title. The surah name stays in that
  /// bar, so this row does not repeat it.
  Widget _compactChapterBar(SurahContent content) {
    if (widget.glance) return const SizedBox(height: 4);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        key: const ValueKey('go-to-ayah'),
        onPressed: () => _askForAyah(content),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: AppColors.gold,
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Text(
          qc(context, 'goToAyah'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _pinnedHeader(SurahContent content) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: _SurahHeader(
        meta: content.meta,
        onGoToAyah: widget.glance ? null : () => _askForAyah(content),
      ),
    );
  }

  Widget _buildScrollMode(SurahContent content, QuranFontOption quranFont) {
    final bismillah = _showsBismillah;
    return Column(
      children: [
        _pinnedHeader(content),
        Expanded(
          child: ScrollablePositionedList.builder(
            itemScrollController: _itemScroll,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: content.verses.length + (bismillah ? 1 : 0),
            itemBuilder: (context, index) {
              if (bismillah && index == 0) {
                return _buildBismillahLine(quranFont);
              }
              final verse = content.verses[index - (bismillah ? 1 : 0)];
              return _scrollVerse(content, verse, quranFont);
            },
          ),
        ),
      ],
    );
  }

  Widget _scrollVerse(
    SurahContent content,
    QuranVerse verse,
    QuranFontOption quranFont,
  ) {
    // Scroll mode doesn't auto-count hasanat just by scrolling a verse
    // into view — only warm the tafsir cache here. Counting happens
    // when the reader taps the verse number (see _buildVerseCard).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prefetchUpcomingTafsir(content, verse);
    });
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _buildVerseCard(content, verse, quranFont, tapToCount: true),
    );
  }

  Widget _buildSwipeMode(SurahContent content, QuranFontOption quranFont) {
    final lastPage = content.verses.length - 1;
    final page = _currentPage.clamp(0, lastPage);
    _pageController ??= PageController(initialPage: page);
    // Previous/Next cross surah boundaries; they only disappear at the
    // absolute ends of the Quran (Al-Fatihah 1:1 and An-Nas 114:6).
    final isQuranStart = _surahNumber == 1 && page == 0;
    final isQuranEnd = _surahNumber == _lastSurah && page == lastPage;

    // Count the initially shown verse.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onVerseSeen(content, content.verses[page]);
    });

    // Reaching the very last verse of the Quran: celebrate, stay put.
    // A separate reading does not finish the daily Quran, so it stays quiet.
    if (isQuranEnd && !_quranEndCelebrated && !widget.practice) {
      _quranEndCelebrated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _confetti.play());
    }

    final verse = content.verses[page];
    void goBack() {
      if (page > 0) {
        _goToPage(page - 1);
      } else {
        _goToSurah(_surahNumber - 1, page: 1 << 20);
      }
    }

    void goForward() {
      if (widget.glance) return;
      if (page < lastPage) {
        _goToPage(page + 1);
      } else if (widget.practice) {
        // Finishing a surah here does not count, so skip the celebration
        // and open the next surah directly.
        if (_surahNumber < _lastSurah) {
          _goToSurah(_surahNumber + 1, page: 0);
        }
      } else {
        _finishSurahAndAdvance();
      }
    }

    return Column(
      children: [
        _compactChapterBar(content),
        _juzProgressStrip(verse),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: content.verses.length,
            onPageChanged: (newPage) {
              setState(() => _currentPage = newPage);
              _onVerseSeen(content, content.verses[newPage]);
            },
            itemBuilder: (context, index) {
              final shown = content.verses[index];
              final transliteration = shown.transliteration.trim();
              final translation = shown.translation.trim();
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSwipeCard(
                      content,
                      shown,
                      quranFont,
                      onUndo: () {
                        if (index > 0) {
                          _goToPage(index - 1);
                        } else if (_surahNumber > 1) {
                          _goToSurah(_surahNumber - 1, page: 1 << 20);
                        }
                      },
                      keyed: index == page,
                    ),
                    if (translation.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        translation,
                        textDirection: quranTranslationDirection(
                          quranLang(context),
                        ),
                        style: TextStyle(
                          fontSize: _metrics.translation(16),
                          height: 1.45,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                    if (transliteration.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        transliteration,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                          color: AppColors.textReadable,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: widget.glanceVerseByVerse ? 188 : 0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _roundStepButton(
                      key: const ValueKey('verse-previous'),
                      icon: Icons.arrow_back,
                      label: qc(context, 'previous'),
                      filled: false,
                      onPressed: isQuranStart || _celebrating ? null : goBack,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: FilledButton(
                          key: const ValueKey('verse-done'),
                          onPressed: () => Navigator.of(context).pop(),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF1C1C1C),
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                            side: BorderSide(color: AppColors.border),
                          ),
                          child: Text(
                            qc(context, 'imDone'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _roundStepButton(
                      key: const ValueKey('verse-next'),
                      icon: Icons.arrow_forward,
                      label: qc(context, 'next'),
                      filled: true,
                      badge: isQuranEnd || widget.practice
                          ? null
                          : '+${QuranProgressService.hasanatForText(verse.arabic)}',
                      glow: widget.glanceVerseByVerse && !_glanceAdvanced,
                      onPressed: isQuranEnd || _celebrating ? null : goForward,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _juzProgressStrip(QuranVerse verse) {
    final progress = juzProgressFor(
      surah: _surahNumber,
      verse: verse.numberInSurah,
    );
    if (progress == null) return const SizedBox.shrink();
    final fraction = progress.total == 0
        ? 0.0
        : progress.completed / progress.total;
    return Padding(
      key: const ValueKey('verse-juz-progress'),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: AppColors.border,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            qc(context, 'juzReadLine', {
              'n': progress.number,
              'read': progress.completed,
              'total': progress.total,
            }),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textReadable,
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundStepButton({
    required Key key,
    required IconData icon,
    required String label,
    required bool filled,
    required VoidCallback? onPressed,
    String? badge,
    bool glow = false,
  }) {
    final button = SizedBox(
      width: 56,
      height: 56,
      child: filled
          ? FilledButton(
              key: key,
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.onGold,
                shape: const CircleBorder(),
                padding: EdgeInsets.zero,
              ),
              child: Icon(icon),
            )
          : OutlinedButton(
              key: key,
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: BorderSide(color: AppColors.gold.withValues(alpha: 0.4)),
                shape: const CircleBorder(),
                padding: EdgeInsets.zero,
              ),
              child: Icon(icon),
            ),
    );
    return Tooltip(
      message: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 18,
            width: 56,
            child: badge == null
                ? null
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: glow
                  ? [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.85),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: button,
          ),
        ],
      ),
    );
  }

  Widget _buildSwipeCard(
    SurahContent content,
    QuranVerse verse,
    QuranFontOption quranFont, {
    required VoidCallback onUndo,
    required bool keyed,
  }) {
    final meta = content.meta;
    final playing = _playingVerse == verse.numberInSurah;
    final bookmarked = _bookmarked.contains(verse.numberInSurah);
    final favorited = _favorited.contains(verse.numberInSurah);
    final highlighted = _highlightVerse == verse.numberInSurah;
    final noteKey = '$_surahNumber:${verse.numberInSurah}';
    final hasNote = (_notes[noteKey] ?? '').isNotEmpty;
    final isQuranStart = _surahNumber == 1 && verse.numberInSurah == 1;

    return Card(
      key: ValueKey(
        highlighted
            ? 'ayah-highlight-${verse.numberInSurah}'
            : 'ayah-${verse.numberInSurah}',
      ),
      color: highlighted
          ? Color.lerp(AppColors.card, AppColors.gold, 0.35)
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.gold, width: highlighted ? 3 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    playing
                        ? Icons.stop_circle_outlined
                        : Icons.play_circle_outline,
                    color: AppColors.gold,
                  ),
                  tooltip: qc(context, 'play'),
                  onPressed: () => _toggleAudio(verse),
                ),
                IconButton(
                  key: keyed ? const ValueKey('verse-repeat') : null,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.repeat_one,
                    color: _repeatVerse
                        ? AppColors.gold
                        : AppColors.textReadable,
                  ),
                  tooltip: qc(context, 'repeatVerse'),
                  onPressed: _toggleRepeat,
                ),
                Expanded(
                  child: Text(
                    qc(context, 'ayahOfCount', {
                      'n': verse.numberInSurah,
                      'total': meta.verseCount,
                    }),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                InkWell(
                  key: keyed ? const ValueKey('verse-heart') : null,
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _toggleFavorite(content, verse),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          favorited ? Icons.favorite : Icons.favorite_border,
                          size: 22,
                          color: favorited
                              ? const Color(0xFFE25555)
                              : AppColors.gold,
                        ),
                        Text(
                          favorited ? '1' : '0',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textReadable,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    bookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: AppColors.gold,
                  ),
                  tooltip: qc(context, 'bookmark'),
                  onPressed: () => _toggleBookmark(content, verse),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (verse.numberInSurah == 1 && _showsBismillah) ...[
              Text(
                _bismillah!,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: quranTextStyle(
                  quranFont,
                  TextStyle(
                    fontSize: _metrics.arabic(22),
                    height: 1.8,
                    fontWeight: FontWeight.w600,
                    color: _arabicInk,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              _displayArabic(verse),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: quranTextStyle(
                quranFont,
                TextStyle(
                  fontSize: _metrics.arabic(26),
                  height: 1.8,
                  fontWeight: FontWeight.w600,
                  color: _arabicInk,
                ),
              ),
            ),
            Row(
              children: [
                IconButton(
                  key: keyed ? const ValueKey('verse-undo') : null,
                  visualDensity: VisualDensity.compact,
                  tooltip: qc(context, 'undo'),
                  onPressed: isQuranStart || _celebrating ? null : onUndo,
                  icon: Icon(Icons.undo, color: AppColors.textReadable),
                ),
                const Spacer(),
                IconButton(
                  key: keyed ? const ValueKey('verse-note') : null,
                  visualDensity: VisualDensity.compact,
                  tooltip: qc(context, 'verseNote'),
                  onPressed: () => _editNote(verse),
                  icon: Icon(
                    hasNote ? Icons.edit : Icons.edit_outlined,
                    color: hasNote ? AppColors.gold : AppColors.textReadable,
                  ),
                ),
                IconButton(
                  key: keyed ? const ValueKey('verse-tafsir') : null,
                  visualDensity: VisualDensity.compact,
                  tooltip: qc(context, 'tafsir'),
                  onPressed: () => _openTafsir(verse),
                  icon: Icon(
                    Icons.menu_book_outlined,
                    color: _tafsirOpen ? AppColors.gold : AppColors.textReadable,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Opens this verse's tafsir without pushing the verse down the page.
  Future<void> _openTafsir(QuranVerse verse) async {
    if (!mounted) return;
    setState(() => _tafsirOpen = true);
    final total = _loadedContent?.meta.verseCount ?? verse.numberInSurah;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final height = MediaQuery.sizeOf(sheetContext).height * 0.72;
        return SizedBox(
          height: height,
          child: _VerseTafsir(
            surah: _surahNumber,
            verse: verse.numberInSurah,
            verseTotal: total,
          ),
        );
      },
    );
    if (mounted) setState(() => _tafsirOpen = false);
  }

  /// Asks for an ayah number in this surah, then jumps to it.
  Future<void> _askForAyah(SurahContent content) async {
    final picked = await showDialog<int>(
      context: context,
      builder: (dialogContext) =>
          GoToAyahDialog(count: content.meta.verseCount),
    );
    if (picked == null || !mounted) return;
    _jumpToAyah(content, picked);
  }

  /// Moves to [number] in the current surah and lights that ayah briefly.
  /// Scroll mode can reach an ayah that has not been built yet.
  void _jumpToAyah(SurahContent content, int number) {
    _highlightTimer?.cancel();
    setState(() => _highlightVerse = number);
    _highlightTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _highlightVerse = null);
    });
    if (_swipeMode) {
      _goToPage(number - 1);
      return;
    }
    if (!_itemScroll.isAttached) return;
    _itemScroll.jumpTo(index: _ayahListIndex(number), alignment: 0.05);
  }

  void _goToPage(int page) {
    final content = _loadedContent;
    setState(() => _currentPage = page);
    _pageController?.jumpToPage(page);
    if (content != null && page >= 0 && page < content.verses.length) {
      unawaited(_onVerseSeen(content, content.verses[page]));
    }
  }

  /// Switches verse-by-verse mode to another surah. [page] is clamped to
  /// the new surah's verse range, so a huge value means "last verse".
  void _goToSurah(int surah, {required int page}) {
    setState(() {
      _surahNumber = surah;
      _setFuture(
        QuranApiService.instance.fetchSurah(surah, lang: quranLang(context)),
      );
      _pageController?.dispose();
      _pageController = null;
      _currentPage = page;
      _readThisSession.clear();
      _hasanatRequested.clear();
      _highlightVerse = null;
    });
    _loadState();
  }

  /// Hides one up-and-down mark. The hasanat already earned stays.
  Future<void> _deselectScrollVerse(QuranVerse verse) async {
    setState(() => _readThisSession.remove(verse.numberInSurah));
    final removed = await _progress.deselectVerse(
      surface: QuranSelectionSurface.scroll,
      surah: _surahNumber,
      verse: verse.numberInSurah,
    );
    if (!mounted) return;
    if (!removed) {
      setState(() => _readThisSession.add(verse.numberInSurah));
    }
  }

  Future<void> _confirmClearScroll() async {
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
    await _progress.clearSelection(
      surface: QuranSelectionSurface.scroll,
      surah: _surahNumber,
    );
    if (!mounted) return;
    setState(() => _readThisSession.clear());
  }

  /// Confetti celebration for finishing a surah, then on to the next one.
  void _finishSurahAndAdvance() {
    setState(() => _celebrating = true);
    _confetti.play();
    Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      _celebrating = false;
      _goToSurah(_surahNumber + 1, page: 0);
    });
  }

  /// Stacked verse, or the meaning on the left and the Arabic on the right.
  Widget _verseBody(QuranVerse verse, QuranFontOption quranFont) {
    final arabicSize = _sideBySide ? 18.0 : 24.0;
    final arabic = Text(
      _displayArabic(verse),
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      style: quranTextStyle(
        quranFont,
        TextStyle(
          fontSize: _metrics.arabic(arabicSize),
          height: 1.35,
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
    final transliteration = verse.transliteration.isEmpty
        ? null
        : Text(
            verse.transliteration,
            style: TextStyle(
              fontSize: _sideBySide ? 12 : 13,
              fontStyle: FontStyle.italic,
              height: 1.45,
              color: AppColors.textReadable,
            ),
          );
    final meaning = Text(
      verse.translation,
      textDirection: quranTranslationDirection(_readingLang),
      textAlign: TextAlign.start,
      style: TextStyle(
        fontSize: _metrics.translation(_sideBySide ? 13 : 15),
        height: 1.5,
      ),
    );
    final arabicColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        arabic,
        if (transliteration != null) ...[
          const SizedBox(height: 2),
          transliteration,
        ],
      ],
    );
    if (!_sideBySide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [arabicColumn, const SizedBox(height: 4), meaning],
      );
    }
    final readingDirection = Directionality.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Directionality(
              textDirection: readingDirection,
              child: meaning,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: arabicColumn),
        ],
      ),
    );
  }

  Widget _buildVerseCard(
    SurahContent content,
    QuranVerse verse,
    QuranFontOption quranFont, {
    required bool tapToCount,
  }) {
    final playing = _playingVerse == verse.numberInSurah;
    final bookmarked = _bookmarked.contains(verse.numberInSurah);
    final favorited = _favorited.contains(verse.numberInSurah);
    final hasanat = QuranProgressService.hasanatForText(verse.arabic);
    // In scroll mode, hasanat are only counted once the reader taps the
    // verse number below; in swipe mode they're already counted by the
    // time this builds (see _onVerseSeen), so `counted` is always true.
    final counted =
        !tapToCount || _readThisSession.contains(verse.numberInSurah);
    final highlighted = _highlightVerse == verse.numberInSurah;

    final numberBadge = Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: counted ? AppColors.gold : AppColors.surface,
        border: Border.all(color: AppColors.gold, width: 1),
        // In the tour, the first number glows so the eye lands on it.
        boxShadow: widget.glance && verse.numberInSurah == 1
            ? [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.75),
                  blurRadius: 14,
                  spreadRadius: 3,
                ),
              ]
            : null,
      ),
      child: counted && tapToCount
          ? Icon(Icons.check, size: 16, color: AppColors.onGold)
          : Text(
              '${verse.numberInSurah}',
              style: TextStyle(
                // The badge fills with gold once the verse is counted; the
                // number must follow (white on gold was 2.4 : 1).
                color: counted ? AppColors.onGold : AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
    );

    return Card(
      key: ValueKey(
        highlighted
            ? 'ayah-highlight-${verse.numberInSurah}'
            : 'ayah-${verse.numberInSurah}',
      ),
      color: highlighted
          ? Color.lerp(AppColors.card, AppColors.gold, 0.35)
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.gold, width: highlighted ? 3 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                tapToCount
                    ? Tooltip(
                        message: qc(context, 'tapNumberToCount'),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            if (counted) {
                              _deselectScrollVerse(verse);
                            } else {
                              _recordVerseRead(
                                content,
                                verse,
                                rememberScrollMark: true,
                              );
                            }
                          },
                          child: numberBadge,
                        ),
                      )
                    : numberBadge,
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    counted
                        ? qc(context, 'hasanatNote', {'n': hasanat})
                        : qc(context, 'tapNumberToCount'),
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 11,
                      color: counted ? AppColors.gold : AppColors.textReadable,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            _verseBody(verse, quranFont),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    playing
                        ? Icons.stop_circle_outlined
                        : Icons.play_circle_outline,
                    color: AppColors.gold,
                  ),
                  tooltip: qc(context, 'play'),
                  onPressed: () => _toggleAudio(verse),
                ),
                IconButton(
                  icon: Icon(
                    bookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: bookmarked ? AppColors.gold : AppColors.gold,
                  ),
                  tooltip: qc(context, 'bookmark'),
                  onPressed: () => _toggleBookmark(content, verse),
                ),
                IconButton(
                  icon: Icon(
                    favorited ? Icons.favorite : Icons.favorite_border,
                    color: favorited ? AppColors.gold : AppColors.gold,
                  ),
                  tooltip: qc(context, 'favorite'),
                  onPressed: () => _toggleFavorite(content, verse),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    Icons.menu_book_outlined,
                    color: _tafsirOpen
                        ? AppColors.gold
                        : AppColors.textReadable,
                  ),
                  tooltip: qc(context, 'tafsir'),
                  onPressed: () => _openTafsir(verse),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Owns the note field so the controller is released with the sheet,
/// not while the sheet is still animating closed.
class _VerseNoteSheet extends StatefulWidget {
  final String initial;
  final String title;
  final String hint;
  final String cancel;
  final String save;

  const _VerseNoteSheet({
    required this.initial,
    required this.title,
    required this.hint,
    required this.cancel,
    required this.save,
  });

  @override
  State<_VerseNoteSheet> createState() => _VerseNoteSheetState();
}

class _VerseNoteSheetState extends State<_VerseNoteSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 2,
            maxLines: 5,
            decoration: InputDecoration(hintText: widget.hint),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(widget.cancel),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.pop(context, _controller.text),
                child: Text(widget.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  final SurahMeta meta;
  final VoidCallback? onGoToAyah;

  const _SurahHeader({required this.meta, this.onGoToAyah});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      decoration: BoxDecoration(
        gradient: AppColors.bannerGradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            meta.arabicName,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${qc(context, 'versesCount', {'n': meta.verseCount})} \u2022 ${revelationLabel(quranLang(context), meta.revelationType)}',
            style: TextStyle(
              color: AppColors.textPrimary.withValues(alpha: 0.85),
              fontSize: 12,
            ),
          ),
          if (onGoToAyah != null)
            TextButton.icon(
              key: const ValueKey('go-to-ayah'),
              onPressed: onGoToAyah,
              icon: const Icon(Icons.tag, size: 16),
              label: Text(qc(context, 'goToAyah')),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ibn Kathir first, then the other Salafi commentaries this language has.
class _VerseTafsir extends StatefulWidget {
  final int surah;
  final int verse;
  final int verseTotal;

  const _VerseTafsir({
    required this.surah,
    required this.verse,
    required this.verseTotal,
  });

  @override
  State<_VerseTafsir> createState() => _VerseTafsirState();
}

class _VerseTafsirState extends State<_VerseTafsir> {
  List<TafsirEdition> _editions = tafsirEditionsFor('en');
  String _selected = 'ibnKathir';
  String? _lang;
  int? _surah;
  int? _verse;
  Future<String?>? _future;
  Future<({int from, int to})?>? _range;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(quranLang(context));
  }

  @override
  void didUpdateWidget(_VerseTafsir oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(quranLang(context));
  }

  void _sync(String lang) {
    if (_lang == lang && _surah == widget.surah && _verse == widget.verse) {
      return;
    }
    _lang = lang;
    _surah = widget.surah;
    _verse = widget.verse;
    _editions = tafsirEditionsFor(lang);
    if (!_editions.any((edition) => edition.id == _selected)) {
      _selected = _editions.first.id;
    }
    _load(_editions.firstWhere((edition) => edition.id == _selected), lang);
  }

  void _load(TafsirEdition edition, String lang) {
    _future = TafsirService.instance.loadEdition(
      edition,
      widget.surah,
      widget.verse,
      lang,
    );
    _range = TafsirService.instance.passageRange(
      edition,
      widget.surah,
      widget.verse,
      widget.verseTotal,
    );
  }

  void _choose(TafsirEdition edition) {
    if (edition.id == _selected) return;
    setState(() {
      _selected = edition.id;
      _load(edition, quranLang(context));
    });
  }

  @override
  Widget build(BuildContext context) {
    final edition = _editions.firstWhere((item) => item.id == _selected);
    final heading = qc(context, 'ayahOfCount', {
      'n': widget.verse,
      'total': widget.verseTotal,
    });
    final body = FutureBuilder<String?>(
      future: _future,
      builder: (context, snapshot) {
        final waiting = snapshot.connectionState == ConnectionState.waiting;
        final text = snapshot.data;
        final words = waiting
            ? null
            : Text(
                text ?? qc(context, 'tafsirUnavailable'),
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: text == null
                      ? AppColors.textReadable
                      : AppColors.textPrimary,
                ),
              );
        if (waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [words!],
        );
      },
    );
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(
            children: [
              Icon(Icons.menu_book_outlined, color: AppColors.gold, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${qc(context, 'tafsir')} · $heading',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (final item in _editions) ...[
                ChoiceChip(
                  label: Text(qc(context, item.labelKey)),
                  selected: item.id == _selected,
                  onSelected: (_) => _choose(item),
                  selectedColor: AppColors.gold,
                  labelStyle: TextStyle(
                    color: item.id == _selected
                        ? AppColors.onGold
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        if (edition.passage)
          FutureBuilder<({int from, int to})?>(
            future: _range,
            builder: (context, snapshot) {
              final range = snapshot.data;
              if (range == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Text(
                  qc(context, 'tafsirPassageNote', {
                    'name': qc(context, edition.labelKey),
                    'from': range.from,
                    'to': range.to,
                  }),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textReadable,
                  ),
                ),
              );
            },
          ),
        Expanded(child: body),
      ],
    );
    return column;
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_outlined, size: 44, color: AppColors.gold),
            const SizedBox(height: 16),
            Text(
              qc(context, 'loadError'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: Text(qc(context, 'retry'))),
          ],
        ),
      ),
    );
  }
}
