import 'package:seerah_app/l10n/salah_phrases.dart';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../utils/app_strings.dart';
import '../utils/app_theme.dart';

/// The one "Allah is calling" screen body, shared by the in-app incoming
/// reminder ([IncomingSalahScreen]) and the Android App Guard block screen
/// (`guard_main.dart`) so the two can never drift apart: same arch, stars,
/// rising aura, text, and Answer/Decline buttons.
///
/// Owns all the purely visual animation controllers. The caller owns the
/// behavior: what Answer/Decline do, and when the "ringing" motion (button
/// pulse / wiggle / ripples) should stop via [ringing].
class PrayerCallScene extends StatefulWidget {
  /// Big gold prayer name, e.g. "Dhuhr".
  final String prayerLabel;

  /// The single supporting line under the headline.
  final String supportingLine;

  final PrayerPalette palette;
  final VoidCallback onAnswer;
  final VoidCallback onDecline;

  /// While false, Answer and Decline both ignore taps and look dimmed.
  /// Defaults to true so callers that don't use the pause keep both
  /// buttons immediate.
  final bool declineEnabled;

  /// While true, a countdown sits centered under both buttons, showing how
  /// many of the three long vibrations are still left. [dismissPauseDone]
  /// is how many have already finished (0–3).
  final bool showDismissPause;
  final int dismissPauseDone;

  /// While false the Answer pulse / wiggle / ripples freeze (the user has
  /// already chosen). Ambient scene motion keeps playing.
  final bool ringing;

  /// Fajr: a living sunrise fills the whole screen behind the arch, the
  /// text, and the buttons — purple hills, drifting mist, and a sun that
  /// comes up over the ridge.
  final bool dawn;

  /// Isha: a living night fills the whole screen — a deep navy sky full
  /// of twinkling stars, a shooting star now and then, the last blue
  /// light resting on the horizon, and dunes with mist drifting over them.
  final bool night;

  /// Maghrib: a living sunset fills the whole screen — the sun sinking
  /// behind plum hills, a sky burning orange into violet, and clouds lit
  /// from below drifting across it.
  final bool dusk;

  /// Asr: a living golden afternoon fills the whole screen — the sun
  /// lowering over a desert of dunes, still well clear of the horizon,
  /// with sand blowing off the crests and heat haze drifting across.
  final bool afternoon;

  /// Dhuhr: a living midday fills the whole screen — the sun climbing to
  /// the top of a clear blue sky over pale desert dunes.
  final bool noon;

  const PrayerCallScene({
    super.key,
    required this.prayerLabel,
    required this.supportingLine,
    required this.palette,
    required this.onAnswer,
    required this.onDecline,
    this.declineEnabled = true,
    this.showDismissPause = false,
    this.dismissPauseDone = 0,
    this.ringing = true,
    this.dawn = false,
    this.night = false,
    this.dusk = false,
    this.afternoon = false,
    this.noon = false,
    this.duha = false,
    this.qiyam = false,
  });

  /// Duha: a living morning fills the whole screen — a teal sky warming
  /// to pale gold, the young sun lifting off sunlit dunes, thin clouds.
  /// Takes the place of every other scene.
  final bool duha;

  /// Qiyam: the still, last third of the night — a near-black teal sky,
  /// a thin crescent, a few stars, and a soft teal glow over dark dunes.
  /// Takes the place of every other scene.
  final bool qiyam;

  /// True when one of the painted scenes replaces the flat sky and panel.
  bool get _painted =>
      dawn || night || dusk || afternoon || noon || duha || qiyam;

  /// True when the scene has a sun that moves once as the screen opens.
  bool get _sunMoves => dawn || dusk || afternoon || noon || duha;

  @override
  State<PrayerCallScene> createState() => _PrayerCallSceneState();
}

class _PrayerCallSceneState extends State<PrayerCallScene>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _shake;
  late final AnimationController _ripple;
  late final AnimationController _kenBurns;
  late final AnimationController _aura;
  late final AnimationController _shimmer;
  late final AnimationController _sunburst;
  late final AnimationController _risingAura;
  late final AnimationController _twinkle;
  late final AnimationController _entrance;

  late final AnimationController _sunrise;
  late final AnimationController _mist;

  @override
  void initState() {
    super.initState();
    // The sun climbs once, then rests on the ridge and breathes. Mist
    // keeps crossing the hills. These only run on the Fajr and Isha scenes.
    _sunrise = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 9000),
    );
    _mist = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    );
    // The same one-shot drives the sun up at Fajr and down at Maghrib.
    if (widget._sunMoves) _sunrise.forward();
    if (widget._painted) _mist.repeat();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
    _ripple = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _kenBurns = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 9000),
    )..repeat(reverse: true);
    _aura = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
    _sunburst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);
    _risingAura = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
    _twinkle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7000),
    )..repeat();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant PrayerCallScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The guard screen learns which prayer it is after its first frame.
    if (widget._sunMoves && !oldWidget._sunMoves) _sunrise.forward();
    if (widget._painted && !_mist.isAnimating) _mist.repeat();
    if (oldWidget.ringing && !widget.ringing) {
      // Freeze the ringing cues instantly once a choice was made.
      _pulse.stop();
      _shake.stop();
      _ripple.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _shake.dispose();
    _ripple.dispose();
    _kenBurns.dispose();
    _aura.dispose();
    _shimmer.dispose();
    _sunburst.dispose();
    _risingAura.dispose();
    _twinkle.dispose();
    _entrance.dispose();
    _sunrise.dispose();
    _mist.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.palette;
    final panelTop = theme.gradientBottom;
    // Blend toward THIS prayer's own accent, not a universal gold — gold
    // flatters Asr/Maghrib's warm scenes but turns Fajr/Isha's cool blues
    // into a muddy grey.
    final panelBottom = Color.lerp(theme.gradientBottom, theme.accent, 0.5)!;

    return ColoredBox(
      color: panelTop,
      child: FadeTransition(
        opacity: CurvedAnimation(parent: _entrance, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.97, end: 1.0).animate(
            CurvedAnimation(parent: _entrance, curve: Curves.easeOutCubic),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // The vector arch scene takes most of the screen; real,
              // accessible Answer/Decline buttons live in the panel below.
              const artFraction = 0.64;
              const minPanelHeight = 230.0;
              var artHeight = constraints.maxHeight * artFraction;
              if (constraints.maxHeight - artHeight < minPanelHeight) {
                artHeight = (constraints.maxHeight - minPanelHeight).clamp(
                  0.0,
                  constraints.maxHeight,
                );
              }
              // The two voluntary scenes take the place of every other.
              final duha = widget.duha;
              final qiyam = widget.qiyam && !duha;
              final voluntary = duha || qiyam;
              final dawn = widget.dawn && !voluntary;
              final night = widget.night && !dawn && !voluntary;
              final dusk = widget.dusk && !dawn && !night && !voluntary;
              // A painted scene replaces the flat sky and panel.
              final afternoon =
                  widget.afternoon && !dawn && !night && !dusk && !voluntary;
              final noon =
                  widget.noon &&
                  !dawn &&
                  !night &&
                  !dusk &&
                  !afternoon &&
                  !voluntary;
              final scenic =
                  dawn || night || dusk || afternoon || noon || voluntary;
              return Stack(
                children: [
                  if (duha)
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _DuhaPainter(
                            rise: _sunrise,
                            breathe: _aura,
                            sway: _kenBurns,
                            drift: _mist,
                          ),
                        ),
                      ),
                    ),
                  if (qiyam)
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _QiyamPainter(
                            breathe: _aura,
                            sway: _kenBurns,
                            drift: _mist,
                            twinkle: _twinkle,
                          ),
                        ),
                      ),
                    ),
                  if (dawn)
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _DawnPainter(
                            rise: _sunrise,
                            breathe: _aura,
                            sway: _kenBurns,
                            mist: _mist,
                          ),
                        ),
                      ),
                    ),
                  if (noon)
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _NoonPainter(
                            climb: _sunrise,
                            breathe: _aura,
                            sway: _kenBurns,
                            drift: _mist,
                          ),
                        ),
                      ),
                    ),
                  if (afternoon)
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _AfternoonPainter(
                            lower: _sunrise,
                            breathe: _aura,
                            sway: _kenBurns,
                            drift: _mist,
                          ),
                        ),
                      ),
                    ),
                  if (dusk)
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _DuskPainter(
                            set: _sunrise,
                            breathe: _aura,
                            sway: _kenBurns,
                            drift: _mist,
                          ),
                        ),
                      ),
                    ),
                  if (night)
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _NightPainter(
                            breathe: _aura,
                            sway: _kenBurns,
                            drift: _mist,
                            twinkle: _twinkle,
                          ),
                        ),
                      ),
                    ),
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: artHeight,
                        child: _HeroArt(
                          prayerLabel: widget.prayerLabel,
                          supportingLine: widget.supportingLine,
                          palette: theme,
                          fadeToColor: panelTop,
                          dawn: scenic,
                          night: night,
                          // Both warm scenes take the gold arch.
                          dusk: dusk || afternoon,
                          noon: noon,
                          // Duha: pale gold. Qiyam: mint over teal.
                          archRim: duha
                              ? const Color(0xFFFFF0C4)
                              : qiyam
                              ? const Color(0xFFC6F2E4)
                              : null,
                          archGlow: duha
                              ? const Color(0xFFFFDC8A)
                              : qiyam
                              ? const Color(0xFF2FBFA6)
                              : null,
                          // The night painters draw their own stars.
                          stars: !afternoon && !noon && !voluntary,
                          kenBurns: _kenBurns,
                          aura: _aura,
                          shimmer: _shimmer,
                          twinkle: _twinkle,
                        ),
                      ),
                      Expanded(
                        child: _ActionPanel(
                          theme: theme,
                          gradientTop: panelTop,
                          gradientBottom: panelBottom,
                          dawn: scenic,
                          pulse: _pulse,
                          shake: _shake,
                          ripple: _ripple,
                          sunburst: _sunburst,
                          onAnswer: widget.onAnswer,
                          onDecline: widget.onDecline,
                          declineEnabled: widget.declineEnabled,
                          showDismissPause: widget.showDismissPause,
                          dismissPauseDone: widget.dismissPauseDone,
                        ),
                      ),
                    ],
                  ),
                  // A magical aura rising from the bottom of the screen
                  // toward the middle, over the whole scene.
                  // The painted scenes carry their own light.
                  if (!scenic)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: _RisingAuraGlow(
                          controller: _risingAura,
                          color: theme.accent,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The prayer scene — a per-prayer gradient sky, a vector-drawn glowing
/// Islamic arch, and crisp real text (eyebrow label, prayer name, headline,
/// supporting line). Nothing here is a raster image: every line and letter
/// is drawn at the device's own resolution, so it's sharp on every screen,
/// unlike a fixed-size bitmap stretched to fit. Animated with a slow Ken
/// Burns drift, a breathing radiant glow, and a soft light sweep — then
/// faded seamlessly into the action panel's background color at the bottom.
class _HeroArt extends StatelessWidget {
  final String prayerLabel;
  final String supportingLine;
  final PrayerPalette palette;
  final Color fadeToColor;

  /// True on either painted scene (Fajr or Isha): the sky is drawn behind.
  final bool dawn;
  final bool night;
  final bool dusk;
  final Animation<double> kenBurns;
  final Animation<double> aura;
  final Animation<double> shimmer;
  final Animation<double> twinkle;

  /// False on the daylight scene: no stars in an afternoon sky.
  final bool stars;

  /// The midday scene: a fine pale-gold arch against the blue.
  final bool noon;

  /// Set on the Duha and Qiyam scenes, which bring their own arch colors.
  final Color? archRim;
  final Color? archGlow;

  const _HeroArt({
    this.dusk = false,
    this.noon = false,
    this.archRim,
    this.archGlow,
    this.stars = true,
    required this.prayerLabel,
    required this.supportingLine,
    required this.palette,
    required this.fadeToColor,
    required this.dawn,
    required this.night,
    required this.kenBurns,
    required this.aura,
    required this.shimmer,
    required this.twinkle,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Per-prayer sky, flowing straight into the action panel's own
          // gradient below it — one continuous backdrop, not a flat image.
          if (!dawn)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    palette.gradientTop,
                    palette.gradientMid,
                    fadeToColor,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          AnimatedBuilder(
            animation: kenBurns,
            builder: (context, child) {
              final t = Curves.easeInOut.transform(kenBurns.value);
              return Transform.scale(
                scale: 1.0 + 0.035 * t,
                alignment: const Alignment(0, -0.2),
                child: child,
              );
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                // A quiet scatter of twinkling stars in the upper sky —
                // the first hint that this scene is alive, not flat.
                if (stars)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _StarFieldPainter(twinkle: twinkle),
                    ),
                  ),
                // Breathing radiant glow behind the arch.
                IgnorePointer(
                  child: Align(
                    alignment: const Alignment(0, -0.15),
                    child: AnimatedBuilder(
                      animation: aura,
                      builder: (context, _) {
                        final t = Curves.easeInOut.transform(aura.value);
                        return Container(
                          width: 280 + 90 * t,
                          height: 280 + 90 * t,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.18 * t),
                                palette.accent.withValues(alpha: 0.16 * t),
                                palette.softAccent.withValues(alpha: 0.08 * t),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.35, 0.65, 1.0],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                // Vector Islamic arch — a glowing outline, crisp at any
                // resolution, in place of a baked-in raster illustration.
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([kenBurns, aura]),
                    builder: (context, _) {
                      final arch = CustomPaint(
                        painter: _ArchPainter(
                          // Dawn: a fine lilac-white line, like the
                          // first light catching the doorway.
                          // Night: pale gold over a violet glow.
                          // Sunset: warm gold, like the picture.
                          rim: archRim != null
                              ? archRim!
                              : noon
                              ? const Color(0xFFFFF1C2)
                              : dusk
                              ? const Color(0xFFFFE2A6)
                              : night
                              ? const Color(0xFFF6E7C4)
                              : dawn
                              ? const Color(0xFFF1E9FF)
                              : AppTheme.softGold,
                          glow: archGlow != null
                              ? archGlow!
                              : noon
                              ? const Color(0xFFFFD77A)
                              : dusk
                              ? const Color(0xFFFF9A3C)
                              : night
                              ? const Color(0xFF8E7CFF)
                              : dawn
                              ? const Color(0xFFB79CFF)
                              : AppTheme.gold,
                          rayRotation: kenBurns.value * math.pi / 6,
                          rayPulse: Curves.easeInOut.transform(aura.value),
                        ),
                      );
                      if (!dawn) return arch;
                      // The arch's feet melt into the light on the horizon.
                      return ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (rect) => const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.white, Colors.transparent],
                          stops: [0.62, 0.93],
                        ).createShader(rect),
                        child: arch,
                      );
                    },
                  ),
                ),
                // Crisp, real text — never baked into an image.
                Positioned.fill(
                  child: _HeroText(
                    prayerLabel: prayerLabel,
                    supportingLine: supportingLine,
                  ),
                ),
              ],
            ),
          ),
          // Soft diagonal light sweep drifting across the arch and text,
          // like light moving across glass.
          IgnorePointer(
            child: AnimatedBuilder(
              animation: shimmer,
              builder: (context, _) {
                final t = shimmer.value;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1.6 + 3.2 * t, -1.0),
                      end: Alignment(-0.6 + 3.2 * t, 1.0),
                      colors: [
                        Colors.transparent,
                        Colors.white.withValues(alpha: 0.14),
                        Colors.transparent,
                      ],
                      stops: const [0.35, 0.5, 0.65],
                    ),
                  ),
                );
              },
            ),
          ),
          // Seamless fade into the action panel below.
          if (!dawn)
            IgnorePointer(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, fadeToColor],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A glowing Islamic pointed-arch outline — a bright, crisp rim over a
