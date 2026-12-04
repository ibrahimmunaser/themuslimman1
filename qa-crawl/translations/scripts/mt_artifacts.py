# -*- coding: utf-8 -*-
"""Step 7: machine-translation artefacts that need pattern checks of their own:
 - leaked placeholder-protection tokens (XPNX, XPPCTX, एक्सपीएचएनएक्स …)
 - sentence punctuation added to labels (Urdu "۔", Hindi "।", "." ) where English has none
 - lower-case initial where English is capitalised (Latin-script languages)
 - ALL-CAPS translation of a non-all-caps English label
 - stale translation: English source changed meaning (heuristic: translation ends with ? while English does not, and vice versa)
Writes work/mt_artifacts.txt + work/mt_artifacts.json
"""
import io, json, os, re
from collections import defaultdict, Counter
from dartlit import OUT, LANGS
from units import build

us = build()
FALL = ('FALLBACK-EN', 'RAW-KEY', 'ABSENT', 'pack.ui==EN', 'hand==EN', 'pack.phrase==EN', 'FALLBACK-EN(pending badge)', 'TRANSLIT-EN')
TOKEN = re.compile(r'\bX[A-Z]{1,10}X\b|एक्सपी[\u0900-\u097F]*|एक्स[\u0900-\u097F]*एक्स|ХП[А-Я]{1,8}Х|XP[A-Z]+|X[A-Z][a-z]+x[a-z]*|ایکس\s?پی[\u0600-\u06FF ]*ایکس|اکس\s?پی[\u0600-\u06FF ]*اکس|এক্সপি[\u0980-\u09FF]*|এক্স[\u0980-\u09FF]*এক্স|ЭксП[а-яА-Я]*|Икс[а-яА-Я]*икс')
LAT = {'fr', 'id', 'ms', 'sw', 'es', 'de', 'tr'}
res = defaultdict(list)
for u in us:
    en = u.get('en') or ''
    if u.get('no_en_compare') or u.get('scripture'):
        continue
    for l in LANGS:
        if l == 'en' or l not in u['values'] or u['origin'].get(l) in FALL:
            continue
        v = u['values'][l] or ''
        row = {'source': u['source'], 'key': u['key'][:80], 'line': u.get('line'), 'lang': l, 'en': en[:200], 'value': v[:200]}
        m = TOKEN.search(v)
        if m and not TOKEN.search(en):
            res['leaked-token'].append(dict(row, detail=m.group(0)))
        if en and len(en) < 40 and not re.search(r'[.!?。！？…:]\s*$', en):
            if re.search(r'[۔।.。]\s*$', v) and not re.search(r'\.\.\.$|…$', v):
                res['added-final-punct'].append(row)
        if l in LAT and en[:1].isupper() and v[:1].islower() and len(en) < 60 and u['source'] in ('app_strings', 'salah._p', 'salah.morePhrases', 'salah.extraPhrases', 'quran_strings'):
            res['lowercase-initial'].append(row)
        if l in LAT | {'ru'} and len(v) > 3 and v.upper() == v and re.search(r'[A-Za-zА-Яа-я]{3}', v) and en.upper() != en:
            res['allcaps'].append(row)
        if en and (en.rstrip().endswith('?') != (v.rstrip()[-1:] in '?？؟')) and len(en) < 80:
            res['question-mark-mismatch'].append(row)
with io.open(os.path.join(OUT, 'work', 'mt_artifacts.json'), 'w', encoding='utf-8') as f:
    json.dump(res, f, ensure_ascii=False, indent=0)
with io.open(os.path.join(OUT, 'work', 'mt_artifacts.txt'), 'w', encoding='utf-8') as f:
    for k, rows in res.items():
        f.write('\n===== %s: %d  %s\n' % (k, len(rows), dict(Counter(r['lang'] for r in rows))))
        lim = 400 if k in ('leaked-token', 'question-mark-mismatch') else 60
        for r in rows[:lim]:
            f.write('[%s] %s | %s | EN=%r | %r %s\n' % (r['lang'], r['source'], r['key'], r['en'][:70], r['value'][:90], r.get('detail', '')))
print({k: len(v) for k, v in res.items()})
