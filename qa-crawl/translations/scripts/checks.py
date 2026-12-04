# -*- coding: utf-8 -*-
"""Step 2: automated checks over every unit/language.
Writes work/issues.json, work/coverage_table.json, ../string-inventory.json and
work/issues_<check>.txt (human readable, UTF-8).
"""
import io
import json
import os
import re
import unicodedata
from collections import Counter, defaultdict

from dartlit import OUT, LANGS, RTL
from units import build, load

data = load()
units = build(data)
issues = []


def add(check, u, lang, detail, value=None):
    issues.append({'check': check, 'source': u['source'], 'file': u.get('file'), 'line': u.get('line'), 'key': u['key'],
                   'lang': lang, 'en': u.get('en'), 'value': u['values'].get(lang) if value is None else value, 'detail': detail})


LATIN_LANGS = {'en', 'fr', 'id', 'ms', 'sw', 'es', 'de', 'tr'}
EXPECT = {'ar': 'ARABIC', 'ur': 'ARABIC', 'fa': 'ARABIC', 'ru': 'CYRILLIC', 'zh': 'CJK', 'hi': 'DEVANAGARI', 'bn': 'BENGALI'}


def script_of(ch):
    o = ord(ch)
    if 0x0600 <= o <= 0x06FF or 0x0750 <= o <= 0x077F or 0xFB50 <= o <= 0xFDFF or 0xFE70 <= o <= 0xFEFF or 0x08A0 <= o <= 0x08FF:
        return 'ARABIC'
    if 0x0400 <= o <= 0x052F:
        return 'CYRILLIC'
    if 0x4E00 <= o <= 0x9FFF or 0x3400 <= o <= 0x4DBF or 0x3000 <= o <= 0x303F or 0xFF00 <= o <= 0xFFEF:
        return 'CJK'
    if o in (0x0964, 0x0965):
        return None   # danda is shared by Bengali and Devanagari
    if 0x0900 <= o <= 0x097F:
        return 'DEVANAGARI'
    if 0x0980 <= o <= 0x09FF:
        return 'BENGALI'
    if ch.isalpha() and o < 0x250:
        return 'LATIN'
    if 0x1E00 <= o <= 0x1EFF:
        return 'LATIN'
    return None


# Latin tokens that are legitimately left in Latin inside non-Latin languages.
LATIN_OK = set('''iOS Android iPhone iPad Apple Google Play App Store YouTube WhatsApp Wi-Fi WiFi GPS PDF URL OK ID FAQ
The Muslim Man Seerah Xiaomi Samsung Huawei Oppo Vivo OnePlus Realme Face Touch Siri AlarmKit km AM PM PIN SMS QR
Amiri Scheherazade Lateef Noto Naskh Uthmani KFGQPC Hafs email Email Gmail com www https http TikTok Instagram Facebook Snapchat
Telegram Twitter X Reddit Netflix Chrome Safari AI NotebookLM MP3 MP4 HD USD CE AH BCE'''.split())

MARKERS = [
    ('TODO', re.compile(r'\b(TODO|FIXME|TBD|XXX|Lorem ipsum|lorem ipsum)\b')),
    ('[xx] marker', re.compile(r'\[(?:[a-z]{2}|[A-Z]{2})\]')),
    ('?? marker', re.compile(r'\?\?|\uFFFD')),
    ('{{ }}', re.compile(r'\{\{|\}\}')),
    ('HTML entity', re.compile(r'&(?:[a-zA-Z]{2,8}|#\d{2,5}|#x[0-9a-fA-F]{2,5});')),
    ('HTML tag', re.compile(r'</?[a-zA-Z][a-zA-Z0-9]*(?:\s[^<>]*)?>')),
    ('mojibake', re.compile(r'Ã.|â€|Â[\u00a0-\u00bf ]|ï¿½|Ø§|Ù\u0084|Ð\u00b0')),
    ('literal \\n', re.compile(r'\\[nrt](?![a-z])|\\u[0-9a-fA-F]{4}')),
    ('markdown leftovers', re.compile(r'\*\*|__|^#{1,3} ', re.M)),
    ('double space', re.compile(r'(?<=\S)  +(?=\S)')),
    ('space before punctuation', re.compile(r'(?<=\w) +[,.;](?:\s|$)')),
    ('doubled punctuation', re.compile(r'(?<![.!?…])([,;:،؛])\1|\.\.(?!\.)(?<!\.\.\.)|[。，]{2}')),
]
PLACE = re.compile(r'\{[A-Za-z_][A-Za-z0-9_]*\}')
PRINTF = re.compile(r'%(?:\d+\$)?[sdif@]')
DOLLAR = re.compile(r'\$\{?[A-Za-z_][A-Za-z0-9_]*\}?')
DIG = {'ascii': re.compile(r'[0-9]'), 'arabic-indic': re.compile(r'[\u0660-\u0669]'), 'persian': re.compile(r'[\u06F0-\u06F9]'),
       'bengali': re.compile(r'[\u09E6-\u09EF]'), 'devanagari': re.compile(r'[\u0966-\u096F]')}
