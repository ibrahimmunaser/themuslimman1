# -*- coding: utf-8 -*-
"""Step 3: key usage. Finds t()/tv()/tWithStorePrice()/tq()/qc() calls, keys used but
not defined, keys defined but never referenced, dynamic keys, and which English
fallbacks are rescued by the localized Text wrapper.
Writes work/usage.json and work/usage.txt
"""
import glob
import io
import json
import os
import re
from collections import defaultdict

from dartlit import APP, OUT, LANGS, read, tokenize
from units import load, resolve_app

data = load()
LIB = os.path.join(APP, 'lib')
files = sorted(glob.glob(os.path.join(LIB, '**', '*.dart'), recursive=True))
rel = lambda p: os.path.relpath(p, APP).replace('\\', '/')

salah_keys = set()
for t in data['salah_tables'].values():
    salah_keys |= set(t['entries'])

file_info = {}
calls = defaultdict(list)      # (fn, key) -> [(file, line)]
dynamic = []                   # calls whose key is not a literal
literal_refs = defaultdict(set)  # string literal -> files (outside l10n tables)
interp_prefixes = defaultdict(set)

CALL_FNS = {'t': 1, 'tv': 1, 'tWithStorePrice': 1, 'tq': 1, 'qc': 1, '_t': 1, 'tr': 1}
for p in files:
    src = read(p)
    r = rel(p)
    hide = bool(re.search(r"import 'package:flutter/material\.dart'\s+hide\s+[^;]*\bText\b", src))
    loc = 'localized_text.dart' in src
    file_info[r] = {'hide_text': hide, 'imports_localized_text': loc, 'auto_translate': hide and loc,
                    'imports_material': 'package:flutter/material.dart' in src}
    toks = tokenize(src)
    for i, tk in enumerate(toks):
        if tk.kind == 'str' and not r.startswith('lib/l10n/'):
            literal_refs[tk.val].add(r)
            if tk.interp:
                m = re.match(r'^([A-Za-z_]+)\$', tk.val)
                if m:
                    interp_prefixes[m.group(1)].add(r)
        if tk.kind == 'id' and tk.val in ('t', 'tv', 'tWithStorePrice', 'tq', 'qc') and i + 1 < len(toks) and toks[i + 1].kind == 'p' and toks[i + 1].val == '(':
            # previous token must not be '.' or a declaration keyword
            if i > 0 and toks[i - 1].kind == 'p' and toks[i - 1].val == '.':
                continue
            if i > 0 and toks[i - 1].kind == 'id' and toks[i - 1].val in ('String', 'void', 'final', 'var', 'Widget'):
                continue
            # find the 2nd argument at depth 1
            j = i + 2
            depth = 1
            args = [[]]
            while j < len(toks) and depth:
                x = toks[j]
                if x.kind == 'p' and x.val in '([{':
                    depth += 1
                elif x.kind == 'p' and x.val in ')]}':
                    depth -= 1
                    if depth == 0:
                        break
                elif x.kind == 'p' and x.val == ',' and depth == 1:
                    args.append([])
                    j += 1
                    continue
                args[-1].append(x)
                j += 1
            if len(args) < 2 or not args[1]:
                continue
            a = args[1]
            if len(a) == 1 and a[0].kind == 'str' and not a[0].interp:
                calls[(tk.val, a[0].val)].append((r, tk.line))
            else:
                dynamic.append({'fn': tk.val, 'file': r, 'line': tk.line, 'expr': ' '.join(str(x.val) for x in a)[:160]})

# Supplement: calls that sit inside string interpolations ('${t(lang, 'key')} …') are
# invisible to the tokenizer, so sweep the raw source with a regex as well.
RX = re.compile(r"(?<![\w.])(t|tv|tWithStorePrice|tq|qc)\(\s*[\w.!\[\]'()]+?\s*,\s*'([A-Za-z0-9_]+)'")
for p in files:
    src = read(p)
    r = rel(p)
    for m in RX.finditer(src):
        ln = src.count('\n', 0, m.start()) + 1
        key = (m.group(1), m.group(2))
        if (r, ln) not in calls[key]:
            calls[key].append((r, ln))
    if not r.startswith('lib/l10n/'):
        for m in re.finditer(r"'([A-Za-z][A-Za-z0-9_]{2,})'", src):
            literal_refs[m.group(1)].add(r)

app = data['app_strings']
qkeys = set(data['quran']['keys'])
used_app = defaultdict(list)
missing = []
for (fn, key), locs in calls.items():
    if fn in ('tq', 'qc'):
        if key not in qkeys:
            missing.append({'fn': fn, 'key': key, 'locs': locs, 'table': 'quran_strings._keys'})
    else:
        if key not in app:
            missing.append({'fn': fn, 'key': key, 'locs': locs, 'table': 'app_strings._kStrings'})
        else:
            used_app[key].extend([(fn,) + l for l in locs])

