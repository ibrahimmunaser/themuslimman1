import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers/part_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/salah_phrases.dart';
import '../salah/navigation.dart';
import 'tour_film.dart';
import 'tour_glances.dart';

/// Targets the spotlight can point at. Tab slots are measured from the
/// bottom bar; the Salah-screen targets are real widgets on that screen.
enum TourTarget {
  salahTab,
  settings,
  qibla,
  prayers,
  quranTab,
  quranGoal,
  quranLibrary,
  duaTab,
  duaSearch,
  duaLoved,
  duaLibrary,
  seerahTab,
  seerahLessons,
  seerahResources,
  seerahReferences,
  seerahProgress,
  accountTab,
}

class TourStep {
  const TourStep({
    required this.target,
    required this.route,
    required this.title,
    required this.body,
    this.demo = TourDemo.none,
  });

  final TourTarget target;
  final String route;
  final String title;
  final String body;

  /// Played on its own when this step opens. Skip stays unavailable
  /// until it finishes.
  final TourDemo demo;
}

/// A short, automatic look at a real screen. The user cannot skip it.
enum TourDemo { none, salahCalls, quranReading, duaCard, seerahFacts }

const kTourSteps = <TourStep>[
  TourStep(
    target: TourTarget.salahTab,
    route: '/salah',
    title: 'Salah',
    body:
        'Today\'s prayers, the next prayer, and how long until it. Duha and Tahajjud are on the same list.',
  ),
  TourStep(
    target: TourTarget.prayers,
    route: '/salah',
    title: 'Prayer times',
    demo: TourDemo.salahCalls,
    body:
        'The five daily prayers open on their own, half a second each: Fajr, Dhuhr, Asr, Maghrib, and Isha. The icon at the end of a row sets that prayer\'s alert — a full-screen adhan, a beep, vibration, or silence.',
  ),
  TourStep(
    target: TourTarget.qibla,
    route: '/salah',
    title: 'Qibla',
    body: 'Opens the compass, pointed toward the Kaaba. Turn until the needle lines up.',
  ),
  TourStep(
    target: TourTarget.settings,
    route: '/salah',
    title: 'Settings',
    body:
        'Set your city, the calculation method, and the Hijri date. You can also preview each adhan before it is used.',
  ),
  TourStep(
    target: TourTarget.quranTab,
    route: '/quran',
    title: 'Quran',
    body:
        'Your reading home: a daily verse goal, the days you read this week, and your totals.',
  ),
  TourStep(
    target: TourTarget.quranGoal,
    route: '/quran',
    title: 'Daily goal',
    body:
        'Example: set the goal to 10 verses. Open a surah and tap a verse number to count it toward today.',
  ),
  TourStep(
    target: TourTarget.quranLibrary,
    route: '/quran',
    title: 'Full Quran',
    body:
        'Opens every surah and juz. Continue reading returns to the last verse. The chips jump to Al-Fatihah, Yasin, and others. The font button changes the Arabic typeface.',
  ),
  TourStep(
    target: TourTarget.quranLibrary,
    route: '/quran',
    title: 'How you read',
    demo: TourDemo.quranReading,
    body:
        'Up and down stacks each verse: the Arabic, the Latin line, then the meaning. Side by side puts the Arabic beside the meaning. A short celebration plays over the page.',
  ),
  TourStep(
    target: TourTarget.duaTab,
    route: '/dua',
    title: 'Du\'a',
    body:
        'Search the library, keep reminders for people you love, and browse du\'a and dhikr by situation.',
  ),
  TourStep(
    target: TourTarget.duaSearch,
    route: '/dua',
    title: 'Search',
    body:
        'Example: type a word from the meaning, such as forgiveness, and open a match.',
  ),
  TourStep(
    target: TourTarget.duaLoved,
    route: '/dua',
    title: 'For loved ones',
    demo: TourDemo.duaCard,
    body:
        'Your own person opens on their own: a second with just their name, so you can make du\'a in your own words, then a second with a suggested du\'a. Add someone and tap Make du\'a now for the full quiet card.',
  ),
  TourStep(
    target: TourTarget.duaLibrary,
    route: '/dua',
    title: 'Duas and dhikr',
    body:
        'Each card shows the Arabic, a Latin line so you can recite it, the meaning, and the source. Tap to count a dhikr, then mark it read.',
  ),
  TourStep(
    target: TourTarget.seerahTab,
    route: '/course',
    title: 'Seerah',
    body:
        'The life of the Prophet ﷺ in 100 parts, plus a library of study materials, references, and your progress.',
  ),
  TourStep(
    target: TourTarget.seerahTab,
    route: '/course',
    title: 'From the Prophet ﷺ',
    demo: TourDemo.seerahFacts,
    body:
        'Did you know, the miracles, and the prophecies. The cards use the theme you chose, and the words change on their own.',
  ),
  TourStep(
    target: TourTarget.seerahLessons,
    route: '/course',
    title: 'Lessons',
    body:
        'Example: open Part 1. Each part has a video, audio, a briefing, key facts, flashcards, and a quiz.',
  ),
  TourStep(
    target: TourTarget.seerahResources,
    route: '/course',
    title: 'Resources',
    body:
        'Briefings, key facts, slides, infographics, mind maps, flashcards, and quizzes, gathered by type.',
  ),
  TourStep(
    target: TourTarget.seerahReferences,
    route: '/course',
    title: 'References',
    body:
        'Family, the timeline, battles, miracles, places, and the tribes. Each entry names its source.',
  ),
  TourStep(
    target: TourTarget.seerahProgress,
    route: '/course',
    title: 'Progress',
    body:
        'Parts you have studied, quizzes you have passed, and the course map by era.',
  ),
  TourStep(
    target: TourTarget.accountTab,
    route: '/account',
    title: 'Account',
    body: 'Language, theme, and your account live here. You can replay this tour anytime.',
  ),
];