/// soft blurred glow, like neon against the night sky. Drawn with
/// [Canvas.drawPath] rather than decoded from a bitmap, so it is exactly as
/// sharp on a small phone as on a tablet.
class _ArchPainter extends CustomPainter {
  final Color rim;
  final Color glow;
  final double rayRotation;
  final double rayPulse;

  const _ArchPainter({
    required this.rim,
    required this.glow,
    required this.rayRotation,
    required this.rayPulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outline = _buildPath(size, 0);
    final echo = _buildPath(size, size.width * 0.045);

    _drawHaloRays(canvas, size);

    // A faint inset "echo" of the arch just inside the main outline — the
    // double-line detailing of real Islamic doorway arches — drawn first
    // so the bright main outline sits on top of it.
    canvas.drawPath(
      echo,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round
        ..color = rim.withValues(alpha: 0.28),
    );

    final outerGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..color = glow.withValues(alpha: 0.32)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    canvas.drawPath(outline, outerGlow);

    final innerGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..color = glow.withValues(alpha: 0.58)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawPath(outline, innerGlow);

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..color = rim.withValues(alpha: 0.95);
    canvas.drawPath(outline, rimPaint);

    // A small bright finial where the two sides meet at the point — a
    // tiny focal spark, like the real thing is capped in gold.
    final apex = Offset(size.width / 2, size.height * 0.04);
    canvas.drawCircle(
      apex,
      5,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  /// Slow-rotating, slowly-breathing rays fanning out behind the arch's
  /// point — a quiet halo/mandorla, the kind of small extra detail that
  /// keeps the scene from reading as a flat, static outline.
  void _drawHaloRays(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.30);
    const rayCount = 20;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.05 + 0.05 * rayPulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    // Kept well inside the arch's silhouette so it reads as a soft glow
    // behind the point, never as lines poking past the outline.
    final innerR = size.width * 0.07;
    final outerR = size.width * (0.14 + 0.03 * rayPulse);
    for (var i = 0; i < rayCount; i++) {
      final angle = rayRotation + (i / rayCount) * 2 * math.pi;
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(center + dir * innerR, center + dir * outerR, paint);
    }
  }

  /// An onion-dome ("ogee") silhouette: near-vertical walls rise from
  /// inset feet, bulge outward past the feet to their widest point around
  /// the springline, then sweep sharply back in to a crisp point at the
  /// top — the flame-like profile of a real mosque doorway, not a flat
  /// triangle. [inset] shrinks the whole shape inward by a fixed amount,
  /// used to draw the fainter echo line just inside the main outline.
  Path _buildPath(Size size, double inset) {
    final w = size.width;
    final h = size.height;
    final baseY = h * 0.985 - inset * 0.3;
    final apexY = h * 0.04 + inset * 1.6;
    final footInset = w * 0.07 + inset;
    final cx = w / 2;
    final halfSpan = cx - footInset;
    final bulgeSpan = halfSpan * 1.12;
    final bulgeY = h * 0.40 + inset * 0.6;

    final leftFootX = cx - halfSpan;
    final rightFootX = cx + halfSpan;
    final leftBulgeX = cx - bulgeSpan;
    final rightBulgeX = cx + bulgeSpan;

    return Path()
      ..moveTo(leftFootX, baseY)
      // Left wall rises, bulging out past the foot to its widest point.
      ..cubicTo(
        leftFootX,
        baseY - h * 0.22,
        leftBulgeX,
        bulgeY + h * 0.10,
        leftBulgeX,
        bulgeY,
      )
      // Then sweeps sharply back in to the point at the top.
      ..cubicTo(
        leftBulgeX + bulgeSpan * 0.35,
        bulgeY - h * 0.15,
        cx - w * 0.018,
        apexY + h * 0.09,
        cx,
        apexY,
      )
      // Mirror back down the right side.
      ..cubicTo(
        cx + w * 0.018,
        apexY + h * 0.09,
        rightBulgeX - bulgeSpan * 0.35,
        bulgeY - h * 0.15,
        rightBulgeX,
        bulgeY,
      )
      ..cubicTo(
        rightBulgeX,
        bulgeY + h * 0.10,
        rightFootX,
        baseY - h * 0.22,
        rightFootX,
        baseY,
      );
  }

  @override
  bool shouldRepaint(covariant _ArchPainter oldDelegate) =>
      oldDelegate.rim != rim ||
      oldDelegate.glow != glow ||
      oldDelegate.rayRotation != rayRotation ||
      oldDelegate.rayPulse != rayPulse;
}

/// The arch's content: eyebrow label, prayer name, headline, and supporting
/// line — real, crisp text widgets, positioned proportionally to the arch
/// behind them.
/// A soft dark halo so the small white lines stay readable over the bright
/// Dhuhr and Duha skies.
const _skyShadow = [Shadow(color: Color(0x99000000), blurRadius: 6)];

class _HeroText extends StatelessWidget {
  final String prayerLabel;
  final String supportingLine;

  const _HeroText({required this.prayerLabel, required this.supportingLine});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding: EdgeInsets.only(
            top: constraints.maxHeight * 0.32,
            left: 28,
            right: 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'PRAYER TIME',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 5,
                  shadows: _skyShadow,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                // Translate first: the upper-cased English ("QIYAM", "DUHA")
                // matches no phrase and stayed English in every language.
                translateSalah(salahLang, prayerLabel).toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.softGold,
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3,
                  height: 1.0,
                  shadows: [Shadow(color: Color(0x80C9A24B), blurRadius: 18)],
                ),
              ),
              const SizedBox(height: 26),
              const Text(
                AppStrings.incomingHeadline,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Georgia',
                  height: 1.18,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                supportingLine,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.95),
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                  shadows: _skyShadow,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A fixed scatter of tiny stars in the upper sky, each twinkling on its
/// own phase so the field never pulses in unison — real randomness, not a
/// single repeating blink. Purely decorative atmosphere, drawn once per
/// frame as simple blurred dots rather than any bitmap.
class _StarSeed {
  final double dx; // fraction of width, 0..1
  final double dy; // fraction of height, 0..1 (kept to the upper sky)
  final double radius;
  final double phase; // 0..1, offsets this star's twinkle cycle

  const _StarSeed(this.dx, this.dy, this.radius, this.phase);
}

const _starSeeds = <_StarSeed>[
  _StarSeed(0.10, 0.07, 1.6, 0.05),
  _StarSeed(0.22, 0.14, 1.1, 0.42),
  _StarSeed(0.33, 0.05, 1.3, 0.71),
  _StarSeed(0.80, 0.09, 1.7, 0.18),
  _StarSeed(0.90, 0.19, 1.1, 0.63),
  _StarSeed(0.70, 0.04, 1.0, 0.33),
  _StarSeed(0.15, 0.26, 1.2, 0.86),
  _StarSeed(0.60, 0.15, 0.9, 0.50),
  _StarSeed(0.87, 0.30, 1.4, 0.08),
  _StarSeed(0.45, 0.08, 1.0, 0.95),
  _StarSeed(0.05, 0.33, 1.1, 0.27),
  _StarSeed(0.95, 0.40, 1.0, 0.60),
];

class _StarFieldPainter extends CustomPainter {
  final Animation<double> twinkle;

  _StarFieldPainter({required this.twinkle}) : super(repaint: twinkle);

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in _starSeeds) {
      final cycle = (twinkle.value + star.phase) % 1.0;
      final glow = 0.35 + 0.55 * (0.5 + 0.5 * math.sin(cycle * 2 * math.pi));
      final center = Offset(star.dx * size.width, star.dy * size.height);
      canvas.drawCircle(
        center,
        star.radius * 2.2,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.22 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4),
      );
      canvas.drawCircle(
        center,
        star.radius,
        Paint()..color = Colors.white.withValues(alpha: 0.75 * glow),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarFieldPainter oldDelegate) => false;
}

/// One ridge of the Fajr hills: where it sits, how tall it rolls, its two
/// wave lengths and offsets, how far it sways, and its top and foot colors.
class _Ridge {
  final double base;
  final double amp;
  final double f1;
  final double f2;
  final double p1;
  final double p2;
  final double sway;
  final Color top;
  final Color foot;