# dynamic key candidates: string literals elsewhere in lib that equal a key
dead = []
indirect = []
for key in app:
    if key in used_app:
        continue
    refs = literal_refs.get(key, set())
    pref = [p for p in interp_prefixes if key.startswith(p) and len(p) >= 3]
    if refs:
        indirect.append({'key': key, 'files': sorted(refs)})
    elif pref:
        indirect.append({'key': key, 'files': sorted(set().union(*[interp_prefixes[p] for p in pref])), 'via_prefix': pref})
    else:
        dead.append(key)
dead_q = [k for k in qkeys if ('tq', k) not in calls and ('qc', k) not in calls and k not in literal_refs]

# English fallbacks: is the English text rescued by the Text wrapper?
rescue = []
for key, e in app.items():
    fb = [l for l in LANGS if resolve_app(data, key, l)[1] in ('FALLBACK-EN', 'hand==EN', 'pack.ui==EN')]
    if not fb:
        continue
    en = e['values'].get('en')
    locs = used_app.get(key, [])
    fl = sorted(set(l[1] for l in locs)) or [f for x in indirect if x['key'] == key for f in x['files']]
    rescue.append({'key': key, 'line': e['line'], 'en': en, 'fallback_langs': fb, 'en_in_salah_tables': en in salah_keys,
                   'used_in': [{'file': f, 'auto_translate_Text': file_info.get(f, {}).get('auto_translate', False)} for f in fl],
                   'tv_only': bool(locs) and all(l[0] == 'tv' for l in locs)})

out = {'file_info': file_info, 'missing_keys': missing, 'dead_app_keys': dead, 'indirect_app_keys': indirect, 'dead_quran_keys': dead_q,
       'dynamic_calls': dynamic, 'fallback_rescue': rescue,
       'used_app': {k: [list(x) for x in v] for k, v in used_app.items()},
       'tv_keys': sorted(set(k for (fn, k) in calls if fn == 'tv')), 'price_keys': sorted(set(k for (fn, k) in calls if fn == 'tWithStorePrice'))}
with io.open(os.path.join(OUT, 'work', 'usage.json'), 'w', encoding='utf-8') as f:
    json.dump(out, f, ensure_ascii=False, indent=1)
with io.open(os.path.join(OUT, 'work', 'usage.txt'), 'w', encoding='utf-8') as f:
    f.write('files: %d, auto-translating (hide Text + localized_text): %d\n' % (len(file_info), sum(1 for v in file_info.values() if v['auto_translate'])))
    f.write('hide Text WITHOUT localized_text import: %s\n' % [k for k, v in file_info.items() if v['hide_text'] and not v['imports_localized_text']])
    f.write('\nNOT auto-translating but importing material (plain Text):\n')
    for k, v in file_info.items():
        if v['imports_material'] and not v['auto_translate']:
            f.write('  ' + k + '\n')
    f.write('\n== keys used in code but missing from table: %d\n' % len(missing))
    for m in missing:
        f.write('  %s(%r) -> %s  %s\n' % (m['fn'], m['key'], m['table'], m['locs']))
    f.write('\n== dynamic (non-literal) key calls: %d\n' % len(dynamic))
    for d in dynamic:
        f.write('  %s:%d  %s(…, %s)\n' % (d['file'], d['line'], d['fn'], d['expr']))
    f.write('\n== dead app_strings keys (no literal reference anywhere in lib/): %d\n' % len(dead))
    for k in dead:
        f.write('  %s (L%d)  %r\n' % (k, app[k]['line'], (app[k]['values'].get('en') or '')[:70]))
    f.write('\n== keys only referenced indirectly (literal elsewhere / interpolated prefix): %d\n' % len(indirect))
    for x in indirect:
        f.write('  %s  %s %s\n' % (x['key'], x.get('via_prefix', ''), x['files'][:3]))
    f.write('\n== dead quran keys: %s\n' % dead_q)
    f.write('\n== English fallbacks and whether the Text wrapper rescues them: %d\n' % len(rescue))
    for x in rescue:
        f.write('  %s (L%d) EN=%r\n      langs(%d)=%s  en_in_salah_tables=%s tv_only=%s\n      used: %s\n' % (
            x['key'], x['line'], (x['en'] or '')[:80], len(x['fallback_langs']), ' '.join(x['fallback_langs']), x['en_in_salah_tables'], x['tv_only'],
            ', '.join('%s[%s]' % (u['file'].split('/')[-1], 'auto' if u['auto_translate_Text'] else 'plain') for u in x['used_in']) or 'UNUSED'))
print('missing', len(missing), 'dead', len(dead), 'dynamic', len(dynamic))
