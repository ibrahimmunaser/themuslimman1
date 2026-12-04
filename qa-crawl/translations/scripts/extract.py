# -*- coding: utf-8 -*-
"""Step 1: dump every translation table of the app to work/data.json.
Run:  python extract.py
"""
import io
import json
import os
import re
import glob

from dartlit import APP, OUT, LANGS, read, tokenize, parse_decl, parse_value, find_decl, Ctor, Opaque, line_of, all_decl_names

L10N = os.path.join(APP, 'lib', 'l10n')
ORDER14 = ['ar', 'fr', 'es', 'de', 'tr', 'ur', 'id', 'ms', 'hi', 'bn', 'fa', 'ru', 'zh', 'sw']
data = {}


def J(x):
    """Make parsed structures JSON-safe."""
    if isinstance(x, dict):
        return {str(k): J(v) for k, v in x.items()}
    if isinstance(x, (list, tuple)):
        return [J(v) for v in x]
    if isinstance(x, Ctor):
        return {'_ctor': x.name, '_line': x.line, 'args': J(x.args), 'named': J(x.named)}
    if isinstance(x, Opaque):
        return {'_opaque': x.text}
    return str(x) if isinstance(x, str) else x


# ---------------------------------------------------------------- app_strings
src = read(os.path.join(L10N, 'app_strings.dart'))
toks = tokenize(src)
k = parse_decl(toks, '_kStrings')
dups = k.pop('__dups__', [])
app = {}
for key, entry in k.items():
    app[str(key)] = {'line': line_of(key), 'values': {str(l): str(v) for l, v in entry.items() if l != '__dups__'},
                     'dup_langs': entry.get('__dups__', [])}
data['app_strings'] = app
data['app_strings_dup_keys'] = dups

packs = {}
for p in sorted(glob.glob(os.path.join(APP, 'assets', 'i18n', '*.json'))):
    lang = os.path.basename(p)[:-5]
    raw = read(p)
    j = json.loads(raw)
    packs[lang] = {'ui': j.get('ui', {}), 'phrases': j.get('phrases', {}), 'other_top_keys': [x for x in j if x not in ('ui', 'phrases')]}
    # duplicate JSON keys
    pairs = []
    json.loads(raw, object_pairs_hook=lambda kv: pairs.append([a for a, _ in kv]) or dict(kv))
    d = []
    for ks in pairs:
        seen = set()
        for a in ks:
            if a in seen:
                d.append(a)
            seen.add(a)
    packs[lang]['dup_keys'] = d
data['packs'] = packs

# ---------------------------------------------------------------- salah tables
salah = {}
for fn, names in (('salah_phrases.dart', ['_p']), ('salah_phrases_more.dart', ['morePhrases', 'notifPhrases']), ('salah_phrases_extra.dart', ['extraPhrases'])):
    tk = tokenize(read(os.path.join(L10N, fn)))
    for n in names:
        tbl = parse_decl(tk, n)
        d = tbl.pop('__dups__', [])
        salah[n] = {'file': 'lib/l10n/' + fn, 'dups': d,
                    'entries': {str(en): {'line': line_of(en), 'values': [str(x) if isinstance(x, str) else None for x in vals]} for en, vals in tbl.items()}}
data['salah_tables'] = salah

# positional templates (14 langs, ORDER14)
tpl = {}
tk = tokenize(read(os.path.join(L10N, 'salah_phrases_more.dart')))
for n in ['_minWord', '_verWord', '_guardedTpl', '_selectedTpl', '_snoozeTpl', '_duaForTpl', '_duaCountTpl', '_enteredTpl', '_returnTpl', '_openTpl', '_kWord', '_mWord', '_hWord', '_minShort', 'used', 'tpl']:
    tpl['more.' + n] = J(parse_decl(tk, n))
tpl['more._prayerNames'] = J(parse_decl(tk, '_prayerNames'))
tk = tokenize(read(os.path.join(L10N, 'salah_phrases_extra.dart')))
for n in ['_batteryTpl', '_permStatusTpl', '_egWord', '_guardTpl', '_noMatchTpl']:
    tpl['extra.' + n] = J(parse_decl(tk, n))
tpl['extra._compass'] = J(parse_decl(tk, '_compass'))
tk = tokenize(read(os.path.join(L10N, 'salah_phrases.dart')))
for n in ['_hijriOther', '_ah', '_ampm', '_units', '_inTpl', '_didTpl', '_kmTpl', '_bearTpl']:
    tpl['base.' + n] = J(parse_decl(tk, n))
data['salah_templates'] = tpl

