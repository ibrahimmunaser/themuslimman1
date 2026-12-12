from pathlib import Path

p = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
    r"\lib\features\iman_heart\iman_heart_celebration.dart"
)
s = p.read_text(encoding="utf-8")


def swap(old, new):
    global s
    assert s.count(old) == 1, old
    s = s.replace(old, new)


swap(
    "(0.36 - 0.60 * side * (cosTurn * 0.9 + sinTurn * 0.45)).clamp(0.0, 1.0);",
    "(0.20 - 0.78 * side * (cosTurn * 0.9 + sinTurn * 0.45)).clamp(0.0, 1.0);",
)
# The shine is its own top layer, on the side that faces the viewer.
swap(
    "      // The slice a little in front of the middle carries the shine.\n"
    "      final shine = i == (_slices * 0.70).round();\n",
    "",
)
swap(
    "            painter: _HeartSlicePainter(color, shine: shine),",
    "            painter: _HeartSlicePainter(color),",
)
swap(
    "    return Stack(fit: StackFit.expand, children: layers);\n  }\n}\n\n/// The soft light",
    "    // The streak of reflected light, on the curve that faces the viewer.\n"
    "    // It fades as that side turns away.\n"
    "    final facing = cosTurn * cosTurn;\n"
    "    if (facing > 0.04) {\n"
    "      const around = 0.30 * math.pi;\n"
    "      final width = math.pow(math.cos(around), 0.72).toDouble();\n"
    "      layers.add(\n"
    "        Transform(\n"
    "          alignment: Alignment.center,\n"
    "          transform: Matrix4.identity()\n"
    "            ..setEntry(3, 2, 0.0016)\n"
    "            ..rotateY(turn)\n"
    "            ..translateByDouble(\n"
    "              0,\n"
    "              0,\n"
    "              (frontShowing ? -1 : 1) * math.sin(around) * depth,\n"
    "              1,\n"
    "            )\n"
    "            ..scaleByDouble(scale * width, scale * width, 1, 1),\n"
    "          child: CustomPaint(\n"
    "            size: Size.infinite,\n"
    "            painter: _HeartShinePainter(facing),\n"
    "          ),\n"
    "        ),\n"
    "      );\n"
    "    }\n"
    "    return Stack(fit: StackFit.expand, children: layers);\n  }\n}\n\n/// The soft light",
)
start = s.index("/// One thin slice of the solid heart.")
end = s.index("/// Everything behind and around the heart")
s = s[:start] + r'''/// One thin slice of the solid heart.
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

''' + s[end:]
p.write_text(s, encoding="utf-8")
print("ok")
