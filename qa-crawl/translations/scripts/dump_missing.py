# -*- coding: utf-8 -*-
"""Human-readable dump: per source, each key that is missing/identical in >=1 language, with the language list."""
import io, json, os
from collections import defaultdict
from dartlit import OUT, LANGS
from units import build

us = build()
FALL = ('FALLBACK-EN', 'RAW-KEY', 'ABSENT', 'pack.ui==EN', 'hand==EN', 'pack.phrase==EN', 'FALLBACK-EN(pending badge)', 'PRESENT-UNVERIFIED(pending badge)')
with io.open(os.path.join(OUT, 'work', 'missing_by_key.txt'), 'w', encoding='utf-8') as f:
    cur = None
    for u in us:
        miss = defaultdict(list)
        for l in LANGS:
            o = u['origin'].get(l)
            if o in FALL:
                miss[o].append(l)
        if not miss:
            continue
        if u['source'] != cur:
            cur = u['source']
            f.write('\n===== %s =====\n' % cur)
        f.write('%s (L%s)  EN=%r\n' % (u['key'][:60], u.get('line'), (u.get('en') or '')[:110]))
        for o, ls in miss.items():
            f.write('     %-18s %2d: %s\n' % (o, len(ls), ' '.join(ls)))
