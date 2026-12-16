import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_theme_provider.dart';
import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/course_numbers.dart';
import '../../iman_heart/iman_heart_widgets.dart';
import '../data/dua_citation.dart';
import '../data/tasbeeh_dhikr.dart';
import '../models/dua_library_models.dart';
import '../providers/tasbeeh_provider.dart';
import '../widgets/tasbeeh_beads.dart';

/// A number in the app language's digits. Chinese keeps standard digits,
/// as the rest of the app does for plain counts.
String tasbeehNumber(String lang, int n) =>
    lang == 'zh' ? '$n' : formatCourseNumber(lang, n);

/// A phrase with one `{n}` number in it.
String _withNumber(String lang, String key, int n) =>
    t(lang, key).replaceAll('{n}', tasbeehNumber(lang, n));

TasbeehColors _themeColors() => TasbeehColors(
  accent: AppColors.gold,
  accentLight: AppColors.goldLight,
  accentDark: AppColors.goldDark,
  background: AppColors.background,
  surface: AppColors.card,
  text: AppColors.textPrimary,
  muted: AppColors.textMuted,
  isDark: AppColors.isDark,
);

/// The Tasbeeh counter: pick a dhikr, pick how many times, and tap. Each
/// tap slides a bead across the string and moves the ring forward. The
/// count is saved as you go, so leaving the page keeps your place.
class TasbeehScreen extends ConsumerStatefulWidget {
  const TasbeehScreen({super.key});