NATIVE = {'ar': 'arabic-indic', 'fa': 'persian', 'ur': 'persian', 'bn': 'bengali', 'hi': 'devanagari'}
AR_ONLY = re.compile(r'[\u064A\u0643\u0649\u0629]')          # ي ك ى ة  (Arabic forms; fa/ur use ی ک ه/ہ)
FA_UR_ONLY = re.compile(r'[\u06CC\u06A9\u06AF\u067E\u0686\u0698\u06D2\u0679\u0688\u0691\u06BA\u06C1\u06BE\u06C3\u06D3]')
UR_ONLY = re.compile(r'[\u06D2\u0679\u0688\u0691\u06BA\u06C1\u06C3\u06D3]')   # ے ٹ ڈ ڑ ں ہ ۃ ۓ
FA_ONLY = re.compile(r'[\u0698]')
ARROWS = re.compile(r'->|=>|[\u2190-\u21FF\u203A\u2039\u00BB\u00AB]|(?<!\w)[<>](?!\w)')
ASCII_PUNCT_IN_RTL = re.compile(r'[?;,]')
LATIN_WORD = re.compile(r"[A-Za-z][A-Za-z'\u2019\-]*[A-Za-z]|[A-Za-z]")


def strip_place(s):
    return PLACE.sub(' ', s)


def letters_by_script(s):
    c = Counter()
    for ch in s:
        sc = script_of(ch)
        if sc:
            c[sc] += 1
    return c


inventory = []
cov = defaultdict(lambda: defaultdict(Counter))   # source -> lang -> Counter
FALLBACKS = ('FALLBACK-EN', 'RAW-KEY', 'ABSENT', 'pack.ui==EN', 'hand==EN', 'pack.phrase==EN', 'FALLBACK-EN(pending badge)', 'PRESENT-UNVERIFIED(pending badge)')

