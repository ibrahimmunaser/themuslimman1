import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../app_splash.dart';
import 'app_logo.dart';

export '../app_splash.dart';

/// The opening animation, drawn over the app on a cold start.
///
/// The launch image is plain black, so this is where the logo first
/// appears. A star of light ignites in the dark and bursts: the logo lands
/// out of the flash with shockwaves and a spray of gold, rays of light turn
/// behind it, a shine crosses it, and the name closes in underneath. The
/// picture comes to rest, the app underneath finishes loading behind it,
/// and the view pushes through the logo into the app. A tap moves straight
/// to that last step.
///
/// Everything is drawn by one painter that repaints off the animation
/// itself, with the logo, the name and the rays prepared as images
/// beforehand, so a frame costs very little to produce.
class AnimatedSplash extends StatefulWidget {
  const AnimatedSplash({super.key, required this.onDone});

  /// Called once the layer has faded out and can be removed.
  final VoidCallback onDone;

  @override
  State<AnimatedSplash> createState() => _AnimatedSplashState();
}

/// Moments on the 0..1 timeline.
abstract final class _Beat {
  static const burst = 0.20;

  /// Everything has arrived and stopped moving by here. The animation
  /// rests on this beat while the app underneath loads, then leaves.
  static const exit = 0.84;
}

const _gold = Color(0xFFE9B949);
const _goldLight = Color(0xFFF8DE8A);
const _logoWidth = 164.0;
const _logoHeight = _logoWidth * 454 / 512;
const _name = 'The Muslim Man';

double _seg(double t, double from, double to, [Curve curve = Curves.linear]) {
  return curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));
}

/// The images the painter draws, prepared before the animation starts.
class _SplashArt {
  ui.Image? logo;
  ui.Image? name;
  ui.Image? rays;
  double nameScale = 1;

  void dispose() {
    logo?.dispose();
    name?.dispose();
    rays?.dispose();
    logo = name = rays = null;
  }
}

