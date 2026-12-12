import re, sys, json, collections
sys.stdout.reconfigure(encoding='utf8')
ROOT = r'C:\Users\abe\Documents\Websites\Seerah'
APPLY = '--apply' in sys.argv
sys.argv = ['x']
exec(open(ROOT + r'\qa-crawl\scope_scan.py', encoding='utf8').read().split("print('== tables")[0])
stats = collections.Counter()

def fix_text(lang, t):
    L = t.replace('\r', '').split('\n')
    out = []; i = 0
    while i < len(L):
        if not L[i].lstrip().startswith('|'):
            out.append(L[i]); i += 1; continue
        j = i
        while j < len(L) and L[j].lstrip().startswith('|'): j += 1
        blk = L[i:j]
        pr = table_problems(blk)
        if pr:
            n = ncols(blk[0])
            has_sep = len(blk) > 1 and re.match(r'^\s*\|?[\s:\-|]+$', blk[1]) and '-' in blk[1]
            data_rows = blk[2:] if has_sep else blk[1:]
            if data_rows and all(ncols(r) == n for r in data_rows):
                sep = '|' + '|'.join(['---'] * n) + '|'
                blk = [blk[0], sep] + data_rows
                stats[(lang, 'separator_rewritten')] += 1
        out += blk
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
