import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../core/constants/app_constants.dart';
import '../../core/data/parts_data.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/part_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_strings.dart';
import '../course/screens/part_screen.dart';
import '../progress/screens/progress_screen.dart';
import '../reference/screens/reference_screen.dart';
import '../resources/screens/resources_screen.dart';
import '../course/widgets/audio_tab.dart';
import '../course/widgets/flashcards_tab.dart';
import '../course/widgets/quiz_tab.dart';
import '../course/widgets/read_tab.dart';
import '../course/widgets/video_tab.dart';
import '../course/widgets/visuals_tab.dart';
import '../dua_library/data/content/daily_life_content.dart';
import '../dua_library/screens/dua_entry_detail_screen.dart';
import '../salah/navigation.dart';
import '../salah/screens/full_quran_screen.dart';
import '../salah/screens/qibla_screen.dart';
import '../salah/screens/surah_reader_screen.dart';
import 'app_tour.dart';
import 'tour_glances.dart';

/// A full screen of the tour. It fades in and out, so the stops run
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

  /// Routes the tour has open, so Skip can take them down even though each
  /// one refuses the back button.
  static final List<Route<dynamic>> open = [];

  @override
  TickerFuture didPush() {
    open.add(this);
    return super.didPush();
  }

  @override
  bool didPop(T? result) {
    open.remove(this);
    return super.didPop(result);
  }

  @override
  void dispose() {
    open.remove(this);
    super.dispose();
  }
}

/// One moment of the countdown. Null while the tour is not running.
class TourClockTick {
  const TourClockTick({required this.fraction, required this.seconds});

  /// Share of the tour still ahead, from 1 down to 0.
  final double fraction;
  final int seconds;
}

final ValueNotifier<TourClockTick?> tourClockTick = ValueNotifier(null);

/// Set while a tour is on screen. The ring calls it.
VoidCallback? tourClockSkip;

/// What the caption says at one moment of the tour.
class TourNote {
  const TourNote({
    required this.section,
    required this.title,
    required this.body,
    required this.progress,
  });

  final String section;
  final String title;
  final String body;

  /// How far through the whole tour this moment is, 0 to 1.
  final double progress;
}

/// A caption change inside one screen, [at] after the screen opens.
class TourCue {
  const TourCue(this.at, this.title, this.body);

  final Duration at;
  final String title;
  final String body;
}

/// One automated pass. Each stop explains itself and ends on its own.
/// The countdown ring can skip the rest at any moment.
class TourFilm extends ConsumerStatefulWidget {
  const TourFilm({super.key, required this.onDone});

  final Future<void> Function() onDone;

  @override
  ConsumerState<TourFilm> createState() => _TourFilmState();
}

