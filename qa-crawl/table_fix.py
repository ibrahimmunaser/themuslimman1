import re, sys, json, collections
sys.stdout.reconfigure(encoding='utf8')
ROOT = r'C:\Users\abe\Documents\Websites\Seerah'
APPLY = '--apply' in sys.argv
sys.argv = ['x']
exec(open(ROOT + r'\qa-crawl\scope_scan.py', encoding='utf8').read().split("print('== tables")[0])
stats = collections.Counter()

def cells(l):
    s = l.strip()
    if s.startswith('|'): s = s[1:]
    if s.endswith('|'): s = s[:-1]
    return s.split('|')

def fix_text(lang, t):
    L = t.replace('\r', '').split('\n')
    out = []; i = 0
    while i < len(L):
        if not L[i].lstrip().startswith('|'):
            out.append(L[i]); i += 1; continue
        j = i
        while j < len(L) and L[j].lstrip().startswith('|'): j += 1
        blk = L[i:j]
        n = len(cells(blk[0]))
        new = []
        for k, row in enumerate(blk):
            c = cells(row)
            # two rows glued with "||"
            if len(c) == 2 * n + 1 and c[n].strip() == '' and not SEP.match(row):
                a = '|' + '|'.join(c[:n]) + '|'
                b = '|' + '|'.join(c[n + 1:]) + '|'
                new += [a, b]; stats[(lang, 'glued_rows')] += 1
            else:
                new.append(row)
        out += new
        i = j
    return '\n'.join(out)

for lang in LANGS:
    path = f'{ROOT}/data/i18n/{lang}.json'
    d = json.load(open(path, encoding='utf8'))
    for p, part in d['parts'].items():
        v = part.get('briefingText')
        if v:
            nv = fix_text(lang, v)
            if nv != v: part['briefingText'] = nv
    if APPLY:
        open(path, 'wb').write(json.dumps(d, ensure_ascii=False, separators=(',', ':')).encode('utf8'))
    print(lang, {k[1]: v for k, v in stats.items() if k[0] == lang})
