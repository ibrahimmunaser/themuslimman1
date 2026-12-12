import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../../../core/theme/app_colors.dart';

/// Where the card's text is on screen right now, so the scene behind it can
/// keep its hands and hearts from showing through the words.
///
/// The text is always painted on top of the scene, but a bright gold hand
/// directly behind pale lettering swallows it and reads as being in front.
/// So the screen wraps each piece of text in a [DuaTextZone], and the scene
/// fades whatever passes behind those areas to a faint ghost.
class DuaTextZones {
  final Set<RenderBox> _boxes = {};

  /// The text areas in the coordinate space of [scene].
  List<Rect> rectsIn(RenderBox scene) {
    if (_boxes.isEmpty || !scene.attached) return const [];
    final origin = scene.localToGlobal(Offset.zero);
    return [
      for (final box in _boxes)
        if (box.attached && box.hasSize)
          MatrixUtils.transformRect(
            box.getTransformTo(null),
            Offset.zero & box.size,
          ).shift(-origin),
    ];
  }
}

/// Marks [child] as text the du'a scene must stay faint behind.
class DuaTextZone extends SingleChildRenderObjectWidget {
  const DuaTextZone({super.key, required this.zones, super.child});

  final DuaTextZones zones;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderDuaTextZone(zones);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderDuaTextZone).zones = zones;
  }
}

class _RenderDuaTextZone extends RenderProxyBox {
  _RenderDuaTextZone(this._zones);

  DuaTextZones _zones;
  set zones(DuaTextZones value) {
    if (identical(value, _zones)) return;
    if (attached) {
      _zones._boxes.remove(this);
      value._boxes.add(this);
    }
    _zones = value;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _zones._boxes.add(this);
  }

  @override
  void detach() {
    _zones._boxes.remove(this);
    super.detach();
  }
}

/// The colours of the du'a card scene, derived from the app theme the user
/// picked: its page background, accent and main text colour.
///
/// On a dark theme the scene is made of light: the accent is lifted into a
/// glow colour and a brighter highlight (on Black & Gold that is the warm
/// gold-on-night look the scene was designed in). On a light theme there is
/// nothing to glow against, so the same shapes are drawn in the accent and
/// a darker shade of it, like ink on paper.
@immutable
class DuaPalette {
  const DuaPalette({
    required this.isDark,
    required this.background,
    required this.accent,
    required this.bright,
    required this.text,
    required this.muted,
    required this.buttonEdge,
    required this.buttonCenter,
    required this.onButton,
  });

  /// The palette for the app theme that is active right now.
  factory DuaPalette.current() => DuaPalette.fromTheme(
    background: AppColors.background,
    accent: AppColors.gold,
    text: AppColors.textPrimary,
  );

  factory DuaPalette.fromTheme({
    required Color background,
    required Color accent,
    required Color text,
  }) {
    final isDark =
        ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
    final hsl = HSLColor.fromColor(accent);
    final s = hsl.saturation;
    final l = hsl.lightness;

    final HSLColor glow;
    final HSLColor bright;
    final HSLColor buttonCenter;
    if (isDark) {
      // Lift the accent until it reads as light on the dark sky, then take
      // a paler, more vivid step above it for crisp lines and highlights.
      glow = hsl
          .withSaturation(s * 0.9)
          .withLightness(l.clamp(0.59, 0.86).toDouble());
      bright = hsl
          .withSaturation((s * 1.25).clamp(0.0, 1.0).toDouble())
          .withLightness((glow.lightness + 0.1).clamp(0.78, 0.94).toDouble());
      buttonCenter = hsl
          .withSaturation((s * 1.1).clamp(0.0, 1.0).toDouble())
          .withLightness((glow.lightness + 0.13).clamp(0.0, 0.92).toDouble());
    } else {
      glow = hsl;
      bright = hsl.withLightness(l * 0.8);
      // Only a gentle sheen: the label on it is white, and must stay
      // readable at the lightest point.
      buttonCenter = hsl.withLightness((l + 0.05).clamp(0.0, 1.0).toDouble());
    }

    final edge = glow.toColor();
    // Whichever of near-black / white contrasts more with the button.
    final onButton = edge.computeLuminance() > 0.179
        ? Color.lerp(const Color(0xFF000000), accent, 0.12)!
        : const Color(0xFFFFFFFF);

    return DuaPalette(
      isDark: isDark,
      background: background,
      accent: edge,
      bright: bright.toColor(),
      // The theme's text colours, warmed very slightly by the accent.
      text: Color.lerp(text, accent, 0.11)!,
      muted: Color.lerp(
        Color.lerp(text, background, isDark ? 0.45 : 0.26),
        accent,
        0.15,
      )!,
      buttonEdge: edge,
      buttonCenter: buttonCenter.toColor(),
      onButton: onButton,
    );
  }