class _TourFilmState extends ConsumerState<TourFilm>
    with SingleTickerProviderStateMixin {
  static const _stops = 28;

  TourNote? _note;
  GlobalKey? _spotKey;
  int? _spotTab;
  var _spotTrailing = false;

  /// Follows the ringed widget every frame, so the ring stays on it when
  /// the page scrolls or its content loads and moves.
  late final Ticker _follow;
  Rect? _lastRect;
  var _spotSince = DateTime.now();

  /// A plain backdrop under the full screens, so one screen fades into the
  /// next without the tab page flashing between them.
  var _cover = false;
  String _section = '';
  var _done = 0;
  var _closed = false;

  /// Scripted length of [_run], including the fades between screens.
  /// The ring counts down from this and holds its last second if a stop
  /// runs long, so it never reads 0 while the tour is still going.
  static const _tourLength = Duration(seconds: 61);

  Timer? _clockTimer;
  late DateTime _clockStart;

  @override
  void initState() {
    super.initState();
    _clockStart = DateTime.now();
    tourClockSkip = _skip;
    _publishClock();
    _clockTimer = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => _publishClock(),
    );
    // Debug builds can have the inspector's baseline guides turned on.
    // Those paint a line under every piece of text. The tour should not
    // show them.
    assert(() {
      debugPaintBaselinesEnabled = false;
      return true;
    }());
    _follow = createTicker((_) {
      if (_note == null || _spotKey == null) return;
      final now = _spotRect();
      if (now != _lastRect) setState(() {});
    })..start();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  @override
  void dispose() {
    _closed = true;
    _clockTimer?.cancel();
    tourClockSkip = null;
    if (tourClockTick.value != null) tourClockTick.value = null;
    _follow.dispose();
    super.dispose();
  }

  void _publishClock() {
    if (!mounted || _closed) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      return;
    }
    final total = _tourLength.inMilliseconds;
    final gone = DateTime.now().difference(_clockStart).inMilliseconds;
    final left = math.max(0, total - gone);
    // A stop that runs past the script keeps one second on the ring.
    final shown = left == 0 ? 1000 : left;
    tourClockTick.value = TourClockTick(
      fraction: (left == 0 ? 0.04 : left / total).clamp(0.0, 1.0),
      seconds: (shown / 1000).ceil(),
    );
  }

  /// Leaves the tour wherever it is and returns to Salah.
  void _skip() {
    if (_closed) return;
    _closed = true;
    _clockTimer?.cancel();
    tourClockTick.value = null;
    HapticFeedback.selectionClick();
    for (final route in List<Route<dynamic>>.of(FilmRoute.open)) {
      if (route.isActive) route.navigator?.removeRoute(route);
    }
    if (!mounted) {
      widget.onDone();
      return;
    }
    context.go('/salah');
    widget.onDone();
  }

  bool get _alive => mounted && !_closed;

  double get _progress => (_done / _stops).clamp(0.0, 1.0);

  Future<void> _run() async {
    const beat = Duration(milliseconds: 1500);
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
        AppTourTargets.nextPrayer,
        'Next Prayer',
        'The next prayer and the time left until it.',
        '/salah',
        const Duration(milliseconds: 1500),
      );
      await _spot(
        AppTourTargets.prayers,
        'Today',
        'Every prayer time for today, with Duha and Qiyam.',
        '/salah',
        const Duration(milliseconds: 1600),
      );
      await _spot(
        AppTourTargets.prayers,
        'Alerts',
        'Tap a symbol to choose that prayer\'s alert.',
        '/salah',
        const Duration(milliseconds: 1800),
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
      await _show(
        const FullQuranScreen(glance: true),
        const [
          TourCue(
            Duration.zero,
            'Full Quran',
            'One continuous page, surah after surah.',
          ),
          TourCue(
            Duration(milliseconds: 1100),
            'Tap the verse number',
            'That counts the verse and its hasanat.',
          ),
        ],
        hold: const Duration(milliseconds: 2800),
      );
      await _show(const SurahReaderScreen(surahNumber: 1, glance: true), const [
        TourCue(
          Duration.zero,
          'Up and down',
          'One verse per card. Tap the number to count its hasanat.',
        ),
        TourCue(
          Duration(milliseconds: 2500),
          'Side by side',
          'Arabic beside the meaning.',
        ),
      ]);
      await _show(
        const SurahReaderScreen(
          surahNumber: 1,
          glance: true,
          glanceVerseByVerse: true,
        ),
        const [
          TourCue(
            Duration.zero,
            'Verse by verse',
            'Tap Next to go to the next verse.',
          ),
        ],
      );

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

      // Themes are only painted here. The saved theme stays Black & Gold.
      await _show(const TourThemeReel(), const [
        TourCue(
          Duration.zero,
          'Appearance',
          'Every color theme. Black and gold stays yours.',
        ),
      ]);
    } catch (_) {}
    if (!_alive) return;
    _clockTimer?.cancel();
    if (tourClockTick.value != null) tourClockTick.value = null;
    if (!mounted) return;
    context.go('/salah');
    await widget.onDone();
  }

  /// A full-screen title card that opens a section.
  Future<void> _chapter(IconData icon, String title, String body) async {
    if (!_alive) return;
    final nav = rootNavigatorKey.currentState;
    if (nav == null || !nav.mounted) return;
    setState(() {
      _section = title;
      _note = null;
      _cover = true;
    });
    await nav.push<void>(
      FilmRoute<void>(
        builder: (_) => TourHold(
          hold: const Duration(milliseconds: 1500),
          child: _TourChapter(icon: icon, title: title, body: body),
        ),
      ),
    );
  }

  /// Explains something on a tab page, with a ring around [key]'s widget.
  Future<void> _spot(
    GlobalKey? key,
    String title,
    String body,
    String route,
    Duration hold, {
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
      _spotSince = DateTime.now();
      _spotKey = key;
      _spotTab = tab;
      _spotTrailing = trailing;
      _note = TourNote(
        section: _section,
        title: title,
        body: body,
        progress: _progress,
      );
    });
    final target = key?.currentContext;
    if (_alive && target != null && target.mounted) {
      // Bring it onto the screen when it sits below the fold.
      await Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
    if (_alive) setState(() {});
    await Future<void>.delayed(hold);
    _done++;
  }

  /// Opens a real screen with its caption. With no [hold], the screen
  /// closes itself.
  Future<void> _show(Widget child, List<TourCue> cues, {Duration? hold}) async {
    if (!_alive) return;
    final nav = rootNavigatorKey.currentState;
    if (nav == null || !nav.mounted) return;
    setState(() {
      _note = null;
      _cover = true;
    });
    final section = _section;
    final progress = _progress;
    await nav.push<void>(
      FilmRoute<void>(
        builder: (_) => TourStage(
          section: section,
          progress: progress,
          cues: cues,
          hold: hold,
          child: child,
        ),
      ),
    );
    _done++;
  }

  /// Starts loading everything the Seerah stops show.
  void _warm(int part) {
    for (final load in <Future<Object?> Function()>[
      () => ref.read(partAssetsProvider(part).future),
      () => ref.read(partContentProvider(part).future),
      () => ref.read(flashcardSetProvider(part).future),
      () => ref.read(quizProvider(part).future),
      () async {
        // The first slide of each deck, so Visuals opens on a picture.
        final slides = await ref.read(slidesProvider(part).future);
        for (final deck in [slides.detailed, slides.presented, slides.facts]) {
          if (deck.isEmpty || !mounted) continue;
          unawaited(
            precacheImage(
              CachedNetworkImageProvider(deck.first.medium),
              context,
              onError: (_, __) {},
            ),
          );
        }
        return slides;
      },
    ]) {
      try {
        unawaited(load().catchError((Object _) => null));
      } catch (_) {}
    }
  }

  Future<void> _tab(String title, String body, Widget child, Duration hold) {
    return _show(
      Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(title), automaticallyImplyLeading: false),
        body: child,
      ),
      [TourCue(Duration.zero, title, body)],
      hold: hold,
    );
  }

  Future<PartAssets?> _partAssets(int part) async {
    if (!_alive) return null;
    final current = ref.read(partAssetsProvider(part)).valueOrNull;
    if (current != null) return current;
    try {
      return await ref
          .read(partAssetsProvider(part).future)
          .timeout(const Duration(seconds: 2));
    } catch (_) {
      return null;
    }
  }

  Rect? _spotRect() {
    final ctx = _spotKey?.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    var raw = box.localToGlobal(Offset.zero) & box.size;
    if (_spotTrailing) {
      // Only the column of alert symbols at the end of each row.
      final rtl = Directionality.of(context) == TextDirection.rtl;
      raw = rtl
          ? Rect.fromLTRB(raw.left + 8, raw.top, raw.left + 54, raw.bottom)
          : Rect.fromLTRB(raw.right - 54, raw.top, raw.right - 8, raw.bottom);
    }
    final tab = _spotTab;
    if (tab != null) {
      // One slot of the bottom bar: its icon and its label.
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final slot = raw.width / 5;
      final inset = MediaQuery.paddingOf(context).bottom;
      final bottom = math.min(
        raw.bottom,
        MediaQuery.sizeOf(context).height - inset,
      );
      raw = Rect.fromLTRB(
        raw.left + (rtl ? 4 - tab : tab) * slot + 6,
        raw.top + 6,
        raw.left + ((rtl ? 4 - tab : tab) + 1) * slot - 6,
        bottom - 8,
      );
    }
    return _keepOnScreen(raw, MediaQuery.sizeOf(context));
  }

  /// Slides a highlight that sits against the screen edge inward, so the
  /// ring around it stays fully visible. The settings gear is the case
  /// that was clipped on the right.
  Rect _keepOnScreen(Rect hole, Size size) {
    const margin = 5.0;
    final opening = hole.inflate(_SpotPainter.pad);
    // Shrink evenly about the centre instead of sliding, so the ring stays
    // centred on the control it marks.
    var over = 0.0;
    over = math.max(over, opening.right - (size.width - margin));
    over = math.max(over, margin - opening.left);
    over = math.max(over, margin - opening.top);
    over = math.max(over, opening.bottom - (size.height - margin));
    if (over <= 0) return hole;
    final most = math.min(hole.width, hole.height) / 2 - 12;
    return hole.deflate(math.min(over, math.max(0, most)));
  }

  @override
  Widget build(BuildContext context) {
    final note = _note;
    if (note == null) {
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
            const TourClockSlot(),
          ],
        ),
      );
    }
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    var hole = _spotRect();
    _lastRect = hole;
    // Glide only when moving to a new target. After that, stay locked on.
    final gliding =
        DateTime.now().difference(_spotSince) <
        const Duration(milliseconds: 420);
    if (hole != null && (hole.bottom < 0 || hole.top > size.height - 40)) {
      hole = null;
    }
    final captionOnTop =
        hole != null && _spotTab == null && hole.center.dy > size.height * 0.5;
    // Keep the ring out from under the caption, so the box matches the
    // control instead of running behind the card.
    if (hole != null) {
      final limit = captionOnTop
          ? padding.top + 210.0
          : size.height - padding.bottom - 230;
      if (captionOnTop && hole.top < limit && hole.bottom > limit + 28) {
        hole = Rect.fromLTRB(hole.left, limit, hole.right, hole.bottom);
      } else if (!captionOnTop &&
          hole.bottom > limit &&
          hole.top < limit - 28) {
        hole = Rect.fromLTRB(hole.left, hole.top, hole.right, limit);
      }
    }
    return PopScope(
      canPop: false,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              // The ring glides from one widget to the next. With nothing
              // to ring, the page is only dimmed.
              child: hole == null
                  ? CustomPaint(
                      painter: _SpotPainter(hole: null, ring: AppColors.gold),
                    )
                  : TweenAnimationBuilder<Rect?>(
                      tween: RectTween(end: hole),
                      duration: gliding
                          ? const Duration(milliseconds: 300)
                          : Duration.zero,
                      curve: Curves.easeOutCubic,
                      builder: (context, rect, _) => CustomPaint(
                        painter: _SpotPainter(hole: rect, ring: AppColors.gold),
                      ),
                    ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: captionOnTop ? padding.top + 12 : null,
            bottom: captionOnTop ? null : padding.bottom + 104,
            child: TourCaption(note: note),
          ),
          TourClockSlot(low: captionOnTop),
        ],
      ),
    );
  }
}

