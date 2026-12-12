import re, sys, collections
sys.argv = ['x']
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])

def cols(line):
    s = line.strip()
    if s.startswith('|'): s = s[1:]
    if s.endswith('|'): s = s[:-1]
    return len(s.split('|'))

bad = collections.defaultdict(list)
for lang, parts in data.items():
    for pn, f in parts.items():
        for fld, t in f.items():
            if not t: continue
            lines = t.replace('\r', '').split('\n')
            i = 0
            while i < len(lines):
                if lines[i].lstrip().startswith('|'):
                    j = i
                    while j < len(lines) and lines[j].lstrip().startswith('|'): j += 1
                    blk = lines[i:j]
                    n = cols(blk[0])
                    probs = []
                    if len(blk) < 2 or not re.match(r'^\s*\|?[\s:\-|]+$', blk[1]) or cols(blk[1]) != n:
                        probs.append('sep')
                    for r in blk[2:]:
                        if cols(r) != n: probs.append('row')
                    if '||' in ''.join(blk): probs.append('dblpipe')
                    if probs:
                        bad[lang].append((pn, fld, sorted(set(probs))))
                    i = j
                else:
                    i += 1
for lang in data:
    print(lang, len(bad[lang]), bad[lang][:12])
