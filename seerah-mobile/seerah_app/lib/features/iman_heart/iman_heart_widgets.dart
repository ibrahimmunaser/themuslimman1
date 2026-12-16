import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' show ReadContext, WatchContext;

import '../../core/constants/app_constants.dart';
import '../../core/providers/app_theme_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/part_provider.dart' show courseLangProvider;
import '../../core/theme/app_colors.dart';
import '../../l10n/app_strings.dart';
import '../../l10n/salah_phrases.dart';
import '../salah/models/salah_prayer.dart';
import '../salah/services/quran_progress_service.dart';
import '../salah/state/app_controller.dart';
import 'iman_heart_service.dart';

/// The outline of the heart inside [box].
Path imanHeartPath(Rect box) {
  final w = box.width;
  final h = box.height;
  double x(double f) => box.left + w * f;
  double y(double f) => box.top + h * f;
  return Path()
    ..moveTo(x(0.5), y(0.94))
    ..cubicTo(x(0.18), y(0.72), x(0), y(0.50), x(0), y(0.30))
    ..cubicTo(x(0), y(0.12), x(0.14), y(0.04), x(0.27), y(0.04))
    ..cubicTo(x(0.38), y(0.04), x(0.46), y(0.10), x(0.5), y(0.20))
    ..cubicTo(x(0.54), y(0.10), x(0.62), y(0.04), x(0.73), y(0.04))
    ..cubicTo(x(0.86), y(0.04), x(1), y(0.12), x(1), y(0.30))
    ..cubicTo(x(1), y(0.50), x(0.82), y(0.72), x(0.5), y(0.94))
    ..close();
}

/// Draws the heart filled from the bottom up to [fill] (0 to 1). A full
/// heart glows.
class ImanHeartPainter extends CustomPainter {
  final double fill;
  final Color accent;
  final Color accentLight;
  final Color accentDark;
  final Color empty;

  /// Where the moving surface is in its ripple, 0 to 1.
  final double ripple;

  const ImanHeartPainter({
    required this.fill,
    required this.accent,
    required this.accentLight,
    required this.accentDark,
    required this.empty,
    this.ripple = 0,
  });

  /// The liquid's top edge: a soft wave across [box] at height [surface].
  Path _liquid(Rect box, double surface, double wave, double phase) {
    final path = Path()..moveTo(box.left, surface);
    const steps = 24;
    for (var i = 0; i <= steps; i++) {
      final f = i / steps;
      path.lineTo(
        box.left + box.width * f,
        surface + math.sin((f + phase) * math.pi * 2) * wave,
      );
    }
    return path
      ..lineTo(box.right, box.bottom)
      ..lineTo(box.left, box.bottom)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    // The large heart is drawn as glass. The small app-bar heart keeps
    // the same look with fewer layers so it stays crisp.
    final glass = s >= 60;
    final stroke = glass ? s * 0.024 : math.max(1.4, s * 0.055);
    final box = (Offset.zero & size).deflate(glass ? s * 0.05 : stroke);
    final heart = imanHeartPath(box);
    final level = fill.clamp(0.0, 1.0);
    const white = Color(0xFFFFFFFF);

    // The glow around the heart. Stronger the fuller it is.
    if (glass || level >= 1) {
      canvas.drawPath(
        heart,
        Paint()
          ..color = accentLight.withValues(
            alpha: glass ? 0.30 + level * 0.30 : 0.55,
          )
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            glass ? s * 0.10 : stroke * 2.2,
          ),
      );
    }

    if (glass) {
      // A thin halo, the heart's shape drawn a little larger.
      final halo = imanHeartPath(
        Rect.fromCenter(
          center: box.center.translate(0, -box.height * 0.01),
          width: box.width * 1.20,
          height: box.height * 1.20,
        ),
      );
      canvas.drawPath(
        halo,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.0, s * 0.009)
          ..color = accentLight.withValues(alpha: 0.38),
      );

