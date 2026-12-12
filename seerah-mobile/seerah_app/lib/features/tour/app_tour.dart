import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import 'tour_film.dart';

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
    body:
        'Opens the compass, pointed toward the Kaaba. Turn until the needle lines up.',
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
    body:
        'Language, theme, and your account live here. You can replay this tour anytime.',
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStart());
  }

  Future<void> _maybeStart() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(AppConstants.keyAppTourSeen) ?? false) return;
    if (!mounted) return;
    if (ref.read(appTourProvider) != null) return;
    ref.read(appTourProvider.notifier).start();
  }

  @override
  Widget build(BuildContext context) {
    final step = ref.watch(appTourProvider);
    if (step == null) return const SizedBox.shrink();
    return TourFilm(onDone: () => ref.read(appTourProvider.notifier).finish());
  }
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
        subtitle: const Text(
          'Salah, Quran, Du\'a, and Seerah, with an example in each',
        ),
        trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(appTourProvider.notifier).start();
        },
      ),
    );
  }
}
