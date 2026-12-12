import re, sys, json, collections
sys.stdout.reconfigure(encoding='utf8')
ROOT = r'C:\Users\abe\Documents\Websites\Seerah'
APPLY = '--apply' in sys.argv
sys.argv = ['x']
exec(open(ROOT + r'\qa-crawl\scope_scan.py', encoding='utf8').read().split("print('== tables")[0])
stats = collections.Counter()
unresolved = collections.defaultdict(list)
SEPCELL = re.compile(r'^:?-{2,}:?$')

def en_shape(blk):
    n = ncols(blk[0])
    rows = [r for r in blk if not SEP.match(r)]
    return n, len(rows)

def rebuild(tblk, eblk):
    n, nrows = en_shape(eblk)
    flat = ''.join(tblk)
    toks = [c.strip() for c in flat.split('|')]
    toks = [c for c in toks if c and not SEPCELL.match(c)]
    if len(toks) != n * nrows:
        return None
    rows = [toks[i * n:(i + 1) * n] for i in range(nrows)]
    out = ['| ' + ' | '.join(rows[0]) + ' |', '|' + '|'.join(['---'] * n) + '|']
    out += ['| ' + ' | '.join(r) + ' |' for r in rows[1:]]
    return out

def fix_part(lang, p, tt, et):
    EB = tables(et)
    L = tt.replace('\r', '').split('\n')
    # locate T blocks
    spans = []; i = 0
    while i < len(L):
        if L[i].lstrip().startswith('|'):
            j = i
            while j < len(L) and L[j].lstrip().startswith('|'): j += 1
            spans.append((i, j)); i = j
        else: i += 1
    bad = [k for k, (a, b) in enumerate(spans) if table_problems(L[a:b])]
    if not bad: return tt
    if len(spans) != len(EB):
        stats[(lang, 'block_count_differs')] += len(bad)
        unresolved[lang].append((p, 'block count', len(spans), len(EB)))
        return tt
    for k in sorted(bad, reverse=True):
        a, b = spans[k]
        new = rebuild(L[a:b], EB[k])
        if new is None or table_problems(new):
            stats[(lang, 'cell_count_differs')] += 1
            unresolved[lang].append((p, 'cells', k))
            continue
        L[a:b] = new
        stats[(lang, 'rebuilt')] += 1
    return '\n'.join(L)

for lang in LANGS:
    path = f'{ROOT}/data/i18n/{lang}.json'
    d = json.load(open(path, encoding='utf8'))
    for p, part in d['parts'].items():
        v = part.get('briefingText'); et = data['en'].get(int(p), {}).get('briefingText')
        if v and et:
            nv = fix_part(lang, int(p), v, et)
            if nv != v: part['briefingText'] = nv
    if APPLY:
        open(path, 'wb').write(json.dumps(d, ensure_ascii=False, separators=(',', ':')).encode('utf8'))
    print(lang, {k[1]: v for k, v in stats.items() if k[0] == lang}, unresolved[lang][:4])
