import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The colours the counter paints with. Built from the active app theme
/// on every build, so the beads follow whichever theme is chosen.
class TasbeehColors {
  final Color accent;
  final Color accentLight;
  final Color accentDark;
  final Color background;
  final Color surface;
  final Color text;
  final Color muted;
  final bool isDark;

  const TasbeehColors({
    required this.accent,
    required this.accentLight,
    required this.accentDark,
    required this.background,
    required this.surface,
    required this.text,
    required this.muted,
    required this.isDark,
  });

  /// A bead still waiting to be counted: the card colour with a hint of
  /// the accent, so it reads as a bead on dark and light themes alike.
  Color get waitingBead => Color.lerp(surface, accent, isDark ? 0.30 : 0.26)!;

  /// The ring's empty track.
  Color get track => Color.lerp(background, text, 0.12)!;
}

/// A string of prayer beads. Beads wait on the leading side, and each
/// count slides one across the gap to the counted side, where it lights
/// up in the theme's accent colour.
///
/// [count] is the count after the latest tap and [slide] runs 0 to 1 as
/// that bead crosses. [goal] of 0 is an endless string.
class TasbeehBeads extends StatelessWidget {
  final int count;
  final int goal;
  final Animation<double> slide;
  final TasbeehColors colors;
  final double height;

  const TasbeehBeads({
    super.key,
    required this.count,
    required this.goal,
    required this.slide,
    required this.colors,
    this.height = 84,
  });

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _BeadsPainter(
            count: count,
            goal: goal,
            slide: slide,
            colors: colors,
            rtl: rtl,
          ),
        ),
      ),
    );
  }
}

class _BeadsPainter extends CustomPainter {
  final int count;
  final int goal;
  final Animation<double> slide;
  final TasbeehColors colors;
  final bool rtl;

  _BeadsPainter({
    required this.count,
    required this.goal,
    required this.slide,
    required this.colors,
    required this.rtl,
  }) : super(repaint: slide);

  /// Where the waiting beads end and the counted beads begin, as a
  /// fraction of the string's length.
  static const _waitingEdge = 0.34;
  static const _countedEdge = 0.66;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final radius = math.min(w * 0.052, h * 0.27).clamp(8.0, 24.0);
    final step = (radius * 2 + 2.5) / w;
    final sag = h * 0.24;
    final top = radius * 1.7;

    Offset at(double u) {
      final x = (rtl ? 1 - u : u) * w;
      final bend = 1 - math.pow(2 * u - 1, 2).toDouble();
      return Offset(x, top + sag * bend);
    }

    // The string.
    final string = Path();
    for (var i = 0; i <= 48; i++) {
      final point = at(-0.05 + 1.1 * i / 48);
      if (i == 0) {
        string.moveTo(point.dx, point.dy);
      } else {
        string.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      string,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = colors.muted.withValues(alpha: 0.55),
    );

    final p = slide.value.clamp(0.0, 1.0);
    final eased = Curves.easeInOutCubic.transform(p);
    final perSide = (_waitingEdge / step).ceil() + 2;

    // Beads still waiting. They shuffle up one place as a bead leaves.
    for (var j = perSide; j >= 0; j--) {
      final number = count + 1 + j;
      if (goal > 0 && number > goal) continue;
      final u = _waitingEdge - (j + 1 - eased) * step;
      _bead(canvas, at(u), radius, 0, number);
    }

    // Beads already counted. They make room as the new one arrives.
    for (var j = perSide; j >= 0; j--) {
      final number = count - 1 - j;
      if (number < 1) continue;
      final u = _countedEdge + (j + eased) * step;
      _bead(canvas, at(u), radius, 1, number);
    }

    // The bead being counted, lifting a little as it crosses.
    if (count >= 1) {
      final u = _waitingEdge + (_countedEdge - _waitingEdge) * eased;
      final lift = math.sin(math.pi * eased) * radius * 0.7;
      final center = at(u).translate(0, -lift);
      if (p < 1) {
        canvas.drawCircle(
          center,
          radius * (1.25 + 0.9 * math.sin(math.pi * p)),
          Paint()
            ..color = colors.accent.withValues(
              alpha: 0.22 * math.sin(math.pi * p),
            ),
        );
      }
      _bead(canvas, center, radius, eased, count);
    }
  }