class _AnimatedSplashState extends State<AnimatedSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Ember> _embers;
  late final List<_Sparkle> _sparkles;
  final _SplashArt _art = _SplashArt();
  bool _prepared = false;
  bool _finished = false;
  bool _resting = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 3200),
        )..addStatusListener((status) {
          if (status != AnimationStatus.completed) return;
          if (_controller.value >= 1) {
            _finish();
          } else {
            _restThenLeave();
          }
        });
    final random = math.Random(7);
    _embers = List.generate(64, (_) {
      return _Ember(
        angle: random.nextDouble() * math.pi * 2,
        distance: 130 + random.nextDouble() * 330,
        size: 1.2 + random.nextDouble() * 3.2,
        delay: random.nextDouble() * 0.05,
        life: 0.34 + random.nextDouble() * 0.24,
        star: random.nextInt(4) == 0,
      );
    });
    _sparkles = List.generate(16, (_) {
      return _Sparkle(
        angle: random.nextDouble() * math.pi * 2,
        distance: 96 + random.nextDouble() * 120,
        size: 3 + random.nextDouble() * 6,
        start: 0.38 + random.nextDouble() * 0.22,
        life: 0.14 + random.nextDouble() * 0.10,
      );
    });
    AppSplash.skip.addListener(_onSkip);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prepared) return;
    _prepared = true;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final nameStyle =
        (Theme.of(context).textTheme.titleLarge ?? const TextStyle()).copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
          decoration: TextDecoration.none,
        );
    final pixelRatio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 3.0;
    final screen = MediaQuery.maybeSizeOf(context) ?? const Size(360, 780);
    // All of this happens behind the black launch screen, so nothing has
    // to be prepared while the animation is playing.
    _prepare(nameStyle, pixelRatio, screen)
        .timeout(const Duration(milliseconds: 1500))
        .catchError((Object _) {})
        .whenComplete(() {
          FlutterNativeSplash.remove();
          if (!mounted) return;
          if (reduceMotion || AppSplash.skip.value || _art.logo == null) {
            _finish();
          } else {
            setState(() {});
            _controller.animateTo(_Beat.exit);
          }
        });
  }

  Future<void> _prepare(TextStyle style, double pixelRatio, Size screen) async {
    await Future.wait<void>([
      _loadLogo(),
      _renderName(style, pixelRatio),
      _renderRays(),
    ]);
    if (!mounted) return;
    await _warmUp(screen, pixelRatio);
  }

  Future<void> _loadLogo() async {
    final data = await rootBundle.load(AppAssets.dashboardLogo);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    codec.dispose();
    if (!mounted) {
      frame.image.dispose();
      return;
    }
    _art.logo = frame.image;
  }

  /// Draws the gold name into an image at the screen's own resolution.
  Future<void> _renderName(TextStyle style, double pixelRatio) async {
    try {
      final measure = TextPainter(
        text: TextSpan(text: _name, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final width = measure.width + 8;
      final height = measure.height + 8;
      measure.dispose();
      final gold = Paint()
        ..shader = const LinearGradient(
          colors: [_goldLight, _gold, _goldLight],
        ).createShader(Rect.fromLTWH(0, 0, width, height));
      final golden = TextPainter(
        text: TextSpan(
          text: _name,
          style: style.copyWith(foreground: gold),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(pixelRatio);
      golden.paint(canvas, const Offset(4, 4));
      final picture = recorder.endRecording();
      final image = await picture.toImage(
        (width * pixelRatio).ceil(),
        (height * pixelRatio).ceil(),
      );
      picture.dispose();
      golden.dispose();
      if (!mounted) {
        image.dispose();
        return;
      }
      _art.name = image;
      _art.nameScale = pixelRatio;
    } catch (_) {
      // The name is simply left out if it cannot be drawn.
    }
  }

  /// Draws the fan of light rays once. The painter then only has to turn
  /// and fade this one image, which is far cheaper than redrawing a
  /// screen-sized shape on every frame.
  Future<void> _renderRays() async {
    try {
      const side = 640.0;
      const center = Offset(side / 2, side / 2);
      const reach = side / 2;
      final rays = Path();
      const count = 14;
      for (var i = 0; i < count; i++) {
        final a = i * math.pi * 2 / count;
        final half = i.isEven ? 0.085 : 0.045;
        rays
          ..moveTo(center.dx, center.dy)
          ..lineTo(
            center.dx + math.cos(a - half) * reach * 1.1,
            center.dy + math.sin(a - half) * reach * 1.1,
          )
          ..lineTo(
            center.dx + math.cos(a + half) * reach * 1.1,
            center.dy + math.sin(a + half) * reach * 1.1,
          )
          ..close();
      }
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawPath(
        rays,
        Paint()
          ..shader = RadialGradient(
            colors: [
              _goldLight,
              _gold.withValues(alpha: 0.34),
              _gold.withValues(alpha: 0),
            ],
            stops: const [0, 0.45, 1],
          ).createShader(Rect.fromCircle(center: center, radius: reach)),
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(side.toInt(), side.toInt());
      picture.dispose();
      if (!mounted) {
        image.dispose();
        return;
      }
      _art.rays = image;
    } catch (_) {
      // The rays are simply left out if they cannot be drawn.
    }
  }

  /// Draws a few moments of the animation off screen first. This makes the
  /// graphics card compile everything the animation uses before it starts,
  /// so the first time each effect appears costs no more than the rest.
  Future<void> _warmUp(Size screen, double pixelRatio) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(pixelRatio);
      final probe = ValueNotifier<double>(0);
      final painter = _SplashPainter(
        progress: probe,
        art: _art,
        embers: _embers,
        sparkles: _sparkles,
      );
      for (final t in const [0.1, 0.19, 0.24, 0.32, 0.5, 0.6, 0.8, 0.92]) {
        probe.value = t;
        painter.paint(canvas, screen);
      }
      probe.dispose();
      final picture = recorder.endRecording();
      final image = await picture.toImage(
        (screen.width * pixelRatio).ceil(),
        (screen.height * pixelRatio).ceil(),
      );
      picture.dispose();
      image.dispose();
    } catch (_) {
      // Warming up is an optimisation only.
    }
  }

  /// Holds the finished, motionless picture while the app underneath
  /// builds its screens, then plays the exit. The picture is completely
  /// still here, so that work cannot be seen, and none of it lands in the
  /// moving parts of the animation.
  Future<void> _restThenLeave() async {
    if (_resting) return;
    _resting = true;
    AppSplash.markQuiet();
    final binding = WidgetsBinding.instance;
    final total = Stopwatch()..start();
    final frame = Stopwatch()..start();
    var calm = 0;
    // Leave once frames arrive on time again, several in a row.
    while (calm < 6 && total.elapsedMilliseconds < 1600) {
      binding.scheduleFrame();
      await binding.endOfFrame;
      if (!mounted || _finished) return;
      calm = frame.elapsedMilliseconds < 40 ? calm + 1 : 0;
      frame.reset();
    }
    _resting = false;
    _controller.forward();
  }

  @override
  void dispose() {
    AppSplash.skip.removeListener(_onSkip);
    _controller.dispose();
    _art.dispose();
    super.dispose();
  }

  void _onSkip() {
    if (AppSplash.skip.value) _finish();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    AppSplash.markSettled();
    // The skip signal can arrive mid-frame; hand back after it.
    scheduleMicrotask(() {
      if (mounted) widget.onDone();
    });
  }

  void _skipAhead() {
    if (!_controller.isAnimating || _controller.value >= _Beat.exit) return;
    // Stopping on the exit beat hands over to [_restThenLeave].
    _controller.value = _Beat.exit;
    _restThenLeave();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _skipAhead,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            isComplex: true,
            willChange: true,
            painter: _SplashPainter(
              progress: _controller,
              art: _art,
              embers: _embers,
              sparkles: _sparkles,
            ),
          ),
        ),
      ),
    );
  }
}

