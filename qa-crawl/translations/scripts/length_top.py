# -*- coding: utf-8 -*-
"""Worst length ratios for short labels -> work/length_top.txt"""
import io, json, os, re
from collections import Counter
from dartlit import OUT
iss = [i for i in json.load(io.open(os.path.join(OUT, 'work', 'issues.json'), encoding='utf-8')) if i['check'] == 'length' and i['source'] in ('app_strings', 'salah._p', 'salah.morePhrases', 'salah.extraPhrases', 'quran_strings', 'dua_taxonomy')]
for i in iss:
    i['r'] = float(re.search(r'ratio ([\d.]+)', i['detail']).group(1))
iss.sort(key=lambda i: -i['r'])
with io.open(os.path.join(OUT, 'work', 'length_top.txt'), 'w', encoding='utf-8') as f:
    f.write('%d  by source %s\n' % (len(iss), dict(Counter(i['source'] for i in iss))))
    seen = Counter()
    for i in iss:
        if len(i['en']) > 14 or seen[i['lang']] >= 4:
            continue
        seen[i['lang']] += 1
        f.write('[%s] %s %s | %r -> %r (%.1fx)\n' % (i['lang'], i['source'], i['key'][:30], i['en'], i['value'], i['r']))
