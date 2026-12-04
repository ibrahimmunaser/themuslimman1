import re,io
p='qa_harness/sweep_main.dart'
s=io.open(p,encoding='utf-8').read()
s=s.replace("DuaDisplayMode.nameOnly","DuaDisplayMode.ownWords")
s=s.replace("import 'dart:io';\n","import 'dart:io';\nimport 'dart:math' as math;\n")
s=s.replace("import 'package:seerah_app/features/dua_library/data/dua_taxonomy.dart';\n","import 'package:seerah_app/features/dua_library/data/dua_taxonomy.dart';\nimport 'package:seerah_app/features/dua_library/models/dua_library_models.dart';\n")
a=s.index("double _lum(")
b=s.index("double _contrast(")
s=s[:a]+'''double _lum(int r, int g, int b) {
  double c(int v) {
    final s = v / 255.0;
    return s <= 0.03928
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * c(r) + 0.7152 * c(g) + 0.0722 * c(b);
}

'''+s[b:]
io.open(p,'w',encoding='utf-8',newline='\n').write(s)