      // The light pooling under the tip.
      final tip = Offset(box.center.dx, box.top + box.height * 0.97);
      canvas.drawOval(
        Rect.fromCenter(center: tip, width: s * 0.72, height: s * 0.07),
        Paint()
          ..color = accentLight.withValues(alpha: 0.55)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.035),
      );
      canvas.drawOval(
        Rect.fromCenter(center: tip, width: s * 0.30, height: s * 0.022),
        Paint()
          ..color = white.withValues(alpha: 0.75)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.012),
      );
    }

    // The glass body.
    canvas.drawPath(heart, Paint()..color = empty);
    if (glass) {
      canvas.drawPath(
        heart,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.55),
            radius: 1.0,
            colors: [
              white.withValues(alpha: 0.30),
              accentLight.withValues(alpha: 0.16),
              accent.withValues(alpha: 0.10),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(box),
      );
    }

    canvas.save();
    canvas.clipPath(heart);
    if (level > 0) {
      // The heart's shape spans 4% to 94% of the box height.
      final bottom = box.top + box.height * 0.94;
      final top = box.top + box.height * 0.04;
      final surface = bottom - (bottom - top) * level;
      final wave = level >= 1 ? 0.0 : box.height * 0.035;
      if (glass && wave > 0) {
        // The far side of the surface, paler, seen through the glass.
        canvas.drawPath(
          _liquid(box, surface - wave * 1.1, wave * 0.9, ripple + 0.5),
          Paint()
            ..color = Color.lerp(
              accentLight,
              white,
              0.45,
            )!.withValues(alpha: 0.80),
        );
      }
      final liquid = _liquid(box, surface, wave, ripple);
      canvas.drawPath(
        liquid,
        Paint()
          ..shader =
              LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: glass
                    ? [
                        Color.lerp(accentLight, white, 0.15)!,
                        accentLight,
                        accent,
                      ]
                    : [accentLight, accent, accentDark],
              ).createShader(
                glass
                    ? Rect.fromLTRB(box.left, surface, box.right, bottom)
                    : box,
              ),
      );
    }
    if (glass) {
      // Light caught just inside the rim.
      canvas.drawPath(
        heart,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.11
          ..color = white.withValues(alpha: 0.26)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.045),
      );
    }
    canvas.restore();

    // The rim.
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round;
    if (glass) {
      rim.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          white.withValues(alpha: 0.95),
          Color.lerp(accentLight, white, 0.35)!,
          accentLight,
        ],
      ).createShader(box);
    } else {
      rim.color = accent;
    }
    canvas.drawPath(heart, rim);

    if (glass) {
      // The bright streak on the left lobe.
      double x(double f) => box.left + box.width * f;
      double y(double f) => box.top + box.height * f;
      canvas.drawPath(
        Path()
          ..moveTo(x(0.085), y(0.33))
          ..cubicTo(x(0.075), y(0.20), x(0.15), y(0.115), x(0.26), y(0.105)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.032
          ..strokeCap = StrokeCap.round
          ..color = white.withValues(alpha: 0.80)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.006),
      );
    }
  }

  @override
  bool shouldRepaint(ImanHeartPainter old) =>
      old.fill != fill ||
      old.accent != accent ||
      old.accentLight != accentLight ||
      old.accentDark != accentDark ||
      old.empty != empty ||
      old.ripple != ripple;
}

/// Today's heart, drawn at [size]. It rises smoothly when the fill
/// changes and beats once each time the heart gains.
class ImanHeart extends StatefulWidget {
  final double size;

  const ImanHeart({super.key, this.size = 26});

  @override
  State<ImanHeart> createState() => _ImanHeartState();
}

class _ImanHeartState extends State<ImanHeart> with TickerProviderStateMixin {
  final _service = ImanHeartService.instance;