  const _Ridge(
    this.base,
    this.amp,
    this.f1,
    this.f2,
    this.p1,
    this.p2,
    this.sway,
    this.top,
    this.foot,
  );
}

/// Far ridges first. Each nearer ridge is darker and sways a little more,
/// so the hills gain depth as the scene drifts.
const _ridges = <_Ridge>[
  _Ridge(
    0.612,
    0.016,
    1.1,
    2.6,
    0.4,
    1.9,
    3,
    Color(0xFF9A78E0),
    Color(0xFF6A4FBE),
  ),
  _Ridge(
    0.640,
    0.020,
    0.9,
    2.1,
    2.6,
    0.3,
    6,
    Color(0xFF7355C8),
    Color(0xFF4A3699),
  ),
  _Ridge(
    0.676,
    0.024,
    1.3,
    2.9,
    5.0,
    3.6,
    10,
    Color(0xFF4E3A9E),
    Color(0xFF30256F),
  ),
  _Ridge(
    0.722,
    0.026,
    0.8,
    1.9,
    1.2,
    4.4,
    15,
    Color(0xFF34297C),
    Color(0xFF1F1A52),
  ),
  _Ridge(
    0.790,
    0.024,
    1.2,
    2.5,
    4.1,
    2.2,
    18,
    Color(0xFF241D5C),
    Color(0xFF15133C),
  ),
  _Ridge(
    0.872,
    0.028,
    1.0,
    2.3,
    3.7,
    0.9,
    22,
    Color(0xFF191646),
    Color(0xFF0A0C26),
  ),
];

/// The Fajr backdrop, painted fresh every frame: a night sky that warms as
/// the sun climbs behind rolling purple hills, light rays fanning upward,
/// and mist drifting across the valleys.
class _DawnPainter extends CustomPainter {
  final Animation<double> rise;
  final Animation<double> breathe;
  final Animation<double> sway;
  final Animation<double> mist;

  _DawnPainter({
    required this.rise,
    required this.breathe,
    required this.sway,
    required this.mist,
  }) : super(repaint: Listenable.merge([rise, breathe, sway, mist]));

  static const _nightSky = [
    Color(0xFF060919),
    Color(0xFF0B0E2A),
    Color(0xFF151240),
    Color(0xFF221A58),
    Color(0xFF33256E),
  ];
  static const _dawnSky = [
    Color(0xFF0A0F2E),
    Color(0xFF16164C),
    Color(0xFF3B2B8C),
    Color(0xFF8E5ACB),
    Color(0xFFF0B0DC),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final e = Curves.easeInOutCubic.transform(rise.value);
    final b = Curves.easeInOut.transform(breathe.value);
    final s = Curves.easeInOut.transform(sway.value) - 0.5;
    final horizon = h * 0.615;

    // Sky, warming from night to dawn as the sun climbs.
    final sky = Rect.fromLTWH(0, 0, w, horizon + h * 0.03);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = _ridges.last.foot,
    );
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            for (var i = 0; i < _nightSky.length; i++)
              Color.lerp(_nightSky[i], _dawnSky[i], e)!,
          ],
          stops: const [0.0, 0.28, 0.58, 0.84, 1.0],
        ).createShader(sky),
    );

    // The sun starts below the ridge and comes to rest with its crown
    // above it.
    final sunR = w * 0.115;
    final sun = Offset(
      w / 2,
      lerpDouble(horizon + sunR * 1.6, horizon - sunR * 0.15, e)!,
    );
    final light = (0.25 + 0.75 * e) * (0.88 + 0.12 * b);

    // Wide bloom of light across the horizon.
    final bloomR = w * (0.95 + 0.08 * b);
    canvas.drawCircle(
      sun,
      bloomR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF4E6).withValues(alpha: 0.85 * light),
            const Color(0xFFFFC4E4).withValues(alpha: 0.50 * light),
            const Color(0xFFB98BFF).withValues(alpha: 0.22 * light),
            Colors.transparent,
          ],
          stops: const [0.0, 0.16, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: bloomR)),
    );

    // A band of pink light lying along the horizon.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, horizon),
        width: w * 1.7,
        height: h * (0.10 + 0.015 * b),
      ),
      Paint()
        ..color = const Color(0xFFFFC2E2).withValues(alpha: 0.55 * e)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36),
    );

    // Soft rays fanning up from the sun, turning slowly.
    final rayPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05 * e * (0.7 + 0.3 * b))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    const rays = 9;
    final rayLen = h * 0.5;
    for (var i = 0; i < rays; i++) {
      final a = -math.pi + (i + 0.5) / rays * math.pi + s * 0.10;
      const half = 0.045;
      canvas.drawPath(
        Path()
          ..moveTo(sun.dx, sun.dy)
          ..lineTo(
            sun.dx + math.cos(a - half) * rayLen,
            sun.dy + math.sin(a - half) * rayLen,
          )
          ..lineTo(
            sun.dx + math.cos(a + half) * rayLen,
            sun.dy + math.sin(a + half) * rayLen,
          )
          ..close(),
        rayPaint,
      );
    }

    // The sun's disc.
    canvas.drawCircle(
      sun,
      sunR * 1.5,
      Paint()
        ..color = const Color(0xFFFFE9D2).withValues(alpha: 0.55 * light)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sunR * 0.6),
    );
    canvas.drawCircle(
      sun,
      sunR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.98),
            const Color(0xFFFFE3C4).withValues(alpha: 0.95),
            const Color(0xFFFFB9D9).withValues(alpha: 0.85),
          ],
          stops: const [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: sunR)),
    );

    // Hills, far to near, with mist between them.
    for (var i = 0; i < _ridges.length; i++) {
      final r = _ridges[i];
      final dx = s * 2 * r.sway;
      double ridgeY(double x) {
        final u = (x + dx) / w * 2 * math.pi;
        return h * r.base -
            h *
                r.amp *
                (0.62 * math.sin(u * r.f1 + r.p1) +
                    0.38 * math.sin(u * r.f2 + r.p2));
      }

      final path = Path()..moveTo(-2, h);
      for (var x = -2.0; x <= w + 8; x += 8) {
        path.lineTo(x, ridgeY(x));
      }
      path
        ..lineTo(w + 2, h)
        ..close();

      // Far ridges catch more of the sunlight.
      final lit = e * (1 - i / _ridges.length) * 0.45;
      // Before the sun is up the hills are still in shadow.
      final shade = 0.55 * (1 - e);
      const night = Color(0xFF0C0D2B);
      final top = Color.lerp(
        Color.lerp(r.top, const Color(0xFFE7B4F0), lit)!,
        night,
        shade,
      )!;
      final foot = Color.lerp(r.foot, night, shade)!;
      final bandTop = h * (r.base - r.amp);
      final band = Rect.fromLTRB(0, bandTop, w, bandTop + h * 0.11);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, foot],
          ).createShader(band),
      );

      // A thin line of light along each ridge facing the sun.
      if (i < 5) {
        final rim = Path()..moveTo(-2, ridgeY(-2));
        for (var x = 6.0; x <= w + 8; x += 8) {
          rim.lineTo(x, ridgeY(x));
        }
        canvas.drawPath(
          rim,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = const Color(
              0xFFFFD6F0,
            ).withValues(alpha: (0.34 - i * 0.07) * e)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
        );
      }

      // Mist drifting through the valley behind the next ridge.
      if (i < 3) {
        final t = (mist.value + i * 0.37) % 1.0;
        final fade = math.sin(t * math.pi);
        final cx = lerpDouble(-w * 0.45, w * 1.45, t)!;
        final cy = h * (r.base + 0.022);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(i.isEven ? cx : w - cx, cy),
            width: w * 0.95,
            height: h * 0.034,
          ),
          Paint()
            ..color = const Color(
              0xFFF3D2FF,
            ).withValues(alpha: (0.10 + 0.10 * e) * fade)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DawnPainter oldDelegate) => false;
}

