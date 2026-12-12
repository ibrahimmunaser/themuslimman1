import re, sys
lang, part, sec = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
sys.argv = ['x']
sys.stdout.reconfigure(encoding='utf8')
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])

def section(t, n):
    secs = [[]]
    for l in t.replace('\r', '').split('\n'):
        if re.match(r'#{1,6} ', l): secs.append([])
        secs[-1].append(l)
    return secs[n] if n < len(secs) else []

for name in ('en', lang):
    print('=====', name)
    for l in section(data[name][part]['briefingText'], sec)[:40]:
        print(repr(l[:150]))
