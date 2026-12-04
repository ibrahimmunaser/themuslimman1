# -*- coding: utf-8 -*-
"""Reference-library fields with no translation, grouped by class.field -> work/ref_missing.txt"""
import io, os
from collections import defaultdict
from dartlit import OUT
from units import build
g = defaultdict(lambda: defaultdict(list))
for u in build():
    if u['source'] != 'reference_data':
        continue
    for l in ('ar', 'id', 'zh', 'fr'):
        if u['origin'].get(l) == 'FALLBACK-EN':
            g[l][u['key'].split('@')[0] + '.' + u['key'].split('.')[-1]].append('%s (L%s)' % (u['en'][:40], u['line']))
with io.open(os.path.join(OUT, 'work', 'ref_missing.txt'), 'w', encoding='utf-8') as f:
    for l, d in g.items():
        f.write('== %s\n' % l)
        for k, v in d.items():
            f.write('  %s: %d  e.g. %s\n' % (k, len(v), ' | '.join(v[:6])))
