from pathlib import Path

p = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
    r"\lib\features\iman_heart\iman_heart_celebration.dart"
)
s = p.read_text(encoding="utf-8")
start = s.index("/// The heart as a solid object.")
end = s.index("/// Everything behind and around the heart")

new = r'''/// The heart as a solid, rounded object, like a full balloon. It is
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

  static const _slices = 48;

  @override
  Widget build(BuildContext context) {
    final cosTurn = math.cos(turn);
    final sinTurn = math.sin(turn);
    // In this view a larger z is farther from the viewer.
    final frontShowing = cosTurn >= 0;
    final darkest = Color.lerp(AppColors.goldDark, const Color(0xFF000000), 0.30)!;
    final lightest = Color.lerp(AppColors.goldLight, const Color(0xFFFFFFFF), 0.30)!;

    final layers = <Widget>[];
    // Farthest slice first, so nearer ones cover it.
    for (var i = 1; i < _slices; i++) {
      // Even steps around the curve, so the rounding is smooth.
      final around = (i / _slices - 0.5) * math.pi;
      final side = frontShowing ? -math.sin(around) : math.sin(around);
      final z = side * depth;
      final width = math.pow(math.cos(around), 0.72).toDouble();
      // Light comes from the front and a little from the right.
      final light =
          (0.5 - 0.5 * side * (cosTurn * 0.9 + sinTurn * 0.45)).clamp(0.0, 1.0);
      final color = light < 0.5
          ? Color.lerp(darkest, AppColors.gold, light * 2)!
          : Color.lerp(AppColors.gold, lightest, (light - 0.5) * 2)!;
      // The slice a little in front of the middle carries the shine.
      final shine = i == (_slices * 0.70).round();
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
            painter: _HeartSlicePainter(color, shine: shine),
          ),
        ),
      );
    }
    return Stack(fit: StackFit.expand, children: layers);
  }
}

/// One thin slice of the solid heart.
class _HeartSlicePainter extends CustomPainter {
  final Color color;

  /// Adds the bright streak of reflected light.
  final bool shine;

  const _HeartSlicePainter(this.color, {this.shine = false});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final box = (Offset.zero & size).deflate(s * 0.05);
    final heart = imanHeartPath(box);
    canvas.drawPath(heart, Paint()..color = color);
    if (!shine) return;
    double x(double f) => box.left + box.width * f;
    double y(double f) => box.top + box.height * f;
    canvas.save();
    canvas.clipPath(heart);
    canvas.drawPath(
      Path()
        ..moveTo(x(0.10), y(0.36))
        ..cubicTo(x(0.08), y(0.20), x(0.16), y(0.11), x(0.30), y(0.11)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.07
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.75)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.035),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeartSlicePainter old) =>
      old.color != color || old.shine != shine;
}

'''
p.write_text(s[:start] + new + s[end:], encoding="utf-8")
print("ok")
