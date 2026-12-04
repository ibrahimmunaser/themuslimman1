import io
p='qa_harness/sweep_main.dart'
s=io.open(p,encoding='utf-8').read()
def rep(a,b):
    global s
    assert a in s, a
    s=s.replace(a,b)
rep("""List<Map<String, Object?>> _collectTexts(_Shot? shot, double dpr) {""","""/// Layout boxes that are overflowing right now. Flutter prints the overflow
/// error only the first time for a given box, so this reads the live state
/// of every visible box instead of relying on the printed error.
final _overflows = <Map<String, Object?>>[];

String _whereCreated(RenderObject node) {
  try {
    final creator = node.debugCreator;
    if (creator == null) return '';
    final lines = debugTransformDebugCreator([
      DiagnosticsDebugCreator(creator),
    ]).map((d) => d.toString()).join(' ');
    return lines.replaceAll(RegExp(r'\\s+'), ' ').trim();
  } catch (_) {
    return '';
  }
}

List<Map<String, Object?>> _collectTexts(_Shot? shot, double dpr) {
  _overflows.clear();""")
rep("""    node.visitChildrenForSemantics((child) {
      var childClip = clip;""","""    if (node is RenderBox && node.hasSize) {
      final short = node.toStringShort();
      if (short.contains('OVERFLOWING')) {
        Rect? r;
        try {
          r = MatrixUtils.transformRect(
            node.getTransformTo(null),
            Offset.zero & node.size,
          );
        } catch (_) {}
        final where = _whereCreated(node);
        _overflows.add({
          'box': short,
          'dir': node is RenderFlex ? node.direction.name : null,
          if (r != null && r.isFinite) ...{
            'x': r.left.round(),
            'y': r.top.round(),
            'w': r.width.round(),
            'h': r.height.round(),
          },
          'where': where.length > 500 ? where.substring(0, 500) : where,
        });
      }
    }
    node.visitChildrenForSemantics((child) {
      var childClip = clip;""")
rep("""          entry['texts'] = texts;""","""          entry['texts'] = texts;
          entry['overflows'] = List<Map<String, Object?>>.from(_overflows);""")
rep("""              _errors.isNotEmpty ||""","""              _errors.isNotEmpty ||
              _overflows.isNotEmpty ||""")
rep("      if (r.isFinite) out.add({","      if (r.isFinite) {\n        out.add({")
rep("""        'h': (r.height / dpr).round(),
      });
    }
    node.visitChildren((child) {""","""        'h': (r.height / dpr).round(),
      });
      }
    }
    node.visitChildren((child) {""")
io.open(p,'w',encoding='utf-8',newline='\n').write(s)