class _Ember {
  const _Ember({
    required this.angle,
    required this.distance,
    required this.size,
    required this.delay,
    required this.life,
    required this.star,
  });

  final double angle;
  final double distance;
  final double size;
  final double delay;
  final double life;
  final bool star;
}

class _Sparkle {
  const _Sparkle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.start,
    required this.life,
  });

  final double angle;
  final double distance;
  final double size;
  final double start;
  final double life;
}

/// A four-point star, the same shape as the one in the logo.
Path _starPath(Offset at, double r) {
  final inner = r * 0.24;
  final path = Path()..moveTo(at.dx, at.dy - r);
  for (var i = 1; i < 8; i++) {
    final radius = i.isEven ? r : inner;
    final a = -math.pi / 2 + i * math.pi / 4;
    path.lineTo(at.dx + math.cos(a) * radius, at.dy + math.sin(a) * radius);
  }
  return path..close();
}

/// Draws the whole animation for the current moment.
///
/// Large soft shapes are drawn as plain rectangles filled with a gradient
/// and the rays as one image; both are the cheapest things a phone can
/// draw, which keeps every frame well inside its time budget.
class _SplashPainter extends CustomPainter {
  _SplashPainter({
    required this.progress,
    required this.art,
    required this.embers,
    required this.sparkles,
  }) : super(repaint: progress);

  final ValueListenable<double> progress;
  final _SplashArt art;
  final List<_Ember> embers;
  final List<_Sparkle> sparkles;

  static final _whiten = const ColorFilter.mode(Colors.white, BlendMode.srcIn);