  /// One beat each time the heart gains.
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
    value: 1,
  );

  /// A burst of mini hearts each time the heart gains.
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
    value: 1,
  );

  /// The heart's steady life: breathing, the moving surface, and the mini
  /// hearts rising around it. Loops for as long as the heart is showing.
  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );
  late int _seenGains = _service.gains;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    _service.addListener(_onHeart);
    _service.load();
    _scheduleMidnight();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A phone set to reduce motion gets a still heart.
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _life.stop();
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
  }

  /// Empties the heart on screen when the day changes while it is showing.
  void _scheduleMidnight() {
    _midnight?.cancel();
    _midnight = Timer(_service.untilMidnight + const Duration(seconds: 1), () {
      if (!mounted) return;
      _service.refresh();
      _scheduleMidnight();
    });
  }

  void _onHeart() {
    if (!mounted) return;
    if (_service.gains != _seenGains) {
      _seenGains = _service.gains;
      _beat.forward(from: 0);
      _burst.forward(from: 0);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _service.removeListener(_onHeart);
    _beat.dispose();
    _burst.dispose();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final empty = Color.lerp(
      AppColors.background,
      AppColors.textPrimary,
      0.10,
    )!;
    final size = Size.square(widget.size);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: _service.today.fill),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, fill, _) => AnimatedBuilder(
        animation: Listenable.merge([_beat, _burst, _life]),
        builder: (context, _) {
          final life = _life.value;
          // A slow breath, like a resting heartbeat: a quick swell, a
          // smaller second one, then rest. Six beats in each loop.
          final beatAt = (life * 6) % 1;
          final breath =
              _pulse(beatAt, 0.00, 0.16) + _pulse(beatAt, 0.20, 0.14) * 0.55;
          // One bigger beat when the heart gains.
          final swell = math.sin(_beat.value * math.pi);
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: size,
                painter: _MiniHeartsPainter(
                  life: life,
                  burst: _burst.value,
                  fill: fill,
                  color: AppColors.goldLight,
                ),
              ),
              Transform.scale(
                scale: 1 + breath * 0.045 + swell * 0.22,
                child: CustomPaint(
                  size: size,
                  painter: ImanHeartPainter(
                    fill: fill,
                    ripple: (life * 4) % 1,
                    accent: AppColors.gold,
                    accentLight: AppColors.goldLight,
                    accentDark: AppColors.goldDark,
                    empty: empty,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// A single smooth bump that starts at [start] and lasts [length], both
  /// as parts of one beat.
  static double _pulse(double at, double start, double length) {
    final f = (at - start) / length;
    if (f <= 0 || f >= 1) return 0;
    return math.sin(f * math.pi);
  }
}

/// A heart with the iman heart's life that fills as [progress] runs from
/// 0 to 1: it beats, its surface moves, mini hearts rise around it, and it
/// pops with a burst when it becomes full.
class LivingHeart extends StatefulWidget {
  final double size;

  /// Runs from 0 (empty) to 1 (full).
  final Animation<double> progress;

  /// Shows the heart full, whatever [progress] says.
  final bool full;
  final Color accent;
  final Color accentLight;
  final Color accentDark;
  final Color empty;

  const LivingHeart({
    super.key,
    required this.progress,
    required this.accent,
    required this.accentLight,
    required this.accentDark,
    required this.empty,
    this.full = false,
    this.size = 84,
  });

  @override
  State<LivingHeart> createState() => _LivingHeartState();
}

class _LivingHeartState extends State<LivingHeart>
    with TickerProviderStateMixin {
  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  /// The pop and the flying mini hearts when the heart becomes full.
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
    value: 1,
  );
  bool _wasFull = false;

  bool get _isFull => widget.full || widget.progress.value >= 1;

  @override
  void initState() {
    super.initState();
    _wasFull = _isFull;
    widget.progress.addListener(_onProgress);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _life.stop();
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
  }

  @override
  void didUpdateWidget(LivingHeart old) {
    super.didUpdateWidget(old);
    if (old.progress != widget.progress) {
      old.progress.removeListener(_onProgress);
      widget.progress.addListener(_onProgress);
    }
    _onProgress();
  }

  void _onProgress() {
    final full = _isFull;
    if (full && !_wasFull) _burst.forward(from: 0);
    _wasFull = full;
  }

  @override
  void dispose() {
    widget.progress.removeListener(_onProgress);
    _life.dispose();
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = Size.square(widget.size);
    return AnimatedBuilder(
      animation: Listenable.merge([widget.progress, _life, _burst]),
      builder: (context, _) {
        final fill = _isFull ? 1.0 : widget.progress.value.clamp(0.0, 1.0);
        final life = _life.value;
        // The heart beats faster and stronger the fuller it gets.
        final beatAt = (life * 8) % 1;
        final breath =
            _ImanHeartState._pulse(beatAt, 0.00, 0.16) +
            _ImanHeartState._pulse(beatAt, 0.20, 0.14) * 0.55;
        final pop = math.sin(_burst.value * math.pi);
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: size,
              painter: _MiniHeartsPainter(
                life: life,
                burst: _burst.value,
                fill: fill,
                color: widget.accentLight,
              ),
            ),
            Transform.scale(
              scale: 1 + breath * (0.05 + fill * 0.05) + pop * 0.22,
              child: CustomPaint(
                size: size,
                painter: ImanHeartPainter(
                  fill: fill,
                  ripple: (life * 4) % 1,
                  accent: widget.accent,
                  accentLight: widget.accentLight,
                  accentDark: widget.accentDark,
                  empty: widget.empty,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Mini hearts around the big one. A few always drift upward, more of
/// them the fuller the heart is, and a burst flies out when it gains.
class _MiniHeartsPainter extends CustomPainter {
  final double life;
  final double burst;
  final double fill;
  final Color color;

  const _MiniHeartsPainter({
    required this.life,
    required this.burst,
    required this.fill,
    required this.color,
  });

  static const _driftCount = 10;
  static const _burstCount = 9;

  /// Fixed, scattered values so each mini heart keeps its own path.
  static final List<double> _scatter = () {
    final random = math.Random(33);
    return List.generate(
      (_driftCount + _burstCount) * 4,
      (_) => random.nextDouble(),
    );
  }();

  void _heart(Canvas canvas, Offset center, double width, double alpha) {
    if (alpha <= 0.01 || width <= 0.5) return;
    canvas.drawPath(
      imanHeartPath(
        Rect.fromCenter(center: center, width: width, height: width),
      ),
      Paint()..color = color.withValues(alpha: alpha.clamp(0.0, 1.0)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = size.center(Offset.zero);
    final level = fill.clamp(0.0, 1.0);

    // Drifting hearts: two at rest, up to ten when full.
    final showing = 2 + (level * (_driftCount - 2)).round();
    for (var i = 0; i < showing; i++) {
      final a = _scatter[i * 4];
      final b = _scatter[i * 4 + 1];
      final c = _scatter[i * 4 + 2];
      final d = _scatter[i * 4 + 3];
      // Whole turns per loop, so the loop joins without a jump.
      final turns = 2 + (i % 2);
      final p = (life * turns + a) % 1;
      // Left or right of the heart, never across its middle.
      final side = i.isEven ? -1.0 : 1.0;
      final x =
          center.dx +
          side * s * (0.42 + b * 0.36) +
          math.sin((p + c) * math.pi * 2) * s * 0.06;
      final y = center.dy + s * (0.42 - p * (1.0 + d * 0.35));
      // Full opacity at the peak of each heart's rise; it only fades at the
      // very start/end of its path (sin(p*pi) still shapes that fade-in and
      // fade-out), never dimmed by how full the big heart is.
      final alpha = math.sin(p * math.pi);
      _heart(canvas, Offset(x, y), s * (0.09 + c * 0.09), alpha);
    }

    // The burst when the heart gains.
    if (burst > 0 && burst < 1) {
      final out = Curves.easeOutCubic.transform(burst);
      for (var i = 0; i < _burstCount; i++) {
        final base = (_driftCount + i) * 4;
        final a = _scatter[base];
        final b = _scatter[base + 1];
        // Fan out over the top half.
        final angle = math.pi * (1.08 + (i + a * 0.6) / _burstCount * 0.84);
        final reach = s * (0.55 + b * 0.55) * out;
        final at =
            center +
            Offset(math.cos(angle) * reach, math.sin(angle) * reach) -
            Offset(0, s * 0.25 * burst);
        _heart(canvas, at, s * (0.12 + a * 0.10), 1 - burst);
      }
    }
  }

  @override
  bool shouldRepaint(_MiniHeartsPainter old) =>
      old.life != life ||
      old.burst != burst ||
      old.fill != fill ||
      old.color != color;
}

/// The small heart for an app bar. Tapping it opens today's heart.
class ImanHeartButton extends ConsumerWidget {
  const ImanHeartButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    ref.watch(appThemeProvider);
    return IconButton(
      key: const ValueKey('iman-heart-button'),
      tooltip: t(lang, 'imanHeartTitle'),
      onPressed: () => showImanHeartSheet(context),
      icon: const ImanHeart(),
    );
  }
}

/// Opens today's heart: how full it is, the five prayers to mark as
/// prayed, and the other acts of worship that fill it.
Future<void> showImanHeartSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (context) => const ImanHeartSheet(),
  );
}

class ImanHeartSheet extends ConsumerStatefulWidget {
  const ImanHeartSheet({super.key});

  @override
  ConsumerState<ImanHeartSheet> createState() => _ImanHeartSheetState();
}

class _ImanHeartSheetState extends ConsumerState<ImanHeartSheet> {
  final _service = ImanHeartService.instance;
  int _versesToday = 0;
  int _verseGoal = 10;

  @override
  void initState() {
    super.initState();
    _service.addListener(_onHeart);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncPrayers();
      _loadQuran();
    });
  }

  Future<void> _loadQuran() async {
    final goal = await QuranProgressService.instance.getDailyGoal();
    final read = await QuranProgressService.instance.versesCountedToday();
    if (!mounted) return;
    setState(() {
      _verseGoal = goal <= 0 ? 10 : goal;
      _versesToday = read.length;
    });
  }

  /// Prayers already marked as completed elsewhere count here too.
  void _syncPrayers() {
    if (!mounted) return;
    final controller = context.read<AppController?>();
    if (controller == null) return;
    for (final prayer in SalahPrayer.values) {
      if (controller.isPrayerCompletedToday(prayer)) {
        _service.setPrayer(prayer.name, true);
      }
    }
  }

  void _onHeart() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _service.removeListener(_onHeart);
    super.dispose();
  }

  Future<void> _togglePrayer(SalahPrayer prayer, bool prayed) async {
    HapticFeedback.selectionClick();
    final controller = context.read<AppController?>();
    if (controller == null) {
      await _service.setPrayer(prayer.name, prayed);
    } else if (prayed) {
      await controller.markPrayerCompleted(prayer);
    } else {
      await controller.unmarkPrayerCompleted(prayer);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    ref.watch(appThemeProvider);
    final controller = context.watch<AppController?>();
    final day = _service.today;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              const ImanHeart(key: ValueKey('iman-heart-large'), size: 124),
              const SizedBox(height: 14),
              Text(
                t(lang, 'imanHeartTitle'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                t(lang, day.isFull ? 'imanHeartFull' : 'imanHeartSubtitle'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.45,
                  color: day.isFull ? AppColors.gold : AppColors.textSecondary,
                  fontWeight: day.isFull ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                tv(lang, 'imanHeartPrayersLogged', {'n': day.prayerCount}),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final prayer in SalahPrayer.values)
                    _PrayerChip(
                      key: ValueKey('iman-heart-prayer-${prayer.name}'),
                      label: translateSalah(lang, prayer.displayName),
                      prayed: day.prayers.contains(prayer.name),
                      enabled:
                          day.prayers.contains(prayer.name) ||
                          (controller?.hasPrayerEnteredToday(prayer) ?? true),
                      onChanged: (value) => _togglePrayer(prayer, value),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                t(lang, 'imanHeartPrayed'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 18),
              _SourceRow(
                icon: Icons.menu_book_rounded,
                label: t(lang, 'imanHeartQuran'),
                detail: tv(lang, 'imanHeartVerseCount', {
                  'n': _versesToday,
                  'goal': _verseGoal,
                }),
                progress: _verseGoal == 0
                    ? 0
                    : (_versesToday / _verseGoal).clamp(0.0, 1.0),
                showBar: true,
              ),
              _SourceRow(
                icon: Icons.blur_circular_rounded,
                label: t(lang, 'imanHeartTasbeeh'),
                done: day.roundCount >= ImanHeartRules.tasbeehRoundGoal,
              ),
              _SourceRow(
                icon: Icons.auto_stories_rounded,
                label: t(lang, 'imanHeartSeerah'),
                done: day.lessonCount >= ImanHeartRules.lessonGoal,
                onTap: day.lessonCount >= ImanHeartRules.lessonGoal
                    ? null
                    : () {
                        final access = ref.read(authProvider).hasAccess;
                        Navigator.of(context).pop();
                        context.push(
                          access
                              ? '/course'
                              : '/part/${AppConstants.kFreePartNumber}',
                        );
                      },
              ),
              _SourceRow(
                icon: Icons.volunteer_activism_rounded,
                label: t(lang, 'imanHeartDua'),
                done: day.duaCount >= ImanHeartRules.duaPeopleGoal,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One of the five prayers. Tap to mark it as prayed, tap again to take
/// it back. Waits, dimmed, until the prayer's time has entered.
class _PrayerChip extends StatelessWidget {
  final String label;
  final bool prayed;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _PrayerChip({
    super.key,
    required this.label,
    required this.prayed,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = prayed
        ? AppColors.onGold
        : enabled
        ? AppColors.textPrimary
        : AppColors.textMuted;
    return Semantics(
      button: true,
      checked: prayed,
      enabled: enabled,
      child: Material(
        color: prayed ? AppColors.gold : Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(
            color: prayed
                ? AppColors.gold
                : enabled
                ? AppColors.gold.withValues(alpha: 0.7)
                : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? () => onChanged(!prayed) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    prayed
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: foreground,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: foreground,
                      ),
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

/// One other act of worship. A counted goal shows its numbers and a bar.
/// A single action shows a check once it is done.
class _SourceRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? detail;
  final double progress;
  final bool showBar;
  final bool done;
  final VoidCallback? onTap;

  const _SourceRow({
    required this.icon,
    required this.label,
    this.detail,
    this.progress = 0,
    this.showBar = false,
    this.done = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    final finished = done || (showBar && value >= 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        // The count is not a flex sibling of the label. A flex factor would
        // reserve half the row even for a short "1 / 5", and the bar would
        // stop halfway across. Cap the count so a long translation ellipsizes
        // instead of overflowing, and let the label keep whatever is left.
        final maxDetail = constraints.maxWidth.isFinite
            ? constraints.maxWidth * 0.48
            : 180.0;
        final row = Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.3,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (showBar) ...[
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 6,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color.lerp(
                              AppColors.surface,
                              AppColors.textPrimary,
                              0.14,
                            ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: FractionallySizedBox(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: value == 0 ? 0.001 : value,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: value == 0
                                    ? Colors.transparent
                                    : AppColors.gold,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (showBar && detail != null)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxDetail),
                  child: Text(
                    detail!,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else if (finished)
                Icon(
                  Icons.check_circle_rounded,
                  size: 22,
                  color: AppColors.gold,
                )
              else
                Icon(
                  Icons.radio_button_unchecked_rounded,
                  size: 22,
                  color: AppColors.textMuted,
                ),
            ],
          ),
        );
        if (onTap == null) return row;
        return InkWell(onTap: onTap, child: row);
      },
    );
  }
}
