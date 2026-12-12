import re, sys, os
sys.argv = ['x']
sys.stdout.reconfigure(encoding='utf8')
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])
rx = re.compile(r'(?<=[^\s\-|*#>])- (?=\S)')
which = os.environ.get('LANGS', 'zh hi bn ur fa').split()
for lang in which:
    print('=====', lang)
    for pn, f in sorted(data[lang].items()):
        for fld, t in f.items():
            if not t: continue
            for m in rx.finditer(t):
                s = t.rfind('\n', 0, m.start()) + 1
                e = t.find('\n', m.end()); e = len(t) if e < 0 else e
                line = t[s:e]
                inbullet = bool(re.match(r'\s*([-*]|\d+\.) ', line))
                nxt = t[m.end():m.end() + 1]
                print(pn, 'B' if inbullet else 'p', 'U' if nxt.isupper() else '-', repr(t[max(0, m.start() - 30):m.end() + 30]))
