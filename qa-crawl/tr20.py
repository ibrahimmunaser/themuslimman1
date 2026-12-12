import re, sys
sys.argv = ['x']
sys.stdout.reconfigure(encoding='utf8')
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])
for name in ('en', 'tr'):
    t = data[name][20]['briefingText']
    L = t.replace('\r', '').split('\n')
    print('=====', name, len(t), 'chars', len([l for l in L if l.strip()]), 'nonblank lines')
    for l in L:
        if re.match(r'#{1,6} ', l): print('  ', l[:90])
# first bullet list lines
t = data['tr'][20]['briefingText']
L = [l for l in t.split('\n') if l.strip()]
print('--- tr 20 lines 0-40')
for l in L[:45]: print(repr(l[:110]))
print('--- en 20 lines 0-40')
for l in [l for l in data['en'][20]['briefingText'].split('\n') if l.strip()][:45]: print(repr(l[:110]))
