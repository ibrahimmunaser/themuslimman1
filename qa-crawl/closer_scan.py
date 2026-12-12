import json, re, sys, unicodedata
APPLY = '--apply' in sys.argv
LANGS = 'id ms zh ru sw es de tr hi ur bn fa'.split()
FIELDS = ('briefingText', 'statementOfFactsText', 'studyGuideText')

def punct(c):
    return unicodedata.category(c).startswith('P') or unicodedata.category(c).startswith('S')

# a bold pair **...** on a line; flag closers preceded by punctuation and followed by a non-space, non-punct char
PAIR = re.compile(r'\*\*(?!\*)(.+?)(?<!\*)\*\*')

def fix_line(line):
    changed = [False]
    def rep(m):
        inner = m.group(1)
        end = m.end()
        nxt = line[end] if end < len(line) else ''
        if inner and punct(inner[-1]) and nxt and not nxt.isspace() and not punct(nxt):
            # move trailing punctuation outside the bold
            k = len(inner)
            while k > 0 and inner[k - 1] in '：:，,；;':
                k -= 1
            if k == 0:
                return m.group(0)
            changed[0] = True
            return '**' + inner[:k] + '**' + inner[k:]
        return m.group(0)
    new = PAIR.sub(rep, line)
    return new, changed[0]

total = 0
for lang in LANGS:
    path = f'data/i18n/{lang}.json'
    raw = open(path, encoding='utf8', newline='').read()
    data = json.loads(raw)
    n = 0
    shown = 0
    for pn, v in data['parts'].items():
        for f in FIELDS:
            t = (v or {}).get(f)
            if not t:
                continue
            lines = t.split('\n')
            out = []
            for l in lines:
                nl, ch = fix_line(l)
                if ch:
                    n += 1
                    if shown < 2:
                        print(lang, pn, repr(l[:70]), '->', repr(nl[:70]))
                        shown += 1
                out.append(nl)
            if APPLY:
                v[f] = '\n'.join(out)
    total += n
    print(lang, 'closers glued:', n)
    if APPLY and n:
        open(path, 'w', encoding='utf8', newline='').write(json.dumps(data, ensure_ascii=False, separators=(',', ':')))
print('total', total, 'APPLIED' if APPLY else 'dry run')

