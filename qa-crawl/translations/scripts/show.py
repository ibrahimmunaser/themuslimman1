# -*- coding: utf-8 -*-
"""Utility: print the resolved value of keys/phrases in every language.
usage: python show.py <outfile> <source-prefix> <key-regex> [maxlen]
Writes UTF-8 to work/<outfile>.
"""
import io, os, re, sys
from dartlit import OUT, LANGS
from units import build

us = build()
outf, src, rx = sys.argv[1], sys.argv[2], re.compile(sys.argv[3])
maxlen = int(sys.argv[4]) if len(sys.argv) > 4 else 400
with io.open(os.path.join(OUT, 'work', outf), 'w', encoding='utf-8') as f:
    for u in us:
        if not u['source'].startswith(src) or not rx.search(u['key']):
            continue
        f.write('## %s | %s (L%s)\n' % (u['source'], u['key'][:90].replace('\n', '\\n'), u.get('line')))
        for l in LANGS:
            if l in u['values']:
                v = u['values'][l]
                f.write('  %s [%s]: %r\n' % (l, u['origin'].get(l, '')[:12], (v or '')[:maxlen]))