/// The Asr backdrop, painted fresh every frame: a golden afternoon sky,
/// the sun lowering but staying well above the horizon, a desert of dunes
/// with a lit face and a shaded face, sand blowing off the crests, and
/// heat haze drifting across.
class _AfternoonPainter extends CustomPainter {
  final Animation<double> lower;
  final Animation<double> breathe;
  final Animation<double> sway;
  final Animation<double> drift;

  _AfternoonPainter({
    required this.lower,
    required this.breathe,
    required this.sway,
    required this.drift,
  }) : super(repaint: Listenable.merge([lower, breathe, sway, drift]));

  /// The sky as the screen opens, and once the sun has come lower.
  static const _earlySky = [
    Color(0xFF4A2E12),
    Color(0xFF7A4C18),
    Color(0xFFB0741F),
    Color(0xFFE0A236),
    Color(0xFFF7CB62),
  ];
  static const _lateSky = [
    Color(0xFF3E2610),
    Color(0xFF6C4014),
    Color(0xFFA5651B),
    Color(0xFFD98F2C),
    Color(0xFFF2B84E),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final e = Curves.easeInOutCubic.transform(lower.value);
    final b = Curves.easeInOut.transform(breathe.value);
    final s = Curves.easeInOut.transform(sway.value) - 0.5;
    final horizon = h * 0.615;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF2E1B0A),
    );
    final sky = Rect.fromLTWH(0, 0, w, horizon + h * 0.03);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            for (var i = 0; i < _earlySky.length; i++)
              Color.lerp(_earlySky[i], _lateSky[i], e)!,
          ],
          stops: const [0.0, 0.28, 0.56, 0.84, 1.0],
        ).createShader(sky),
    );

    // The sun comes down the sky and stops well above the dunes. This is
    // afternoon: it never reaches the horizon.
    final sunR = w * 0.058;
    final sun = Offset(w / 2, lerpDouble(h * 0.485, h * 0.558, e)!);
    final glowPulse = 0.92 + 0.08 * b;

    // Wide golden bloom around the sun.
    final bloomR = w * (0.92 + 0.06 * b);
    canvas.drawCircle(
      sun,
      bloomR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF6D0).withValues(alpha: 0.80 * glowPulse),
            const Color(0xFFFFD36A).withValues(alpha: 0.48 * glowPulse),
            const Color(0xFFF0A030).withValues(alpha: 0.20),
            Colors.transparent,
          ],
          stops: const [0.0, 0.13, 0.42, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: bloomR)),
    );

    // Bright dusty haze lying along the horizon.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, horizon - h * 0.006),
        width: w * 1.8,
        height: h * (0.075 + 0.010 * b),
      ),
      Paint()
        ..color = const Color(0xFFFFE08A).withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );

    // Thin streaks of high cloud, drifting slowly.
    for (var i = 0; i < _clouds.length; i++) {
      final c = _clouds[i];
      final t = (drift.value * c.speed + c.phase) % 1.0;
      final cw = w * c.width * 0.8;
      final cx = lerpDouble(-cw * 0.6, w + cw * 0.6, t)!;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(i.isEven ? cx : w - cx, h * (c.y + 0.02)),
          width: cw,
          height: h * c.height * 0.55,
        ),
        Paint()
          ..color = const Color(0xFFFFD98A).withValues(alpha: 0.26)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }

    // Soft rays fanning out from the sun, turning slowly.
    final rayPaint = Paint()
      ..color = const Color(
        0xFFFFF2C4,
      ).withValues(alpha: 0.045 * (0.7 + 0.3 * b))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    const rays = 14;
    final rayLen = h * 0.34;
    for (var i = 0; i < rays; i++) {
      final a = i / rays * 2 * math.pi + s * 0.16 + drift.value * 0.5;
      const half = 0.05;
      canvas.drawPath(
        Path()
          ..moveTo(sun.dx, sun.dy)
          ..lineTo(
            sun.dx + math.cos(a - half) * rayLen,
            sun.dy + math.sin(a - half) * rayLen,
          )
          ..lineTo(
            sun.dx + math.cos(a + half) * rayLen,
            sun.dy + math.sin(a + half) * rayLen,
          )
          ..close(),
        rayPaint,
      );
    }

    // The sun's disc.
    canvas.drawCircle(
      sun,
      sunR * 1.7,
      Paint()
        ..color = const Color(0xFFFFE9A0).withValues(alpha: 0.60 * glowPulse)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sunR * 0.7),
    );
    canvas.drawCircle(
      sun,
      sunR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFFDF0),
            const Color(0xFFFFF0A8),
            Color.lerp(const Color(0xFFFFDC6A), const Color(0xFFFFC850), e)!,
          ],
          stops: const [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: sunR)),
    );

    // Dunes, far to near. Each has a sunlit crest that falls away into
    // its own shadow.
    final last = _ridges.length - 1;
    for (var i = 0; i < _ridges.length; i++) {
      final r = _ridges[i];
      final depth = i / last;
      final dx = s * 2 * r.sway;
      double ridgeY(double x) {
        final u = (x + dx) / w * 2 * math.pi;
        return h * r.base -
            h *
                r.amp *
                (0.62 * math.sin(u * r.f1 + r.p1) +
                    0.38 * math.sin(u * r.f2 + r.p2));
      }

      final path = Path()..moveTo(-2, h);
      final rim = Path()..moveTo(-2, ridgeY(-2));
      for (var x = -2.0; x <= w + 8; x += 8) {
        final y = ridgeY(x);
        path.lineTo(x, y);
        rim.lineTo(x, y);
      }
      path
        ..lineTo(w + 2, h)
        ..close();

      // As the sun lowers, the sand warms and the shadows deepen a little.
      final top = Color.lerp(
        Color.lerp(const Color(0xFFF0BC58), const Color(0xFF8A5418), depth)!,
        const Color(0xFFD98E2E),
        0.18 * e,
      )!;
      final foot = Color.lerp(
        Color.lerp(const Color(0xFFB87A26), const Color(0xFF2E1B0A), depth)!,
        const Color(0xFF2E1B0A),
        0.14 * e,
      )!;
      final bandTop = h * (r.base - r.amp);
      final band = Rect.fromLTRB(0, bandTop, w, bandTop + h * 0.105);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, foot],
          ).createShader(band),
      );

      // Sunlight along each crest.
      if (i < 5) {
        canvas.drawPath(
          rim,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = const Color(
              0xFFFFEDB0,
            ).withValues(alpha: (0.62 - i * 0.10) * glowPulse)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
        );
      }

      // Sand blowing off the crest, carried on the wind.
      if (i < 5) {
        for (var k = 0; k < 2; k++) {
          final t = (drift.value * 2 + i * 0.23 + k * 0.5) % 1.0;
          final fade = math.sin(t * math.pi);
          final cx = lerpDouble(-w * 0.35, w * 1.35, t)!;
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, ridgeY(cx.clamp(0.0, w)) - h * 0.004),
              width: w * (0.42 + 0.10 * k),
              height: h * 0.011,
            ),
            Paint()
              ..color = const Color(
                0xFFFFE6A8,
              ).withValues(alpha: (0.30 - i * 0.04) * fade)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
          );
        }
      }

      // Heat haze drifting through the hollows.
      if (i < 3) {
        final t = (drift.value + i * 0.37) % 1.0;
        final fade = math.sin(t * math.pi);
        final cx = lerpDouble(-w * 0.45, w * 1.45, t)!;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(i.isEven ? w - cx : cx, h * (r.base + 0.022)),
            width: w * 0.95,
            height: h * 0.034,
          ),
          Paint()
            ..color = const Color(0xFFFFDFA0).withValues(alpha: 0.16 * fade)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AfternoonPainter oldDelegate) => false;
}

/// The Dhuhr backdrop, painted fresh every frame: a clear blue sky, the
/// sun climbing to the very top of it and resting on the arch's point,
/// pale desert dunes that brighten as it rises, thin wisps of cloud near
/// the horizon, sand lifting off the crests, and heat haze in the hollows.
class _NoonPainter extends CustomPainter {
  final Animation<double> climb;
  final Animation<double> breathe;
  final Animation<double> sway;
  final Animation<double> drift;

  _NoonPainter({
    required this.climb,
    required this.breathe,
    required this.sway,
    required this.drift,
  }) : super(repaint: Listenable.merge([climb, breathe, sway, drift]));

