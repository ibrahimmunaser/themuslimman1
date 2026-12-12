import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' hide Consumer;

import '../../core/providers/part_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_options.dart';
import '../../l10n/app_strings.dart';
import '../course/widgets/prophet_facts_section.dart';
import '../salah/models/dua.dart';
import '../salah/models/salah_prayer.dart';
import '../salah/screens/dua_card_screen.dart';
import '../salah/screens/surah_reader_screen.dart';
import '../salah/state/app_controller.dart';
import '../salah/utils/app_strings.dart';
import '../salah/utils/app_theme.dart';
import '../salah/utils/system_ui.dart';
import '../salah/widgets/prayer_call_scene.dart';

/// Every color theme, one after another, ending on Black & Gold.
/// The saved theme is never changed.
class TourThemeReel extends ConsumerStatefulWidget {
  const TourThemeReel({super.key});

  @override
  ConsumerState<TourThemeReel> createState() => _TourThemeReelState();
}

class _TourThemeReelState extends ConsumerState<TourThemeReel> {
  static const _hold = Duration(milliseconds: 420);

  Timer? _timer;
  var _step = 0;

  /// Other themes first, then Black & Gold.
  late final List<int> _order = [
    for (var i = 1; i < kAppThemeOptions.length; i++) i,
    0,
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_hold, (timer) {
      if (!mounted) return;
      if (_step >= _order.length - 1) {
        timer.cancel();
        Future<void>.delayed(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          final route = ModalRoute.of(context);
          if (route?.isCurrent ?? false) Navigator.of(context).pop();
        });
        return;
      }
      setState(() => _step++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final option = kAppThemeOptions[_order[_step]];
    final lang = ref.watch(courseLangProvider);
    final name = t(lang, option.labelKey);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: option.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 180),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: option.accent,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: option.mainText,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: option.cardNav,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: option.accent, width: 1.5),
                  ),
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: option.mainText,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A route with no slide, so a glance replaces the screen at once.
class GlanceRoute<T> extends PageRouteBuilder<T> {
  GlanceRoute({required WidgetBuilder builder})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        opaque: true,
      );
}

/// Al-Fatihah up and down, then side by side, then the celebration.
class TourQuranReel extends StatelessWidget {
  const TourQuranReel({super.key});

  @override
  Widget build(BuildContext context) {
    return const SurahReaderScreen(surahNumber: 1, glance: true);
  }
}

/// The three Prophet cards, in the theme the user has selected.
class TourFactsReel extends ConsumerStatefulWidget {
  const TourFactsReel({super.key});

  @override
  ConsumerState<TourFactsReel> createState() => _TourFactsReelState();
}

class _TourFactsReelState extends ConsumerState<TourFactsReel> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2800), () {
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
    final lang = ref.watch(courseLangProvider);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [ProphetFactsSection(lang: lang)],
          ),
        ),
      ),
    );
  }
}

/// The real full-screen call, once for each daily prayer, half a second
/// each. No sound, no vibration, and nothing is recorded.
class TourPrayerReel extends StatefulWidget {
  const TourPrayerReel({super.key});

  @override
  State<TourPrayerReel> createState() => _TourPrayerReelState();
}

class _TourPrayerReelState extends State<TourPrayerReel> {
  static const _hold = Duration(milliseconds: 430);

  Timer? _timer;
  var _index = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: const [],
    );
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _timer = Timer.periodic(_hold, (timer) {
      if (!mounted) return;
      if (_index >= SalahPrayer.values.length - 1) {
        timer.cancel();
        _close();
        return;
      }
      setState(() => _index++);
    });
  }

  void _close() {
    final route = ModalRoute.of(context);
    if (route?.isCurrent ?? false) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _timer?.cancel();
    restoreAppSystemUi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prayer = SalahPrayer.values[_index];
    final theme = AppTheme.forPrayer(prayer);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: theme.gradientBottom,
        body: PrayerCallScene(
          prayerLabel: prayer.displayName,
          supportingLine: AppStrings.incomingSupportingLine(prayer),
          palette: theme,
          ringing: true,
          declineEnabled: true,
          dawn: prayer == SalahPrayer.fajr,
          noon: prayer == SalahPrayer.dhuhr,
          afternoon: prayer == SalahPrayer.asr,
          dusk: prayer == SalahPrayer.maghrib,
          night: prayer == SalahPrayer.isha,
          onAnswer: () {},
          onDecline: () {},
        ),
      ),
    );
  }
}

/// The real du'a card for the user's own person: a second with only their
/// name, then a second with a suggested du'a. Nothing is saved, and the
/// phone does not vibrate.
class TourDuaReel extends StatefulWidget {
  const TourDuaReel({super.key});

  @override
  State<TourDuaReel> createState() => _TourDuaReelState();
}

class _TourDuaReelState extends State<TourDuaReel> {
  Timer? _timer;
  var _suggested = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() => _suggested = true);
      _timer = Timer(const Duration(milliseconds: 1700), () {
        if (!mounted) return;
        final route = ModalRoute.of(context);
        if (route?.isCurrent ?? false) Navigator.of(context).pop();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  DuaPerson _person() {
    return const DuaPerson(
      id: 'tour-mother',
      name: 'Mother',
      relation: DuaRelation.mother,
      isFemale: true,
      deceased: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final person = _person().copyWith(
      displayMode: _suggested
          ? DuaDisplayMode.suggested
          : DuaDisplayMode.ownWords,
    );
    var seconds = 30;
    try {
      seconds = context.read<AppController>().settings.duaCardSeconds;
    } catch (_) {}
    return PopScope(
      canPop: false,
      child: DuaCardScreen(
        key: ValueKey(_suggested),
        people: [person],
        seconds: seconds,
        vibrationEnabled: false,
        ameenEnabled: false,
        countsForHeart: false,
      ),
    );
  }
}
