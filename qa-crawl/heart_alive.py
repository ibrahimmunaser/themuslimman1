# -*- coding: utf-8 -*-
"""Makes the iman heart alive: breathing, moving surface, rising mini hearts."""
import io

P = 'seerah-mobile/seerah_app/lib/features/iman_heart/iman_heart_widgets.dart'
s = io.open(P, encoding='utf-8', newline='').read()
crlf = '\r\n' in s
s = s.replace('\r\n', '\n')


def rep(old, new):
    global s
    assert s.count(old) == 1, old[:50]
    s = s.replace(old, new)


# Painter: moving surface.
rep("  final Color empty;\n\n  const ImanHeartPainter({",
    "  final Color empty;\n\n  /// Where the moving surface is in its ripple, 0 to 1.\n"
    "  final double ripple;\n\n  const ImanHeartPainter({")
rep("    required this.empty,\n  });",
    "    required this.empty,\n    this.ripple = 0,\n  });")
rep("math.sin(f * math.pi * 2) * wave",
    "math.sin((f + ripple) * math.pi * 2) * wave")
rep("      old.empty != empty;", "      old.empty != empty ||\n      old.ripple != ripple;")

start = s.index("class _ImanHeartState extends State<ImanHeart>")
end = s.index("/// The small heart for an app bar.")
NEW = r'''class _ImanHeartState extends State<ImanHeart>
    with TickerProviderStateMixin {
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
    _midnight = Timer(
      _service.untilMidnight + const Duration(seconds: 1),
      () {
        if (!mounted) return;
        _service.refresh();
        _scheduleMidnight();
      },
    );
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
      imanHeartPath(Rect.fromCenter(center: center, width: width, height: width)),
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
      final alpha = math.sin(p * math.pi) * (0.35 + level * 0.5);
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
        final angle =
            math.pi * (1.08 + (i + a * 0.6) / _burstCount * 0.84);
        final reach = s * (0.55 + b * 0.55) * out;
        final at =
            center +
            Offset(math.cos(angle) * reach, math.sin(angle) * reach) -
            Offset(0, s * 0.25 * burst);
        _heart(canvas, at, s * (0.12 + a * 0.10), (1 - burst) * 0.95);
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

'''
s = s[:start] + NEW + s[end:]
if crlf:
    s = s.replace('\n', '\r\n')
io.open(P, 'w', encoding='utf-8', newline='').write(s)
print('ok')
