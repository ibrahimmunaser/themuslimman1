# -*- coding: utf-8 -*-
"""Final step: assemble ../findings.md from scripts/findings_body.md + generated tables.
Run after: extract.py, checks.py, usage.py, literals.py, layout_rtl.py, mt_artifacts.py, numerals.py
"""
import io, json, os, re
from collections import Counter, defaultdict
from dartlit import OUT, LANGS

W = lambda n: os.path.join(OUT, 'work', n)
cov = json.load(io.open(W('coverage_table.json'), encoding='utf-8'))
issues = json.load(io.open(W('issues.json'), encoding='utf-8'))
mt = json.load(io.open(W('mt_artifacts.json'), encoding='utf-8'))
lit = json.load(io.open(W('literals.json'), encoding='utf-8'))
usage = json.load(io.open(W('usage.json'), encoding='utf-8'))
lay = json.load(io.open(W('layout_rtl.json'), encoding='utf-8'))
num = json.load(io.open(W('numerals.json'), encoding='utf-8'))

SRC_ORDER = ['app_strings', 'salah._p', 'salah.morePhrases', 'salah.extraPhrases', 'salah.notifPhrases', 'salah.templates', 'quran_strings',
             'surah_names', 'dua_taxonomy', 'dua_composed', 'dua_entries', 'parts_data', 'reference_data', 'facts.facts', 'facts.miracles',
             'facts.prophecies', 'facts.headings', 'pack.phrases', 'pack.ui-orphan']
NOTE = {'app_strings': 'lib/l10n/app_strings.dart `_kStrings` + assets/i18n/<lang>.json#ui (resolved exactly like `t()`)',
        'salah._p': 'lib/l10n/salah_phrases.dart `_p`', 'salah.morePhrases': 'salah_phrases_more.dart `morePhrases`',
        'salah.extraPhrases': 'salah_phrases_extra.dart `extraPhrases`', 'salah.notifPhrases': 'salah_phrases_more.dart `notifPhrases`',
        'salah.templates': 'dynamic templates/units/prayer names/Hijri months in the three salah_phrases files',
        'quran_strings': 'lib/l10n/quran_strings.dart (`tq`)', 'surah_names': 'surah_names.dart (zh/ru/hi/bn only; ar/ur/fa use Arabic, Latin languages use the API transliteration by design)',
        'dua_taxonomy': 'dua_taxonomy_strings.dart `kDuaTaxonomyLabels`', 'dua_composed': 'dua_composed_phrases.dart (wording + relations)',
        'dua_entries': 'lib/features/dua_library/data/content/*.dart (missing = UI shows the English meaning + "translation pending" note)',
        'parts_data': 'lib/core/data/parts_data.dart displayed fields only (part title/subtitle, era name); ar=*Ar fields, fr=parts_titles_fr.dart, others=phrase pack',
        'reference_data': 'lib/features/reference/data/reference_data.dart via `locField`/phrase pack',
        'facts.facts': 'assets/facts/facts*.json + assets/facts/i18n', 'facts.miracles': 'assets/facts/miracles*.json', 'facts.prophecies': 'assets/facts/prophecies*.json',
        'facts.headings': 'three card headings', 'pack.phrases': 'assets/i18n/<lang>.json#phrases (727 English-keyed phrases; ar never uses the pack)',
        'pack.ui-orphan': 'pack `ui` keys with no `_kStrings` entry (unreachable)'}

out = []
out.append('### Per-source coverage (missing = user sees English or a raw fallback; `=EN` = value stored but identical to English)\n')
out.append('| Source | Keys | ' + ' | '.join(LANGS) + ' |')
out.append('|---|---:|' + '---:|' * len(LANGS))
tot_missing = Counter()
tot_same = Counter()
tot_total = Counter()
for s in SRC_ORDER:
    if s not in cov:
        continue
    row = []
    n = max(c.get('total', 0) for c in cov[s].values())
    for l in LANGS:
        c = cov[s].get(l)
        if not c:
            row.append('n/a')
            continue
        m, e = c.get('missing', 0), c.get('same_as_en', 0)
        if s not in ('pack.phrases', 'pack.ui-orphan'):
            tot_missing[l] += m
            tot_same[l] += e
            tot_total[l] += c.get('total', 0)
        row.append(('**%d**' % m if m else '0') + (' (+%d=EN)' % e if e else ''))
    out.append('| `%s` | %d | %s |' % (s, n, ' | '.join(row)))
