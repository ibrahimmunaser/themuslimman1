import re, sys, collections
sys.argv = ['x']
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])
extra = {
    'hr_glued': re.compile(r'[^\s\-]-{3,}|-{3,}[^\s\-]'),
    'quote_glued': re.compile(r'[^\n\s>]>\s\S'),
    'num_glued': re.compile(r'[.!?。]\s?\d{1,2}\.\s\*\*'),
    'star_glued': re.compile(r'[^\n\s*]\*\s\S'),
    'fullwidth_hash': re.compile(r'＃'),
    'colon_dash': re.compile(r'\w:-\s'),
    'bold_dash': re.compile(r'\*\*- '),
}
c = collections.Counter(); ex = collections.defaultdict(list)
for l, parts in data.items():
    for pn, f in parts.items():
        for fld, t in f.items():
            if not t:
                continue
            for n, rx in extra.items():
                for m in rx.finditer(t):
                    c[(l, n)] += 1
                    if len(ex[(l, n)]) < 2:
                        ex[(l, n)].append((pn, fld, t[max(0, m.start() - 30):m.end() + 30].replace('\n', '\\n')))
for k, v in sorted(c.items()):
    print(k, v, ex[k][:1])
