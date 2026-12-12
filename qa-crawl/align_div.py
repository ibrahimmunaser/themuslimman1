import re, sys, os
lang = sys.argv[1]; limit = int(sys.argv[2]) if len(sys.argv) > 2 else 8
sys.argv = ['x']
sys.stdout.reconfigure(encoding='utf8')
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])
LI = re.compile(r'^(\s*)([-*]|\d+\.)\s+')
def nb(t): return [l for l in t.replace('\r', '').split('\n') if l.strip()]
def sig(l):
    if l.startswith('#'): return 'H' + str(len(l) - len(l.lstrip('#')))
    if l.lstrip().startswith('|'): return 'T'
    if l.lstrip().startswith('>'): return 'Q'
    if l.strip().startswith('---'): return 'R'
    m = LI.match(l)
    if m: return 'L' + str(len(m.group(1)) // 2)
    return 'P'
n = 0
for p, e in sorted(data['en'].items()):
    et = e.get('briefingText'); tt = data[lang][p].get('briefingText')
    if not et or not tt: continue
    E = nb(et); T = nb(tt)
    if len(E) == len(T): continue
    i = 0
    while i < min(len(E), len(T)) and sig(E[i]) == sig(T[i]): i += 1
    # resync window
    print(f'--- part {p}: E={len(E)} T={len(T)} diverge at {i}')
    for k in range(max(0, i - 1), min(i + 3, len(E))):
        print('  E', sig(E[k]), repr(E[k][:90]))
    for k in range(max(0, i - 1), min(i + 3, len(T))):
        print('  T', sig(T[k]), repr(T[k][:90]))
    n += 1
    if n >= limit: break
