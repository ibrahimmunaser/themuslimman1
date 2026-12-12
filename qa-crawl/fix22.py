import json, sys
sys.stdout.reconfigure(encoding='utf8')
root = r'C:\Users\abe\Documents\Websites\Seerah\data\i18n'

def fix(lang, part, cell_fix):
    f = f'{root}\\{lang}.json'
    d = json.load(open(f, encoding='utf8'))
    p = d['parts'][part]
    t = p['briefingText']
    out = []
    for ln in t.split('\n'):
        if ln.startswith('|') and '||' in ln:
            for r in ln.split('||'):
                r = r.strip('|')
                cells = r.split('|')
                if len(cells) == 3:
                    cells = cell_fix(cells)
                    assert len(cells) == 4, cells
                out.append('|' + '|'.join(cells) + '|')
        else:
            out.append(ln)
    p['briefingText'] = '\n'.join(out)
    json.dump(d, open(f, 'w', encoding='utf8', newline=''), ensure_ascii=False, separators=(',', ':'))

def zh_fix(c):
    a = c[0]
    i = a.index('家族') + 2
    return [a[:i].strip() + ' ', a[i:].strip() + ' ', c[1], c[2]]

def ur_fix(c):
    b = c[1]
    key = 'امیہ بن خلف کا غلام'
    assert b.strip().startswith(key)
    return [c[0], key + ' ', b.strip()[len(key):].strip(), c[2]]

if '--apply' in sys.argv:
    fix('zh', '22', zh_fix)
    fix('ur', '22', ur_fix)
    print('applied')
