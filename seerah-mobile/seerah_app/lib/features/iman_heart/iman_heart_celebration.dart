import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_theme_provider.dart';
import '../../core/providers/part_provider.dart' show courseLangProvider;
import '../../core/theme/app_colors.dart';
import '../../l10n/app_strings.dart';
import 'iman_heart_service.dart';
import 'iman_heart_widgets.dart';

/// The full-screen moment when today's heart becomes full.
///
/// Sits above every screen. It stays out of the way until the heart
/// fills, then the heart rises to the middle of the screen, spins, lands
/// with a burst of light and small hearts, and beats. It plays once a
/// day. A tap closes it early.
class ImanHeartCelebration extends ConsumerStatefulWidget {
  const ImanHeartCelebration({super.key});

  @override
  ConsumerState<ImanHeartCelebration> createState() =>
      _ImanHeartCelebrationState();
}

class _ImanHeartCelebrationState extends ConsumerState<ImanHeartCelebration>
    with TickerProviderStateMixin {
  final _service = ImanHeartService.instance;

  /// The whole celebration, start to end.
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5600),
  );

  /// The quick fade when the user taps to close it early.
  late final AnimationController _close = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  /// The part of the play where the heart reaches the middle.
  static const _landAt = 0.36;

  Timer? _startTimer;
  bool _showing = false;
  bool _landed = false;
  late int _seenPreview;

  @override
  void initState() {
    super.initState();
    _seenPreview = _service.celebrationPreview;
    _service.addListener(_onHeart);
    _play.addListener(_onTick);
    _play.addStatusListener((status) {
      if (status == AnimationStatus.completed) _end();
    });
  }

  void _onHeart() {
    if (!mounted) return;
    if (_service.celebrationPreview != _seenPreview) {
      _seenPreview = _service.celebrationPreview;
      _startTimer?.cancel();
      _startTimer = null;
      _begin(mark: false);
      return;
    }
    if (_showing || _startTimer != null) return;
    if (!_service.celebrationPending) return;
    // A short wait lets the heart on screen finish filling first.
    _startTimer = Timer(
      const Duration(milliseconds: 650),
      () => _begin(mark: true),
    );
  }

  void _begin({required bool mark}) {
    _startTimer = null;
    if (!mounted) return;
    if (mark) {
      if (!_service.celebrationPending) return;
      _service.markCelebrated();
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _showing = true;
      _landed = false;
    });
    _close.value = 0;
    _play.forward(from: 0);
  }

  void _onTick() {
    if (!_landed && _play.value >= _landAt) {
      _landed = true;
      HapticFeedback.heavyImpact();
    }
  }

  void _dismiss() {
    if (!_showing || _close.isAnimating) return;
    _close.forward().whenComplete(_end);
  }

  void _end() {
    if (!mounted) return;
    _play.stop();
    setState(() => _showing = false);
    // The heart filled while a preview was playing, so play it for real.
    if (_service.celebrationPending && _startTimer == null) {
      _startTimer = Timer(
        const Duration(milliseconds: 400),
        () => _begin(mark: true),
      );
    }
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _service.removeListener(_onHeart);
    _play.dispose();
    _close.dispose();
    super.dispose();
  }

  static double _interval(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  /// A resting heartbeat: a strong beat, a softer one, then rest.
  static double _beat(double at) {
    double bump(double start, double length) {
      final f = (at - start) / length;
      if (f <= 0 || f >= 1) return 0;
      return math.sin(f * math.pi);
    }

    return bump(0.00, 0.18) + bump(0.22, 0.16) * 0.55;
  }

  @override
  Widget build(BuildContext context) {
    if (!_showing) return const SizedBox.shrink();
    final lang = ref.watch(courseLangProvider);
    ref.watch(appThemeProvider);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final message = t(lang, 'imanHeartFull');

    return Semantics(
      liveRegion: true,
      label: message,
      button: true,
      onTap: _dismiss,
      child: GestureDetector(
        key: const ValueKey('iman-heart-celebration'),
        behavior: HitTestBehavior.opaque,
        onTap: _dismiss,
        child: Material(
          type: MaterialType.transparency,
          child: AnimatedBuilder(
            animation: Listenable.merge([_play, _close]),
            builder: (context, _) => _scene(
              context,
              time: _play.value,
              closing: _close.value,
              still: still,
              message: message,
            ),
          ),
        ),
      ),
    );
  }

  /// One frame of the celebration, [time] of the way through (0 to 1).
  /// [closing] runs 0 to 1 while it fades out early.
  static Widget _scene(
    BuildContext context, {
    required double time,
    required double closing,
    required bool still,
    required String message,
    bool flat = false,
    double riseFrom = 0.42,
  }) {
    final shown =
        _interval(time, 0, 0.07) *
        (1 - _interval(time, 0.90, 1)) *
        (1 - closing);
    // 0 to 1 while the heart travels to the middle.
    final arrive = still ? 1.0 : _interval(time, 0.03, _landAt);
    // 0 to 1 from the landing until the end.
    final after = _interval(time, _landAt, 0.92);
    final words = _interval(time, _landAt + 0.07, _landAt + 0.19);

    return Opacity(
      opacity: shown.clamp(0.0, 1.0),
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.biggest;
          final heartSize = math.min(210.0, size.shortestSide * 0.52);
          final middle = Offset(size.width / 2, size.height * 0.42);
          final rise = Curves.easeOutCubic.transform(arrive);
          final grow = Curves.easeOutBack.transform(arrive);
          // Two full turns that slow to a stop facing forward.
          final turn = (1 - rise) * math.pi * 4;
          final beat = still
              ? 0.0
              : _beat((after * 7) % 1) * (after > 0 ? 1 : 0);
          // The squeeze and bounce at the moment it lands.
          final land = still
              ? 0.0
              : math.sin(_interval(after, 0, 0.09) * math.pi);
          final scale = (0.2 + grow * 0.8) + land * 0.22 + beat * 0.07;
          final heartAt = Offset(
            middle.dx,
            middle.dy + (1 - rise) * size.height * riseFrom,
          );

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _CelebrationPainter(
                    middle: middle,
                    heartSize: heartSize,
                    arrive: arrive,
                    after: after,
                    time: time,
                    still: still,
                    background: AppColors.background,
                    accent: AppColors.gold,
                    accentLight: AppColors.goldLight,
                  ),
                ),
              ),
              Positioned(
                left: heartAt.dx - heartSize / 2,
                top: heartAt.dy - heartSize / 2,
                width: heartSize,
                height: heartSize,
                child: flat
                    // The same heart that was filling, now full. It
                    // grows and beats, with no turning.
                    ? Transform.scale(
                        scale: scale,
                        child: LivingHeart(
                          size: heartSize,
                          progress: const AlwaysStoppedAnimation(1),
                          full: true,
                          accent: AppColors.gold,
                          accentLight: AppColors.goldLight,
                          accentDark: AppColors.goldDark,
                          empty: AppColors.surface,
                        ),
                      )
                    : _SolidHeart(
                        // After it lands it sways a little, so its
                        // sides keep showing.
                        turn: still
                            ? 0
                            : turn +
                                  math.sin(after * math.pi * 6) *
                                      0.30 *
                                      (1 - after),
                        scale: scale,
                        depth: heartSize * 0.14,
                      ),
              ),
              Positioned(
                left: 24,
                right: 24,
                top: middle.dy + heartSize * 0.78,
                bottom: 20 + MediaQuery.paddingOf(context).bottom,
                child: Opacity(
                  opacity: words,
                  child: Transform.translate(
                    offset: Offset(0, (1 - words) * 18),
                    // Long wording on a small screen shrinks to
                    // fit instead of running off the bottom.
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: size.width - 48,
                          child: Text(
                            message,
                            key: const ValueKey('iman-heart-celebration-text'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              height: 1.35,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              shadows: [
                                Shadow(
                                  color: AppColors.goldLight.withValues(
                                    alpha: 0.55,
                                  ),
                                  blurRadius: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The same full-heart moment, for a screen that fills a heart of its own
/// (a guided du'a, a du'a in your own words). It plays once as soon as it
/// is shown, then calls [onDone]. A tap ends it early.
class HeartFullCelebration extends StatefulWidget {
  const HeartFullCelebration({
    super.key,
    required this.onDone,
    this.message = '',
    this.riseFrom = 0.42,
  });

  /// How far below the middle the heart starts, as a part of the screen
  /// height. Near 0 it grows where it stands.
  final double riseFrom;

  /// Shown under the heart once it lands. Empty shows nothing.
  final String message;

  final VoidCallback onDone;

  @override
  State<HeartFullCelebration> createState() => _HeartFullCelebrationState();
}

class _HeartFullCelebrationState extends State<HeartFullCelebration>
    with TickerProviderStateMixin {
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3800),
  );
  late final AnimationController _close = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  bool _landed = false;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    _play.addListener(() {
      if (!_landed && _play.value >= _ImanHeartCelebrationState._landAt) {
        _landed = true;
        HapticFeedback.heavyImpact();
      }
    });
    _play.addStatusListener((status) {
      if (status == AnimationStatus.completed) _end();
    });
    HapticFeedback.mediumImpact();
    _play.forward();
  }

  void _dismiss() {
    if (_ended || _close.isAnimating) return;
    _close.forward().whenComplete(_end);
  }

  void _end() {
    if (_ended || !mounted) return;
    _ended = true;
    _play.stop();
    widget.onDone();
  }

  @override
  void dispose() {
    _play.dispose();
    _close.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      liveRegion: true,
      label: widget.message.isEmpty ? null : widget.message,
      button: true,
      onTap: _dismiss,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _dismiss,
        child: Material(
          type: MaterialType.transparency,
          child: AnimatedBuilder(
            animation: Listenable.merge([_play, _close]),
            builder: (context, _) => _ImanHeartCelebrationState._scene(
              context,
              time: _play.value,
              closing: _close.value,
              still: still,
              message: widget.message,
              flat: true,
              riseFrom: widget.riseFrom,
            ),
          ),
        ),
      ),
    );
  }
}

/// The heart as a solid, rounded object, like a full balloon. It is
/// built from many thin slices, widest in the middle and smaller toward
/// the front and the back, so every side curves and none is flat.
class _SolidHeart extends StatelessWidget {
  final double turn;
  final double scale;

  /// Half of the heart's thickness at its fullest point.
  final double depth;

  const _SolidHeart({
    required this.turn,
    required this.scale,
    required this.depth,
  });

  static const _slices = 90;

  @override
  Widget build(BuildContext context) {
    final cosTurn = math.cos(turn);
    final sinTurn = math.sin(turn);
    // In this view a larger z is farther from the viewer.
    final frontShowing = cosTurn >= 0;
    final darkest = Color.lerp(
      AppColors.goldDark,
      const Color(0xFF000000),
      0.30,
    )!;
    final lightest = Color.lerp(
      AppColors.goldLight,
      const Color(0xFFFFFFFF),
      0.12,
    )!;

    final layers = <Widget>[
      // The glow around the heart. It does not turn.
      Transform.scale(
        scale: scale,
        child: CustomPaint(
          size: Size.infinite,
          painter: _HeartGlowPainter(AppColors.goldLight),
        ),
      ),
    ];
    // Farthest slice first, so nearer ones cover it.
    for (var i = 1; i < _slices; i++) {
      // Even steps around the curve, so the rounding is smooth.
      final around = (i / _slices - 0.5) * math.pi;
      final side = frontShowing ? -math.sin(around) : math.sin(around);
      final z = side * depth;
      final width = math.pow(math.cos(around), 0.72).toDouble();
      // Light comes from the front and a little from the right.
      final light = (0.20 - 0.78 * side * (cosTurn * 0.9 + sinTurn * 0.45))
          .clamp(0.0, 1.0);
      final color = light < 0.5
          ? Color.lerp(darkest, AppColors.gold, light * 2)!
          : Color.lerp(AppColors.gold, lightest, (light - 0.5) * 2)!;
      layers.add(
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0016)
            ..rotateY(turn)
            ..translateByDouble(0, 0, z, 1)
            ..scaleByDouble(scale * width, scale * width, 1, 1),
          child: CustomPaint(
            size: Size.infinite,
            painter: _HeartSlicePainter(color),
          ),
        ),
      );
    }
    // The streak of reflected light, on the curve that faces the viewer.
    // It fades as that side turns away.
    final facing = cosTurn * cosTurn;
    if (facing > 0.04) {
      const around = 0.30 * math.pi;
      final width = math.pow(math.cos(around), 0.72).toDouble();
      layers.add(
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0016)
            ..rotateY(turn)
            ..translateByDouble(
              0,
              0,
              (frontShowing ? -1 : 1) * math.sin(around) * depth,
              1,
            )
            ..scaleByDouble(scale * width, scale * width, 1, 1),
          child: CustomPaint(
            size: Size.infinite,
            painter: _HeartShinePainter(facing),
          ),
        ),
      );
    }
    return Stack(fit: StackFit.expand, children: layers);
  }
}