  /// The sky as the screen opens, and once the sun stands overhead.
  static const _morningSky = [
    Color(0xFF2A6FC4),
    Color(0xFF3F86D6),
    Color(0xFF68A6E4),
    Color(0xFF8FBFEC),
    Color(0xFFC6DDF2),
  ];
  static const _middaySky = [
    Color(0xFF0F55B4),
    Color(0xFF1C6CCB),
    Color(0xFF3F8EDD),
    Color(0xFF6FAEE8),
    Color(0xFFBCD9F3),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final e = Curves.easeInOutCubic.transform(climb.value);
    final b = Curves.easeInOut.transform(breathe.value);
    final s = Curves.easeInOut.transform(sway.value) - 0.5;
    final horizon = h * 0.615;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF8A6230),
    );
    final sky = Rect.fromLTWH(0, 0, w, horizon + h * 0.03);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            for (var i = 0; i < _morningSky.length; i++)
              Color.lerp(_morningSky[i], _middaySky[i], e)!,
          ],
          stops: const [0.0, 0.26, 0.54, 0.82, 1.0],
        ).createShader(sky),
    );

    // The sun climbs to the highest point of the sky and rests there, on
    // the point of the arch.
    final sunR = w * 0.056;
    final sun = Offset(w / 2, lerpDouble(h * 0.345, h * 0.066, e)!);
    final glowPulse = 0.92 + 0.08 * b;

    // Wide white-gold bloom around the sun.
    final bloomR = w * (0.80 + 0.06 * b);
    canvas.drawCircle(
      sun,
      bloomR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFFBE6).withValues(alpha: 0.78 * glowPulse),
            const Color(0xFFFFEFB0).withValues(alpha: 0.36 * glowPulse),
            const Color(0xFFBFE0FF).withValues(alpha: 0.16),
            Colors.transparent,
          ],
          stops: const [0.0, 0.12, 0.40, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: bloomR)),
    );

    // Pale bright haze lying along the horizon.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, horizon + h * 0.006),
        width: w * 1.8,
        height: h * (0.040 + 0.008 * b),
      ),
      Paint()
        ..color = const Color(0xFFFFF6DC).withValues(alpha: 0.50)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );

    // Thin wisps of white cloud low in the sky, drifting slowly.
    for (var i = 0; i < _clouds.length; i++) {
      final c = _clouds[i];
      if (c.y < 0.46 || c.y > 0.55) continue;
      final t = (drift.value * c.speed + c.phase) % 1.0;
      final cw = w * c.width * 0.75;
      final cx = lerpDouble(-cw * 0.6, w + cw * 0.6, t)!;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(i.isEven ? cx : w - cx, h * (c.y + 0.015)),
          width: cw,
          height: h * c.height * 0.5,
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.30)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }

    // Rays all around the sun, turning slowly and growing as it climbs.
    final rayPaint = Paint()
      ..color = Colors.white.withValues(
        alpha: (0.035 + 0.035 * e) * (0.7 + 0.3 * b),
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    const rays = 16;
    final rayLen = h * (0.20 + 0.10 * e);
    for (var i = 0; i < rays; i++) {
      final a = i / rays * 2 * math.pi + s * 0.16 + drift.value * 0.6;
      final half = i.isEven ? 0.050 : 0.028;
      final len = i.isEven ? rayLen : rayLen * 0.68;
      canvas.drawPath(
        Path()
          ..moveTo(sun.dx, sun.dy)
          ..lineTo(
            sun.dx + math.cos(a - half) * len,
            sun.dy + math.sin(a - half) * len,
          )
          ..lineTo(
            sun.dx + math.cos(a + half) * len,
            sun.dy + math.sin(a + half) * len,
          )
          ..close(),
        rayPaint,
      );
    }

    // The sun's disc.
    canvas.drawCircle(
      sun,
      sunR * 1.8,
      Paint()
        ..color = const Color(0xFFFFF4C4).withValues(alpha: 0.62 * glowPulse)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sunR * 0.75),
    );
    canvas.drawCircle(
      sun,
      sunR,
      Paint()
        ..shader = RadialGradient(
          colors: const [
            Color(0xFFFFFFFF),
            Color(0xFFFFFBE0),
            Color(0xFFFFE9A0),
          ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: sunR)),
    );

    // Dunes, far to near. With the sun overhead the sand is bright and
    // the shadows are short.
    final last = _ridges.length - 1;
    for (var i = 0; i < _ridges.length; i++) {
      final r = _ridges[i];
      final depth = i / last;
      final dx = s * 2 * r.sway;
      double ridgeY(double x) {
        final u = (x + dx) / w * 2 * math.pi;
        return h * r.base -
            h *
                r.amp *
                (0.62 * math.sin(u * r.f1 + r.p1) +
                    0.38 * math.sin(u * r.f2 + r.p2));
      }

      final path = Path()..moveTo(-2, h);
      final rim = Path()..moveTo(-2, ridgeY(-2));
      for (var x = -2.0; x <= w + 8; x += 8) {
        final y = ridgeY(x);
        path.lineTo(x, y);
        rim.lineTo(x, y);
      }
      path
        ..lineTo(w + 2, h)
        ..close();

      // The sand brightens as the sun reaches its height.
      final top = Color.lerp(
        Color.lerp(const Color(0xFFF2DDA8), const Color(0xFFC89A52), depth)!,
        const Color(0xFFFFF0C8),
        0.16 * e,
      )!;
      final foot = Color.lerp(
        Color.lerp(const Color(0xFFDCBC7C), const Color(0xFF8A6230), depth)!,
        const Color(0xFFE8C888),
        0.14 * e,
      )!;
      final bandTop = h * (r.base - r.amp);
      final band = Rect.fromLTRB(0, bandTop, w, bandTop + h * 0.105);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, foot],
          ).createShader(band),
      );

      // Sunlight along each crest.
      if (i < 5) {
        canvas.drawPath(
          rim,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = const Color(
              0xFFFFFAE6,
            ).withValues(alpha: (0.55 - i * 0.09) * glowPulse)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
        );
      }

      // Sand lifting off the crest, carried on the wind.
      if (i < 5) {
        for (var k = 0; k < 2; k++) {
          final t = (drift.value * 2 + i * 0.23 + k * 0.5) % 1.0;
          final fade = math.sin(t * math.pi);
          final cx = lerpDouble(-w * 0.35, w * 1.35, t)!;
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, ridgeY(cx.clamp(0.0, w)) - h * 0.004),
              width: w * (0.42 + 0.10 * k),
              height: h * 0.011,
            ),
            Paint()
              ..color = const Color(
                0xFFFFF6DA,
              ).withValues(alpha: (0.30 - i * 0.04) * fade)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
          );
        }
      }

      // Heat haze drifting through the hollows.
      if (i < 3) {
        final t = (drift.value + i * 0.37) % 1.0;
        final fade = math.sin(t * math.pi);
        final cx = lerpDouble(-w * 0.45, w * 1.45, t)!;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(i.isEven ? w - cx : cx, h * (r.base + 0.022)),
            width: w * 0.95,
            height: h * 0.034,
          ),
          Paint()
            ..color = const Color(0xFFFFF4D8).withValues(alpha: 0.18 * fade)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NoonPainter oldDelegate) => false;
}

/// One streak of sunset cloud: where it sits, its size, how fast it
/// crosses, and where in the crossing it starts.
class _Cloud {
  final double y;
  final double width;
  final double height;
  final int speed;
  final double phase;

  const _Cloud(this.y, this.width, this.height, this.speed, this.phase);
}

const _clouds = <_Cloud>[
  _Cloud(0.335, 0.80, 0.016, 1, 0.10),
  _Cloud(0.385, 1.05, 0.020, 1, 0.62),
  _Cloud(0.430, 0.70, 0.014, 2, 0.33),
  _Cloud(0.468, 1.20, 0.022, 1, 0.86),
  _Cloud(0.505, 0.85, 0.016, 2, 0.05),
  _Cloud(0.538, 1.10, 0.018, 1, 0.45),
  _Cloud(0.566, 0.75, 0.012, 2, 0.74),
];

/// The Maghrib backdrop, painted fresh every frame: the sun sinking behind
/// plum hills, a sky that burns orange and deepens to violet as it goes,
/// long clouds lit from below drifting across, and haze in the valleys.
class _DuskPainter extends CustomPainter {
  final Animation<double> set;
  final Animation<double> breathe;
  final Animation<double> sway;
  final Animation<double> drift;

  _DuskPainter({
    required this.set,
    required this.breathe,
    required this.sway,
    required this.drift,
  }) : super(repaint: Listenable.merge([set, breathe, sway, drift]));

  /// The sky while the sun is still up, and once it has gone down.
  static const _sunsetSky = [
    Color(0xFF2E1A55),
    Color(0xFF4A2468),
    Color(0xFF8A3A72),
    Color(0xFFE2603F),
    Color(0xFFFFB03A),
  ];
  static const _afterglowSky = [
    Color(0xFF1C1140),
    Color(0xFF331A56),
    Color(0xFF64305F),
    Color(0xFFB3472F),
    Color(0xFFF08A2E),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final e = Curves.easeInOutCubic.transform(set.value);
    final b = Curves.easeInOut.transform(breathe.value);
    final s = Curves.easeInOut.transform(sway.value) - 0.5;
    final horizon = h * 0.615;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF140B2C),
    );
    final sky = Rect.fromLTWH(0, 0, w, horizon + h * 0.03);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            for (var i = 0; i < _sunsetSky.length; i++)
              Color.lerp(_sunsetSky[i], _afterglowSky[i], e)!,
          ],
          stops: const [0.0, 0.30, 0.60, 0.86, 1.0],
        ).createShader(sky),
    );

    // The sun starts clear of the ridge and sinks until only its crown
    // still shows.
    final sunR = w * 0.125;
    final sun = Offset(
      w / 2,
      // It starts low enough that its glare stays under the headline.
      lerpDouble(horizon - sunR * 1.15, horizon + sunR * 0.5, e)!,
    );
    final light = (1.0 - 0.35 * e) * (0.90 + 0.10 * b);

    // Wide bloom of warm light around the sun.
    final bloomR = w * (1.0 + 0.07 * b);
    canvas.drawCircle(
      sun,
      bloomR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF0C2).withValues(alpha: 0.85 * light),
            const Color(0xFFFFA63A).withValues(alpha: 0.55 * light),
            const Color(0xFFE5506A).withValues(alpha: 0.24 * light),
            Colors.transparent,
          ],
          stops: const [0.0, 0.15, 0.44, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: bloomR)),
    );

    // A band of fire lying along the horizon. It lingers after the sun.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, horizon),
        width: w * 1.8,
        height: h * (0.085 + 0.012 * b),
      ),
      Paint()
        ..color = const Color(0xFFFFB347).withValues(alpha: 0.62 - 0.12 * e)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 34),
    );

    // Long clouds drifting across, lit from below by the sun.
    for (var i = 0; i < _clouds.length; i++) {
      final c = _clouds[i];
      final t = (drift.value * c.speed + c.phase) % 1.0;
      final cw = w * c.width;
      final cx = lerpDouble(-cw * 0.6, w + cw * 0.6, t)!;
      final center = Offset(i.isEven ? cx : w - cx, h * c.y);
      // Lower clouds sit nearer the sun and burn brighter.
      final near = ((c.y - 0.33) / 0.24).clamp(0.0, 1.0);
      final body = Color.lerp(
        const Color(0xFF7A3A78),
        const Color(0xFFE0562F),
        near,
      )!;
      canvas.drawOval(
        Rect.fromCenter(center: center, width: cw, height: h * c.height),
        Paint()
          ..color = body.withValues(alpha: (0.72 + 0.20 * near) * (1 - 0.2 * e))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: center + Offset(0, h * c.height * 0.30),
          width: cw * 0.82,
          height: h * c.height * 0.42,
        ),
        Paint()
          ..color = const Color(
            0xFFFFC466,
          ).withValues(alpha: (0.45 + 0.45 * near) * light)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
      );
    }

    // The sun's disc.
    canvas.drawCircle(
      sun,
      sunR * 1.5,
      Paint()
        ..color = const Color(0xFFFFD27A).withValues(alpha: 0.60 * light)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sunR * 0.6),
    );
    canvas.drawCircle(
      sun,
      sunR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFFBEA),
            const Color(0xFFFFD873),
            // It reddens as it nears the ridge.
            Color.lerp(const Color(0xFFFFA23A), const Color(0xFFFF6A3C), e)!,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: sunR)),
    );

    // Hills, far to near, with warm haze between them.
    final last = _ridges.length - 1;
    for (var i = 0; i < _ridges.length; i++) {
      final r = _ridges[i];
      final depth = i / last;
      final dx = s * 2 * r.sway;
      double ridgeY(double x) {
        final u = (x + dx) / w * 2 * math.pi;
        return h * r.base -
            h *
                r.amp *
                (0.62 * math.sin(u * r.f1 + r.p1) +
                    0.38 * math.sin(u * r.f2 + r.p2));
      }

      final path = Path()..moveTo(-2, h);
      final rim = Path()..moveTo(-2, ridgeY(-2));
      for (var x = -2.0; x <= w + 8; x += 8) {
        final y = ridgeY(x);
        path.lineTo(x, y);
        rim.lineTo(x, y);
      }
      path
        ..lineTo(w + 2, h)
        ..close();

      // The hills settle into shadow as the light goes.
      const shadow = Color(0xFF160C2E);
      final top = Color.lerp(
        Color.lerp(const Color(0xFF7C4480), const Color(0xFF2A1748), depth)!,
        shadow,
        0.30 * e,
      )!;
      final foot = Color.lerp(
        Color.lerp(const Color(0xFF55306E), const Color(0xFF140B2C), depth)!,
        shadow,
        0.30 * e,
      )!;
      final bandTop = h * (r.base - r.amp);
      final band = Rect.fromLTRB(0, bandTop, w, bandTop + h * 0.11);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, foot],
          ).createShader(band),
      );

      // Firelight along each crest facing the sun.
      if (i < 5) {
        canvas.drawPath(
          rim,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = const Color(
              0xFFFFB25C,
            ).withValues(alpha: (0.50 - i * 0.09) * light)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8),
        );
      }

      // Warm haze drifting through the valleys.
      if (i < 3) {
        final t = (drift.value + i * 0.37) % 1.0;
        final fade = math.sin(t * math.pi);
        final cx = lerpDouble(-w * 0.45, w * 1.45, t)!;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(i.isEven ? cx : w - cx, h * (r.base + 0.022)),
            width: w * 0.95,
            height: h * 0.034,
          ),
          Paint()
            ..color = const Color(0xFFFFB98A).withValues(alpha: 0.16 * fade)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DuskPainter oldDelegate) => false;
}

