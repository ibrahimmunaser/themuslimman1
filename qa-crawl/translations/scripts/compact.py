# -*- coding: utf-8 -*-
"""Compact view of selected issue types: python compact.py <check> [source-prefix-exclude,...]  -> work/compact_<check>.txt"""
import io, json, os, sys
from collections import defaultdict
from dartlit import OUT
iss = json.load(io.open(os.path.join(OUT, 'work', 'issues.json'), encoding='utf-8'))
chk = sys.argv[1]
excl = tuple(sys.argv[2].split(',')) if len(sys.argv) > 2 else ()
g = defaultdict(list)
for i in iss:
    if i['check'] != chk or (excl and i['source'].startswith(excl)):
        continue
    g[(i['source'], i['key'])].append(i)
with io.open(os.path.join(OUT, 'work', 'compact_%s.txt' % chk), 'w', encoding='utf-8') as f:
    f.write('%s: %d keys\n' % (chk, len(g)))
    for (s, k), lst in g.items():
        f.write('%s | %s | EN=%r\n' % (s, k[:60].replace('\n', ' '), (lst[0]['en'] or '')[:60]))
        for i in lst:
            f.write('    %s: %r  <%s>\n' % (i['lang'], (i['value'] or '')[:70], i['detail'][:70]))