/// The soft light around the solid heart.
class _HeartGlowPainter extends CustomPainter {
  final Color color;

  const _HeartGlowPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.drawCircle(
      size.center(Offset.zero),
      s * 0.40,
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.16),
    );
  }

  @override
  bool shouldRepaint(_HeartGlowPainter old) => old.color != color;
}

/// One thin slice of the solid heart.
class _HeartSlicePainter extends CustomPainter {
  final Color color;

  const _HeartSlicePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(size.shortestSide * 0.05);
    canvas.drawPath(imanHeartPath(box), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HeartSlicePainter old) => old.color != color;
}

/// The bright streak of reflected light on the heart's upper curve.
class _HeartShinePainter extends CustomPainter {
  final double strength;

  const _HeartShinePainter(this.strength);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final box = (Offset.zero & size).deflate(s * 0.05);
    double x(double f) => box.left + box.width * f;
    double y(double f) => box.top + box.height * f;
    canvas.drawPath(
      Path()
        ..moveTo(x(0.13), y(0.36))
        ..cubicTo(x(0.11), y(0.22), x(0.18), y(0.14), x(0.30), y(0.14)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.06
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.85 * strength)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.025),
    );
  }

  @override
  bool shouldRepaint(_HeartShinePainter old) => old.strength != strength;
}