  @override
  ConsumerState<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends ConsumerState<TasbeehScreen>
    with TickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
    value: 1,
  );
  late final AnimationController _celebrate = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );

  @override
  void dispose() {
    _slide.dispose();
    _celebrate.dispose();
    super.dispose();
  }

  void _count() {
    final result = ref.read(tasbeehProvider.notifier).tap();
    _slide.forward(from: 0);
    if (result == TasbeehTap.completed) {
      HapticFeedback.heavyImpact();
      _celebrate.forward(from: 0);
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _undo() {
    HapticFeedback.selectionClick();
    ref.read(tasbeehProvider.notifier).undo();
    _slide.value = 1;
  }

  Future<void> _reset(String lang) async {
    final state = ref.read(tasbeehProvider);
    if (state.count == 0 && state.completedRounds == 0) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.border),
        ),
        content: Text(
          t(lang, 'tasbeehResetQuestion'),
          style: TextStyle(
            fontSize: 16,
            height: 1.4,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              t(lang, 'tasbeehCancel'),
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              t(lang, 'tasbeehReset'),
              style: TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    HapticFeedback.mediumImpact();
    ref.read(tasbeehProvider.notifier).reset();
    _slide.value = 1;
  }

  Future<void> _chooseDhikr(String lang) async {
    final state = ref.read(tasbeehProvider);
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => _DhikrSheet(lang: lang, state: state),
    );
    if (picked == null || !mounted) return;
    HapticFeedback.selectionClick();
    ref.read(tasbeehProvider.notifier).select(picked);
    _slide.value = 1;
  }

  Future<void> _chooseGoal(String lang, DuaEntry entry) async {
    final state = ref.read(tasbeehProvider);
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) =>
          _GoalSheet(lang: lang, entry: entry, current: state.goal),
    );
    if (picked == null || !mounted) return;
    var goal = picked;
    if (picked == _GoalSheet.custom) {
      final typed = await _askNumber(lang, state.goal);
      if (typed == null || !mounted) return;
      goal = typed;
    }
    HapticFeedback.selectionClick();
    ref.read(tasbeehProvider.notifier).setGoal(goal);
    _slide.value = 1;
  }

  Future<int?> _askNumber(String lang, int current) {
    return showDialog<int>(
      context: context,
      builder: (context) => _NumberDialog(lang: lang, initial: current),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    // Rebuilds with the new colours when the theme changes.
    ref.watch(appThemeProvider);
    final state = ref.watch(tasbeehProvider);
    final entry = tasbeehDhikrById(state.dhikrId);
    final colors = _themeColors();
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          t(lang, 'tasbeehTitle'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [ImanHeartButton()],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: screenHeight * 0.31),
                child: _DhikrCard(
                  entry: entry,
                  lang: lang,
                  onTap: () => _chooseDhikr(lang),
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                button: true,
                label: t(lang, 'tapToCount'),
                value: tasbeehNumber(lang, state.count),
                child: GestureDetector(
                  key: const ValueKey('tasbeeh-tap-area'),
                  behavior: HitTestBehavior.opaque,
                  onTap: state.loaded ? _count : null,
                  child: _Counter(
                    state: state,
                    lang: lang,
                    colors: colors,
                    slide: _slide,
                    celebrate: _celebrate,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: _PillButton(
                      key: const ValueKey('tasbeeh-undo'),
                      icon: Icons.undo_rounded,
                      label: t(lang, 'tasbeehUndo'),
                      onPressed: state.count > 0 ? _undo : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _PillButton(
                      key: const ValueKey('tasbeeh-goal'),
                      icon: Icons.flag_rounded,
                      label: state.goal == 0
                          ? t(lang, 'tasbeehNoLimit')
                          : _withNumber(lang, 'tasbeehGoal', state.goal),
                      onPressed: () => _chooseGoal(lang, entry),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _PillButton(
                      key: const ValueKey('tasbeeh-reset'),
                      icon: Icons.refresh_rounded,
                      label: t(lang, 'tasbeehReset'),
                      onPressed: state.count > 0 || state.completedRounds > 0
                          ? () => _reset(lang)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What to say: the Arabic, how to read it, what it means, and where it
/// is from. Tapping it opens the list of dhikr.
class _DhikrCard extends StatelessWidget {
  final DuaEntry entry;
  final String lang;
  final VoidCallback onTap;

  const _DhikrCard({
    required this.entry,
    required this.lang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final reading = tasbeehReadingLine(entry, lang);
    final meaning = entry.textFor(lang).text.translation;
    final long = entry.arabic.length > 90;
    final cardColor = Color.lerp(
      AppColors.background,
      AppColors.textPrimary,
      0.06,
    )!;

    return Material(
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('tasbeeh-dhikr-card'),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
                child: Column(
                  children: [
                    Text(
                      entry.arabic,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: long ? 20 : 27,
                        height: 1.7,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (reading != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        reading,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.4,
                          fontStyle: FontStyle.italic,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                    if (lang != 'ar') ...[
                      const SizedBox(height: 6),
                      Text(
                        meaning,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      localizeDuaSource(lang, entry.source),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.swap_horiz_rounded,
                    size: 18,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      t(lang, 'tasbeehChooseDhikr'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The ring and the beads are one tap target. The hint sits directly
/// under the ring so the place to tap is obvious.
class _Counter extends StatelessWidget {
  final TasbeehState state;
  final String lang;
  final TasbeehColors colors;
  final AnimationController slide;
  final AnimationController celebrate;

  const _Counter({
    required this.state,
    required this.lang,
    required this.colors,
    required this.slide,
    required this.celebrate,
  });

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final goal = state.goal;
    final count = state.count;
    final progress = goal > 0 ? (count / goal).clamp(0.0, 1.0) : 0.0;
    final complete = state.isComplete;
    final rounds = state.completedRounds;

    final hint = complete ? t(lang, 'tasbeehCompleted') : t(lang, 'tapToCount');
    final below = complete
        ? t(lang, 'tasbeehNextRound')
        : rounds > 0
        ? _withNumber(lang, 'tasbeehRounds', rounds)
        : null;

    return LayoutBuilder(
      builder: (context, box) {
        const beadsHeight = 84.0;
        final ring = math
            .min(box.maxWidth * 0.62, box.maxHeight - beadsHeight - 86)
            .clamp(110.0, 260.0);

        return FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: box.maxWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: ring,
                  height: ring,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: progress),
                    duration: const Duration(milliseconds: 380),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => CustomPaint(
                      painter: TasbeehRingPainter(
                        progress: value,
                        pulse: slide,
                        celebrate: celebrate,
                        colors: colors,
                        rtl: rtl,
                      ),
                      child: child,
                    ),
                    child: Center(
                      child: AnimatedBuilder(
                        animation: slide,
                        builder: (context, child) => Transform.scale(
                          scale: 1 + 0.09 * math.sin(math.pi * slide.value),
                          child: child,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: ring * 0.2),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  tasbeehNumber(lang, count),
                                  key: const ValueKey('tasbeeh-count'),
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: ring * 0.3,
                                    height: 1.1,
                                    fontWeight: FontWeight.w700,
                                    color: complete
                                        ? AppColors.gold
                                        : AppColors.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              if (goal > 0)
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '/ ${tasbeehNumber(lang, goal)}',
                                    textDirection: TextDirection.ltr,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: ring * 0.095,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    child: Column(
                      key: ValueKey('$hint|$below'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          hint,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: complete ? 16 : 14,
                            fontWeight: complete
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: complete
                                ? AppColors.gold
                                : AppColors.textSecondary,
                          ),
                        ),
                        if (below != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            below,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                TasbeehBeads(
                  count: count,
                  goal: goal,
                  slide: slide,
                  colors: colors,
                  height: beadsHeight,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback? onPressed;

  const _PillButton({
    super.key,
    required this.icon,
    required this.label,
    this.filled = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final foreground = filled
        ? AppColors.onGold
        : enabled
        ? AppColors.textPrimary
        : AppColors.textMuted.withValues(alpha: 0.6);
    return Material(
      color: filled ? AppColors.gold : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: filled
              ? AppColors.gold
              : enabled
              ? AppColors.gold.withValues(alpha: 0.6)
              : AppColors.border,
          width: 1.2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 19, color: foreground),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final String title;
  const _SheetHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 10),
        Container(
          width: 42,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.textMuted.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// The list of dhikr to pick from, each with its saved count.
class _DhikrSheet extends StatelessWidget {
  final String lang;
  final TasbeehState state;

  const _DhikrSheet({required this.lang, required this.state});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetHeader(t(lang, 'tasbeehChooseDhikr')),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: kTasbeehDhikr.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final entry = kTasbeehDhikr[i];
                  final selected = entry.id == state.dhikrId;
                  final count = state.countFor(entry.id);
                  final goal = state.goalFor(entry.id);
                  final reading = tasbeehReadingLine(entry, lang);
                  return Material(
                    color: selected
                        ? AppColors.gold.withValues(alpha: 0.12)
                        : AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: selected ? AppColors.gold : AppColors.border,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey('tasbeeh-pick-${entry.id}'),
                      onTap: () => Navigator.of(context).pop(entry.id),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              entry.arabic,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 20,
                                height: 1.6,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (reading != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                reading,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.ltr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.readableOn(
                                    selected
                                        ? Color.alphaBlend(
                                            AppColors.gold.withValues(
                                              alpha: 0.12,
                                            ),
                                            AppColors.surface,
                                          )
                                        : AppColors.background,
                                    AppColors.gold,
                                  ),
                                ),
                              ),
                            ],
                            if (lang != 'ar') ...[
                              const SizedBox(height: 2),
                              Text(
                                entry.textFor(lang).text.translation,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.35,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                            if (count > 0) ...[
                              const SizedBox(height: 6),
                              Text(
                                goal > 0
                                    ? '${tasbeehNumber(lang, count)} / '
                                          '${tasbeehNumber(lang, goal)}'
                                    : tasbeehNumber(lang, count),
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How many times to say it. Pops the chosen number, 0 for no limit, or
/// [custom] to type one.
class _GoalSheet extends StatelessWidget {
  static const custom = -1;

  final String lang;
  final DuaEntry entry;
  final int current;

  const _GoalSheet({
    required this.lang,
    required this.entry,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    final narrated = entry.repetitions;
    final options = <int>{
      if (narrated != null) narrated,
      33,
      99,
      100,
      500,
      1000,
    }.toList()..sort();
    final isCustom = current > 0 && !options.contains(current);

    Widget chip(String label, int value, {bool selected = false}) {
      return Material(
        color: selected ? AppColors.gold : AppColors.background,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.gold : AppColors.border,
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('tasbeeh-goal-$value'),
          onTap: () => Navigator.of(context).pop(value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 64, minHeight: 46),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.onGold : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetHeader(t(lang, 'tasbeehHowMany')),
            if (narrated != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  '${tv(lang, 'duaRepeatTimes', {'n': tasbeehNumber(lang, narrated)})}'
                  ' · ${localizeDuaSource(lang, entry.repetitionSource ?? entry.source)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final n in options)
                  chip(tasbeehNumber(lang, n), n, selected: n == current),
                chip(
                  isCustom
                      ? '${t(lang, 'tasbeehCustom')}: '
                            '${tasbeehNumber(lang, current)}'
                      : t(lang, 'tasbeehCustom'),
                  custom,
                  selected: isCustom,
                ),
                chip(t(lang, 'tasbeehNoLimit'), 0, selected: current == 0),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps only digits, and writes the Arabic-Indic, Persian, Devanagari and
/// Bengali ones as 0-9. The goal sheet shows its numbers in those digits, so a
/// phone keyboard in the same language may type them; `digitsOnly` would
/// silently drop every one.
class AsciiDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final out = StringBuffer();
    var cursor = newValue.selection.baseOffset;
    var kept = 0;
    final text = newValue.text;
    for (var i = 0; i < text.length; i++) {
      final unit = text.codeUnitAt(i);
      int? digit;
      if (unit >= 0x30 && unit <= 0x39) {
        digit = unit - 0x30;
      } else if (unit >= 0x0660 && unit <= 0x0669) {
        digit = unit - 0x0660;
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        digit = unit - 0x06F0;
      } else if (unit >= 0x0966 && unit <= 0x096F) {
        digit = unit - 0x0966;
      } else if (unit >= 0x09E6 && unit <= 0x09EF) {
        digit = unit - 0x09E6;
      }
      if (digit == null) {
        if (i < cursor) cursor--;
        continue;
      }
      out.write(digit);
      kept++;
    }
    final result = out.toString();
    cursor = cursor.clamp(0, kept);
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

class _NumberDialog extends StatefulWidget {
  final String lang;
  final int initial;

  const _NumberDialog({required this.lang, required this.initial});

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final TextEditingController _text =
      TextEditingController(text: widget.initial > 0 ? '${widget.initial}' : '')
        ..selection = TextSelection(
          baseOffset: 0,
          // Select the current goal so typing replaces it instead of appending.
          extentOffset: widget.initial > 0 ? '${widget.initial}'.length : 0,
        );

  int? get _value {
    final n = int.tryParse(_text.text.trim());
    if (n == null || n < 1 || n > kTasbeehMaxGoal) return null;
    return n;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _value;
    if (value != null) Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppColors.border),
      ),
      title: Text(
        t(lang, 'tasbeehHowMany'),
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      content: TextField(
        key: const ValueKey('tasbeeh-custom-field'),
        controller: _text,
        autofocus: true,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLength: 4,
        inputFormatters: [AsciiDigitsFormatter()],
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
        cursorColor: AppColors.gold,
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          counterText: '',
          helperText: t(lang, 'tasbeehNumberHint'),
          helperMaxLines: 2,
          helperStyle: TextStyle(color: AppColors.textSecondary),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.border),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.gold, width: 2),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            t(lang, 'tasbeehCancel'),
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        TextButton(
          onPressed: _value == null ? null : _submit,
          child: Text(
            t(lang, 'tasbeehSet'),
            style: TextStyle(
              color: _value == null ? AppColors.textMuted : AppColors.gold,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