  /// Whether the scene sits on a dark background (glows) or a light one.
  final bool isDark;

  /// The page behind everything.
  final Color background;

  /// The scene's main colour: glows, the countdown arc, the small label.
  final Color accent;

  /// Crisp lines and highlights drawn over [accent] glows.
  final Color bright;

  /// The loved one's name and the du'a text.
  final Color text;

  /// Secondary text: relation, transliteration, source.
  final Color muted;

  /// The Ameen button's gradient, edge to centre, and its label colour.
  final Color buttonEdge;
  final Color buttonCenter;
  final Color onButton;

  /// Meaning and context text: a step quieter than [text], still easy to read.
  Color get soft => Color.lerp(text, background, 0.2)!;

  /// Transliteration: between [muted] and [text].
  Color get quiet => Color.lerp(muted, text, 0.25)!;

  /// The colour the glass heart fills with: the same light gold used for
  /// the body of the liquid, lighter than [accent].
  Color get heartFill => Color.lerp(accent, bright, 0.55)!;

  /// How strongly soft glows are drawn. They are light on a dark page but
  /// a tint on a light one, where full strength would look smudged.
  double get glowStrength => isDark ? 1 : 0.55;

  @override
  bool operator ==(Object other) =>
      other is DuaPalette &&
      other.isDark == isDark &&
      other.background == background &&
      other.accent == accent &&
      other.bright == bright &&
      other.text == text &&
      other.muted == muted &&
      other.buttonEdge == buttonEdge &&
      other.buttonCenter == buttonCenter &&
      other.onButton == onButton;

  @override
  int get hashCode => Object.hash(
    isDark,
    background,
    accent,
    bright,
    text,
    muted,
    buttonEdge,
    buttonCenter,
    onButton,
  );
}

/// Seconds since the scene appeared, ticking every frame. Painters listen
/// to [seconds] directly (via `CustomPainter.repaint`), so nothing rebuilds.
///
/// Unlike a repeating [AnimationController], this never wraps, so particles
/// with different periods loop without a visible jump.
class _SceneClock {
  _SceneClock(TickerProvider vsync) {
    _ticker = vsync.createTicker(
      (elapsed) => seconds.value = elapsed.inMicroseconds / 1e6,
    );
  }

  final ValueNotifier<double> seconds = ValueNotifier(0);
  late final Ticker _ticker;

