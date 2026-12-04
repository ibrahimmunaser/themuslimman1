# -*- coding: utf-8 -*-
"""file:line lists per layout RTL check -> work/layout_compact.txt"""
import io, json, os
from collections import defaultdict
from dartlit import OUT
rows = json.load(io.open(os.path.join(OUT, 'work', 'layout_rtl.json'), encoding='utf-8'))
g = defaultdict(lambda: defaultdict(list))
for r in rows:
    g[r['check']][r['file'].replace('lib/features/', 'f/').replace('lib/core/', 'c/')].append(str(r['line']))
with io.open(os.path.join(OUT, 'work', 'layout_compact.txt'), 'w', encoding='utf-8') as f:
    for c, d in g.items():
        f.write('%s: %s\n' % (c, '; '.join('%s:%s' % (k, ','.join(sorted(set(v), key=int))) for k, v in d.items())))
    f.write('\n')
    for r in rows:
        if r['check'] in ('TextAlign.left/right', 'TextDirection.ltr forced', 'arrow glyph in string', 'toUpperCase() on UI text'):
            f.write('%s:%d [%s] %s\n' % (r['file'], r['line'], r['check'][:14], r['code'][:110]))