/// One star of the Isha sky: position, size, twinkle offset and speed.
class _NightStar {
  final double dx;
  final double dy;
  final double radius;
  final double phase;
  final int speed;
  final bool sparkle;

  const _NightStar(
    this.dx,
    this.dy,
    this.radius,
    this.phase,
    this.speed,
    this.sparkle,
  );
}

/// A fixed sky of stars, the same on every phone and every launch.
final List<_NightStar> _nightStars = () {
  final rnd = math.Random(19);
  return [
    for (var i = 0; i < 90; i++)
      _NightStar(
        rnd.nextDouble(),
        // More stars high in the sky, thinning toward the horizon.
        math.pow(rnd.nextDouble(), 1.5) * 0.56,
        0.5 + rnd.nextDouble() * 1.1,
        rnd.nextDouble(),
        1 + rnd.nextInt(3),
        i % 11 == 0,
      ),
  ];
}();

/// The Isha backdrop, painted fresh every frame: a deep navy sky full of
/// twinkling stars, a shooting star now and then, the last blue light
/// breathing on the horizon, and dark dunes with mist drifting over them.
class _NightPainter extends CustomPainter {
  final Animation<double> breathe;
  final Animation<double> sway;
  final Animation<double> drift;
  final Animation<double> twinkle;

  _NightPainter({
    required this.breathe,
    required this.sway,
    required this.drift,
    required this.twinkle,
  }) : super(repaint: Listenable.merge([breathe, sway, drift, twinkle]));

  static const _sky = [
    Color(0xFF040716),
    Color(0xFF080D28),
    Color(0xFF0F1741),
    Color(0xFF1A2766),
    Color(0xFF34479E),
  ];

  /// When each shooting star crosses, as a fraction of the drift cycle,
  /// with where it starts and which way it falls.
  static const _meteors = [
    (0.08, 0.78, 0.07, -1.0),
    (0.44, 0.16, 0.12, 1.0),
    (0.76, 0.62, 0.04, -1.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final b = Curves.easeInOut.transform(breathe.value);
    final s = Curves.easeInOut.transform(sway.value) - 0.5;
    final horizon = h * 0.615;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF04061A),
    );
    final sky = Rect.fromLTWH(0, 0, w, horizon + h * 0.03);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _sky,
          stops: [0.0, 0.30, 0.60, 0.86, 1.0],
        ).createShader(sky),
    );

    // Stars, each on its own rhythm. The sky turns very slightly.
    final starPaint = Paint();
    final haloPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.6);
    final sparkPaint = Paint()
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;
    for (final star in _nightStars) {
      final cycle = twinkle.value * star.speed + star.phase;
      final glow = 0.30 + 0.70 * (0.5 + 0.5 * math.sin(cycle * 2 * math.pi));
      // Stars dim as they near the glow on the horizon.
      final lift = (1 - star.dy / 0.56).clamp(0.0, 1.0);
      final a = glow * (0.35 + 0.65 * lift);
      final c = Offset(star.dx * w + s * 5, star.dy * h);
      canvas.drawCircle(
        c,
        star.radius * 2.4,
        haloPaint..color = const Color(0xFFBFD0FF).withValues(alpha: 0.26 * a),
      );
      canvas.drawCircle(
        c,
        star.radius,
        starPaint..color = Colors.white.withValues(alpha: 0.9 * a),
      );
      if (star.sparkle) {
        final len = star.radius * (3.5 + 3.0 * glow);
        sparkPaint.color = Colors.white.withValues(alpha: 0.55 * a);
        canvas.drawLine(c - Offset(len, 0), c + Offset(len, 0), sparkPaint);
        canvas.drawLine(c - Offset(0, len), c + Offset(0, len), sparkPaint);
      }
    }

    // A shooting star now and then.
    for (final (at, sx, sy, dir) in _meteors) {
      final p = (drift.value - at) / 0.035;
      if (p < 0 || p > 1) continue;
      final travel = Curves.easeOut.transform(p);
      final head = Offset(
        sx * w + dir * travel * w * 0.34,
        sy * h + travel * h * 0.13,
      );
      final tail = head - Offset(dir * w * 0.16, h * 0.061);
      final fade = math.sin(p * math.pi);
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              Colors.white.withValues(alpha: 0.85 * fade),
            ],
          ).createShader(Rect.fromPoints(tail, head)),
      );
      canvas.drawCircle(
        head,
        2.2,
        Paint()
          ..color = Colors.white.withValues(alpha: fade)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }

    // The last blue light, resting on the horizon and breathing.
    final glowCenter = Offset(w / 2, horizon + h * 0.01);
    final glowR = w * (0.85 + 0.07 * b);
    canvas.drawCircle(
      glowCenter,
      glowR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFAFC2FF).withValues(alpha: 0.50 + 0.12 * b),
            const Color(0xFF6C82F0).withValues(alpha: 0.28 + 0.06 * b),
            const Color(0xFF4050C0).withValues(alpha: 0.10),
            Colors.transparent,
          ],
          stops: const [0.0, 0.18, 0.48, 1.0],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: glowR)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, horizon),
        width: w * 1.6,
        height: h * (0.07 + 0.012 * b),
      ),
      Paint()
        ..color = const Color(0xFF9DB2FF).withValues(alpha: 0.40 + 0.10 * b)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 34),
    );

    // Dunes, far to near, with mist between them.
    final last = _ridges.length - 1;
    for (var i = 0; i < _ridges.length; i++) {
      final r = _ridges[i];
      final depth = i / last;
      final dx = s * 2 * r.sway;
      double ridgeY(double x) {
        final u = (x + dx) / w * 2 * math.pi;
        return h * r.base -
            h *
                r.amp *
                (0.62 * math.sin(u * r.f1 + r.p1) +
                    0.38 * math.sin(u * r.f2 + r.p2));
      }

      final path = Path()..moveTo(-2, h);
      final rim = Path()..moveTo(-2, ridgeY(-2));
      for (var x = -2.0; x <= w + 8; x += 8) {
        final y = ridgeY(x);
        path.lineTo(x, y);
        rim.lineTo(x, y);
      }
      path
        ..lineTo(w + 2, h)
        ..close();

      final top = Color.lerp(
        const Color(0xFF34479A),
        const Color(0xFF0A0E2C),
        depth,
      )!;
      final foot = Color.lerp(
        const Color(0xFF1B2666),
        const Color(0xFF04061A),
        depth,
      )!;
      final bandTop = h * (r.base - r.amp);
      final band = Rect.fromLTRB(0, bandTop, w, bandTop + h * 0.11);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, foot],
          ).createShader(band),
      );

      // Cool light catching the crest of each dune.
      if (i < 5) {
        canvas.drawPath(
          rim,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3
            ..color = const Color(
              0xFFB9C8FF,
            ).withValues(alpha: (0.30 - i * 0.055) * (0.8 + 0.2 * b))
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
        );
      }

      // Night mist drifting through the valleys.
      if (i < 4) {
        final t = (drift.value + i * 0.29) % 1.0;
        final fade = math.sin(t * math.pi);
        final cx = lerpDouble(-w * 0.45, w * 1.45, t)!;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(i.isEven ? cx : w - cx, h * (r.base + 0.022)),
            width: w * 0.95,
            height: h * 0.034,
          ),
          Paint()
            ..color = const Color(0xFFC6D3FF).withValues(alpha: 0.13 * fade)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NightPainter oldDelegate) => false;
}

/// Draws the shared dunes, far to near, in the given colors. [crest] is
/// the light along each ridge line and [haze] drifts through the hollows.
void _paintDunes(
  Canvas canvas,
  Size size, {
  required double sway,
  required double drift,
  required Color farTop,
  required Color nearTop,
  required Color farFoot,
  required Color nearFoot,
  required Color crest,
  required double crestAlpha,
  required Color haze,
  required double hazeAlpha,
}) {
  final w = size.width;
  final h = size.height;
  final last = _ridges.length - 1;
  for (var i = 0; i < _ridges.length; i++) {
    final r = _ridges[i];
    final depth = i / last;
    final dx = sway * 2 * r.sway;
    double ridgeY(double x) {
      final u = (x + dx) / w * 2 * math.pi;
      return h * r.base -
          h *
              r.amp *
              (0.62 * math.sin(u * r.f1 + r.p1) +
                  0.38 * math.sin(u * r.f2 + r.p2));
    }

    final path = Path()..moveTo(-2, h);
    final rim = Path()..moveTo(-2, ridgeY(-2));
    for (var x = -2.0; x <= w + 8; x += 8) {
      final y = ridgeY(x);
      path.lineTo(x, y);
      rim.lineTo(x, y);
    }
    path
      ..lineTo(w + 2, h)
      ..close();

    final bandTop = h * (r.base - r.amp);
    final band = Rect.fromLTRB(0, bandTop, w, bandTop + h * 0.11);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(farTop, nearTop, depth)!,
            Color.lerp(farFoot, nearFoot, depth)!,
          ],
        ).createShader(band),
    );

    if (i < 5) {
      canvas.drawPath(
        rim,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = crest.withValues(
            alpha: (crestAlpha * (1 - i * 0.17)).clamp(0.0, 1.0),
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
      );
    }

    if (i < 4) {
      final t = (drift + i * 0.29) % 1.0;
      final fade = math.sin(t * math.pi);
      final cx = lerpDouble(-w * 0.45, w * 1.45, t)!;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(i.isEven ? cx : w - cx, h * (r.base + 0.022)),
          width: w * 0.95,
          height: h * 0.034,
        ),
        Paint()
          ..color = haze.withValues(alpha: hazeAlpha * fade)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
      );
    }
  }
}