for u in units:
    en = u.get('en') or ''
    inv = {'source': u['source'], 'file': u.get('file'), 'line': u.get('line'), 'key': u['key'], 'en': u.get('en'), 'languages': {}}
    for l in LANGS:
        if l not in u['values']:
            continue
        v = u['values'][l]
        o = u['origin'].get(l, '')
        inv['languages'][l] = {'present': o not in FALLBACKS and v not in (None, ''), 'origin': o, 'value': v}
        cov[u['source']][l]['total'] += 1
        if o in ('FALLBACK-EN', 'RAW-KEY', 'ABSENT', 'FALLBACK-EN(pending badge)') or v in (None, ''):
            cov[u['source']][l]['missing'] += 1
        elif o in ('pack.ui==EN', 'hand==EN', 'pack.phrase==EN'):
            cov[u['source']][l]['same_as_en'] += 1
        else:
            cov[u['source']][l]['translated'] += 1
    inventory.append(inv)

    for l in LANGS:
        if l not in u['values']:
            continue
        v = u['values'][l]
        o = u['origin'].get(l, '')
        if l == 'en':
            if v is None:
                add('missing', u, l, 'no English source value')
            else:
                for name, rx in MARKERS:
                    m = rx.search(v)
                    if m:
                        add('marker', u, l, '%s: %r' % (name, m.group(0)))
            continue
        # ---- missing / fallback
        if o in ('FALLBACK-EN', 'RAW-KEY', 'ABSENT', 'FALLBACK-EN(pending badge)'):
            add('missing', u, l, o)
            continue
        if o == 'PRESENT-UNVERIFIED(pending badge)':
            add('unverified', u, l, 'text present but language not in verifiedLanguages: UI shows it with the "translation pending" badge')
        if v is None:
            add('missing', u, l, 'null')
            continue
        # ---- empty
        if v.strip() == '':
            add('empty', u, l, 'empty/whitespace-only value')
            continue
        if v != v.strip():
            add('whitespace', u, l, 'leading/trailing whitespace: %r' % (v[:15] + '…' + v[-15:]))
        if en and (en != en.strip()) and v == v.strip() and not u.get('no_en_compare'):
            add('whitespace-lost', u, l, 'English source has significant leading/trailing whitespace (%r…%r) that the translation dropped; strings are concatenated in code' % (en[:3], en[-3:]))
        # ---- identical to English
        if not u.get('no_en_compare') and en and v == en:
            add('identical', u, l, o)
        if u.get('scripture'):
            # du'a meanings: only structural checks
            pass
        # ---- markers
        for name, rx in MARKERS:
            m = rx.search(v)
            if m and not (en and rx.search(en)):
                add('marker', u, l, '%s: %r' % (name, m.group(0)))
        # quotes balance
        for a, b in (('“', '”'), ('«', '»'), ('(', ')'), ('[', ']'), ('„', '“')):
            if a == '„':
                if l == 'de' and v.count('„') != (v.count('“') + v.count('”')) and v.count('„'):
                    add('marker', u, l, 'unbalanced German quotes „ “')
                continue
            if a == '[' and u['source'] == 'dua_composed':
                continue
            if v.count(a) != v.count(b):
                if a == '“' and l == 'de':
                    continue
                add('marker', u, l, 'unbalanced %s%s (%d vs %d)' % (a, b, v.count(a), v.count(b)))
        if v.count('"') % 2 == 1:
            add('marker', u, l, 'odd number of straight double quotes')
        # ---- placeholders
        if not u.get('no_en_compare') and en:
            pe, pv = Counter(PLACE.findall(en)), Counter(PLACE.findall(v))
            if u['source'] == 'dua_composed':
                pe = pv
            if set(pe) != set(pv):
                add('placeholder', u, l, 'en has %s, %s has %s  (missing %s, extra %s)' % (sorted(pe), l, sorted(pv), sorted(set(pe) - set(pv)), sorted(set(pv) - set(pe))))
            elif pe != pv:
                add('placeholder-count', u, l, 'placeholder repeated differently: en %s vs %s' % (dict(pe), dict(pv)))
            for rx, nm in ((PRINTF, 'printf'), (DOLLAR, '$var')):
                a, b = sorted(rx.findall(en)), sorted(rx.findall(v))
                if a != b:
                    add('placeholder', u, l, '%s tokens differ: en %s vs %s' % (nm, a, b))
            # broken braces
            if v.count('{') != v.count('}'):
                add('placeholder', u, l, 'unbalanced braces')
            if re.search(r'\{\s+\w+\s*\}|\{\w+\s+\}|｛|｝', v):
                add('placeholder', u, l, 'malformed placeholder (spaces/fullwidth braces)')
        # ---- script
        body = strip_place(v)
        sc = letters_by_script(body)
        total = sum(sc.values())
        if l in EXPECT and total:
            exp = EXPECT[l]
            if sc[exp] == 0 and total >= 2 and not u.get('no_en_compare'):
                add('script-wrong', u, l, 'no %s letters at all (scripts: %s)' % (exp, dict(sc)))
            else:
                words = [w for w in LATIN_WORD.findall(body) if w not in LATIN_OK and w.rstrip("'s") not in LATIN_OK]
                if words and not u.get('scripture'):
                    add('script-latin-fragment', u, l, 'Latin fragment(s): ' + ', '.join(sorted(set(words))[:12]))
            for other in ('ARABIC', 'CYRILLIC', 'CJK', 'DEVANAGARI', 'BENGALI'):
                if other != exp and sc[other]:
                    if other == 'ARABIC' and re.sub(r'[\uFDFA\uFDFB\uFDF2\u0610-\u0615\u0612\u0613\u0611\u0614]', '', body) and not re.search(r'[\u0621-\u064A\u0671-\u06D3]', body):
                        continue
                    add('script-foreign', u, l, '%s letters inside %s text' % (other, l))
        if l in LATIN_LANGS and total:
            for other in ('ARABIC', 'CYRILLIC', 'CJK', 'DEVANAGARI', 'BENGALI'):
                if sc[other]:
                    if other == 'ARABIC' and not re.search(r'[\u0621-\u064A\u0671-\u06D3]', body):
                        continue   # only ﷺ-style ligatures / honorific signs
                    if en and letters_by_script(en)[other]:
                        continue   # English source carries the same script (quoted Arabic)
                    add('script-foreign', u, l, '%s letters inside %s text' % (other, l))
        if l == 'ar':
            m = FA_UR_ONLY.findall(v)
            if m:
                add('script-arabic-variant', u, l, 'Persian/Urdu letters in Arabic: ' + ' '.join(sorted(set(m))))
        if l in ('fa', 'ur'):
            m = AR_ONLY.findall(v)
            if m and not u.get('scripture'):
                c = Counter(m)
                add('script-arabic-variant', u, l, 'Arabic-form letters (ي ك ى ة) in %s: %s' % (l, ' '.join('%s×%d' % (k, n) for k, n in c.items())))
        if l == 'fa':
            m = UR_ONLY.findall(v)
            if m:
                add('script-arabic-variant', u, l, 'Urdu-only letters in Persian: ' + ' '.join(sorted(set(m))))
        if l == 'ur':
            m = FA_ONLY.findall(v)
            if m:
                add('script-arabic-variant', u, l, 'Persian-only letter ژ in Urdu')
        # ---- digits
        kinds = [k for k, rx in DIG.items() if rx.search(body)]
        if len(kinds) > 1:
            add('digits-mixed', u, l, 'digit systems in one string: ' + '+'.join(kinds))
        nat = NATIVE.get(l)
        for k in kinds:
            if k != 'ascii' and k != nat:
                add('digits-wrong-system', u, l, '%s digits in %s (expected %s)' % (k, l, nat or 'ascii'))
        # ---- RTL
        if l in RTL and not u.get('scripture'):
            lat = [w for w in LATIN_WORD.findall(body)]
            if lat:
                add('rtl-latin-embedded', u, l, 'Latin run(s) inside RTL string: ' + ', '.join(sorted(set(lat))[:10]))
            if PLACE.search(v):
                # placeholder at string edge or next to punctuation flips order when the inserted value is LTR
                if re.match(r'^\s*\{', v) or re.search(r'\}\s*[:：.!?؟]?\s*$', v):
                    add('rtl-placeholder-edge', u, l, 'placeholder at start/end of RTL string (LTR value will jump sides)')
            if ARROWS.search(v):
                add('rtl-arrow', u, l, 'arrow/chevron character: %r' % ARROWS.search(v).group(0))
            m = ASCII_PUNCT_IN_RTL.findall(re.sub(r'\{[^}]*\}', '', v))
            if m and l in ('ar', 'ur', 'fa'):
                add('rtl-ascii-punct', u, l, 'ASCII punctuation %s in %s text (expected ؟ ، ؛)' % (' '.join(sorted(set(m))), l))
            if re.search(r'^[\s]*[:.…!?()\[\]]|\.\.\.$|^\.\.\.', v):
                add('rtl-edge-punct', u, l, 'leading neutral punctuation / ellipsis at edge')
        # ---- length
        if not u.get('no_en_compare') and en and 0 < len(en) < 25 and u['source'] not in ('facts.facts', 'facts.miracles', 'facts.prophecies', 'dua_entries'):
            ratio = len(v) / float(len(en))
            if l == 'zh':
                ratio = (len(v) * 1.8) / float(len(en))
            if ratio > 1.6 and len(v) - len(en) >= 6:
                add('length', u, l, 'ratio %.2f (%d vs %d chars)' % (len(v) / float(len(en)), len(v), len(en)))

