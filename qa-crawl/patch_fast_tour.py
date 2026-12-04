import io

ROOT = r'c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\lib'


def load(rel):
    return io.open(ROOT + '\\' + rel, encoding='utf-8').read()


def save(rel, s):
    io.open(ROOT + '\\' + rel, 'w', encoding='utf-8', newline='').write(s)


def rep(s, a, b, n=1):
    assert s.count(a) == n, (a[:60], s.count(a))
    return s.replace(a, b)


# ── tour_film.dart ──
p = r'features\tour\tour_film.dart'
s = load(p)
start = s.index('    const short = Duration(milliseconds: 2600);')
end = s.index('    } catch (_) {}\n    if (!_alive) return;')
run = r'''    const beat = Duration(milliseconds: 1500);
    const page = Duration(milliseconds: 1500);
    const tab = Duration(milliseconds: 1150);
    try {
      final lang = ref.read(courseLangProvider);
      final part = ref.read(authProvider).hasAccess
          ? 1
          : AppConstants.kFreePartNumber;
      // Load the Seerah part now, so its pages open already filled in.
      _warm(part);

      // ── Salah ──
      await _chapter(
        Icons.mosque_rounded,
        'Salah',
        'Prayer times, alerts, and Qibla.',
      );
      await _spot(
        AppTourTargets.prayers,
        'Alerts',
        'Tap a symbol to choose that prayer\'s alert.',
        '/salah',
        const Duration(milliseconds: 2100),
        trailing: true,
      );
      await _show(const TourPrayerReel(), const [
        TourCue(
          Duration.zero,
          'Full screen, adhan',
          'Each prayer can call you like this.',
        ),
      ]);
      const qibla = 'Find the direction of the Kaaba.';
      await _spot(
        AppTourTargets.qibla,
        'Qibla',
        qibla,
        '/salah',
        const Duration(milliseconds: 1100),
      );
      await _show(const QiblaScreen(), const [
        TourCue(Duration.zero, 'Qibla', qibla),
      ], hold: page);

      // ── Quran ──
      await _chapter(
        Icons.auto_stories_rounded,
        'Quran',
        'Read, count, and keep a daily goal.',
      );
      await _spot(
        AppTourTargets.quranGoal,
        'Daily goal',
        'Set how many verses to read each day.',
        '/quran',
        beat,
      );
      await _show(const FullQuranScreen(), const [
        TourCue(
          Duration.zero,
          'Full Quran',
          'Every surah and juz, right where you left off.',
        ),
      ], hold: page);
      await _show(const SurahReaderScreen(surahNumber: 1, glance: true), const [
        TourCue(
          Duration.zero,
          'Tap the verse number',
          'That counts the verse and its hasanat.',
        ),
        TourCue(
          Duration(milliseconds: 2100),
          'Side by side',
          'Arabic beside the meaning.',
        ),
      ]);

      // ── Du'a ──
      await _chapter(
        Icons.volunteer_activism_rounded,
        'Du\'a',
        'Search, loved ones, and daily dhikr.',
      );
      await _spot(
        AppTourTargets.duaSearch,
        'Search',
        'Find a du\'a by a word, such as forgiveness.',
        '/dua',
        const Duration(milliseconds: 1300),
      );
      await _spot(
        AppTourTargets.duaLoved,
        'For loved ones',
        'Get a reminder to make du\'a for them.',
        '/dua',
        const Duration(milliseconds: 1300),
      );
      await _show(const TourDuaReel(), const [
        TourCue(
          Duration.zero,
          'My own words',
          'Their name, and your own du\'a.',
        ),
        TourCue(
          Duration(milliseconds: 1400),
          'Suggested duas',
          'Or read a du\'a written for them.',
        ),
      ]);
      const cards = 'Arabic, a Latin line, the meaning, and the source.';
      await _spot(
        AppTourTargets.duaLibrary,
        'Duas and dhikr',
        cards,
        '/dua',
        const Duration(milliseconds: 1200),
      );
      await _show(const DuaEntryDetailScreen(entries: [beforeEating]), const [
        TourCue(Duration.zero, 'Duas and dhikr', cards),
      ], hold: page);

      // ── Seerah ──
      await _chapter(
        Icons.menu_book_rounded,
        t(lang, 'navSeerah'),
        'The life of the Prophet ﷺ in 100 parts.',
      );
      await _show(PartScreen(partNumber: part), const [
        TourCue(
          Duration.zero,
          'Lessons',
          'Each part has a video, audio, reading, visuals, flashcards, and a quiz.',
        ),
      ], hold: page);
      await _tab(
        t(lang, 'watch'),
        'The lesson as a video.',
        VideoTab(partNumber: part),
        tab,
      );
      final audio = (await _partAssets(part))?.audioUrl;
      if (audio != null && audio.isNotEmpty) {
        await _tab(
          t(lang, 'listen'),
          'The same lesson as audio, for the car or a walk.',
          AudioTab(
            audioUrl: audio,
            partNumber: part,
            partTitle: PARTS
                .firstWhere(
                  (p) => p.partNumber == part,
                  orElse: () => PARTS.first,
                )
                .localizedTitle(lang),
          ),
          tab,
        );
      } else {
        _done++;
      }
      await _tab(
        t(lang, 'visuals'),
        'Slides, infographics, and a mind map of the part.',
        VisualsTab(partNumber: part),
        tab,
      );
      await _tab(
        t(lang, 'briefing'),
        'The story of the part, written out in full.',
        ReadTab(partNumber: part, initialSection: 0),
        tab,
      );
      await _tab(
        t(lang, 'keyFacts'),
        'The main points, one line each.',
        ReadTab(partNumber: part, initialSection: 1),
        tab,
      );
      await _tab(
        t(lang, 'flashcards'),
        'A question on the front. Tap the card for the answer.',
        FlashcardsTab(partNumber: part),
        tab,
      );
      await _tab(
        t(lang, 'quiz'),
        'Check what you remember. A passed quiz counts in your progress.',
        QuizTab(partNumber: part),
        tab,
      );
      await _show(const ReferenceScreen(), const [
        TourCue(
          Duration.zero,
          'References',
          'Family, timeline, battles, places, and tribes.',
        ),
      ], hold: tab);
      await _show(const ProgressScreen(), const [
        TourCue(
          Duration.zero,
          'Progress',
          'See what you have studied and passed.',
        ),
      ], hold: tab);
      await _show(const ResourcesScreen(), const [
        TourCue(
          Duration.zero,
          'Resources',
          'Every study material, gathered by type.',
        ),
      ], hold: tab);

      // ── Account ──
      _section = t(lang, 'account');
      await _spot(
        AppTourTargets.navBar,
        t(lang, 'account'),
        'Replay this tour here anytime.',
        '/account',
        beat,
        tab: 4,
      );
'''
s = s[:start] + run + s[end:]

