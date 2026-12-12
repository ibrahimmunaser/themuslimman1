import re, sys, collections
sys.argv = ['x']
sys.stdout.reconfigure(encoding='utf8')
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])
PATS = {
    'letter_dash_space': re.compile(r'(?<=[^\s\-|*#>])- (?=\S)'),
    'alt_bullet_start': re.compile(r'(?m)^[ \t]*[–—•·‐−▪●◦] '),
    'star_inline': re.compile(r'(?<=[^\s*|])\*\s(?=[^\s*])'),
    'num_glued': re.compile(r'(?<=[^\s\d.\-–])(\d{1,2})\.\s(?=\S)(?<=\D\d\.\s)'),
}
cnt = collections.Counter(); ex = collections.defaultdict(list)
for lang, parts in data.items():
    if lang == 'en': continue
    for pn, f in sorted(parts.items()):
        for fld, t in f.items():
            if not t: continue
            for n, rx in PATS.items():
                if n == 'num_glued': continue
                for m in rx.finditer(t):
                    cnt[(lang, n)] += 1
                    if len(ex[(lang, n)]) < 3:
                        ex[(lang, n)].append((pn, fld[:5], t[max(0, m.start() - 35):m.end() + 35].replace('\n', '\\n')))
for k in sorted(cnt):
    print(k, cnt[k], ex[k][:2])