  /// Runs the clock unless the user asked the OS to reduce motion, in which
  /// case the scene simply holds still.
  void sync({required bool animate}) {
    if (animate && !_ticker.isActive) {
      _ticker.start();
    } else if (!animate && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void dispose() {
    _ticker.dispose();
    seconds.dispose();
  }
}

/// The backdrop of the du'a card: the theme's page colour with a soft glow
/// of its accent, a dome outline at the top, twinkling dust, and praying
/// hands rising along long curved trails from the bottom corners, with
/// small glowing gold hearts floating up among them.
///
/// Purely decorative: never intercepts touches.
class DuaSceneBackground extends StatefulWidget {
  const DuaSceneBackground({
    super.key,
    required this.palette,
    this.intensity = 1,
    this.textZones,
    this.domeTop,
    this.domeStrength = 1,
    this.glow = 1,
    this.calm = false,
  });

  final DuaPalette palette;

  /// Y of the dome's tip. By default it sits just below the status bar. A
  /// screen with a heading above the reading can start the dome below it, so
  /// the lines never run behind the heading.
  final double? domeTop;

  /// 0..1 strength of the dome's lines.
  final double domeStrength;

  /// 0..1 strength of the soft glow behind the middle of the scene.
  final double glow;

  /// A calmer scene: a few soft gold particles, no praying hands and no
  /// floating hearts, so nothing competes with the words.
  final bool calm;

  /// 0..1 strength of the hands and dust. Lowered when du'a text is shown
  /// over the scene so the text stays easy to read.
  final double intensity;

  /// Where the text in front of the scene is. Hands, hearts and their
  /// trails fade to a ghost while they pass behind it.
  final DuaTextZones? textZones;

  @override
  State<DuaSceneBackground> createState() => _DuaSceneBackgroundState();
}

class _DuaSceneBackgroundState extends State<DuaSceneBackground>
    with SingleTickerProviderStateMixin {
  late final _SceneClock _clock = _SceneClock(this);
  late final List<_Hand> _hands;
  late final List<_Heart> _hearts;
  late final List<_Sparkle> _sparkles;
  late final List<_Sparkle> _calmSparkles = _sparkles.take(18).toList();

  @override
  void initState() {
    super.initState();
    // Fixed seed: the same deliberate-looking arrangement every time.
    final random = math.Random(11);
    // Each hand spends the first stretch of its climb off-screen, so about
    // three quarters of these are visible at any moment.
    _hands = List.generate(18, (i) => _Hand.generate(random, i, 18));
    _sparkles = List.generate(48, (_) => _Sparkle.generate(random));
    // After the hands and dust, so their arrangement is unchanged.
    _hearts = List.generate(16, (i) => _Heart.generate(random, i, 16));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _clock.sync(animate: !MediaQuery.disableAnimationsOf(context));
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  /// The box the scene is painted in (asked for at paint time).
  RenderBox? _sceneBox() {
    if (!mounted) return null;
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize ? box : null;
  }

  @override
  Widget build(BuildContext context) {
    final tipY = widget.domeTop ?? MediaQuery.paddingOf(context).top + 12;
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Static layer, painted once.
          RepaintBoundary(
            child: CustomPaint(
              painter: _BackdropPainter(
                palette: widget.palette,
                tipY: tipY,
                strength: widget.domeStrength,
                glow: widget.glow,
              ),
            ),
          ),
          RepaintBoundary(
            child: CustomPaint(
              painter: _SkyPainter(
                palette: widget.palette,
                hands: widget.calm ? const [] : _hands,
                hearts: widget.calm ? const [] : _hearts,
                sparkles: widget.calm ? _calmSparkles : _sparkles,
                seconds: _clock.seconds,
                intensity: widget.intensity,
                textZones: widget.textZones,
                sceneBox: _sceneBox,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Soft centre glow plus the dome outline.
class _BackdropPainter extends CustomPainter {
  _BackdropPainter({
    required this.palette,
    required this.tipY,
    this.strength = 1,
    this.glow = 1,
  });

  final DuaPalette palette;

  /// 0..1 strength of the dome's lines.
  final double strength;

  /// 0..1 strength of the centre glow.
  final double glow;

  /// Y of the dome's pointed tip (just below the status bar).
  final double tipY;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // A glow of the accent behind the middle of the card, fading into the
    // page colour at the edges.
    final glowCenter = Offset(size.width / 2, size.height * 0.44);
    final glow = palette.glowStrength * this.glow;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          glowCenter,
          size.height * 0.6,
          [
            palette.accent.withValues(alpha: 0.18 * glow),
            palette.accent.withValues(alpha: 0.055 * glow),
            palette.accent.withValues(alpha: 0),
          ],
          [0, 0.45, 1],
        ),
    );

    // The dome: an ogee arch whose sides fade out as they come down.
    final s = size.width / 438;
    final fadeEnd = tipY + 330 * s;
    Shader fade(double alpha) => ui.Gradient.linear(
      Offset(0, tipY),
      Offset(0, fadeEnd),
      [
        palette.bright.withValues(alpha: alpha * strength),
        palette.accent.withValues(alpha: alpha * strength * 0.55),
        palette.accent.withValues(alpha: 0),
      ],
      [0, 0.45, 1],
    );

    final outer = _domePath(size, tipY, inset: 0);
    canvas.drawPath(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6 * s
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 7 * s)
        ..shader = fade(0.55 * glow),
    );
    canvas.drawPath(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..shader = fade(0.95),
    );
    canvas.drawPath(
      _domePath(size, tipY + 16 * s, inset: 20),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..shader = fade(0.3),
    );
  }

  /// Both halves of the arch, from the tip down each side. Coordinates are
  /// in a 438-wide design space, scaled to the screen width.
  static Path _domePath(Size size, double tipY, {required double inset}) {
    final s = size.width / 438;
    final cx = size.width / 2;
    final path = Path();
    for (final dir in const [-1.0, 1.0]) {
      path
        ..moveTo(cx, tipY)
        // Concave flick out from the tip…
        ..cubicTo(
          cx + dir * 8 * s,
          tipY + 20 * s,
          cx + dir * 34 * s,
          tipY + 30 * s,
          cx + dir * 74 * s,
          tipY + 42 * s,
        )
        // …then the broad shoulder curving down the side.
        ..cubicTo(
          cx + dir * 150 * s,
          tipY + 66 * s,
          cx + dir * (204 - inset) * s,
          tipY + 150 * s,
          cx + dir * (214 - inset) * s,
          tipY + 330 * s,
        );
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) =>
      oldDelegate.tipY != tipY ||
      oldDelegate.palette != palette ||
      oldDelegate.strength != strength ||
      oldDelegate.glow != glow;
}

/// One praying hand and the path it climbs.
class _Hand {
  _Hand({
    required this.side,
    required this.lane,
    required this.period,
    required this.phase,
    required this.size,
  });

  /// -1 climbs the left side, 1 the right.
  final double side;

  /// How far in from its edge the hand ends up (fraction of width).
  final double lane;

  /// Seconds for one full climb.
  final double period;

  /// 0..1 head start, so the hands are spread along the path.
  final double phase;

  /// Emoji size in logical pixels at the bottom of the climb.
  final double size;

  factory _Hand.generate(math.Random random, int index, int total) {
    final perSide = total ~/ 2;
    final right = index.isOdd;
    return _Hand(
      side: right ? 1 : -1,
      lane: 0.07 + random.nextDouble() * 0.17,
      period: 12 + random.nextDouble() * 7,
      // Evenly staggered per side, with the two sides offset from each
      // other and a little jitter so it doesn't look like a conveyor belt.
      phase:
          (index ~/ 2) / perSide +
          (right ? 0.5 / perSide : 0) +
          random.nextDouble() * 0.05,
      size: 30 + random.nextDouble() * 10,
    );
  }

  /// How far through its climb (0..1) the hand is at [seconds].
  double progressAt(double seconds) => (seconds / period + phase) % 1.0;

  /// Position at climb progress [u]: slides in from the side edge about a
  /// fifth of the way up, trailing a long curve behind it.
  Offset positionAt(double u, Size size) => _climbPosition(
    size,
    u: u,
    side: side,
    lane: lane,
    phase: phase,
    sway: 0.012,
  );

  /// Hands shrink as they rise, as if receding into the dome.
  static double scaleAt(double u) => ui.lerpDouble(1, 0.36, u)!;

  static double opacityAt(double u) {
    const fadeIn = 0.08;
    const fadeOut = 0.84;
    if (u < fadeIn) return u / fadeIn;
    if (u > fadeOut) return 1 - (u - fadeOut) / (1 - fadeOut);
    return 1;
  }
}

/// Where something climbing one side of the card is at progress [u] (0..1).
/// It starts well outside the bottom corner and sweeps inward as it rises,
/// ending [lane] (a fraction of the width) in from its edge, wavering by
/// [sway] on the way.
Offset _climbPosition(
  Size size, {
  required double u,
  required double side,
  required double lane,
  required double phase,
  required double sway,
}) {
  const edge = -0.22;
  final ease = 1 - math.pow(1 - u, 3);
  var x =
      edge +
      (lane - edge) * ease +
      sway * math.sin(2 * math.pi * (u * 1.5 + phase));
  if (side > 0) x = 1 - x;
  return Offset(x * size.width, (0.97 - 0.75 * u) * size.height);
}

/// A small glowing heart that floats up alongside the praying hands.
class _Heart {
  _Heart({
    required this.side,
    required this.lane,
    required this.period,
    required this.phase,
    required this.size,
    required this.pulse,
  });

  /// -1 climbs the left side, 1 the right.
  final double side;

  /// How far in from its edge the heart ends up (fraction of width).
  final double lane;

  /// Seconds for one full climb.
  final double period;

  /// 0..1 head start, so the hearts are spread along the path.
  final double phase;

  /// Width in logical pixels at the bottom of the climb.
  final double size;

  /// Seconds for its glow to swell and settle once.
  final double pulse;

  factory _Heart.generate(math.Random random, int index, int total) {
    final perSide = total ~/ 2;
    final right = index.isOdd;
    return _Heart(
      side: right ? 1 : -1,
      // A little wider than the hands' band, so hearts drift on both
      // sides of them rather than hiding behind them.
      lane: 0.03 + random.nextDouble() * 0.27,
      period: 11 + random.nextDouble() * 8,
      phase:
          (index ~/ 2) / perSide +
          (right ? 0.5 / perSide : 0) +
          random.nextDouble() * 0.09,
      size: 11 + random.nextDouble() * 7,
      pulse: 1.6 + random.nextDouble() * 1.4,
    );
  }

  double progressAt(double seconds) => (seconds / period + phase) % 1.0;

  /// The hands' climb, but lighter on its feet: it wavers more.
  Offset positionAt(double u, Size size) => _climbPosition(
    size,
    u: u,
    side: side,
    lane: lane,
    phase: phase,
    sway: 0.022,
  );

  /// Hearts shrink as they rise too, though less than the hands: they
  /// start small.
  static double scaleAt(double u) => ui.lerpDouble(1, 0.55, u)!;
}

/// A heart centred on the origin, [w] wide and [h] tall.
Path _heartPath(double w, double h) {
  double x(double v) => (v - 0.5) * w;
  double y(double v) => (v - 0.46) * h;
  return Path()
    ..moveTo(x(0.5), y(0.94))
    ..cubicTo(x(0.14), y(0.68), x(0), y(0.46), x(0), y(0.28))
    ..cubicTo(x(0), y(0.10), x(0.13), y(0), x(0.27), y(0))
    ..cubicTo(x(0.38), y(0), x(0.46), y(0.07), x(0.5), y(0.17))
    ..cubicTo(x(0.54), y(0.07), x(0.62), y(0), x(0.73), y(0))
    ..cubicTo(x(0.87), y(0), x(1), y(0.10), x(1), y(0.28))
    ..cubicTo(x(1), y(0.46), x(0.86), y(0.68), x(0.5), y(0.94))
    ..close();
}

/// A speck of twinkling dust.
class _Sparkle {
  _Sparkle({
    required this.x,
    required this.y,
    required this.radius,
    required this.period,
    required this.phase,
    required this.drift,
    required this.glows,
  });

  final double x;
  final double y;
  final double radius;
  final double period;
  final double phase;

  /// Screen-heights per second it floats upward.
  final double drift;
  final bool glows;

  factory _Sparkle.generate(math.Random random) => _Sparkle(
    x: random.nextDouble(),
    y: random.nextDouble(),
    radius: 0.5 + random.nextDouble() * 0.9,
    period: 2.2 + random.nextDouble() * 3.5,
    phase: random.nextDouble(),
    drift: 0.002 + random.nextDouble() * 0.006,
    glows: random.nextInt(5) == 0,
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({
    required this.palette,
    required this.hands,
    required this.hearts,
    required this.sparkles,
    required this.seconds,
    required this.intensity,
    required this.textZones,
    required this.sceneBox,
  }) : super(repaint: seconds);

  final DuaPalette palette;
  final List<_Hand> hands;
  final List<_Heart> hearts;
  final List<_Sparkle> sparkles;
  final ValueListenable<double> seconds;
  final double intensity;
  final DuaTextZones? textZones;
  final RenderBox? Function() sceneBox;

  /// How much of a hand or heart still shows while it is behind text: a
  /// ghost, so the words always read as being in front.
  static const _behindText = 0.14;

  /// Distance from text over which things fade to that ghost and back.
  static const _textFade = 20.0;

  /// The text areas in front of the scene, refreshed every frame.
  List<Rect> _text = const [];

  /// 1 out in the open, easing down to [_behindText] as something
  /// [radius] across at [center] slips behind text.
  double _clearOfText(Offset center, double radius) {
    var clear = 1.0;
    for (final zone in _text) {
      final dx = math.max(
        math.max(zone.left - center.dx, center.dx - zone.right),
        0.0,
      );
      final dy = math.max(
        math.max(zone.top - center.dy, center.dy - zone.bottom),
        0.0,
      );
      if (dx >= _textFade + radius || dy >= _textFade + radius) continue;
      final t = ((math.sqrt(dx * dx + dy * dy) - radius) / _textFade).clamp(
        0.0,
        1.0,
      );
      clear = math.min(clear, t * t * (3 - 2 * t));
    }
    return _behindText + (1 - _behindText) * clear;
  }

  static const _emojiSize = 32.0;
  static const _trailSegments = 26;

  /// How much of the climb the trail stretches back over.
  static const _trailSpan = 0.27;

  /// Laid out once and scaled per hand, rather than re-laid-out per frame.
  static final TextPainter _emoji = TextPainter(
    text: const TextSpan(
      text: '🤲',
      style: TextStyle(fontSize: _emojiSize),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  // Butt caps: round caps would overlap at every joint and, being
  // translucent, show up as a string of beads instead of a smooth line.
  final Paint _trailCore = Paint()..style = PaintingStyle.stroke;
  final Paint _trailGlow = Paint()..style = PaintingStyle.stroke;
  final Paint _dot = Paint();

  // The hearts are gold on every theme, like the praying hands they rise
  // with (which are gold emoji whatever the theme).
  static const _heartGlow = Color(0xFFE2AE4A);
  static const _heartOnDark = Color(0xFFFFDC8F);
  static const _heartOnLight = Color(0xFFE0A22E);

  /// One unit wide; scaled to each heart's size when drawn.
  static final Path _heartShape = _heartPath(1, 0.92);

  final Paint _heartFill = Paint();
  final Paint _heartHalo = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final time = seconds.value;
    final scene = sceneBox();
    _text = scene == null ? const [] : (textZones?.rectsIn(scene) ?? const []);
    _paintSparkles(canvas, size, time);
    for (final heart in hearts) {
      _paintHeart(canvas, size, heart, time);
    }
    for (final hand in hands) {
      _paintHand(canvas, size, hand, time);
    }
  }

  void _paintHeart(Canvas canvas, Size size, _Heart heart, double time) {
    final u = heart.progressAt(time);
    final center = heart.positionAt(u, size);
    final width = heart.size * _Heart.scaleAt(u);
    final opacity =
        _Hand.opacityAt(u) * intensity * _clearOfText(center, width * 0.5);
    if (opacity <= 0.01) return;

    // 0..1..0: the glow swells and settles, a little out of step from
    // heart to heart.
    final pulse =
        0.5 +
        0.5 * math.sin(2 * math.pi * (time / heart.pulse + heart.phase * 7));

    // The glow around it. On a light page it is a warm tint rather than
    // light, so it is kept tighter.
    final spread = palette.isDark ? 1.0 : 0.75;
    _heartHalo
      ..color = _heartGlow.withValues(
        alpha: opacity * (0.42 + 0.33 * pulse) * (palette.isDark ? 1 : 0.8),
      )
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, width * 0.5 * spread);
    canvas.drawCircle(
      center,
      width * (0.72 + 0.14 * pulse) * spread,
      _heartHalo,
    );

    _heartFill.color = (palette.isDark ? _heartOnDark : _heartOnLight)
        .withValues(alpha: opacity);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      // Tips gently from side to side as it floats.
      ..rotate(0.22 * math.sin(2 * math.pi * (u * 2.5 + heart.phase)))
      ..scale(width * (1 + 0.08 * pulse))
      ..drawPath(_heartShape, _heartFill)
      ..restore();
  }

  void _paintSparkles(Canvas canvas, Size size, double time) {
    for (final sparkle in sparkles) {
      final twinkle =
          0.5 +
          0.5 * math.sin(2 * math.pi * (time / sparkle.period + sparkle.phase));
      final y = (sparkle.y - time * sparkle.drift) % 1.0;
      final center = Offset(sparkle.x * size.width, y * size.height);
      // Dust dims behind text too: a bright speck between two words looks
      // like punctuation.
      final alpha =
          intensity * (0.15 + 0.75 * twinkle) * _clearOfText(center, 0);
      if (sparkle.glows) {
        _dot.color = palette.accent.withValues(alpha: alpha * 0.22);
        canvas.drawCircle(center, sparkle.radius * 3.6, _dot);
      }
      _dot.color = palette.bright.withValues(alpha: alpha);
      canvas.drawCircle(center, sparkle.radius, _dot);
    }
  }

  void _paintHand(Canvas canvas, Size size, _Hand hand, double time) {
    final u = hand.progressAt(time);
    final climbing = _Hand.opacityAt(u) * intensity;
    if (climbing <= 0.01) return;
    final scale = _Hand.scaleAt(u);
    final head = hand.positionAt(u, size);
    final handSize = hand.size * scale;

    // The trail: the stretch of path the hand just climbed, drawn as a thin
    // line that narrows and fades toward its tail — and wherever it runs
    // behind text.
    var from = head;
    for (var i = 1; i <= _trailSegments; i++) {
      final tailU = u - _trailSpan * i / _trailSegments;
      if (tailU < 0) break;
      final to = hand.positionAt(tailU, size);
      final life = 1 - (i - 1) / _trailSegments;
      final alpha = climbing * _clearOfText(to, 0) * math.pow(life, 1.6) * 0.8;
      final width = (0.5 + 1.3 * life) * (0.55 + 0.45 * scale);
      _trailGlow
        ..color = palette.accent.withValues(alpha: alpha * 0.22)
        ..strokeWidth = width * 4;
      canvas.drawLine(from, to, _trailGlow);
      _trailCore
        ..color = palette.bright.withValues(alpha: alpha)
        ..strokeWidth = width;
      canvas.drawLine(from, to, _trailCore);
      from = to;
    }

    final opacity = climbing * _clearOfText(head, handSize * 0.5);
    if (opacity <= 0.01) return;

    // Soft glow under the hand.
    canvas.drawCircle(
      head,
      handSize * 0.62,
      Paint()
        ..color = palette.accent.withValues(alpha: opacity * 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, handSize * 0.4),
    );

    // The hand itself. Emoji are colour glyphs, so fading them needs a
    // layer; skipped while fully opaque, which is most of the climb.
    final fading = opacity < 0.98;
    if (fading) {
      canvas.saveLayer(
        Rect.fromCircle(center: head, radius: handSize),
        Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
      );
    } else {
      canvas.save();
    }
    canvas
      ..translate(head.dx, head.dy)
      ..scale(handSize / _emojiSize);
    _emoji.paint(canvas, Offset(-_emoji.width / 2, -_emoji.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.hands != hands ||
      oldDelegate.hearts != hearts ||
      oldDelegate.textZones != textZones ||
      oldDelegate.palette != palette;
}

/// A glowing outlined heart inside a glowing ring. The heart beats, the
/// glow breathes with it, and soft rings ripple outward from the circle.
class PulsingHeart extends StatefulWidget {
  const PulsingHeart({super.key, required this.palette, this.size = 236});

  final DuaPalette palette;

  /// Side of the square it occupies; the ring is ~62% of this across.
  final double size;

  @override
  State<PulsingHeart> createState() => _PulsingHeartState();
}

class _PulsingHeartState extends State<PulsingHeart>
    with SingleTickerProviderStateMixin {
  late final _SceneClock _clock = _SceneClock(this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _clock.sync(animate: !MediaQuery.disableAnimationsOf(context));
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _HeartPainter(
          palette: widget.palette,
          seconds: _clock.seconds,
        ),
      ),
    );
  }
}

/// Seconds per heartbeat of [PulsingHeart] — how long one full pulse takes,
/// from one swell to the next. Shared with [DuaCardScreen] so its opening
/// vibration can land in time with the same beat.
const pulsingHeartBeatSeconds = _HeartPainter._beat;

class _HeartPainter extends CustomPainter {
  _HeartPainter({required this.palette, required this.seconds})
    : super(repaint: seconds);

  final DuaPalette palette;
  final ValueListenable<double> seconds;

  /// Seconds per heartbeat.
  static const _beat = 1.9;

  /// Seconds for a ripple to travel out and fade.
  static const _ripple = 3.2;

  @override
  void paint(Canvas canvas, Size size) {
    final time = seconds.value;
    final center = size.center(Offset.zero);
    final radius = size.width * 0.31;

    // 0..1..0, smooth: how "full" the current beat is.
    final beat = 0.5 - 0.5 * math.cos(2 * math.pi * (time / _beat));

    // Wide halo around the whole circle.
    canvas.drawCircle(
      center,
      radius * 1.9,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius * 1.9,
          [
            palette.accent.withValues(alpha: 0.20 + 0.12 * beat),
            palette.accent.withValues(alpha: 0.06 + 0.04 * beat),
            palette.accent.withValues(alpha: 0),
          ],
          [0, 0.55, 1],
        ),
    );

    // Faint fixed rings just outside the circle.
    final faint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas
      ..drawCircle(
        center,
        radius * 1.18,
        faint..color = palette.accent.withValues(alpha: 0.13),
      )
      ..drawCircle(
        center,
        radius * 1.38,
        faint..color = palette.accent.withValues(alpha: 0.07),
      );

    // Ripples travelling outward from the circle.
    for (var i = 0; i < 2; i++) {
      final q = (time / _ripple + i * 0.5) % 1.0;
      canvas.drawCircle(
        center,
        radius * (1 + 0.62 * q),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = palette.bright.withValues(alpha: 0.5 * math.pow(1 - q, 2)),
      );
    }

    // Warm light inside the circle.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [
            // Gathered around the heart, dark toward the rim.
            palette.accent.withValues(alpha: 0.26 + 0.12 * beat),
            palette.accent.withValues(alpha: 0.05),
            palette.accent.withValues(alpha: 0),
          ],
          [0, 0.62, 1],
        ),
    );

    // The circle: a blurred glow under a crisp bright line.
    canvas
      ..drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9)
          ..color = palette.accent.withValues(alpha: 0.55 + 0.35 * beat),
      )
      ..drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = palette.bright,
      );

    // The heart, swelling with each beat.
    final heartWidth = radius * 0.72;
    final heart = _heartPath(heartWidth, heartWidth * 0.92);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(1 + 0.1 * beat)
      ..drawPath(
        heart,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
          ..color = palette.accent.withValues(alpha: 0.5 + 0.4 * beat),
      )
      ..drawPath(
        heart,
        Paint()..color = palette.accent.withValues(alpha: 0.20 + 0.14 * beat),
      )
      ..drawPath(
        heart,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round
          ..color = palette.bright,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _HeartPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

/// A small glowing heart that fills from the bottom as [progress] rises
/// from 0 to 1. The level glides to each new value, the surface ripples
/// gently, and the heart beats. Full, it glows brightest.
class FillingHeart extends StatefulWidget {
  const FillingHeart({
    super.key,
    required this.palette,
    required this.progress,
    this.size = 44,
  });

  final DuaPalette palette;

  /// 0 is empty, 1 is full.
  final double progress;

  /// Side of the square it occupies.
  final double size;

  @override
  State<FillingHeart> createState() => _FillingHeartState();
}

class _FillingHeartState extends State<FillingHeart>
    with SingleTickerProviderStateMixin {
  late final _SceneClock _clock = _SceneClock(this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _clock.sync(animate: !MediaQuery.disableAnimationsOf(context));
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: widget.progress.clamp(0.0, 1.0).toDouble()),
        duration: animate ? const Duration(milliseconds: 900) : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: (context, level, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: _FillingHeartPainter(
            palette: widget.palette,
            level: level,
            seconds: _clock.seconds,
          ),
        ),
      ),
    );
  }
}