# ---------------- consistency: same English source rendered differently across sources
by_en = defaultdict(lambda: defaultdict(lambda: defaultdict(list)))
for u in units:
    en = u.get('en')
    if not en or u.get('no_en_compare') or u['source'] in ('pack.phrases',):
        continue
    for l in LANGS:
        if l == 'en' or l not in u['values']:
            continue
        if u['origin'].get(l) in FALLBACKS:
            continue
        by_en[en.strip().lower()][l][u['values'][l]].append('%s:%s' % (u['source'], u['key'] if u['key'] != en else '(phrase)'))
incons = []
for en, per in by_en.items():
    for l, vals in per.items():
        if len(vals) > 1:
            incons.append({'en': en, 'lang': l, 'variants': {k: v for k, v in vals.items()}})

# same key value duplicated among different keys (identical translation where EN differs)
same_tr = []
app_units = [u for u in units if u['source'] == 'app_strings']
for l in LANGS:
    if l == 'en':
        continue
    m = defaultdict(set)
    for u in app_units:
        if u['origin'][l] in FALLBACKS:
            continue
        m[u['values'][l]].add((u['key'], u['en']))
    for val, ks in m.items():
        ens = set(e for _, e in ks)
        if len(ens) > 1 and len(val) > 2:
            same_tr.append({'lang': l, 'value': val, 'keys': sorted(ks)})

