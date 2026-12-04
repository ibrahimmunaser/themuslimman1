# -*- coding: utf-8 -*-
"""Step 5: layout-level RTL risks in lib/ (physical left/right instead of start/end,
hardcoded directional icons, forced LTR, locale-insensitive upper-casing).
Writes work/layout_rtl.json and work/layout_rtl.txt
"""
import glob
import io
import json
import os
import re
from collections import Counter, defaultdict

from dartlit import APP, OUT, read

LIB = os.path.join(APP, 'lib')
PATTERNS = [
    ('TextAlign.left/right', re.compile(r'TextAlign\.(left|right)\b')),
    ('EdgeInsets.only(left/right)', re.compile(r'EdgeInsets\.only\([^)]*\b(left|right)\s*:')),
    ('EdgeInsets.fromLTRB (asymmetric)', re.compile(r'EdgeInsets\.fromLTRB\(\s*([\d.]+)\s*,\s*[\d.]+\s*,\s*([\d.]+)\s*,')),
    ('Alignment.*Left/Right', re.compile(r'Alignment\.(centerLeft|centerRight|topLeft|topRight|bottomLeft|bottomRight)\b')),
    ('Positioned(left/right)', re.compile(r'Positioned(?:\.fill)?\(\s*(?:[^()]|\([^()]*\))*?\b(left|right)\s*:')),
    ('BorderRadius.only(…Left/Right)', re.compile(r'(topLeft|topRight|bottomLeft|bottomRight)\s*:\s*(?:const\s+)?Radius')),
    ('Border(left/right)', re.compile(r'Border\(\s*(left|right)\s*:')),
    ('directional icon', re.compile(r'Icons\.(chevron_right|chevron_left|arrow_forward|arrow_back|arrow_forward_ios|arrow_back_ios|arrow_back_ios_new|keyboard_arrow_right|keyboard_arrow_left|navigate_next|navigate_before|arrow_right|arrow_left|arrow_right_alt|east|west|subdirectory_arrow_right|play_arrow|skip_next|skip_previous|fast_forward|fast_rewind|send|logout|login|undo|redo|reply|exit_to_app|open_in_new|trending_up|format_list_bulleted|volume_up|help_outline|menu_book|chrome_reader_mode|short_text|sort|notes|subject|list|label|arrow_circle_right|double_arrow)(_rounded|_outlined|_sharp)?\b')),
    ('CupertinoIcons directional', re.compile(r'CupertinoIcons\.(chevron_right|chevron_left|chevron_forward|chevron_back|arrow_right|arrow_left|back|forward)\b')),
    ('arrow glyph in string', re.compile(r"'[^'\n]*(?:→|←|›|‹|»|«|->|=>|▶|◀)[^'\n]*'")),
    ('TextDirection.ltr forced', re.compile(r'TextDirection\.ltr\b')),
    ('Transform/offset dx', re.compile(r'Offset\(\s*-?[\d.]+\s*,\s*0(\.0)?\s*\)')),
    ('toUpperCase() on UI text', re.compile(r'\.toUpperCase\(\)')),
    ('MainAxisAlignment/Row with physical order', re.compile(r'textDirection:\s*TextDirection\.(ltr|rtl)')),
]
MIRRORED_OK = {'play_arrow', 'skip_next', 'skip_previous', 'fast_forward', 'fast_rewind', 'volume_up', 'help_outline', 'menu_book', 'trending_up', 'open_in_new', 'undo', 'redo'}
rows = []
for p in sorted(glob.glob(os.path.join(LIB, '**', '*.dart'), recursive=True)):
    r = os.path.relpath(p, APP).replace('\\', '/')
    if r.startswith('lib/l10n/'):
        continue
    src = read(p)
    lines = src.split('\n')
    uses_directional = 'EdgeInsetsDirectional' in src or 'AlignmentDirectional' in src or 'PositionedDirectional' in src
    for name, rx in PATTERNS:
        for m in rx.finditer(src):
            ln = src.count('\n', 0, m.start()) + 1
            text = lines[ln - 1].strip()
            if text.startswith('//') or text.startswith('///'):
                continue
            if name.startswith('EdgeInsets.fromLTRB'):
                if m.group(1) == m.group(2):
                    continue
            if name == 'directional icon':
                base = m.group(1)
                if base in MIRRORED_OK:
                    continue
            if name == 'arrow glyph in string' and ('debugPrint' in text or 'AppLog' in text):
                continue
            rows.append({'file': r, 'line': ln, 'check': name, 'code': text[:160]})
with io.open(os.path.join(OUT, 'work', 'layout_rtl.json'), 'w', encoding='utf-8') as f:
    json.dump(rows, f, ensure_ascii=False, indent=0)
c = Counter(x['check'] for x in rows)
pf = defaultdict(Counter)
for x in rows:
    pf[x['file']][x['check']] += 1
with io.open(os.path.join(OUT, 'work', 'layout_rtl.txt'), 'w', encoding='utf-8') as f:
    f.write('total %d\n' % len(rows))
    for k, v in c.most_common():
        f.write('  %-40s %d\n' % (k, v))
    f.write('\nDirectional-aware APIs used anywhere: %s\n' % sum(1 for p in glob.glob(os.path.join(LIB, '**', '*.dart'), recursive=True) if 'Directional' in read(p)))
    f.write('\nper file:\n')
    for k, v in sorted(pf.items(), key=lambda kv: -sum(kv[1].values())):
        f.write('  %4d %s  %s\n' % (sum(v.values()), k, dict(v)))
    f.write('\n\nfull list:\n')
    cur = None
    for x in rows:
        if x['file'] != cur:
            cur = x['file']
            f.write('\n### %s\n' % cur)
        f.write('%5d  %-34s %s\n' % (x['line'], x['check'], x['code']))
print(len(rows), c)
