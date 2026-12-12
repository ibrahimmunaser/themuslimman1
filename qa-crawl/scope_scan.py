import re, sys, collections
sys.argv = ['x']
sys.stdout.reconfigure(encoding='utf8')
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])
LANGS = 'id ms zh ru sw es de tr hi ur bn fa'.split()

def lines(t): return t.replace('\r', '').split('\n')

def tables(t):
    L = lines(t); out = []; i = 0
    while i < len(L):
        if L[i].lstrip().startswith('|'):
            j = i
            while j < len(L) and L[j].lstrip().startswith('|'): j += 1
            out.append(L[i:j]); i = j
        else: i += 1
    return out

def ncols(l):
    s = l.strip()
    if s.startswith('|'): s = s[1:]
    if s.endswith('|'): s = s[:-1]
    return len(s.split('|'))

SEP = re.compile(r'^\s*\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?\s*$')

def table_problems(blk):
    probs = []
    if len(blk) < 2 or not SEP.match(blk[1]): probs.append('no_separator')
    else:
        n = ncols(blk[0])
        if ncols(blk[1]) != n: probs.append('sep_cols')
    n = ncols(blk[0])
    if any(ncols(r) != n for r in blk[2:] if not SEP.match(r)): probs.append('row_cols')
    return probs

print('== tables with a problem (en has', sum(len([1 for b in tables(v["briefingText"]) if table_problems(b)]) for v in data['en'].values() if v.get('briefingText')), 'of', sum(len(tables(v["briefingText"])) for v in data['en'].values() if v.get('briefingText')), ')')
ex_tab = {}
for lang in LANGS:
    tot = bad = 0; kinds = collections.Counter(); parts = set()
    for p, v in data[lang].items():
        t = v.get('briefingText')
        if not t: continue
        for b in tables(t):
            tot += 1
            pr = table_problems(b)
            if pr:
                bad += 1; parts.add(p)
                for k in pr: kinds[k] += 1
                ex_tab.setdefault(lang, (p, b[:3]))
    print(lang, f'{bad}/{tot} tables', dict(kinds), 'parts', len(parts))

print('\n== overlong heading lines (heading glued to its paragraph)')
for lang in LANGS + ['en', 'ar', 'fr']:
    n = 0; ex = None; parts = set()
    for p, v in data[lang].items():
        t = v.get('briefingText')
        if not t: continue
        for l in lines(t):
            if re.match(r'#{1,6} ', l) and len(l) > 140:
                n += 1; parts.add(p); ex = ex or (p, l[:60] + ' ... ' + l[100:150])
    print(lang, n, 'in', len(parts), 'parts', ex)

print('\n== blockquote markers lost (aligned lines: English ">" line without ">" in translation)')
def nb(t): return [l for l in lines(t) if l.strip()]
for lang in LANGS:
    lost = tot = 0; parts = set()
    for p, e in data['en'].items():
        et = e.get('briefingText'); tt = data[lang][p].get('briefingText')
        if not et or not tt: continue
        E = nb(et); T = nb(tt)
        if len(E) != len(T): continue
        for a, b in zip(E, T):
            if a.lstrip().startswith('>'):
                tot += 1
                if not b.lstrip().startswith('>'): lost += 1; parts.add(p)
    print(lang, f'{lost}/{tot}', 'parts', len(parts))

print('\n== untranslated English paragraphs (>=70% ASCII letters, 8+ words, in non-Latin languages / id-ms-es-de-tr-sw by stopwords)')
STOP = re.compile(r'\b(the|and|of|was|were|his|that|with)\b', re.I)
for lang in LANGS:
    n = 0; parts = set(); ex = None
    for p, v in data[lang].items():
        t = v.get('briefingText')
        if not t: continue
        for l in lines(t):
            if l.lstrip().startswith(('|', '#')) or len(l) < 60: continue
            if len(STOP.findall(l)) >= 4:
                n += 1; parts.add(p); ex = ex or (p, l[:90])
    print(lang, n, 'lines in', len(parts), 'parts', ex)