out = lambda n: os.path.join(OUT, 'work', n)
with io.open(out('issues.json'), 'w', encoding='utf-8') as f:
    json.dump(issues, f, ensure_ascii=False, indent=0)
with io.open(out('inconsistent.json'), 'w', encoding='utf-8') as f:
    json.dump({'same_en_different_translation': incons, 'different_en_same_translation': same_tr}, f, ensure_ascii=False, indent=1)
with io.open(os.path.join(OUT, 'string-inventory.json'), 'w', encoding='utf-8') as f:
    json.dump({'generated_by': 'qa-crawl/translations/scripts/checks.py', 'languages': LANGS,
               'note': 'value = what the app shows for that language after the fallback chain; present=false means the user sees English (or the raw key) instead. origin explains where the value came from.',
               'units': inventory}, f, ensure_ascii=False, indent=0)
covj = {s: {l: dict(c) for l, c in per.items()} for s, per in cov.items()}
with io.open(out('coverage_table.json'), 'w', encoding='utf-8') as f:
    json.dump(covj, f, ensure_ascii=False, indent=1)

bycheck = defaultdict(list)
for i in issues:
    bycheck[i['check']].append(i)
for c, lst in bycheck.items():
    with io.open(out('issues_%s.txt' % c), 'w', encoding='utf-8') as f:
        f.write('%s: %d\n' % (c, len(lst)))
        f.write('by lang: %s\n' % dict(Counter(i['lang'] for i in lst)))
        f.write('by source: %s\n\n' % dict(Counter(i['source'] for i in lst)))
        for i in lst:
            f.write('[%s] %s | %s | L%s\n   EN: %s\n   %s: %s\n   -> %s\n' % (i['lang'], i['source'], i['key'][:70], i['line'], (i['en'] or '')[:300].replace('\n', '\\n'), i['lang'], (i['value'] or '')[:300].replace('\n', '\\n'), i['detail']))
with io.open(out('summary.txt'), 'w', encoding='utf-8') as f:
    f.write('issues by check:\n')
    for c, lst in sorted(bycheck.items()):
        f.write('  %-26s %5d   %s\n' % (c, len(lst), dict(Counter(i['lang'] for i in lst))))
    f.write('\ncoverage (missing/total) per source per language:\n')
    f.write('%-22s' % 'source' + ''.join('%9s' % l for l in LANGS) + '\n')
    for s in covj:
        f.write('%-22s' % s + ''.join('%9s' % ('%d/%d' % (covj[s].get(l, {}).get('missing', 0), covj[s].get(l, {}).get('total', 0)) if l in covj[s] else '-') for l in LANGS) + '\n')
    f.write('\ninconsistent (same EN, different translation): %d\n' % len(incons))
    f.write('different EN, same translation (app_strings): %d\n' % len(same_tr))
print('issues', len(issues))