# ---------------------------------------------------------------- quran
tk = tokenize(read(os.path.join(L10N, 'quran_strings.dart')))
data['quran'] = {'keys': J(parse_decl(tk, '_keys')), 'tr': J(parse_decl(tk, '_tr'))}

tk = tokenize(read(os.path.join(L10N, 'surah_names.dart')))
data['surah_names'] = J(parse_decl(tk, 'surahNames'))

# ---------------------------------------------------------------- dua taxonomy
tk = tokenize(read(os.path.join(L10N, 'dua_taxonomy_strings.dart')))
tx = parse_decl(tk, 'kDuaTaxonomyLabels')
data['dua_taxonomy_dups'] = tx.pop('__dups__', [])
data['dua_taxonomy'] = {str(a): {'line': line_of(a), 'values': J(b)} for a, b in tx.items()}
tsrc = read(os.path.join(APP, 'lib', 'features', 'dua_library', 'data', 'dua_taxonomy.dart'))
data['dua_taxonomy_nodes'] = [{'kind': m.group(1), 'id': m.group(2), 'title': m.group(3).replace("\\'", "'").replace('\\u2019', '\u2019')}
                              for m in re.finditer(r"(DuaSection|DuaCategory|DuaSubcategory)\(\s*id:\s*'([^']+)',\s*title:\s*'((?:[^'\\]|\\.)*)'", tsrc)]

# ---------------------------------------------------------------- composed dua
tk = tokenize(read(os.path.join(L10N, 'dua_composed_phrases.dart')))
data['composed'] = {'wording': [J(c.named) for c in parse_decl(tk, '_wording')],
                    'relation': J(parse_decl(tk, '_relation')),
                    'gendered': J(parse_decl(tk, '_genderedRelation'))}

# ---------------------------------------------------------------- dua entries
MEANING = ['en', 'fr', 'id', 'ms', 'zh', 'ru', 'sw', 'es', 'de', 'tr', 'hi', 'ur', 'bn', 'fa']
entries = []
for p in sorted(glob.glob(os.path.join(APP, 'lib', 'features', 'dua_library', 'data', 'content', '*.dart'))):
    if p.endswith('cited_dua.dart'):
        continue
    tk = tokenize(read(p))
    i = 0
    rel = os.path.relpath(p, APP).replace('\\', '/')
    while i < len(tk):
        t = tk[i]
        if t.kind == 'id' and t.val in ('DuaEntry', 'citedDua') and i + 1 < len(tk) and tk[i + 1].kind == 'p' and tk[i + 1].val == '(':
            c, j = parse_value(tk, i)
            if isinstance(c, Ctor) and 'id' in c.named:
                n = c.named
                e = {'file': rel, 'line': c.line, 'ctor': c.name, 'id': str(n['id']), 'title': str(n.get('title')),
                     'source': str(n.get('source')), 'arabic': str(n.get('arabic')),
                     'repetitionLabel': J(n.get('repetitionLabel')), 'repetitionSource': J(n.get('repetitionSource')),
                     'repetitions': J(n.get('repetitions')), 'subcategoryIds': J(n.get('subcategoryIds'))}
                if c.name == 'citedDua':
                    tr = n.get('translations') or []
                    e['texts'] = {'ar': e['arabic']}
                    for a, b in zip(MEANING, tr):
                        e['texts'][a] = str(b) if isinstance(b, str) else None
                    e['n_translations'] = len(tr)
                    e['verified'] = ['ar'] + MEANING
                    e['translit'] = {'en': J(n.get('transliteration'))}
                else:
                    e['texts'] = {}
                    e['translit'] = {}
                    for a, b in (n.get('texts') or {}).items():
                        if isinstance(b, Ctor):
                            e['texts'][str(a)] = J(b.named.get('translation'))
                            if 'transliteration' in b.named:
                                e['translit'][str(a)] = J(b.named.get('transliteration'))
                    e['verified'] = J(n.get('verifiedLanguages'))
                entries.append(e)
            i = j
            continue
        i += 1
data['dua_entries'] = entries

# ---------------------------------------------------------------- facts
facts = {}
for n in ['facts', 'miracles', 'prophecies']:
    for suf in ['', '-ar', '-fr']:
        facts[n + suf] = json.loads(read(os.path.join(APP, 'assets', 'facts', n + suf + '.json')))
data['facts'] = facts
data['facts_i18n'] = {os.path.basename(p)[:-5]: json.loads(read(p)) for p in sorted(glob.glob(os.path.join(APP, 'assets', 'facts', 'i18n', '*.json')))}