out.append('')
out.append('Cell = number of keys missing for that language (bold when non-zero); `(+n=EN)` = additional keys whose stored value equals the English text (mostly proper nouns/loanwords, see TR-031 for the ones that are not).\n')
out.append('Source notes:\n')
for s in SRC_ORDER:
    if s in cov:
        out.append('- `%s`: %s' % (s, NOTE.get(s, '')))
out.append('')

# hard-coded literals: user visible ones that are not translatable (verified list lives in findings; here the raw scan numbers)
SKIP = ('lib/core/data/', 'lib/features/dua_library/data/', 'lib/features/reference/data/', 'lib/features/course/data/')
scr = [x for x in lit if not x['file'].startswith(SKIP)]
c = Counter(x['verdict'] for x in scr)
out.append('### Per-language totals\n')
out.append('| Lang | Table keys missing (English shown) | Stored but identical to English | Leaked MT tokens | Whitespace lost (glued sentences) | Script: Latin fragments | Script: wrong/foreign | RTL string risks | Length risk (>1.6x) | Added final punctuation | Lower-case initial |')
out.append('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|')
bc = defaultdict(Counter)
for i in issues:
    bc[i['check']][i['lang']] += 1
mc = {k: Counter(r['lang'] for r in v) for k, v in mt.items()}
for l in LANGS:
    if l == 'en':
        continue
    rtl = sum(bc[k][l] for k in ('rtl-arrow', 'rtl-ascii-punct', 'rtl-edge-punct', 'rtl-latin-embedded', 'rtl-placeholder-edge'))
    out.append('| %s | %d | %d | %d | %d | %d | %d | %s | %d | %d | %d |' % (
        l, tot_missing[l], tot_same[l], mc.get('leaked-token', {}).get(l, 0), bc['whitespace-lost'][l], bc['script-latin-fragment'][l],
        bc['script-wrong'][l] + bc['script-foreign'][l] + bc['script-arabic-variant'][l], rtl if l in ('ar', 'ur', 'fa') else 'n/a', bc['length'][l],
        mc.get('added-final-punct', {}).get(l, 0), mc.get('lowercase-initial', {}).get(l, 0)))
out.append('')
out.append('"Table keys missing" excludes the hard-coded English literals of TR-008, TR-009, TR-010, TR-012, TR-013, TR-014, TR-015, TR-022 and TR-039, which are missing in **all 14** non-English languages on top of these numbers, and excludes `pack.phrases` rows (already counted through `parts_data`/`reference_data`).\n')
out.append('### Raw scan sizes\n')
out.append('- String literals inspected in screens/services/models (data tables excluded): %d — %s' % (len(scr), ', '.join('%s: %d' % kv for kv in c.most_common())))
out.append('- `t()/tv()/tq()` keys used but undefined: %d; dead `_kStrings` keys: %d; dead `tq` keys: %d; dynamic-key call sites reviewed: %d' % (
    len(usage['missing_keys']), len(usage['dead_app_keys']), len(usage['dead_quran_keys']), len(usage['dynamic_calls'])))
out.append('- Layout-level RTL hits: %d (%s)' % (len(lay), ', '.join('%s: %d' % kv for kv in Counter(x['check'] for x in lay).most_common())))
out.append('- Numeral-rewrite risk strings: %d (%s)' % (len(num), ', '.join('%s: %d' % kv for kv in Counter(x['lang'] for x in num).most_common())))
tables = '\n'.join(out)
with io.open(W('tables.md'), 'w', encoding='utf-8') as f:
    f.write(tables)
body_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'findings_body.md')
if os.path.exists(body_path):
    body = io.open(body_path, encoding='utf-8').read()
    ids = re.findall(r'^### (TR-\d+) \[(Critical|High|Medium|Low)\]', body, re.M)
    sev = Counter(s for _, s in ids)
    dup = [k for k, v in Counter(i for i, _ in ids).items() if v > 1]
    summary = '| Severity | Findings |\n|---|---:|\n' + '\n'.join('| %s | %d |' % (s, sev.get(s, 0)) for s in ('Critical', 'High', 'Medium', 'Low')) + '\n| **Total** | **%d** |' % len(ids)
    body = body.replace('{{TABLES}}', tables).replace('{{SEVERITY_TABLE}}', summary)
    with io.open(os.path.join(OUT, 'findings.md'), 'w', encoding='utf-8') as f:
        f.write(body)
    print('findings', len(ids), dict(sev), 'duplicate ids', dup)
print('missing per lang', dict(tot_missing))
print('same', dict(tot_same))