s = rep(s, '''    if (!_alive) return;
    setState(() => _note = null);
    context.go('/salah');''', '''    if (!_alive) return;
    context.go('/salah');
    setState(() {
      _note = null;
      _cover = false;
    });''')

s = rep(s, '  static const _stops = 26;', '  static const _stops = 24;')
s = rep(s, '''  int? _spotTab;
''', '''  int? _spotTab;
  var _spotTrailing = false;

  /// A plain backdrop under the full screens, so one screen fades into the
  /// next without the tab page flashing between them.
  var _cover = false;
''')

# chapter
s = rep(s, '''    setState(() {
      _section = title;
      _note = null;
    });
    await nav.push<void>(
      GlanceRoute<void>(
        builder: (_) => TourHold(
          hold: const Duration(milliseconds: 3200),''', '''    setState(() {
      _section = title;
      _note = null;
      _cover = true;
    });
    await nav.push<void>(
      FilmRoute<void>(
        builder: (_) => TourHold(
          hold: const Duration(milliseconds: 1500),''')

# spot
s = rep(s, '''    Duration hold, {
    int? tab,
  }) async {
    if (!_alive) return;
    if (GoRouterState.of(context).uri.path != route) context.go(route);
    // Let the route land before measuring, so the ring is not drawn on
    // the page we just left.
    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!_alive) return;
    setState(() {
      _spotKey = key;
      _spotTab = tab;''', '''    Duration hold, {
    int? tab,
    bool trailing = false,
  }) async {
    if (!_alive) return;
    if (GoRouterState.of(context).uri.path != route) {
      context.go(route);
      // Let the route land before measuring, so the ring is not drawn on
      // the page we just left.
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    if (!_alive) return;
    setState(() {
      _cover = false;
      _spotKey = key;
      _spotTab = tab;
      _spotTrailing = trailing;''')
s = rep(s, '''        alignment: 0.5,
        duration: const Duration(milliseconds: 350),''', '''        alignment: 0.5,
        duration: const Duration(milliseconds: 220),''')

# show
s = rep(s, '''    setState(() => _note = null);
    final section = _section;
    final progress = _progress;
    await nav.push<void>(
      GlanceRoute<void>(''', '''    setState(() {
      _note = null;
      _cover = true;
    });
    final section = _section;
    final progress = _progress;
    await nav.push<void>(
      FilmRoute<void>(''')

s = rep(s, '''  Future<void> _tab(String title, String body, Widget child) {''',
        '''  /// Starts loading everything the Seerah stops show.
  void _warm(int part) {
    for (final load in <Future<Object?> Function()>[
      () => ref.read(partAssetsProvider(part).future),
      () => ref.read(partContentProvider(part).future),
      () => ref.read(flashcardSetProvider(part).future),
      () => ref.read(quizProvider(part).future),
    ]) {
      try {
        unawaited(load().catchError((Object _) => null));
      } catch (_) {}
    }
  }

  Future<void> _tab(String title, String body, Widget child, Duration hold) {''')
