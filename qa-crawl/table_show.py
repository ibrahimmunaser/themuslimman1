import re, sys
lang = sys.argv[1]; want = int(sys.argv[2]); idx = int(sys.argv[3]) if len(sys.argv) > 3 else 0
sys.argv = ['x']
sys.stdout.reconfigure(encoding='utf8')
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\scope_scan.py', encoding='utf8').read().split("print('== tables")[0])
for name in ('en', lang):
    t = data[name][want]['briefingText']
    tb = tables(t)
    print('=====', name, 'tables in part:', len(tb))
    b = tb[idx] if idx < len(tb) else []
    for l in b[:12]:
        print(ncols(l), repr(l[:170]))