  /// Fills the square around [center] with a radial gradient.
  void _radial(
    Canvas canvas,
    Offset center,
    double radius,
    List<Color> colors,
    List<double> stops,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawRect(
      rect,
      Paint()..shader = ui.Gradient.radial(center, radius, colors, stops),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final center = size.center(Offset.zero);
    final reach = size.longestSide * 0.62;
    final out = _seg(t, _Beat.exit, 1, Curves.easeInCubic);
    final fade = 1 - out;
    // Motion that winds down to a complete stop at the exit beat, so the
    // picture is motionless while it rests there.
    final settle = 1 - _seg(t, 0.62, _Beat.exit, Curves.easeInOut);
    final drift = Curves.easeOutCubic.transform(
      (t / _Beat.exit).clamp(0.0, 1.0),
    );

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.black.withValues(alpha: fade),
    );

    // Rays of light turning slowly behind the logo.
    final raysIn = fade * _seg(t, _Beat.burst, 0.40, Curves.easeOutCubic);
    final rays = art.rays;
    if (raysIn > 0 && rays != null) {
      final breathe = 1 - 0.18 * settle * (0.5 + 0.5 * math.sin(t * 38));
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(drift * 0.75);
      canvas.drawImageRect(
        rays,
        Rect.fromLTWH(0, 0, rays.width.toDouble(), rays.height.toDouble()),
        Rect.fromCircle(center: Offset.zero, radius: reach),
        Paint()
          ..filterQuality = FilterQuality.low
          ..color = Colors.white.withValues(alpha: 0.30 * raysIn * breathe),
      );
      canvas.restore();
    }

    // Warm glow that stays behind the logo.
    final glowIn = fade * _seg(t, _Beat.burst, 0.44, Curves.easeOutCubic);
    if (glowIn > 0) {
      final pulse = 1 - 0.15 * settle * (0.5 + 0.5 * math.sin(t * 44));
      _radial(
        canvas,
        center,
        150 + 110 * glowIn,
        [
          _gold.withValues(alpha: 0.55 * glowIn * pulse),
          _gold.withValues(alpha: 0.16 * glowIn * pulse),
          _gold.withValues(alpha: 0),
        ],
        const [0, 0.5, 1],
      );
    }

    // Three shockwaves, one after another: a bright edge with a soft
    // trail of light behind it.
    for (var i = 0; i < 3; i++) {
      final from = _Beat.burst + i * 0.07;
      final ring = _seg(t, from, from + 0.36, Curves.easeOutCubic);
      if (ring <= 0 || ring >= 1) continue;
      final r = 50 + (reach * 0.95 - i * 60) * ring;
      final edge = 2.5 + (4 - i) * (1 - ring);
      final outer = r + edge;
      final alpha = (0.85 - i * 0.2) * (1 - ring);
      _radial(
        canvas,
        center,
        outer,
        [
          _goldLight.withValues(alpha: 0),
          _goldLight.withValues(alpha: 0),
          _goldLight.withValues(alpha: 0.22 * alpha),
          _goldLight.withValues(alpha: alpha),
          _goldLight.withValues(alpha: 0),
        ],
        [
          0,
          ((r - 46) / outer).clamp(0.0, 0.97),
          ((r - edge) / outer).clamp(0.0, 0.98),
          (r / outer).clamp(0.0, 0.99),
          1,
        ],
      );
    }

    // Embers thrown out by the burst, slowing as they travel.
    final dot = Paint();
    final streak = Paint()..strokeCap = StrokeCap.butt;
    for (final ember in embers) {
      final from = _Beat.burst + ember.delay;
      final p = _seg(t, from, from + ember.life);
      if (p <= 0 || p >= 1) continue;
      final travel = Curves.easeOutCubic.transform(p);
      final dx = math.cos(ember.angle);
      final dy = math.sin(ember.angle);
      final at =
          center +
          Offset(
            dx * ember.distance * travel,
            dy * ember.distance * travel + 34 * p * p,
          );
      final alpha = 1 - p * p;
      dot.color = _goldLight.withValues(alpha: alpha);
      if (ember.star) {
        canvas.drawPath(_starPath(at, ember.size * 2.6 * (1 - 0.4 * p)), dot);
      } else {
        // A short streak pointing back toward the centre.
        final tail = (1 - travel) * 26;
        if (tail > 1) {
          streak
            ..strokeWidth = ember.size * 0.8
            ..color = _gold.withValues(alpha: alpha * 0.6);
          canvas.drawLine(at, at - Offset(dx * tail, dy * tail), streak);
        }
        canvas.drawCircle(at, ember.size, dot);
      }
    }

    // Stars that twinkle once the burst settles.
    for (final sparkle in sparkles) {
      final local = (t - sparkle.start) / sparkle.life;
      if (local <= 0 || local >= 1) continue;
      final alpha = math.sin(math.pi * local);
      final r = sparkle.distance + 14 * local;
      final at =
          center +
          Offset(
            math.cos(sparkle.angle) * r,
            math.sin(sparkle.angle) * r - 10 * local,
          );
      dot.color = _goldLight.withValues(alpha: alpha);
      canvas.drawPath(_starPath(at, sparkle.size * (0.6 + 0.4 * alpha)), dot);
    }

    // The logo, landing out of the burst.
    final logo = art.logo;
    final logoIn = fade * _seg(t, _Beat.burst - 0.02, _Beat.burst + 0.05);
    if (logo != null && logoIn > 0) {
      final land = _seg(t, _Beat.burst - 0.02, 0.46, Curves.easeOutBack);
      final scale = 0.45 + 0.55 * land + 0.9 * out;
      final src = Rect.fromLTWH(
        0,
        0,
        logo.width.toDouble(),
        logo.height.toDouble(),
      );
      final dst = Rect.fromCenter(
        center: center,
        width: _logoWidth * scale,
        height: _logoHeight * scale,
      );
      canvas.drawImageRect(
        logo,
        src,
        dst,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Colors.white.withValues(alpha: logoIn),
      );

      // A band of light crossing the logo: the logo drawn again in white,
      // visible only inside a slanted strip that travels across it.
      final sweep = _seg(t, 0.42, 0.66, Curves.easeInOut);
      if (sweep > 0 && sweep < 1) {
        final span = dst.width * 1.6;
        final x = -span / 2 + span * sweep;
        final shine = Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = _whiten;
        const widths = [0.34, 0.2, 0.09];
        const alphas = [0.28, 0.34, 0.42];
        for (var i = 0; i < widths.length; i++) {
          final w = dst.width * widths[i];
          canvas.save();
          canvas.translate(center.dx, center.dy);
          canvas.rotate(0.38);
          canvas.clipRect(
            Rect.fromLTWH(x - w / 2, -dst.height, w, dst.height * 2),
          );
          canvas.rotate(-0.38);
          canvas.translate(-center.dx, -center.dy);
          shine.color = Colors.white.withValues(alpha: alphas[i] * logoIn);
          canvas.drawImageRect(logo, src, dst, shine);
          canvas.restore();
        }
      }
    }

    // A star of light gathers in the dark before the burst.
    final grow = _seg(t, 0, _Beat.burst, Curves.easeInCubic);
    final gone = 1 - _seg(t, _Beat.burst, _Beat.burst + 0.07);
    if (grow > 0 && gone > 0) {
      _radial(
        canvas,
        center,
        16 + 90 * grow,
        [
          Colors.white.withValues(alpha: 0.9 * grow * gone),
          _goldLight.withValues(alpha: 0.35 * grow * gone),
          _goldLight.withValues(alpha: 0),
        ],
        const [0, 0.35, 1],
      );
      // A thin flare across the screen through the star.
      final half = size.width * 0.5 * grow + 1;
      canvas.drawRect(
        Rect.fromCenter(center: center, width: half * 2, height: 2),
        Paint()
          ..shader = ui.Gradient.linear(
            center - Offset(half, 0),
            center + Offset(half, 0),
            [
              _goldLight.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.9 * grow * gone),
              _goldLight.withValues(alpha: 0),
            ],
            const [0, 0.5, 1],
          ),
      );
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(grow * math.pi / 2);
      canvas.drawPath(
        _starPath(Offset.zero, 5 + 34 * grow),
        Paint()..color = Colors.white.withValues(alpha: gone),
      );
      canvas.restore();
    }

