import re, sys, os
sys.argv = ['x']
sys.stdout.reconfigure(encoding='utf8')
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\scope_scan.py', encoding='utf8').read().split("print('== tables")[0])
for lang in os.environ.get('LANGS', 'id').split():
    n = 0
    print('=====', lang)
    for p, v in sorted(data[lang].items()):
        t = v.get('briefingText')
        if not t: continue
        for b in tables(t):
            pr = table_problems(b)
            if pr and n < int(os.environ.get('N', '6')):
                n += 1
                print('part', p, pr)
                for l in b[:3]: print('   ', ncols(l), repr(l[:130]))
