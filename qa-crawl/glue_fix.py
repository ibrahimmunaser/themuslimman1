import json, re, sys, collections
sys.stdout.reconfigure(encoding='utf8')
ROOT = r'C:\Users\abe\Documents\Websites\Seerah'
APPLY = '--apply' in sys.argv
LANGS = 'id ms zh ru sw es de tr hi ur bn fa'.split()
FIELDS = ('briefingText', 'statementOfFactsText', 'studyGuideText')
PUNCT = '.:;!?؟۔।。)\\]”"»’'

stats = collections.Counter()

def fix(lang, text):
    t = text
    # 1. full-width hashes at line start -> ASCII
    def fw(m):
        stats[(lang, 'fullwidth_hash')] += 1
        return '#' * len(m.group(1))
    t = re.sub(r'(?m)^(＃+)', fw, t)
    # 2. heading without a space after the hashes
    def hs(m):
        stats[(lang, 'heading_space')] += 1
        return m.group(1) + ' '
    t = re.sub(r'(?m)^(#{1,6})(?=[^#\s])', hs, t)
    # 3. "- Label:- text": nested bullet whose line break was lost
    def nested(m):
        stats[(lang, 'label_colon_dash')] += 1
        return m.group(1) + '\n  - '
    t = re.sub(r'(?m)^(- [^\n]*?\S:)- (?=\S)', nested, t)
    # 4. bullet glued to the sentence before it
    def glue(m):
        stats[(lang, 'glued_bullet')] += 1
        return '\n- '
    t = re.sub(r'(?<=[' + PUNCT + r'])- (?=\S)', glue, t)
    return t

def bullets(t):
    return sum(1 for l in t.split('\n') if re.match(r'\s*[-*] ', l))

def headings(t):
    return sum(1 for l in t.split('\n') if re.match(r'#{1,6} ', l))

for lang in LANGS:
    path = f'{ROOT}/data/i18n/{lang}.json'
    d = json.load(open(path, encoding='utf8'))
    changed = 0
    for pn, part in d['parts'].items():
        for f in FIELDS:
            v = part.get(f)
            if isinstance(v, str) and v:
                nv = fix(lang, v)
                if nv != v:
                    changed += 1
                    part[f] = nv
    if APPLY:
        out = json.dumps(d, ensure_ascii=False, separators=(',', ':'))
        open(path, 'wb').write(out.encode('utf8'))
    print(lang, 'fields changed', changed, {k[1]: v for k, v in stats.items() if k[0] == lang})