/// Keys for the widgets the tour highlights. The bar key is the whole
/// tab bar; tab holes are even slices of it so the label is included.
class AppTourTargets {
  static final navBar = GlobalKey();
  static final settings = GlobalKey();
  static final qibla = GlobalKey();
  static final prayers = GlobalKey();
  static final nextPrayer = GlobalKey();
  static final quranGoal = GlobalKey();
  static final quranLibrary = GlobalKey();
  static final duaSearch = GlobalKey();
  static final duaLoved = GlobalKey();
  static final duaLibrary = GlobalKey();
  static final seerahLessons = GlobalKey();
  static final seerahResources = GlobalKey();
  static final seerahReferences = GlobalKey();
  static final seerahProgress = GlobalKey();
}

/// Active step, or null when the tour is closed.
class AppTourController extends StateNotifier<int?> {
  AppTourController() : super(null);

  void start() => state = 0;

  void next() {
    final i = state;
    if (i == null) return;
    if (i >= kTourSteps.length - 1) {
      finish();
      return;
    }
    state = i + 1;
  }

  void back() {
    final i = state;
    if (i == null || i == 0) return;
    state = i - 1;
  }

  Future<void> finish() async {
    state = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyAppTourSeen, true);
  }
}

final appTourProvider = StateNotifierProvider<AppTourController, int?>(
  (ref) => AppTourController(),
);

/// Dims the screen, cuts a hole around the current step, and offers
/// Skip / Back / Next. Starts itself once per device.
class AppTourLayer extends ConsumerStatefulWidget {
  const AppTourLayer({super.key});

  @override
  ConsumerState<AppTourLayer> createState() => _AppTourLayerState();
}

class _AppTourLayerState extends ConsumerState<AppTourLayer> {
  var _measure = 0;

  /// Step whose automatic glance has finished. Cleared when the step
  /// changes, so coming back plays it again.
  int? _shownDemoStep;