class _FillingHeartPainter extends CustomPainter {
  _FillingHeartPainter({
    required this.palette,
    required this.level,
    required this.seconds,
  }) : super(repaint: seconds);

  final DuaPalette palette;
  final double level;
  final ValueListenable<double> seconds;

  @override
  void paint(Canvas canvas, Size size) {
    final time = seconds.value;
    final beat =
        0.5 - 0.5 * math.cos(2 * math.pi * (time / pulsingHeartBeatSeconds));
    final full = level >= 0.999;
    final center = size.center(Offset.zero);
    final width = size.width * 0.8;
    final heart = _heartPath(width, width * 0.92);
    final bounds = heart.getBounds();

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(1 + (full ? 0.09 : 0.05) * beat);

    // Light around the heart, growing as it fills.
    canvas.drawPath(
      heart,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
        ..color = palette.accent.withValues(
          alpha:
              (0.10 + 0.45 * level + 0.2 * beat * level) * palette.glowStrength,
        ),
    );

    // The empty heart.
    canvas.drawPath(
      heart,
      Paint()..color = palette.accent.withValues(alpha: 0.12),
    );

    // The fill: rises from the bottom, its surface rippling.
    if (level > 0.001) {
      final top = bounds.bottom - bounds.height * level;
      final wave = full ? 0.0 : 1.4 * math.sin(math.pi * level).abs() + 0.4;
      final surface = Path()..moveTo(bounds.left - 2, bounds.bottom + 2);
      surface.lineTo(bounds.left - 2, top);
      const steps = 16;
      for (var i = 0; i <= steps; i++) {
        final x = bounds.left - 2 + (bounds.width + 4) * i / steps;
        surface.lineTo(
          x,
          top + wave * math.sin(i / steps * 2 * math.pi * 1.5 + time * 3.2),
        );
      }
      surface
        ..lineTo(bounds.right + 2, bounds.bottom + 2)
        ..close();
      canvas
        ..save()
        ..clipPath(heart)
        ..drawPath(
          surface,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(0, bounds.bottom),
              Offset(0, bounds.top),
              [
                palette.accent.withValues(alpha: 0.9),
                Color.lerp(palette.accent, palette.bright, 0.55)!,
              ],
            ),
        )
        ..restore();
    }

