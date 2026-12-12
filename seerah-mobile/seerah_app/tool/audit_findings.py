"""Group the Quran audit findings (build/audit_results/quran_*.json).

  python tool/quran_findings.py            # everything except CONTRAST
  python tool/quran_findings.py contrast   # CONTRAST only, grouped by text
"""
import collections
import glob
import json
import os
import sys

only_contrast = 'contrast' in sys.argv[1:]
prefix = next((a for a in sys.argv[1:] if a != 'contrast'), 'quran')
groups = collections.defaultdict(lambda: collections.defaultdict(set))
combos = 0
for path in sorted(glob.glob(os.path.join('build', 'audit_results', prefix + '_*.json'))):
    rows = json.load(open(path, encoding='utf8'))
    for r in rows:
        combos += 1
        for p in r['problems']:
            is_contrast = p.startswith('CONTRAST')
            if is_contrast != only_contrast:
                continue
            kind = p.split(' ', 1)[0]
            if is_contrast:
                # CONTRAST 2.31<4.5 "text" fg=#aaa bg=#bbb size=11.0
                import re
                m = re.search(r'fg=(#\w+) bg=(#\w+) size=([\d.]+)', p)
                ratio = p.split(' ')[1]
                text = re.search(r'"(.*?)"', p)
                key = f'{ratio} fg={m.group(1)} bg={m.group(2)} size={m.group(3)}' if m else p
                groups[r['case']][key].add((r['lang'], r['theme'], text.group(1) if text else ''))
            else:
                groups[r['case']][p].add((r['lang'], r['theme']))

print(f'{combos} combinations')
for case, items in groups.items():
    print(f'\n== {case}')
    for text, where in sorted(items.items(), key=lambda kv: -len(kv[1])):
        langs = sorted({w[0] for w in where})
        themes = sorted({w[1] for w in where})
        sample = ''
        if only_contrast:
            sample = '  e.g. ' + ' | '.join(sorted({w[2] for w in where})[:4])
        print(f'  [{len(where):3}] {text[:110]}  langs={",".join(langs)} themes={len(themes)}{sample}')