/// The Duha backdrop, painted fresh every frame: a teal morning sky that
/// warms to pale gold at the horizon, the young sun lifting off the dunes
/// on the right, thin clouds drifting, and sunlit golden sand below.
class _DuhaPainter extends CustomPainter {
  final Animation<double> rise;
  final Animation<double> breathe;
  final Animation<double> sway;
  final Animation<double> drift;

  _DuhaPainter({
    required this.rise,
    required this.breathe,
    required this.sway,
    required this.drift,
  }) : super(repaint: Listenable.merge([rise, breathe, sway, drift]));

  static const _sky = [
    Color(0xFF0B5E6B),
    Color(0xFF16808C),
    Color(0xFF3FA5AC),
    Color(0xFF9CCFC4),
    Color(0xFFF3E3B4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final e = Curves.easeInOutCubic.transform(rise.value);
    final b = Curves.easeInOut.transform(breathe.value);
    final s = Curves.easeInOut.transform(sway.value) - 0.5;
    final horizon = h * 0.615;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF8E6A2E),
    );
    final sky = Rect.fromLTWH(0, 0, w, horizon + h * 0.03);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _sky,
          stops: [0.0, 0.28, 0.58, 0.84, 1.0],
        ).createShader(sky),
    );

    // The young sun lifts off the dunes on the right and rests a little
    // above them.
    final sunR = w * 0.042;
    final sun = Offset(
      w * 0.80,
      lerpDouble(horizon + h * 0.012, h * 0.562, e)!,
    );
    final glowPulse = 0.90 + 0.10 * b;

    // Warm light spreading from the sun across the low sky.
    final bloomR = w * (0.78 + 0.06 * b);
    canvas.drawCircle(
      sun,
      bloomR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF8DC).withValues(alpha: 0.80 * glowPulse),
            const Color(0xFFFFE9A8).withValues(alpha: 0.40 * glowPulse),
            const Color(0xFFFFE2A0).withValues(alpha: 0.14),
            Colors.transparent,
          ],
          stops: const [0.0, 0.14, 0.42, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: bloomR)),
    );

    // Pale gold haze lying along the horizon.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, horizon + h * 0.004),
        width: w * 1.8,
        height: h * (0.060 + 0.010 * b),
      ),
      Paint()
        ..color = const Color(0xFFFFF2CC).withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );

    // Thin wisps of cloud, drifting slowly across the morning.
    for (var i = 0; i < _clouds.length; i++) {
      final c = _clouds[i];
      final t = (drift.value * c.speed + c.phase) % 1.0;
      final cw = w * c.width * 0.8;
      final cx = lerpDouble(-cw * 0.6, w + cw * 0.6, t)!;
      // Higher wisps sit cooler and fainter; low ones catch the gold.
      final low = ((c.y - 0.335) / 0.231).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(i.isEven ? cx : w - cx, h * (c.y - 0.11)),
          width: cw,
          height: h * c.height * 0.55,
        ),
        Paint()
          ..color = Color.lerp(
            Colors.white,
            const Color(0xFFFFF0C8),
            low,
          )!.withValues(alpha: 0.16 + 0.16 * low)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }

    // Soft rays fanning up from the sun.
    final rayPaint = Paint()
      ..color = const Color(
        0xFFFFF6D8,
      ).withValues(alpha: (0.03 + 0.04 * e) * (0.7 + 0.3 * b))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    const rays = 11;
    final rayLen = h * (0.22 + 0.10 * e);
    for (var i = 0; i < rays; i++) {
      final a = -math.pi + i / (rays - 1) * math.pi + s * 0.14;
      final half = i.isEven ? 0.050 : 0.028;
      final len = i.isEven ? rayLen : rayLen * 0.68;
      canvas.drawPath(
        Path()
          ..moveTo(sun.dx, sun.dy)
          ..lineTo(
            sun.dx + math.cos(a - half) * len,
            sun.dy + math.sin(a - half) * len,
          )
          ..lineTo(
            sun.dx + math.cos(a + half) * len,
            sun.dy + math.sin(a + half) * len,
          )
          ..close(),
        rayPaint,
      );
    }

    // The sun's disc.
    canvas.drawCircle(
      sun,
      sunR * 2.0,
      Paint()
        ..color = const Color(0xFFFFF2BC).withValues(alpha: 0.66 * glowPulse)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sunR * 0.8),
    );
    canvas.drawCircle(
      sun,
      sunR,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFFFFBE2), Color(0xFFFFE89C)],
          stops: [0.0, 0.62, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: sunR)),
    );

    // Sunlit golden dunes, brightening as the sun comes up.
    _paintDunes(
      canvas,
      size,
      sway: s,
      drift: drift.value,
      farTop: Color.lerp(const Color(0xFFE6C886), const Color(0xFFF6DEA2), e)!,
      nearTop: const Color(0xFFC08A3C),
      farFoot: const Color(0xFFD0A860),
      nearFoot: const Color(0xFF855C24),
      crest: const Color(0xFFFFF6D6),
      crestAlpha: 0.60 * glowPulse,
      haze: const Color(0xFFFFF0CC),
      hazeAlpha: 0.20,
    );
  }

  @override
  bool shouldRepaint(covariant _DuhaPainter oldDelegate) => false;
}

/// The Qiyam backdrop, painted fresh every frame: the still last third of
/// the night — a near-black teal sky, a thin crescent, a few quiet stars,
/// a soft teal glow breathing on the horizon, and dark dunes below.
class _QiyamPainter extends CustomPainter {
  final Animation<double> breathe;
  final Animation<double> sway;
  final Animation<double> drift;
  final Animation<double> twinkle;

  _QiyamPainter({
    required this.breathe,
    required this.sway,
    required this.drift,
    required this.twinkle,
  }) : super(repaint: Listenable.merge([breathe, sway, drift, twinkle]));

  static const _sky = [
    Color(0xFF020B0D),
    Color(0xFF04161A),
    Color(0xFF07262B),
    Color(0xFF0C3D42),
    Color(0xFF16605F),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final b = Curves.easeInOut.transform(breathe.value);
    final s = Curves.easeInOut.transform(sway.value) - 0.5;
    final horizon = h * 0.615;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF020A0C),
    );
    final sky = Rect.fromLTWH(0, 0, w, horizon + h * 0.03);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _sky,
          stops: [0.0, 0.30, 0.60, 0.86, 1.0],
        ).createShader(sky),
    );

    // A few quiet stars — far fewer than at Isha.
    final starPaint = Paint();
    final haloPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4);
    for (var i = 0; i < _nightStars.length; i += 3) {
      final star = _nightStars[i];
      final cycle = twinkle.value * star.speed + star.phase;
      final glow = 0.30 + 0.70 * (0.5 + 0.5 * math.sin(cycle * 2 * math.pi));
      final lift = (1 - star.dy / 0.56).clamp(0.0, 1.0);
      final a = glow * (0.30 + 0.60 * lift);
      final c = Offset(star.dx * w + s * 5, star.dy * h);
      canvas.drawCircle(
        c,
        star.radius * 2.2,
        haloPaint..color = const Color(0xFFBFF0E4).withValues(alpha: 0.22 * a),
      );
      canvas.drawCircle(
        c,
        star.radius * 0.9,
        starPaint..color = const Color(0xFFF2FFF9).withValues(alpha: 0.85 * a),
      );
    }

    // A thin crescent, high on the left.
    final moonR = w * 0.046;
    final moon = Offset(w * 0.17 + s * 4, h * 0.105);
    canvas.drawCircle(
      moon,
      moonR * 2.6,
      Paint()
        ..color = const Color(0xFFBFEFE0).withValues(alpha: 0.10 + 0.05 * b)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, moonR * 1.4),
    );
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: moon, radius: moonR)),
      Path()..addOval(
        Rect.fromCircle(
          center: moon + Offset(moonR * 0.40, -moonR * 0.16),
          radius: moonR * 0.90,
        ),
      ),
    );
    canvas.drawPath(
      crescent,
      Paint()
        ..color = const Color(0xFFE9FFF6).withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(crescent, Paint()..color = const Color(0xFFF4FBF2));

    // A soft teal light resting on the horizon and breathing.
    final glowCenter = Offset(w / 2, horizon + h * 0.01);
    final glowR = w * (0.82 + 0.07 * b);
    canvas.drawCircle(
      glowCenter,
      glowR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF8FE6D2).withValues(alpha: 0.42 + 0.12 * b),
            const Color(0xFF2FA796).withValues(alpha: 0.24 + 0.06 * b),
            const Color(0xFF14605C).withValues(alpha: 0.10),
            Colors.transparent,
          ],
          stops: const [0.0, 0.18, 0.48, 1.0],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: glowR)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, horizon),
        width: w * 1.6,
        height: h * (0.065 + 0.012 * b),
      ),
      Paint()
        ..color = const Color(0xFF7FDCC8).withValues(alpha: 0.34 + 0.10 * b)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 34),
    );

    // Dark teal dunes with a little mist between them.
    _paintDunes(
      canvas,
      size,
      sway: s,
      drift: drift.value,
      farTop: const Color(0xFF1C6A66),
      nearTop: const Color(0xFF041517),
      farFoot: const Color(0xFF0E403F),
      nearFoot: const Color(0xFF020A0C),
      crest: const Color(0xFFA6F0DE),
      crestAlpha: 0.30 * (0.8 + 0.2 * b),
      haze: const Color(0xFFB4EFE2),
      hazeAlpha: 0.11,
    );
  }

  @override
  bool shouldRepaint(covariant _QiyamPainter oldDelegate) => false;
}

