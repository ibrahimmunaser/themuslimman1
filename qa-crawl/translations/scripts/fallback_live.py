# -*- coding: utf-8 -*-
"""Live (referenced) app_strings keys that fall back to English, by number of languages.
Needs work/usage.json (run usage.py first). Writes work/fallback_live.txt
"""
import io, json, os
from dartlit import OUT

u = json.load(io.open(os.path.join(OUT, 'work', 'usage.json'), encoding='utf-8'))
dead = set(u['dead_app_keys'])
rows = [x for x in u['fallback_rescue']]
with io.open(os.path.join(OUT, 'work', 'fallback_live.txt'), 'w', encoding='utf-8') as f:
    for tag, pred in (('LIVE >=12 langs', lambda x: x['key'] not in dead and len(x['fallback_langs']) >= 12),
                      ('DEAD >=12 langs', lambda x: x['key'] in dead and len(x['fallback_langs']) >= 12),
                      ('LIVE <12 langs', lambda x: x['key'] not in dead and len(x['fallback_langs']) < 12)):
        sel = [x for x in rows if pred(x)]
        f.write('== %s: %d\n' % (tag, len(sel)))
        for x in sel:
            f.write('%s (L%d) [%s] %s | %s\n' % (
                x['key'], x['line'], ','.join(sorted(set(a['file'].split('/')[-1].replace('.dart', '') for a in x['used_in']))),
                ' '.join(x['fallback_langs']) if len(x['fallback_langs']) < 12 else '', (x['en'] or '')[:60]))
print('ok')