/// Dims the page and leaves a ringed opening around one widget.
class _SpotPainter extends CustomPainter {
  _SpotPainter({required this.hole, required this.ring});

  final Rect? hole;
  final Color ring;

  /// The ring is drawn on the widget's own edge, so it thickens a card's
  /// border instead of sitting outside it as a second box.
  static const pad = 0.0;

  @override
  void paint(Canvas canvas, Size size) {
    final overlay = Path()..addRect(Offset.zero & size);
    RRect? opening;
    final rect = hole;
    if (rect != null) {
      opening = RRect.fromRectAndRadius(
        rect,
        Radius.circular(math.min(20, rect.shortestSide / 2)),
      );
      overlay
        ..addRRect(opening)
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(overlay, Paint()..color = const Color(0x99000000));
    if (opening != null) {
      canvas.drawRRect(
        opening,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ring,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpotPainter old) =>
      old.hole != hole || old.ring != ring;
}

/// The countdown ring, pinned to the top corner of whichever tour
/// screen is showing. The number is the time left. Skip ends the tour.
class TourClockSlot extends StatelessWidget {
  const TourClockSlot({super.key, this.low = false});

  /// Drops the ring above the tab bar when the caption is using the top.
  final bool low;

  @override
  Widget build(BuildContext context) {
    if (low) {
      final bottom = MediaQuery.paddingOf(context).bottom + 6;
      return PositionedDirectional(
        bottom: bottom,
        start: 6,
        child: const TourClock(),
      );
    }
    final toolbar = 56.0;
    final size = TourClock.size;
    final top = MediaQuery.paddingOf(context).top + (toolbar - size) / 2;
    return PositionedDirectional(top: top, start: 6, child: const TourClock());
  }
}

class TourClock extends StatelessWidget {
  const TourClock({super.key});

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TourClockTick?>(
      valueListenable: tourClockTick,
      builder: (context, tick, _) {
        if (tick == null) return const SizedBox.shrink();
        final seconds = tick.seconds;
        final label = seconds >= 60
            ? '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}'
            : '$seconds';
        return Material(
          color: AppColors.surface.withValues(alpha: 0.94),
          elevation: 8,
          shadowColor: Colors.black,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: tourClockSkip,
            child: SizedBox(
              width: size,
              height: size,
              child: CustomPaint(
                painter: _ClockPainter(
                  fraction: tick.fraction,
                  color: AppColors.gold,
                  track: AppColors.gold.withValues(alpha: 0.28),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 1),
                    SizedBox(
                      width: 30,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Skip',
                          maxLines: 1,
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 11,
                            height: 1,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter({
    required this.fraction,
    required this.color,
    required this.track,
  });

  final double fraction;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 2.5;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    final sweep = fraction.clamp(0.0, 1.0) * math.pi * 2;
    if (sweep <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _ClockPainter old) =>
      old.fraction != fraction || old.color != color || old.track != track;
}

/// The explaining card: section, a progress line, a title, and a sentence.
/// It slides in again each time the words change.
class TourCaption extends StatelessWidget {
  const TourCaption({super.key, required this.note});

  final TourNote note;

  @override
  Widget build(BuildContext context) {
    // Material gives the text the app's font and theme. Without it the
    // overlay falls back to Flutter's raw text style.
    return Material(
          color: AppColors.surface,
          elevation: 10,
          shadowColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: AppColors.gold, width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      note.section,
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: note.progress),
                          duration: const Duration(milliseconds: 500),
                          builder: (context, value, _) =>
                              LinearProgressIndicator(
                                value: value,
                                minHeight: 3,
                                backgroundColor: AppColors.border,
                                valueColor: AlwaysStoppedAnimation(
                                  AppColors.gold,
                                ),
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Column(
                      key: ValueKey('${note.title}|${note.body}'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          note.title,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          note.body,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14.5,
                            height: 1.38,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    )
                    .animate(key: ValueKey('${note.title}|${note.body}'))
                    .fadeIn(duration: 220.ms)
                    .slideY(
                      begin: 0.18,
                      end: 0,
                      duration: 260.ms,
                      curve: Curves.easeOutCubic,
                    ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 200.ms)
        .slideY(
          begin: 0.25,
          end: 0,
          duration: 280.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

/// A real screen with the caption over it. The caption follows [cues].
class TourStage extends StatefulWidget {
  const TourStage({
    super.key,
    required this.section,
    required this.progress,
    required this.cues,
    required this.child,
    this.hold,
  });

  final String section;
  final double progress;
  final List<TourCue> cues;
  final Widget child;

  /// When set, the screen closes after this long. Otherwise [child]
  /// closes the route itself.
  final Duration? hold;

  @override
  State<TourStage> createState() => _TourStageState();
}

class _TourStageState extends State<TourStage> {
  final _timers = <Timer>[];
  var _cue = 0;

  @override
  void initState() {
    super.initState();
    for (var i = 1; i < widget.cues.length; i++) {
      _timers.add(
        Timer(widget.cues[i].at, () {
          if (mounted) setState(() => _cue = i);
        }),
      );
    }
    final hold = widget.hold;
    if (hold != null) {
      _timers.add(
        Timer(hold, () {
          if (!mounted) return;
          final route = ModalRoute.of(context);
          if (route?.isCurrent ?? false) Navigator.of(context).pop();
        }),
      );
    }
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cue = widget.cues[_cue];
    return PopScope(
      canPop: false,
      child: Stack(
        children: [
          Positioned.fill(child: widget.child),
          // The screen is for looking. Touches stop here.
          const Positioned.fill(
            child: ModalBarrier(dismissible: false, color: Colors.transparent),
          ),
          // The page fades out behind the caption, so no line of it is
          // left showing under the card.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withValues(alpha: 0),
                    AppColors.background.withValues(alpha: 0.94),
                    AppColors.background,
                  ],
                  stops: const [0, 0.22, 1],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  56,
                  16,
                  MediaQuery.paddingOf(context).bottom + 20,
                ),
                child: TourCaption(
                  note: TourNote(
                    section: widget.section,
                    title: cue.title,
                    body: cue.body,
                    progress: widget.progress,
                  ),
                ),
              ),
            ),
          ),
          const TourClockSlot(),
        ],
      ),
    );
  }
}

/// Opens a section: its icon, its name, and one sentence about it.
class _TourChapter extends StatelessWidget {
  const _TourChapter({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.gold.withValues(alpha: 0.14),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(icon, color: AppColors.gold, size: 54),
                  )
                  .animate()
                  .scale(
                    begin: const Offset(0.6, 0.6),
                    end: const Offset(1, 1),
                    duration: 380.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 220.ms),
              const SizedBox(height: 26),
              Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                  .animate(delay: 120.ms)
                  .fadeIn(duration: 260.ms)
                  .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
              const SizedBox(height: 14),
              Text(
                    body,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                      height: 1.45,
                    ),
                  )
                  .animate(delay: 260.ms)
                  .fadeIn(duration: 280.ms)
                  .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows [child] and closes itself. Skip on the countdown can leave early.
class TourHold extends StatefulWidget {
  const TourHold({super.key, required this.hold, required this.child});

  final Duration hold;
  final Widget child;

  @override
  State<TourHold> createState() => _TourHoldState();
}

class _TourHoldState extends State<TourHold> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.hold, () {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route?.isCurrent ?? false) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Stack(
        children: [
          Positioned.fill(child: widget.child),
          const TourClockSlot(),
        ],
      ),
    );
  }
}