    // The outline, brighter as it fills.
    canvas.drawPath(
      heart,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round
        ..color = palette.bright.withValues(alpha: 0.65 + 0.35 * level),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FillingHeartPainter oldDelegate) =>
      oldDelegate.level != level || oldDelegate.palette != palette;
}

/// The small ornament under the name: a hairline, an eight-pointed star,
/// a hairline.
class DuaStarDivider extends StatelessWidget {
  const DuaStarDivider({super.key, required this.palette});

  final DuaPalette palette;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(160, 16),
      painter: _StarPainter(palette),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.palette);

  final DuaPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const gap = 16.0;

    final line = Paint()..strokeWidth = 1;
    for (final dir in const [-1.0, 1.0]) {
      final near = Offset(center.dx + dir * gap, center.dy);
      final far = Offset(center.dx + dir * size.width / 2, center.dy);
      line.shader = ui.Gradient.linear(near, far, [
        palette.accent.withValues(alpha: 0.7),
        palette.accent.withValues(alpha: 0),
      ]);
      canvas.drawLine(near, far, line);
    }

    // Two overlapping squares, one turned 45°, make the eight-pointed star.
    final star = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = palette.accent.withValues(alpha: 0.85);
    final square = Rect.fromCenter(center: Offset.zero, width: 11, height: 11);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..drawRect(square, star)
      ..rotate(math.pi / 4)
      ..drawRect(square, star)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
