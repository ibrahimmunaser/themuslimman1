import re, sys, collections
sys.argv = ['x']
sys.stdout.reconfigure(encoding='utf8')
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])
LI = re.compile(r'^(\s*)([-*]|\d+\.)\s+(.*)$')

def nb(t):
    return [l for l in t.replace('\r', '').split('\n') if l.strip()]

print('lang  equal_count  need>0  need<0   lines_that_would_change(equal parts)')
for lang in 'id ms zh ru sw es de tr hi ur bn fa'.split():
    eq = pos = neg = 0; chg = 0; tot = 0
    needs = []
    for p, e in data['en'].items():
        et = e.get('briefingText'); tt = data[lang][p].get('briefingText')
        if not et or not tt: continue
        E = nb(et); T = nb(tt)
        d = len(E) - len(T)
        if d == 0:
            eq += 1
            for a, b in zip(E, T):
                ma = LI.match(a); mb = LI.match(b)
                if ma:
                    exp = ma.group(1) + ma.group(2) + ' '
                    got = (mb.group(1) + mb.group(2) + ' ') if mb else ''
                    tot += 1
                    if exp != got: chg += 1
        elif d > 0: pos += 1; needs.append(d)
        else: neg += 1
    print(lang, eq, pos, neg, f'{chg}/{tot}', 'median need', sorted(needs)[len(needs)//2] if needs else 0)
