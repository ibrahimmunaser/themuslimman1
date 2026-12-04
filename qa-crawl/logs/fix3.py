import io
p='qa_harness/sweep_main.dart'
s=io.open(p,encoding='utf-8').read()
def rep(a,b):
    global s
    assert a in s, a
    s=s.replace(a,b)
rep("  final screen = view.paintBounds;\n  final out = <Map<String, Object?>>[];","  final screen = Offset.zero & view.size;\n  final out = <Map<String, Object?>>[];")
rep("""      final visible = rect.intersect(clip);""","""      if (!rect.isFinite || rect.width <= 0 || rect.height <= 0) return;
      final visible = rect.intersect(clip);""")
rep("""        'x': (rect.left / dpr).round(),
        'y': (rect.top / dpr).round(),
        'w': (rect.width / dpr).round(),
        'h': (rect.height / dpr).round(),
        'fs': style?.fontSize,""","""        'x': rect.left.round(),
        'y': rect.top.round(),
        'w': rect.width.round(),
        'h': rect.height.round(),
        'fs': style?.fontSize,""")
rep("""        entry.addAll(_measure(shot, visible));""","""        entry.addAll(
          _measure(
            shot,
            Rect.fromLTRB(
              visible.left * dpr,
              visible.top * dpr,
              visible.right * dpr,
              visible.bottom * dpr,
            ),
          ),
        );""")
rep("""          childClip = clip.intersect(global);""","""          if (global.isFinite) childClip = clip.intersect(global);""")
rep("""      final r = MatrixUtils.transformRect(m, node.rect);
      out.add({""","""      final r = MatrixUtils.transformRect(m, node.rect);
      if (r.isFinite) out.add({""")
rep("""          if (target.route != null) {
            router.go(target.route!);""","""          if (target.route != null) {
            // Leave first so the same route with a different query is a
            // fresh screen, as it is when a person opens it.
            router.go('/account');
            await _pause(150);
            router.go(target.route!);""")
io.open(p,'w',encoding='utf-8',newline='\n').write(s)
