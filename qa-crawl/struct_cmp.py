import re, sys, collections
sys.argv = ['x']
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])

def stats(t):
    L = t.replace('\r', '').split('\n')
    return (sum(1 for l in L if re.match(r'#{1,6} ', l)),
            sum(1 for l in L if re.match(r'\s*[-*] ', l)),
            sum(1 for l in L if re.match(r'\s*#', l) and not re.match(r'#{1,6} ', l)))

en = {p: stats(v['briefingText']) for p, v in data['en'].items() if v.get('briefingText')}
for lang in 'id ms zh ru sw es de tr hi ur bn fa'.split():
    hd = bd = bad = 0
    n = 0
    worst = []
    for p, v in data[lang].items():
        t = v.get('briefingText')
        if not t or p not in en: continue
        h, b, x = stats(t)
        eh, eb, _ = en[p]
        hd += abs(h - eh); bd += abs(b - eb); bad += x; n += 1
        worst.append((abs(b - eb) + abs(h - eh), p, (h, eh), (b, eb)))
    worst.sort(reverse=True)
    print(lang, 'parts', n, 'heading diff total', hd, 'bullet diff total', bd, 'bad # lines', bad, worst[:3])
