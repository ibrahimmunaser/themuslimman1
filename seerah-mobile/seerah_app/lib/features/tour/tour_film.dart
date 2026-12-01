import 'dart:async';

import 'package:flutter/material.dart' hide Text;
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
import '../salah/screens/settings_screen.dart';
import '../salah/screens/surah_reader_screen.dart';
import 'app_tour.dart';
import 'tour_glances.dart';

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

/// One automated pass. No skip, back, or next. Each stop explains itself
/// and ends on its own.
class TourFilm extends ConsumerStatefulWidget {
  const TourFilm({super.key, required this.onDone});

  final Future<void> Function() onDone;

  @override
  ConsumerState<TourFilm> createState() => _TourFilmState();
}

class _TourFilmState extends ConsumerState<TourFilm> {
  static const _stops = 26;

  TourNote? _note;
  GlobalKey? _spotKey;
  String _section = '';
  var _done = 0;
  var _closed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }

  bool get _alive => mounted && !_closed;

  double get _progress => (_done / _stops).clamp(0.0, 1.0);

  Future<void> _run() async {
    const short = Duration(milliseconds: 2600);
    const medium = Duration(milliseconds: 3400);
    const long = Duration(milliseconds: 4200);
    try {
      final lang = ref.read(courseLangProvider);
      final part = ref.read(authProvider).hasAccess
          ? 1
          : AppConstants.kFreePartNumber;

      // ── Salah ──
      await _chapter(
        Icons.mosque_rounded,
        'Salah',
        'Today\'s prayers, the next prayer, and how long until it. Duha and Tahajjud are on the same list.',
      );
      await _spot(
        AppTourTargets.prayers,
        'Today',
        'Each row is one prayer. The symbol on the end chooses that prayer\'s alert.',
        '/salah',
        medium,
      );
      await _show(const TourPrayerReel(), const [
        TourCue(
          Duration.zero,
          'Full screen, adhan',
          'See each prayer\'s full-screen call.',
        ),
      ]);
      const qibla =
          'Opens the compass, pointed toward the Kaaba. Turn until the needle lines up.';
      await _spot(AppTourTargets.qibla, 'Qibla', qibla, '/salah', short);
      await _show(const QiblaScreen(), const [
        TourCue(Duration.zero, 'Qibla', qibla),
      ], hold: medium);
      const settings =
          'Set your city, the calculation method, and the Hijri date. You can also preview each adhan before it is used.';
      await _spot(AppTourTargets.settings, 'Settings', settings, '/salah', short);
      await _show(const SettingsScreen(), const [
        TourCue(Duration.zero, 'Settings', settings),
      ], hold: medium);

      // ── Quran ──
      await _chapter(
        Icons.auto_stories_rounded,
        'Quran',
        'Your reading home: a daily verse goal, the days you read this week, and your totals.',
      );
      await _spot(
        AppTourTargets.quranGoal,
        'Daily goal',
        'Example: set the goal to 10 verses. Open a surah and tap a verse number to count it toward today.',
        '/quran',
        long,
      );
      await _show(const FullQuranScreen(), const [
        TourCue(
          Duration.zero,
          'Full Quran',
          'Opens every surah and juz. Continue reading returns to the last verse. The chips jump to Al-Fatihah, Yasin, and others. The font button changes the Arabic typeface.',
        ),
      ], hold: long);
      const reading =
          'Up and down stacks each verse: the Arabic, the Latin line, then the meaning. Side by side puts the Arabic beside the meaning. A short celebration plays over the page.';
      await _show(const SurahReaderScreen(surahNumber: 1, glance: true), const [
        TourCue(Duration.zero, 'Up and down', reading),
        TourCue(Duration(milliseconds: 3400), 'Side by side', reading),
      ]);

      // ── Du'a ──
      await _chapter(
        Icons.volunteer_activism_rounded,
        'Du\'a',
        'Search the library, keep reminders for people you love, and browse du\'a and dhikr by situation.',
      );
      await _spot(
        AppTourTargets.duaSearch,
        'Search',
        'Example: type a word from the meaning, such as forgiveness, and open a match.',
        '/dua',
        medium,
      );
      await _spot(
        AppTourTargets.duaLoved,
        'For loved ones',
        'Add the people you love and get a reminder to make du\'a for them.',
        '/dua',
        short,
      );
      await _show(const TourDuaReel(), const [
        TourCue(
          Duration.zero,
          'My own words',
          'Shows only their name, so you can make du\'a in your own words.',
        ),
        TourCue(
          Duration(milliseconds: 2600),
          'Suggested duas',
          'Shows the suggested duas on the card.',
        ),
      ]);
      const cards =
          'Each card shows the Arabic, a Latin line so you can recite it, the meaning, and the source. Tap to count a dhikr, then mark it read.';
      await _spot(AppTourTargets.duaLibrary, 'Duas and dhikr', cards, '/dua', medium);
      await _show(const DuaEntryDetailScreen(entries: [beforeEating]), const [
        TourCue(Duration.zero, 'Duas and dhikr', cards),
      ], hold: long);

      // ── Seerah ──
      await _chapter(
        Icons.menu_book_rounded,
        t(lang, 'navSeerah'),
        'The life of the Prophet ﷺ in 100 parts, plus a library of study materials, references, and your progress.',
      );
      const lessons =
          'Example: open Part 1. Each part has a video, audio, a briefing, key facts, flashcards, and a quiz.';
      await _show(PartScreen(partNumber: part), const [
        TourCue(Duration.zero, 'Lessons', lessons),
      ], hold: medium);
      await _tab(
        t(lang, 'watch'),
        'The lesson as a video.',
        VideoTab(partNumber: part),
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
        );
      } else {
        _done++;
      }
      await _tab(
        t(lang, 'visuals'),
        'Slides, infographics, and a mind map of the part.',
        VisualsTab(partNumber: part),
      );
      await _tab(
        t(lang, 'briefing'),
        'The story of the part, written out in full.',
        ReadTab(partNumber: part, initialSection: 0),
      );
      await _tab(
        t(lang, 'keyFacts'),
        'The main points, one line each.',
        ReadTab(partNumber: part, initialSection: 1),
      );
      await _tab(
        t(lang, 'flashcards'),
        'A question on the front. Tap the card for the answer.',
        FlashcardsTab(partNumber: part),
      );
      await _tab(
        t(lang, 'quiz'),
        'Check what you remember. A passed quiz counts in your progress.',
        QuizTab(partNumber: part),
      );
      await _show(const ReferenceScreen(), const [
        TourCue(
          Duration.zero,
          'References',
          'Family, the timeline, battles, miracles, places, and the tribes. Each entry names its source.',
        ),
      ], hold: medium);
      await _show(const ProgressScreen(), const [
        TourCue(
          Duration.zero,
          'Progress',
          'Parts you have studied, quizzes you have passed, and the course map by era.',
        ),
      ], hold: medium);
      await _show(const ResourcesScreen(), const [
        TourCue(
          Duration.zero,
          'Resources',
          'Briefings, key facts, slides, infographics, mind maps, flashcards, and quizzes, gathered by type.',
        ),
      ], hold: medium);

      // ── Account ──
      _section = t(lang, 'account');
      await _spot(
        null,
        t(lang, 'account'),
        'Language, theme, and your account live here. You can replay this tour anytime.',
        '/account',
        medium,
      );
    } catch (_) {}
    if (!_alive) return;
    setState(() => _note = null);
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
    });
    await nav.push<void>(
      GlanceRoute<void>(
        builder: (_) => TourHold(
          hold: const Duration(milliseconds: 3200),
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
    Duration hold,
  ) async {
    if (!_alive) return;
    if (GoRouterState.of(context).uri.path != route) context.go(route);
    setState(() {
      _spotKey = key;
      _note = TourNote(
        section: _section,
        title: title,
        body: body,
        progress: _progress,
      );
    });
    // The page needs a moment to lay out before its widget can be ringed.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final target = key?.currentContext;
    if (_alive && target != null && target.mounted) {
      // Bring it onto the screen when it sits below the fold.
      await Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
    if (_alive) setState(() {});
    await Future<void>.delayed(hold);
    _done++;
  }

  /// Opens a real screen with its caption. With no [hold], the screen
  /// closes itself.
  Future<void> _show(
    Widget child,
    List<TourCue> cues, {
    Duration? hold,
  }) async {
    if (!_alive) return;
    final nav = rootNavigatorKey.currentState;
    if (nav == null || !nav.mounted) return;
    setState(() => _note = null);
    final section = _section;
    final progress = _progress;
    await nav.push<void>(
      GlanceRoute<void>(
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

  Future<void> _tab(String title, String body, Widget child) {
    return _show(
      Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(title), automaticallyImplyLeading: false),
        body: child,
      ),
      [TourCue(Duration.zero, title, body)],
      hold: const Duration(milliseconds: 3800),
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
    final raw = box.localToGlobal(Offset.zero) & box.size;
    return _keepOnScreen(raw, MediaQuery.sizeOf(context));
  }

  /// Slides a highlight that sits against the screen edge inward, so the
  /// ring around it stays fully visible. The settings gear is the case
  /// that was clipped on the right.
  Rect _keepOnScreen(Rect hole, Size size) {
    const margin = 14.0;
    const pad = 8.0;
    final opening = hole.inflate(pad);
    var dx = 0.0;
    var dy = 0.0;
    if (opening.right > size.width - margin) {
      dx = size.width - margin - opening.right;
    } else if (opening.left < margin) {
      dx = margin - opening.left;
    }
    if (opening.bottom > size.height - margin) {
      dy = size.height - margin - opening.bottom;
    } else if (opening.top < margin) {
      dy = margin - opening.top;
    }
    return hole.shift(Offset(dx, dy));
  }

  @override
  Widget build(BuildContext context) {
    final note = _note;
    if (note == null) {
      return const PopScope(
        canPop: false,
        child: ModalBarrier(dismissible: false, color: Colors.transparent),
      );
    }
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    var hole = _spotRect();
    if (hole != null &&
        (hole.bottom < 0 || hole.top > size.height - 100)) {
      hole = null;
    }
    final captionOnTop = hole != null && hole.center.dy > size.height * 0.5;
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
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      builder: (context, rect, _) => CustomPaint(
                        painter: _SpotPainter(
                          hole: rect,
                          ring: AppColors.gold,
                        ),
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

  @override
  void paint(Canvas canvas, Size size) {
    final overlay = Path()..addRect(Offset.zero & size);
    RRect? opening;
    final rect = hole;
    if (rect != null) {
      opening = RRect.fromRectAndRadius(
        rect.inflate(8),
        const Radius.circular(16),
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
          ..strokeWidth = 2.5
          ..color = ring,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpotPainter old) =>
      old.hole != hole || old.ring != ring;
}

/// The explaining card: section, a progress line, a title, and a sentence.
/// It slides in again each time the words change.
class TourCaption extends StatelessWidget {
  const TourCaption({super.key, required this.note});

  final TourNote note;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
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
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: note.progress),
                      duration: const Duration(milliseconds: 500),
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 3,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation(AppColors.gold),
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
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      note.body,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14.5,
                        height: 1.38,
                      ),
                    ),
                  ],
                )
                .animate(key: ValueKey('${note.title}|${note.body}'))
                .fadeIn(duration: 320.ms)
                .slideY(begin: 0.18, end: 0, curve: Curves.easeOutCubic),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 260.ms).slideY(
      begin: 0.25,
      end: 0,
      duration: 380.ms,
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
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.paddingOf(context).bottom + 20,
            child: TourCaption(
              note: TourNote(
                section: widget.section,
                title: cue.title,
                body: cue.body,
                progress: widget.progress,
              ),
            ),
          ),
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
                    duration: 520.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 300.ms),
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
                  .animate(delay: 220.ms)
                  .fadeIn(duration: 360.ms)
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
                  .animate(delay: 480.ms)
                  .fadeIn(duration: 420.ms)
                  .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows [child] and closes itself. The person watching cannot leave early.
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
    return PopScope(canPop: false, child: widget.child);
  }
}
