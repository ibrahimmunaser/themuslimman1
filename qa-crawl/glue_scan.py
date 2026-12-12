import json, re, sys, collections
ROOT = r'C:\Users\abe\Documents\Websites\Seerah'
sys.stdout.reconfigure(encoding='utf8')

def load_ts(path):
    s = open(path, encoding='utf8').read()
    out = {}
    for m in re.finditer(r'^  (\d+): \{', s, re.M):
        out[int(m.group(1))] = m.start()
    res = {}
    keys = sorted(out)
    for i, k in enumerate(keys):
        end = out[keys[i + 1]] if i + 1 < len(keys) else len(s)
        blk = s[out[k]:end]
        d = {}
        for f in ('briefingText', 'statementOfFactsText'):
            mm = re.search(f + r': ("(?:[^"\\]|\\.)*")', blk)
            if mm:
                d[f] = json.loads(mm.group(1))
            else:
                mm = re.search(f + r': `((?:[^`\\]|\\.)*)`', blk)
                if mm:
                    d[f] = re.sub(r'\\(.)', r'\1', mm.group(1))
        res[k] = d
    return res

def load_pack(lang):
    d = json.load(open(f'{ROOT}/data/i18n/{lang}.json', encoding='utf8'))['parts']
    return {int(k): {f: v.get(f) for f in ('briefingText', 'statementOfFactsText', 'studyGuideText')} for k, v in d.items()}

data = {
    'en': load_ts(f'{ROOT}/lib/part-content-data.ts'),
    'ar': load_ts(f'{ROOT}/lib/part-content-data-ar.ts'),
    'fr': load_ts(f'{ROOT}/lib/part-content-data-fr.ts'),
}
for l in 'id ms zh ru sw es de tr hi ur bn fa'.split():
    data[l] = load_pack(l)

PATS = {
    'hash_nospace': re.compile(r'(?m)^[ \t]*#{1,6}(?=[^#\s])'),
    'hash_midline': re.compile(r'(?m)^(?!\s*#).*?\S[ \t]*(#{2,6})[ \t]'),
    'hash_glued_prev': re.compile(r'[^\s#]#{2,6}\s?\S'),
    'dot_dash': re.compile(r'[.:;!?؟。)\]”"»]-\s'),
    'dot_dash_nospace': re.compile(r'[.:;!?؟。)\]”"»]-(?=\S)'),
    'dot_star_bullet': re.compile(r'[.:;!?؟。)\]”"»]\*\s(?=\S)'),
    'dash_after_word_bullet': re.compile(r'(?m)\S[ \t]+-[ \t]+\*\*'),
}
show = sys.argv[1] if len(sys.argv) > 1 else None
tot = collections.Counter()
examples = collections.defaultdict(list)
for lang, parts in data.items():
    for pn, fields in sorted(parts.items()):
        for f, txt in fields.items():
            if not txt:
                continue
            for name, rx in PATS.items():
                for m in rx.finditer(txt):
                    tot[(lang, name)] += 1
                    if len(examples[(lang, name)]) < 4:
                        a = max(0, m.start() - 40); b = min(len(txt), m.end() + 40)
                        examples[(lang, name)].append((pn, f, txt[a:b].replace('\n', '\\n').replace('\r', '')))
print('lang  ' + '  '.join(PATS))
for lang in data:
    print(lang.ljust(4), [tot[(lang, n)] for n in PATS])
if show:
    for (lang, name), ex in examples.items():
        if show in (lang, name, 'all'):
            print('==', lang, name, tot[(lang, name)])
            for e in ex:
                print('   ', e)
