from pathlib import Path

p = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
    r"\lib\features\iman_heart\iman_heart_celebration.dart"
)
s = p.read_text(encoding="utf-8")


def swap(old, new, count=1):
    global s
    assert s.count(old) == count, (old, s.count(old))
    s = s.replace(old, new)


swap(
    "      final z = side * depth;\n",
    "      // The faces rise gently from a thin edge, like a cushion, so the\n"
    "      // heart's outline stays clear from every angle.\n"
    "      final z = side.sign * math.pow(side.abs(), _rise) * depth;\n",
)
swap(
    "math.pow(math.cos(around), 0.72).toDouble();",
    "math.pow(math.cos(around), _taper).toDouble();",
    count=2,
)
swap(
    "(frontShowing ? -1 : 1) * math.sin(around) * depth,",
    "(frontShowing ? -1 : 1) *\n"
    "                  math.pow(math.sin(around), _rise) *\n"
    "                  depth,",
)
swap(
    "  static const _slices = 90;\n",
    "  static const _slices = 90;\n\n"
    "  /// How slowly the faces lift away from the edge. Higher is flatter.\n"
    "  static const _rise = 1.8;\n\n"
    "  /// How quickly the slices narrow toward the front and back.\n"
    "  static const _taper = 0.6;\n",
)
swap(
    "/// The heart as a solid, rounded object, like a full balloon. It is\n"
    "/// built from many thin slices, widest in the middle and smaller toward\n"
    "/// the front and the back, so every side curves and none is flat.",
    "/// The heart as a solid object shaped like a smooth cushion. It is\n"
    "/// built from many thin slices, widest in the middle and smaller toward\n"
    "/// the front and the back, so it has a thin edge and softly curved faces.",
)
p.write_text(s, encoding="utf-8")
print("ok")