/// Everything behind and around the heart: the dimmed screen, the
/// turning rays of light, the rings, the burst, and the rising hearts.
class _CelebrationPainter extends CustomPainter {
  final Offset middle;
  final double heartSize;
  final double arrive;
  final double after;
  final double time;
  final bool still;
  final Color background;
  final Color accent;
  final Color accentLight;

  const _CelebrationPainter({
    required this.middle,
    required this.heartSize,
    required this.arrive,
    required this.after,
    required this.time,
    required this.still,
    required this.background,
    required this.accent,
    required this.accentLight,
  });

  static const _burst = 26;
  static const _rising = 18;
  static const _stars = 22;

  /// Fixed, scattered values so every piece keeps its own path.
  static final List<double> _scatter = () {
    final random = math.Random(99);
    return List.generate(
      (_burst + _rising + _stars) * 4,
      (_) => random.nextDouble(),
    );
  }();

  static const _white = Color(0xFFFFFFFF);

  void _heart(Canvas canvas, Offset at, double width, double alpha, Color c) {
    if (alpha <= 0.01 || width <= 0.5) return;
    canvas.drawPath(
      imanHeartPath(Rect.fromCenter(center: at, width: width, height: width)),
      Paint()..color = c.withValues(alpha: alpha.clamp(0.0, 1.0)),
    );
  }

