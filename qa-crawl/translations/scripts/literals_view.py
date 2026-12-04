# -*- coding: utf-8 -*-
"""Filtered view of literals.py output: screens/services only (data tables are covered by units.py)."""
import io, json, os
from dartlit import OUT
rows = json.load(io.open(os.path.join(OUT, 'work', 'literals.json'), encoding='utf-8'))
SKIP = ('lib/core/data/', 'lib/features/dua_library/data/', 'lib/features/reference/data/', 'lib/features/course/data/')
with io.open(os.path.join(OUT, 'work', 'literals_screens.txt'), 'w', encoding='utf-8') as f:
    for verdict in ('NOT-IN-TABLE', 'IN-TABLE-BUT-CHECK-CALLSITE'):
        f.write('\n\n################ %s ################\n' % verdict)
        cur = None
        for x in rows:
            if x['verdict'] != verdict or x['file'].startswith(SKIP):
                continue
            if x['file'] != cur:
                cur = x['file']
                f.write('\n### %s  [%s]\n' % (cur, 'auto' if x['auto_file'] else 'PLAIN'))
            f.write('%5d %s%s %-26s | %s\n' % (x['line'], 'T' if x['in_Text'] else ('u' if x['ui_ctx'] else ' '), '$' if x['interp'] else ' ',
                    ('%s%s' % (x['callee'][-18:], (':' + x['named']) if x['named'] else ''))[:26], x['text'][:130].replace('\n', '\\n')))
