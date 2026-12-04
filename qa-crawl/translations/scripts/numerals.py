# -*- coding: utf-8 -*-
"""Step 8: runtime numeral localisation side effects.
t()/tv()/the localized Text widget rewrite EVERY ASCII digit (ar/fa/ur/hi/bn -> native digits;
zh in t()/tv() -> spoken Chinese numerals for each digit run). This lists strings where that
rewrite damages identifiers or mixes scripts: digits glued to Latin letters, versions, e-mails,
URLs, percentages, decimals, references, 4+ digit numbers (zh).
Writes work/numerals.txt + work/numerals.json
"""
import io, json, os, re
from collections import Counter, defaultdict
from dartlit import OUT, LANGS
from units import build

us = build()
ZH = ['零', '一', '二', '三', '四', '五', '六', '七', '八', '九']


def zh_num(n):
    if n > 9999: return str(n)
    if n < 10: return ZH[n]
    if n < 20: return '十' + (ZH[n % 10] if n % 10 else '')
    if n < 100: return ZH[n // 10] + '十' + (ZH[n % 10] if n % 10 else '')
    if n < 1000:
        r = n % 100
        if r == 0: return ZH[n // 100] + '百'
        if r < 10: return ZH[n // 100] + '百零' + ZH[r]
        return ZH[n // 100] + '百' + zh_num(r)
    r = n % 1000
    if r == 0: return ZH[n // 1000] + '千'
    if r < 100: return ZH[n // 1000] + '千零' + zh_num(r)
    return ZH[n // 1000] + '千' + zh_num(r)


NATIVE = {'ar': '٠١٢٣٤٥٦٧٨٩', 'fa': '۰۱۲۳۴۵۶۷۸۹', 'ur': '۰۱۲۳۴۵۶۷۸۹', 'bn': '০১২৩৪৫৬৭৮৯', 'hi': '०१२३४५६७८९'}


def render(lang, s):
    if lang == 'zh':
        return re.sub(r'\d+', lambda m: zh_num(int(m.group(0))) if int(m.group(0)) <= 9999 else m.group(0), s)
    d = NATIVE.get(lang)
    return re.sub(r'[0-9]', lambda m: d[int(m.group(0))], s) if d else s


RISK = [
    ('digit glued to Latin letters (identifier/reference)', re.compile(r'[A-Za-z][0-9]|[0-9][A-Za-z]')),
    ('e-mail / URL', re.compile(r'@|https?://|www\.|\.com')),
    ('decimal / version', re.compile(r'\d\.\d')),
    ('percent', re.compile(r'\d\s?%|%\s?\d')),
    ('Latin word next to number (English fallback or brand)', re.compile(r'[A-Za-z]{3,}\s\d|\d\s[A-Za-z]{3,}')),
    ('time / ratio / reference n:n', re.compile(r'\d:\d|\d/\d')),
]
ZH_ONLY = [('4+ digit number (year/count read digit-group)', re.compile(r'\d{4,}')), ('leading zero', re.compile(r'\b0\d'))]
rows = []
for u in us:
    if u['source'] not in ('app_strings', 'salah._p', 'salah.morePhrases', 'salah.extraPhrases', 'salah.notifPhrases', 'salah.templates', 'quran_strings', 'dua_taxonomy'):
        continue
    for l in ('ar', 'fa', 'ur', 'hi', 'bn', 'zh'):
        v = u['values'].get(l)
        if not v or not re.search(r'\d', v):
            continue
        if l == 'zh' and u['source'] != 'app_strings':
            continue      # the Text widget skips zh; only t()/tv() convert
        hits = [n for n, rx in RISK + (ZH_ONLY if l == 'zh' else []) if rx.search(v)]
        if hits:
            rows.append({'source': u['source'], 'key': u['key'][:70], 'line': u.get('line'), 'lang': l, 'origin': u['origin'].get(l), 'stored': v[:160], 'rendered': render(l, v)[:160], 'risk': hits})
with io.open(os.path.join(OUT, 'work', 'numerals.json'), 'w', encoding='utf-8') as f:
    json.dump(rows, f, ensure_ascii=False, indent=0)
with io.open(os.path.join(OUT, 'work', 'numerals.txt'), 'w', encoding='utf-8') as f:
    f.write('rows %d by lang %s\n' % (len(rows), dict(Counter(r['lang'] for r in rows))))
    c = Counter()
    for r in rows:
        for h in r['risk']:
            c[(r['lang'], h)] += 1
    for k, v in sorted(c.items()):
        f.write('  %s %-55s %d\n' % (k[0], k[1], v))
    f.write('\n')
    for r in rows:
        f.write('[%s] %s | %s | %s\n    stored  : %s\n    rendered: %s\n    risk: %s\n' % (r['lang'], r['source'], r['key'], r['origin'], r['stored'], r['rendered'], '; '.join(r['risk'])))
print(len(rows), Counter(r['lang'] for r in rows))