  void _star(Canvas canvas, Offset at, double r, double alpha) {
    if (alpha <= 0.01) return;
    final path = Path()
      ..moveTo(at.dx, at.dy - r)
      ..quadraticBezierTo(at.dx, at.dy, at.dx + r, at.dy)
      ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy + r)
      ..quadraticBezierTo(at.dx, at.dy, at.dx - r, at.dy)
      ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy - r)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = _white.withValues(alpha: alpha.clamp(0.0, 1.0)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final reach = size.longestSide;

    // The screen behind, dimmed.
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = background.withValues(alpha: 0.94),
    );

    // A soft light behind the heart that grows as it arrives.
    final light = 0.25 + arrive * 0.35 + after.clamp(0.0, 0.2) * 1.5;
    canvas.drawCircle(
      middle,
      reach * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accentLight.withValues(alpha: (light * 0.55).clamp(0.0, 1.0)),
            accent.withValues(alpha: (light * 0.18).clamp(0.0, 1.0)),
            accent.withValues(alpha: 0),
          ],
          stops: const [0, 0.42, 1],
        ).createShader(Rect.fromCircle(center: middle, radius: reach * 0.62)),
    );

    // Rays of light that turn slowly once the heart has landed.
    final raysShown = still
        ? 0.6
        : Curves.easeOut.transform((after * 5).clamp(0.0, 1.0));
    if (raysShown > 0) {
      const count = 14;
      final spin = still ? 0.0 : time * math.pi * 1.1;
      final rays = Path();
      for (var i = 0; i < count; i++) {
        final a = spin + i * math.pi * 2 / count;
        final half = math.pi / count * (i.isEven ? 0.42 : 0.24);
        rays
          ..moveTo(middle.dx, middle.dy)
          ..lineTo(
            middle.dx + math.cos(a - half) * reach,
            middle.dy + math.sin(a - half) * reach,
          )
          ..lineTo(
            middle.dx + math.cos(a + half) * reach,
            middle.dy + math.sin(a + half) * reach,
          )
          ..close();
      }
      canvas.drawPath(
        rays,
        Paint()
          ..shader = RadialGradient(
            colors: [
              accentLight.withValues(alpha: 0.30 * raysShown),
              accentLight.withValues(alpha: 0.10 * raysShown),
              accentLight.withValues(alpha: 0),
            ],
            stops: const [0, 0.45, 1],
          ).createShader(Rect.fromCircle(center: middle, radius: reach * 0.75)),
      );
    }

    if (still) return;

    // Rings that spread out from the landing.
    for (var k = 0; k < 3; k++) {
      final p = ((after - k * 0.07) / 0.34).clamp(0.0, 1.0);
      if (p <= 0 || p >= 1) continue;
      final out = Curves.easeOutCubic.transform(p);
      canvas.drawCircle(
        middle,
        heartSize * 0.45 + out * reach * 0.55,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0 * (1 - p) + 0.8
          ..color = accentLight.withValues(alpha: (1 - p) * 0.75),
      );
    }

    // Small hearts that float up the whole screen.
    final floating = Curves.easeOut.transform((after * 4).clamp(0.0, 1.0));
    for (var i = 0; i < _rising; i++) {
      final base = (_burst + i) * 4;
      final a = _scatter[base];
      final b = _scatter[base + 1];
      final c = _scatter[base + 2];
      final d = _scatter[base + 3];
      final p = (after * (1.4 + d) + a) % 1;
      final x =
          size.width * b + math.sin((p + c) * math.pi * 2) * size.width * 0.04;
      final y = size.height * (1.06 - p * 1.14);
      _heart(
        canvas,
        Offset(x, y),
        heartSize * (0.07 + c * 0.10),
        math.sin(p * math.pi) * 0.55 * floating,
        i.isEven ? accentLight : accent,
      );
    }

    // The burst of hearts thrown out when it lands.
    final thrown = (after / 0.42).clamp(0.0, 1.0);
    if (thrown > 0 && thrown < 1) {
      final out = Curves.easeOutCubic.transform(thrown);
      for (var i = 0; i < _burst; i++) {
        final a = _scatter[i * 4];
        final b = _scatter[i * 4 + 1];
        final c = _scatter[i * 4 + 2];
        final angle = (i + a * 0.8) / _burst * math.pi * 2;
        final far =
            heartSize * 0.4 + size.shortestSide * (0.30 + b * 0.55) * out;
        final at =
            middle +
            Offset(math.cos(angle) * far, math.sin(angle) * far) +
            Offset(0, thrown * thrown * size.height * 0.05);
        _heart(
          canvas,
          at,
          heartSize * (0.08 + c * 0.11) * (1 - thrown * 0.3),
          (1 - thrown * thrown) * 0.95,
          i % 3 == 0 ? _white : accentLight,
        );
      }
    }

    // Sparkles that twinkle around the heart.
    final sparkle = (after * 6).clamp(0.0, 1.0);
    for (var i = 0; i < _stars; i++) {
      final base = (_burst + _rising + i) * 4;
      final a = _scatter[base];
      final b = _scatter[base + 1];
      final c = _scatter[base + 2];
      final d = _scatter[base + 3];
      final angle = a * math.pi * 2;
      final far = heartSize * (0.62 + b * 1.25);
      final at = middle + Offset(math.cos(angle) * far, math.sin(angle) * far);
      final twinkle = math.sin((after * (5 + d * 4) + c) * math.pi * 2);
      _star(
        canvas,
        at,
        heartSize * (0.025 + c * 0.04),
        math.max(0.0, twinkle) * 0.9 * sparkle,
      );
    }
  }

  @override
  bool shouldRepaint(_CelebrationPainter old) =>
      old.time != time ||
      old.arrive != arrive ||
      old.after != after ||
      old.middle != middle ||
      old.heartSize != heartSize ||
      old.still != still ||
      old.background != background ||
      old.accent != accent ||
      old.accentLight != accentLight;
}

/// Account row that plays the full-heart celebration on demand.
class ImanHeartPreviewTile extends ConsumerWidget {
  const ImanHeartPreviewTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    ref.watch(appThemeProvider);
    return Material(
      color: AppColors.surface,
      child: ListTile(
        key: const ValueKey('iman-heart-preview'),
        leading: Icon(Icons.favorite_rounded, color: AppColors.gold),
        title: Text(t(lang, 'imanHeartPreview')),
        subtitle: Text(t(lang, 'imanHeartPreviewHint')),
        trailing: Icon(
          Icons.play_circle_outline_rounded,
          color: AppColors.textMuted,
        ),
        onTap: () {
          HapticFeedback.selectionClick();
          ImanHeartService.instance.previewCelebration();
        },
      ),
    );
  }
}