  /// One bead. [lit] runs from 0 (waiting) to 1 (counted).
  void _bead(Canvas canvas, Offset center, double radius, double lit, int n) {
    final isLast = goal > 0 && n == goal;
    final r = isLast ? radius * 1.12 : radius;
    final base = Color.lerp(colors.waitingBead, colors.accent, lit)!;
    final light = Color.lerp(
      Color.lerp(colors.waitingBead, colors.text, 0.22)!,
      colors.accentLight,
      lit,
    )!;
    final dark = Color.lerp(
      Color.lerp(colors.waitingBead, colors.background, 0.35)!,
      colors.accentDark,
      lit,
    )!;

    // Soft shadow under the bead.
    canvas.drawCircle(
      center.translate(0, r * 0.28),
      r * 0.98,
      Paint()
        ..color = Colors.black.withValues(alpha: colors.isDark ? 0.35 : 0.14)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.35),
    );

    final rect = Rect.fromCircle(center: center, radius: r);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1.05,
          colors: [light, base, dark],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Color.lerp(
          colors.accent.withValues(alpha: 0.45),
          colors.accentDark,
          lit,
        )!,
    );
    // Highlight.
    canvas.drawCircle(
      center.translate(-r * 0.32, -r * 0.36),
      r * 0.2,
      Paint()..color = Colors.white.withValues(alpha: 0.25 + 0.3 * lit),
    );
    // The last bead of the goal carries a small ring.
    if (isLast) {
      canvas.drawCircle(
        center,
        r * 0.45,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = Color.lerp(colors.accent, colors.background, lit)!,
      );
    }
  }

  @override
  bool shouldRepaint(_BeadsPainter old) =>
      old.count != count ||
      old.goal != goal ||
      old.rtl != rtl ||
      old.colors.accent != colors.accent ||
      old.colors.background != colors.background ||
      old.colors.surface != colors.surface;
}

/// The progress ring around the count. [progress] is 0 to 1, [pulse] runs
/// 0 to 1 on each tap, and [celebrate] runs 0 to 1 when the goal is met.
class TasbeehRingPainter extends CustomPainter {
  final double progress;
  final Animation<double> pulse;
  final Animation<double> celebrate;
  final TasbeehColors colors;
  final bool rtl;

  TasbeehRingPainter({
    required this.progress,
    required this.pulse,
    required this.celebrate,
    required this.colors,
    required this.rtl,
  }) : super(repaint: Listenable.merge([pulse, celebrate]));

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final stroke = (size.shortestSide * 0.055).clamp(6.0, 14.0);
    final radius = size.shortestSide / 2 - stroke * 1.9;
    final tap = pulse.value;
    final done = celebrate.value;

    // A ripple that spreads out on each tap.
    if (tap > 0 && tap < 1) {
      canvas.drawCircle(
        center,
        radius + stroke * (0.4 + 1.5 * tap),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 0.5 * (1 - tap)
          ..color = colors.accent.withValues(alpha: 0.35 * (1 - tap)),
      );
    }

    // Soft glow behind the ring.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colors.accent.withValues(alpha: 0.10 + 0.10 * progress),
            colors.accent.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = colors.track,
    );

    final value = progress.clamp(0.0, 1.0);
    if (value > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final sweep = 2 * math.pi * value * (rtl ? -1 : 1);
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = colors.accent,
      );
      // A bright bead riding the tip of the arc.
      final angle = -math.pi / 2 + sweep;
      final tip = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawCircle(
        tip,
        stroke * 0.78,
        Paint()..color = colors.accentLight,
      );
      canvas.drawCircle(
        tip,
        stroke * 0.78,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = colors.accentDark,
      );
    }

    // Sparks that fly out when the goal is reached.
    if (done > 0 && done < 1) {
      final eased = Curves.easeOutCubic.transform(done);
      const sparks = 16;
      for (var i = 0; i < sparks; i++) {
        final angle = 2 * math.pi * i / sparks + 0.2;
        final distance = radius + stroke * (0.5 + 2.6 * eased);
        final at = center + Offset(math.cos(angle), math.sin(angle)) * distance;
        canvas.drawCircle(
          at,
          stroke * (i.isEven ? 0.36 : 0.24) * (1 - done * 0.5),
          Paint()
            ..color = (i.isEven ? colors.accent : colors.accentLight)
                .withValues(alpha: 1 - done),
        );
      }
    }
  }

  @override
  bool shouldRepaint(TasbeehRingPainter old) =>
      old.progress != progress ||
      old.rtl != rtl ||
      old.colors.accent != colors.accent ||
      old.colors.background != colors.background;
}