  /// Glance currently on the root navigator, so a step change can close it
  /// without popping whatever sits under it.
  Route<void>? _demoRoute;
  int? _runningDemo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStart());
  }

  @override
  void dispose() {
    final route = _demoRoute;
    if (route != null && route.isActive) route.navigator?.pop();
    super.dispose();
  }

  Future<void> _maybeStart() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(AppConstants.keyAppTourSeen) ?? false) return;
    if (!mounted) return;
    if (ref.read(appTourProvider) != null) return;
    ref.read(appTourProvider.notifier).start();
  }

  void _remeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _measure++);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _measure++);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final step = ref.watch(appTourProvider);
    ref.listen(appTourProvider, (prev, next) {
      if (next == null) _popDemo();
    });
    if (step == null) return const SizedBox.shrink();
    return TourFilm(
      onDone: () => ref.read(appTourProvider.notifier).finish(),
    );
  }

  void _popDemo() {
    final route = _demoRoute;
    if (route != null && route.isActive) route.navigator?.pop();
    _demoRoute = null;
    _runningDemo = null;
  }

  Widget _reelFor(TourDemo demo) {
    return switch (demo) {
      TourDemo.salahCalls => const TourPrayerReel(),
      TourDemo.quranReading => const TourQuranReel(),
      TourDemo.duaCard => const TourDuaReel(),
      TourDemo.seerahFacts => const TourFactsReel(),
      TourDemo.none => const SizedBox.shrink(),
    };
  }

  void _kickDemo(int step) {
    final demo = kTourSteps[step].demo;
    if (demo == TourDemo.none) return;
    if (_shownDemoStep == step || _runningDemo == step) return;
    final nav = rootNavigatorKey.currentState;
    if (nav == null || !nav.mounted) {
      setState(() => _shownDemoStep = step);
      return;
    }
    _runningDemo = step;
    final route = GlanceRoute<void>(builder: (_) => _reelFor(demo));
    _demoRoute = route;
    Future<void>.delayed(const Duration(seconds: 12), () {
      if (!mounted || ref.read(appTourProvider) != step) return;
      if (_shownDemoStep == step) return;
      _popDemo();
      setState(() => _shownDemoStep = step);
    });
    unawaited(() async {
      try {
        await nav.push(route);
      } catch (_) {}
      if (!mounted) return;
      if (identical(_demoRoute, route)) _demoRoute = null;
      if (ref.read(appTourProvider) == step) {
        setState(() {
          _shownDemoStep = step;
          _runningDemo = null;
        });
      }
    }());
  }

  Widget _placedCard(Size size, Rect hole, Widget card) {
    const margin = 16.0;
    final spaceAbove = hole.top;
    final spaceBelow = size.height - hole.bottom;
    if (spaceBelow >= 180 && spaceBelow >= spaceAbove) {
      return Positioned(
        left: margin,
        right: margin,
        top: hole.bottom + 12,
        child: card,
      );
    }
    if (spaceAbove >= 160) {
      return Positioned(
        left: margin,
        right: margin,
        bottom: size.height - hole.top + 12,
        child: card,
      );
    }
    return Positioned(
      left: margin,
      right: margin,
      top: margin + MediaQuery.paddingOf(context).top,
      child: card,
    );
  }

  Widget _card(TourStep spec, String counter, int step, bool last) {
    // Reading `_measure` keeps the post-frame remeasure from being dropped.
    final generation = _measure;
    return Material(
      color: AppColors.surface,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      key: ValueKey(generation),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              counter,
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              spec.title,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 132),
              child: SingleChildScrollView(
                child: Text(
                  spec.body,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    ref.read(appTourProvider.notifier).finish();
                  },
                  child: Text(
                    'Skip',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
                const Spacer(),
                if (step > 0) ...[
                  TextButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      ref.read(appTourProvider.notifier).back();
                    },
                    child: Text(
                      'Back',
                      style: TextStyle(color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.onGold,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    ref.read(appTourProvider.notifier).next();
                  },
                  child: Text(last ? 'Done' : 'Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Rect? _holeFor(TourTarget target, bool rtl) {
    switch (target) {
      case TourTarget.salahTab:
        return _tabRect(0, rtl);
      case TourTarget.quranTab:
        return _tabRect(1, rtl);
      case TourTarget.quranGoal:
        return _rectOf(AppTourTargets.quranGoal);
      case TourTarget.quranLibrary:
        return _rectOf(AppTourTargets.quranLibrary);
      case TourTarget.duaTab:
        return _tabRect(2, rtl);
      case TourTarget.duaSearch:
        return _rectOf(AppTourTargets.duaSearch);
      case TourTarget.duaLoved:
        return _rectOf(AppTourTargets.duaLoved);
      case TourTarget.duaLibrary:
        return _rectOf(AppTourTargets.duaLibrary);
      case TourTarget.seerahTab:
        return _tabRect(3, rtl);
      case TourTarget.seerahLessons:
        return _rectOf(AppTourTargets.seerahLessons);
      case TourTarget.seerahResources:
        return _rectOf(AppTourTargets.seerahResources);
      case TourTarget.seerahReferences:
        return _rectOf(AppTourTargets.seerahReferences);
      case TourTarget.seerahProgress:
        return _rectOf(AppTourTargets.seerahProgress);
      case TourTarget.accountTab:
        return _tabRect(4, rtl);
      case TourTarget.settings:
        return _rectOf(AppTourTargets.settings);
      case TourTarget.qibla:
        return _rectOf(AppTourTargets.qibla);
      case TourTarget.prayers:
        return _rectOf(AppTourTargets.prayers);
    }
  }

  Rect? _tabRect(int index, bool rtl) {
    final bar = _rectOf(AppTourTargets.navBar);
    if (bar == null) return null;
    final slot = bar.width / 5;
    final visual = rtl ? (4 - index) : index;
    return Rect.fromLTWH(bar.left + visual * slot, bar.top, slot, bar.height);
  }

  Rect? _rectOf(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    return topLeft & box.size;
  }
}

class _DimPainter extends CustomPainter {
  _DimPainter({required this.hole, required this.ring});

  final Rect? hole;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final overlay = Path()..addRect(Offset.zero & size);
    RRect? holeRrect;
    if (hole != null) {
      final padded = hole!.inflate(8);
      holeRrect = RRect.fromRectAndRadius(padded, const Radius.circular(16));
      overlay
        ..addRRect(holeRrect)
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(
      overlay,
      Paint()..color = const Color(0xC0000000),
    );
    if (holeRrect != null) {
      canvas.drawRRect(
        holeRrect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ring,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DimPainter oldDelegate) =>
      oldDelegate.hole != hole || oldDelegate.ring != ring;
}

/// Account-tab row that replays the tour.
class AppTourReplayTile extends ConsumerWidget {
  const AppTourReplayTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: AppColors.surface,
      child: ListTile(
        leading: Icon(Icons.tips_and_updates_outlined, color: AppColors.gold),
        title: const Text('App tour'),
        subtitle: const Text('Salah, Quran, Du\'a, and Seerah, with an example in each'),
        trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(appTourProvider.notifier).start();
        },
      ),
    );
  }
}