/// A soft, glowing wash of light that rises from the very bottom of the
/// screen toward the middle, blooming as it climbs and fading away before
/// the next pulse begins beneath it — the "magical aura" layered over the
/// whole scene, buttons and all, rather than confined to one section.
class _RisingAuraGlow extends StatelessWidget {
  final Animation<double> controller;
  final Color color;

  const _RisingAuraGlow({required this.controller, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        // Travels from just below the bottom edge (1.35) up to just past
        // the screen's middle (-0.25).
        final centerY = 1.35 - 1.6 * Curves.easeOut.transform(t);
        // Blooms in, holds briefly, fades out — rather than a flat pulse.
        final fade = math.sin((t.clamp(0.0, 1.0)) * math.pi);
        return Align(
          alignment: Alignment(0, centerY),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 520,
                height: 520,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.22 * fade),
                      AppTheme.softGold.withValues(alpha: 0.26 * fade),
                      color.withValues(alpha: 0.16 * fade),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.25, 0.55, 1.0],
                  ),
                ),
              ),
              // A brighter sparking core at the heart of the bloom.
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.55 * fade),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The bottom action row: Decline / Answer, over a warm gradient panel that
/// continues the art's atmosphere, with light radiating up from the very
/// bottom edge — like the source artwork's own sunburst, carried through.
class _ActionPanel extends StatelessWidget {
  final PrayerPalette theme;
  final Color gradientTop;
  final Color gradientBottom;
  final bool dawn;
  final Animation<double> pulse;
  final Animation<double> shake;
  final Animation<double> ripple;
  final Animation<double> sunburst;
  final VoidCallback onAnswer;
  final VoidCallback onDecline;
  final bool declineEnabled;
  final bool showDismissPause;
  final int dismissPauseDone;

  const _ActionPanel({
    required this.theme,
    required this.gradientTop,
    required this.gradientBottom,
    required this.dawn,
    required this.pulse,
    required this.shake,
    required this.ripple,
    required this.sunburst,
    required this.onAnswer,
    required this.onDecline,
    required this.declineEnabled,
    required this.showDismissPause,
    required this.dismissPauseDone,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      // On the Fajr scene the hills show through behind the buttons.
      decoration: dawn
          ? const BoxDecoration()
          : BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [gradientTop, gradientBottom],
              ),
            ),
      child: Stack(
        children: [
          if (!dawn)
            Positioned.fill(
              child: IgnorePointer(
                child: _SunburstGlow(sunburst: sunburst, color: theme.accent),
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 10, 40, 20),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _CallAction(
                        label: AppStrings.declineLabel,
                        labelColor: Colors.white,
                        semanticLabel: translateSalah(
                          salahLang,
                          'Decline prayer reminder',
                        ),
                        semanticHint: translateSalah(
                          salahLang,
                          'Dismisses and reminds you again later',
                        ),
                        onTap: declineEnabled ? onDecline : null,
                        button: _DeclineButton(
                          onTap: declineEnabled ? onDecline : null,
                          enabled: declineEnabled,
                        ),
                      ),
                      _CallAction(
                        label: AppStrings.answer,
                        labelColor: AppTheme.ivory,
                        semanticLabel: translateSalah(
                          salahLang,
                          'Answer prayer reminder',
                        ),
                        semanticHint: translateSalah(
                          salahLang,
                          'You are going to pray now',
                        ),
                        onTap: declineEnabled ? onAnswer : null,
                        button: _AnswerButtonWithRipple(
                          pulse: pulse,
                          shake: shake,
                          ripple: ripple,
                          onTap: onAnswer,
                          enabled: declineEnabled,
                          theme: theme,
                        ),
                      ),
                    ],
                  ),
                  if (showDismissPause)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: _DismissPauseIndicator(done: dismissPauseDone),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A soft wash of light rising from the very bottom edge of the panel —
/// no distinct "sun" disc, no rays, just a gentle glow that breathes
/// (grows/brightens, then eases back) so it reads as light drifting
/// upward rather than an object sitting mid-screen.
class _SunburstGlow extends StatelessWidget {
  final Animation<double> sunburst;
  final Color color;

  const _SunburstGlow({required this.sunburst, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: sunburst,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(sunburst.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.bottomCenter,
              // Anchored exactly on the bottom edge — the glow's radius
              // breathes outward/upward, it never detaches into a sphere.
              radius: 0.95 + 0.25 * t,
              colors: [
                Colors.white.withValues(alpha: 0.30 + 0.14 * t),
                color.withValues(alpha: 0.26 + 0.12 * t),
                color.withValues(alpha: 0.10 + 0.04 * t),
                Colors.transparent,
              ],
              stops: const [0.0, 0.32, 0.65, 1.0],
            ),
          ),
        );
      },
    );
  }
}

/// A circular call action with its label underneath, bottom-aligned so the
/// two differently sized buttons share a baseline.
///
/// Exposed to assistive technology as a single button (icon and visible
/// label merged into one node) so VoiceOver/TalkBack reads e.g. "Answer
/// prayer reminder, button" once, never two unrelated nodes.
class _CallAction extends StatelessWidget {
  final String label;
  final Color labelColor;
  final String semanticLabel;
  final String semanticHint;
  final VoidCallback? onTap;
  final Widget button;

  const _CallAction({
    required this.label,
    required this.labelColor,
    required this.semanticLabel,
    required this.semanticHint,
    required this.onTap,
    required this.button,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel,
      hint: semanticHint,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            button,
            const SizedBox(height: 14),
            Text(
              label,
              style: TextStyle(
                color: labelColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Red Decline button — visually matches the "end/decline call" button on
/// every smartphone, making the dichotomy between the two actions
/// immediately legible. The behavior is still a respectful snooze.
///
/// Sized to match [_AnswerButton] and given a soft outer halo + a bright
/// rim so it reads clearly as a distinct, tappable button rather than a
/// flat sticker on top of the panel's own gradient.
class _DeclineButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool enabled;

  const _DeclineButton({required this.onTap, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFE23E3E);
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: SizedBox(
        width: 108,
        height: 108,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft outer halo for contrast against the gradient panel.
            Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    red.withValues(alpha: 0.28),
                    red.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.55),
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: red.withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: red,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 82,
                    height: 82,
                    child: Icon(Icons.call_end, size: 34, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three-step countdown sitting between Answer and Decline while "Pause
/// before dismissing" is on. Each finished long vibration fills one step;
/// the number is how many are still left.
class _DismissPauseIndicator extends StatelessWidget {
  final int done;

  const _DismissPauseIndicator({required this.done});

  @override
  Widget build(BuildContext context) {
    // The call screen unlocks after five seconds. `done` is how many of
    // those seconds have finished.
    final remaining = (5 - done).clamp(0, 5);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            value: (done / 5).clamp(0.0, 1.0),
            strokeWidth: 2.5,
            color: Colors.white,
            backgroundColor: Colors.white.withValues(alpha: 0.25),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$remaining',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Wraps [_AnswerButton] with small expanding ripple rings, like the visual
/// language of a ringing call concentrated around the one action that
/// matters.
class _AnswerButtonWithRipple extends StatelessWidget {
  final Animation<double> pulse;
  final Animation<double> shake;
  final Animation<double> ripple;
  final VoidCallback onTap;
  final bool enabled;
  final PrayerPalette theme;

  const _AnswerButtonWithRipple({
    required this.pulse,
    required this.shake,
    required this.ripple,
    required this.onTap,
    required this.enabled,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: SizedBox(
        width: 150,
        height: 150,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: ripple,
              builder: (context, _) => CustomPaint(
                painter: _RipplePainter(
                  ripple.value,
                  Colors.white,
                  baseRadius: 48,
                  maxRadius: 75,
                ),
              ),
            ),
            _AnswerButton(
              pulse: pulse,
              shake: shake,
              onTap: enabled ? onTap : null,
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }
}

/// Radiant, pulsing, gently wiggling primary action — the one the eye and
/// thumb are drawn to, like answering a call.
class _AnswerButton extends StatelessWidget {
  final Animation<double> pulse;
  final Animation<double> shake;
  final VoidCallback? onTap;
  final PrayerPalette theme;

  const _AnswerButton({
    required this.pulse,
    required this.shake,
    required this.onTap,
    required this.theme,
  });

  /// Short wiggle at the start of each cycle, then rest — like a ringing
  /// phone, without being frantic.
  double _angle(double t) {
    if (t >= 0.22) return 0;
    return math.sin(t / 0.22 * math.pi * 3) * 0.07;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([pulse, shake]),
      builder: (context, child) {
        final p = Curves.easeInOut.transform(pulse.value);
        return Transform.rotate(
          angle: _angle(shake.value),
          child: Transform.scale(scale: 1.0 + 0.05 * p, child: child),
        );
      },
      child: SizedBox(
        width: 112,
        height: 112,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft outer halo for contrast against the panel's own warm
            // gradient — without it the button nearly vanished into it.
            AnimatedBuilder(
              animation: pulse,
              builder: (context, _) {
                final p = Curves.easeInOut.transform(pulse.value);
                return Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.30 + 0.12 * p),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                );
              },
            ),
            AnimatedBuilder(
              animation: pulse,
              builder: (context, child) {
                final p = Curves.easeInOut.transform(pulse.value);
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.7),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: theme.accent.withValues(alpha: 0.45 + 0.25 * p),
                        blurRadius: 22 + 16 * p,
                        spreadRadius: 2 + 5 * p,
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: child,
                );
              },
              child: Material(
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: Ink(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [theme.softAccent, theme.accent],
                    ),
                  ),
                  child: InkWell(
                    onTap: onTap,
                    customBorder: const CircleBorder(),
                    child: Icon(Icons.call, size: 34, color: theme.onAccent),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Expanding, fading concentric rings — the visual language of a ringing
/// call. [baseRadius]/[maxRadius] let the same painter serve both a large
/// avatar (legacy) and a tight ring hugging a single button.
class _RipplePainter extends CustomPainter {
  final double progress;
  final Color accent;
  final double baseRadius;
  final double maxRadius;

  _RipplePainter(
    this.progress,
    this.accent, {
    this.baseRadius = 70,
    this.maxRadius = 150,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final p = (progress + i / 3) % 1.0;
      final radius = lerpDouble(
        baseRadius,
        maxRadius,
        Curves.easeOut.transform(p),
      )!;
      final opacity = (1 - p) * 0.32;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = accent.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RipplePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accent != accent ||
      oldDelegate.baseRadius != baseRadius ||
      oldDelegate.maxRadius != maxRadius;
}