    // The flash: fills the screen for an instant, then clears.
    final flash = _seg(t, _Beat.burst - 0.01, _Beat.burst + 0.2);
    if (flash > 0 && flash < 1) {
      final radius =
          80 + size.longestSide * 0.8 * Curves.easeOutCubic.transform(flash);
      final alpha = math.pow(1 - flash, 1.6).toDouble();
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            [
              Colors.white.withValues(alpha: alpha),
              _goldLight.withValues(alpha: 0.75 * alpha),
              _goldLight.withValues(alpha: 0),
            ],
            const [0, 0.4, 1],
          ),
      );
    }

    // A fine line that opens under the logo.
    final lineIn = fade * _seg(t, 0.46, 0.66, Curves.easeOutCubic);
    if (lineIn > 0) {
      final half = 75 * _seg(t, 0.46, 0.66, Curves.easeOutCubic) + 0.5;
      final at = center + const Offset(0, _logoHeight / 2 + 34);
      canvas.drawRect(
        Rect.fromCenter(center: at, width: half * 2, height: 1.4),
        Paint()
          ..shader = ui.Gradient.linear(
            at - Offset(half, 0),
            at + Offset(half, 0),
            [
              _gold.withValues(alpha: 0),
              _goldLight.withValues(alpha: lineIn),
              _gold.withValues(alpha: 0),
            ],
            const [0, 0.5, 1],
          ),
      );
    }

    // The name, wide at first, closing into place.
    final name = art.name;
    final nameIn = _seg(t, 0.50, 0.74, Curves.easeOutCubic);
    if (name != null && nameIn > 0 && fade > 0) {
      final w = name.width / art.nameScale;
      final h = name.height / art.nameScale;
      final at =
          center + Offset(0, _logoHeight / 2 + 64 + h / 2 + 10 * (1 - nameIn));
      canvas.drawImageRect(
        name,
        Rect.fromLTWH(0, 0, name.width.toDouble(), name.height.toDouble()),
        Rect.fromCenter(
          center: at,
          width: w * (1 + 0.35 * (1 - nameIn)),
          height: h,
        ),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Colors.white.withValues(alpha: nameIn * fade),
      );
    }
  }

  @override
  bool shouldRepaint(_SplashPainter old) => true;
}
