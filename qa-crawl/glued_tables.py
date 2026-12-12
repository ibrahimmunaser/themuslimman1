import json, re, sys, glob, os
sys.stdout.reconfigure(encoding='utf8')
root = r'C:\Users\abe\Documents\Websites\Seerah\data\i18n'
apply = '--apply' in sys.argv
FIELDS = ['briefingText', 'statementOfFactsText', 'studyGuideText']

def split_stream(cells_lines):
    pass

def try_split(line, n_hint=None):
    """line is one text line beginning with | ; return list of row strings or None."""
    if not line.startswith('|'):
        return None
    cells = line.split('|')
    if cells[0] != '':
        return None
    if cells[-1] == '':
        cells = cells[1:-1]
    else:
        cells = cells[1:]
        return None  # no trailing pipe => not a clean glue
    total = len(cells)
    # find N such that total = R*N + (R-1) with boundary cells empty
    cands = []
    for n in range(2, 13):
        if (total + 1) % (n + 1) == 0:
            r = (total + 1) // (n + 1)
            if r < 2:
                continue
            ok = all(cells[k * (n + 1) + n].strip() == '' for k in range(r - 1))
            if ok:
                cands.append((n, r))
    if n_hint:
        cands = [c for c in cands if c[0] == n_hint]
    if len(cands) != 1:
        return ('AMBIG', cands) if cands else None
    n, r = cands[0]
    rows = []
    for k in range(r):
        seg = cells[k * (n + 1): k * (n + 1) + n]
        rows.append('|' + '|'.join(seg) + '|')
    return rows

def table_runs(lines):
    i = 0
    while i < len(lines):
        if lines[i].startswith('|'):
            j = i
            while j < len(lines) and lines[j].startswith('|'):
                j += 1
            yield i, j
            i = j
        else:
            i += 1

def fix_text(t):
    lines = t.split('\n')
    out = []
    changed = False
    msgs = []
    for ln in lines:
        if ln.startswith('|') and '||' in ln:
            res = try_split(ln)
            if isinstance(res, list):
                out.extend(res)
                changed = True
                continue
            else:
                msgs.append(('unsplit', ln[:80], res))
        out.append(ln)
    return '\n'.join(out), changed, msgs

tot = 0
for f in sorted(glob.glob(root + r'\*.json')):
    lang = os.path.basename(f)[:-5]
    d = json.load(open(f, encoding='utf8'))
    ch = False
    for pn, p in d['parts'].items():
        for fld in FIELDS:
            t = p.get(fld)
            if not t:
                continue
            new, c, msgs = fix_text(t)
            if c or msgs:
                tot += 1
                print(lang, pn, fld, 'split' if c else '', msgs[:2])
            if c and apply:
                p[fld] = new
                ch = True
    if ch and apply:
        json.dump(d, open(f, 'w', encoding='utf8', newline=''), ensure_ascii=False, separators=(',', ':'))
print('fields touched', tot)