s = rep(s, '''      hold: const Duration(milliseconds: 3800),
    );''', '''      hold: hold,
    );''')
s = rep(s, '''      // Load the part's media now, so its tiles are ready when it opens.
      unawaited(_partAssets(part));
''', '') if "unawaited(_partAssets(part));" in s else s

# trailing slice
s = rep(s, '''    final tab = _spotTab;
    if (tab != null) {''', '''    if (_spotTrailing) {
      // Only the column of alert symbols at the end of each row.
      final rtl = Directionality.of(context) == TextDirection.rtl;
      raw = rtl
          ? Rect.fromLTRB(raw.left + 8, raw.top, raw.left + 54, raw.bottom)
          : Rect.fromLTRB(raw.right - 54, raw.top, raw.right - 8, raw.bottom);
    }
    final tab = _spotTab;
    if (tab != null) {''')

# build: cover + no-note
s = rep(s, '''    if (note == null) {
      return const PopScope(
        canPop: false,
        child: ModalBarrier(dismissible: false, color: Colors.transparent),
      );
    }''', '''    if (note == null) {
      return PopScope(
        canPop: false,
        child: Stack(
          children: [
            const Positioned.fill(
              child: ModalBarrier(
                dismissible: false,
                color: Colors.transparent,
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _cover ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: ColoredBox(color: AppColors.background),
                ),
              ),
            ),
          ],
        ),
      );
    }''')
s = rep(s, '''                      tween: RectTween(end: hole),
                      duration: const Duration(milliseconds: 450),''', '''                      tween: RectTween(end: hole),
                      duration: const Duration(milliseconds: 320),''')

# chapter animation speed
s = rep(s, '''                    duration: 520.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 300.ms),''', '''                    duration: 380.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 220.ms),''')
s = rep(s, '''                  .animate(delay: 220.ms)
                  .fadeIn(duration: 360.ms)''', '''                  .animate(delay: 120.ms)
                  .fadeIn(duration: 260.ms)''')
s = rep(s, '''                  .animate(delay: 480.ms)
                  .fadeIn(duration: 420.ms)''', '''                  .animate(delay: 260.ms)
                  .fadeIn(duration: 280.ms)''')

# caption animation speed
s = rep(s, '''                .fadeIn(duration: 320.ms)
                .slideY(begin: 0.18, end: 0, curve: Curves.easeOutCubic),''', '''                .fadeIn(duration: 220.ms)
                .slideY(
                  begin: 0.18,
                  end: 0,
                  duration: 260.ms,
                  curve: Curves.easeOutCubic,
                ),''')
s = rep(s, '''    ).animate().fadeIn(duration: 260.ms).slideY(
      begin: 0.25,
      end: 0,
      duration: 380.ms,''', '''    ).animate().fadeIn(duration: 200.ms).slideY(
      begin: 0.25,
      end: 0,
      duration: 280.ms,''')

s = rep(s, '''/// What the caption says at one moment of the tour.''', '''/// A full screen of the tour. It fades in and out, so the stops run
/// together like one clip.
class FilmRoute<T> extends PageRouteBuilder<T> {
  FilmRoute({required WidgetBuilder builder})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              ),
              child: child,
            ),
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        opaque: true,
      );
}

/// What the caption says at one moment of the tour.''')
save(p, s)

# ── tour_glances.dart ──
p = r'features\tour\tour_glances.dart'
s = load(p)
s = rep(s, 'static const _hold = Duration(milliseconds: 750);',
        'static const _hold = Duration(milliseconds: 430);')
s = rep(s, '''    _timer = Timer(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      setState(() => _suggested = true);
      _timer = Timer(const Duration(milliseconds: 3000), () {''', '''    _timer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() => _suggested = true);
      _timer = Timer(const Duration(milliseconds: 1700), () {''')
save(p, s)

# ── surah_reader_screen.dart ──
p = r'features\salah\screens\surah_reader_screen.dart'
s = load(p)
s = rep(s, '''  /// Up and down, then the meaning beside the Arabic, then the celebration.
  Future<void> _runGlance() async {
    await Future<void>.delayed(const Duration(milliseconds: 3400));
    if (!mounted) return;
    setState(() => _sideBySide = true);
    await Future<void>.delayed(const Duration(milliseconds: 4200));
    if (!mounted) return;
    _confetti.play();
    await Future<void>.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;''', '''  /// The first verse number is tapped and counted, then the meaning moves
  /// beside the Arabic, then the celebration. Nothing is saved.
  Future<void> _runGlance() async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() => _readThisSession.add(1));
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() => _sideBySide = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    _confetti.play();
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;''')
s = rep(s, '''        color: counted ? AppColors.gold : AppColors.surface,
        border: Border.all(color: AppColors.gold, width: 1),
      ),''', '''        color: counted ? AppColors.gold : AppColors.surface,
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
      ),''')
save(p, s)
print('ok')