# ---------------------------------------------------------------- parts / reference (phrase-pack consumers)
def ctors_in(path):
    tk = tokenize(read(path))
    out = []
    i = 0
    while i < len(tk):
        t = tk[i]
        if t.kind == 'id' and t.val[0].isupper() and i + 1 < len(tk) and tk[i + 1].kind == 'p' and tk[i + 1].val == '(' and (i == 0 or not (tk[i - 1].kind == 'id' and tk[i - 1].val in ('class', 'const') and False)):
            try:
                c, j = parse_value(tk, i)
            except Exception:
                i += 1
                continue
            if isinstance(c, Ctor) and c.named and any(isinstance(v, str) for v in c.named.values()):
                out.append(c)
                i = j
                continue
        i += 1
    return out


def flat(c):
    d = {'_ctor': c.name, '_line': c.line}
    for a, b in c.named.items():
        if isinstance(b, str):
            d[a] = str(b)
        elif isinstance(b, list) and all(isinstance(x, str) for x in b):
            d[a] = [str(x) for x in b]
        elif isinstance(b, Opaque) and b.text.isdigit():
            d[a] = int(b.text)
    return d


data['parts'] = [flat(c) for c in ctors_in(os.path.join(APP, 'lib', 'core', 'data', 'parts_data.dart'))]
data['reference'] = [flat(c) for c in ctors_in(os.path.join(APP, 'lib', 'features', 'reference', 'data', 'reference_data.dart'))]
tk = tokenize(read(os.path.join(APP, 'lib', 'core', 'data', 'parts_titles_fr.dart')))
fr_titles = {}
for name, idx in all_decl_names(tk):
    v, _ = parse_value(tk, idx)
    fr_titles[name] = J(v)
data['parts_titles_fr_raw_names'] = list(fr_titles.keys())
src_fr = read(os.path.join(APP, 'lib', 'core', 'data', 'parts_titles_fr.dart'))
data['parts_titles_fr'] = {int(m.group(1)): {'title': m.group(2).replace("\\'", "'"), 'subtitle': m.group(3).replace("\\'", "'")}
                           for m in re.finditer(r"^\s*(\d+):\s*\(title:\s*'((?:[^'\\]|\\.)*)',\s*subtitle:\s*'((?:[^'\\]|\\.)*)'\)", src_fr, re.M)}
data['era_names_fr'] = {m.group(1): m.group(2).replace("\\'", "'") for m in re.finditer(r"^\s*'([a-z\-]+)':\s*'((?:[^'\\]|\\.)*)',", src_fr[src_fr.find('kEraNamesFr'):], re.M)} if 'kEraNamesFr' in src_fr else {}

with io.open(os.path.join(OUT, 'work', 'data.json'), 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=1)

rep = []
rep.append('app_strings keys: %d  dup keys: %s' % (len(app), dups))
rep.append('packs: ' + ', '.join('%s ui=%d ph=%d' % (l, len(p['ui']), len(p['phrases'])) for l, p in packs.items()))
for n, t in salah.items():
    bad = [e for e, v in t['entries'].items() if len(v['values']) != 14]
    rep.append('%s: %d entries, wrong-length lists: %d %s, dups: %s' % (n, len(t['entries']), len(bad), bad[:5], t['dups']))
for n, v in tpl.items():
    rep.append('%s: %s' % (n, len(v)))
rep.append('quran keys %d; lens: %s' % (len(data['quran']['keys']), {l: len(v) for l, v in data['quran']['tr'].items()}))
rep.append('surah names: %s' % {l: len(v) for l, v in data['surah_names'].items()})
rep.append('taxonomy labels %d, nodes %d, dups %s' % (len(data['dua_taxonomy']), len(data['dua_taxonomy_nodes']), data['dua_taxonomy_dups']))
rep.append('composed wording %d relation %d' % (len(data['composed']['wording']), len(data['composed']['relation'])))
rep.append('dua entries %d (cited %d)' % (len(entries), sum(1 for e in entries if e['ctor'] == 'citedDua')))
rep.append('facts: %s' % {a: len(b) for a, b in facts.items()})
rep.append('facts i18n: %s' % {a: len(b) for a, b in data['facts_i18n'].items()})
rep.append('parts ctors %d, reference ctors %d, fr titles %d, fr eras %d' % (len(data['parts']), len(data['reference']), len(data['parts_titles_fr']), len(data['era_names_fr'])))
with io.open(os.path.join(OUT, 'work', 'extract_report.txt'), 'w', encoding='utf-8') as f:
    f.write('\n'.join(rep))
print('ok')
