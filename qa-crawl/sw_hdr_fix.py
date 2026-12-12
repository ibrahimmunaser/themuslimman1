import json, sys, re
sys.stdout.reconfigure(encoding='utf8')
f = r'C:\Users\abe\Documents\Websites\Seerah\data\i18n\sw.json'
d = json.load(open(f, encoding='utf8'))
apply = '--apply' in sys.argv
sepre = re.compile(r'^\|[\s:|-]+\|\s*$')
for pn, p in d['parts'].items():
    for fld in ['briefingText', 'statementOfFactsText', 'studyGuideText']:
        t = p.get(fld)
        if not t:
            continue
        L = t.split('\n')
        out = []
        i = 0
        ch = False
        while i < len(L):
            # header, junk(>>), row, sep   -> header, sep, row
            if (i + 3 < len(L) and L[i].startswith('|') and not sepre.match(L[i])
                    and L[i + 1].strip() in ('>>', '>', '') and L[i + 2].startswith('|') and sepre.match(L[i + 3])
                    and L[i + 1].strip() == '>>'):
                print('sw', pn, fld, 'line', i, repr(L[i][:50]), '|', repr(L[i + 2][:50]), '|', L[i + 3])
                out += [L[i], L[i + 3], L[i + 2]]
                i += 4
                ch = True
                continue
            out.append(L[i])
            i += 1
        if ch and apply:
            p[fld] = '\n'.join(out)
if apply:
    json.dump(d, open(f, 'w', encoding='utf8', newline=''), ensure_ascii=False, separators=(',', ':'))
