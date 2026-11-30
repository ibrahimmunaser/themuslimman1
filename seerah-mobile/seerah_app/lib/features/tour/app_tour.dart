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

/// Targets the spotlight can point at. Tab slots are measured from the
/// bottom bar; the Salah-screen targets are real widgets on that screen.
enum TourTarget { salahTab, settings, qibla, prayers, quranTab, duaTab, seerahTab, accountTab }

class TourStep {
  const TourStep({
    required this.target,
    required this.route,
    required this.title,
    required this.body,
  });

  final TourTarget target;
  final String route;
  final String title;
  final String body;
}

const kTourSteps = <TourStep>[
  TourStep(
    target: TourTarget.salahTab,
    route: '/salah',
    title: 'Salah',
    body: 'This tab shows today\'s prayers, the next prayer, and the adhan.',
  ),
  TourStep(
    target: TourTarget.settings,
    route: '/salah',
    title: 'Settings',
    body: 'Adhan sound, each prayer\'s alert, and the calculation method are in here.',
  ),
  TourStep(
    target: TourTarget.qibla,
    route: '/salah',
    title: 'Qibla',
    body: 'Opens the compass, pointed toward the Kaaba.',
  ),
  TourStep(
    target: TourTarget.prayers,
    route: '/salah',
    title: 'Prayer times',
    body: 'Each row is one prayer. The symbol on the end chooses that prayer\'s alert.',
  ),
  TourStep(
    target: TourTarget.quranTab,
    route: '/quran',
    title: 'Quran',
    body: 'Read and listen here. Tap a verse number to count it, and your progress stays on this tab.',
  ),
  TourStep(
    target: TourTarget.duaTab,
    route: '/dua',
    title: 'Du\'a',
    body: 'Add the people you love and get a reminder to make du\'a for them.',
  ),
  TourStep(
    target: TourTarget.seerahTab,
    route: '/course',
    title: 'Seerah',
    body: 'The life of the Prophet, part by part: video, audio, text, and quizzes.',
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
      if (next == null) return;
      final route = kTourSteps[next].route;
      final loc = GoRouterState.of(context).uri.path;
      if (!loc.startsWith(route)) context.go(route);
      _remeasure();
    });
    if (step == null) return const SizedBox.shrink();

    final lang = ref.watch(courseLangProvider);
    final rtl = isRtlCourseLang(lang);
    final hole = _holeFor(kTourSteps[step].target, rtl);
    final size = MediaQuery.sizeOf(context);
    final spec = kTourSteps[step];
    final counter = translateSalah(
      lang,
      '{n} of {t}',
    ).replaceAll('{n}', '${step + 1}').replaceAll('{t}', '${kTourSteps.length}');
    final last = step == kTourSteps.length - 1;
    final card = _card(spec, counter, step, last);

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            child: CustomPaint(
              painter: _DimPainter(hole: hole, ring: AppColors.gold),
            ),
          ),
        ),
        if (hole == null)
          Positioned(
            left: 16,
            right: 16,
            top: size.height * 0.32,
            child: card,
          )
        else
          _placedCard(size, hole, card),
      ],
    );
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
            Text(
              spec.body,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.35,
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
      case TourTarget.duaTab:
        return _tabRect(2, rtl);
      case TourTarget.seerahTab:
        return _tabRect(3, rtl);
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
        subtitle: const Text('A short walk through the app'),
        trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(appTourProvider.notifier).start();
        },
      ),
    );
  }
}
