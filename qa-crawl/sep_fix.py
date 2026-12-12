import json, sys, re, glob, os
sys.stdout.reconfigure(encoding='utf8')
root = r'C:\Users\abe\Documents\Websites\Seerah\data\i18n'
apply = '--apply' in sys.argv

def ncols(h):
    return len(h.strip().strip('|').split('|'))

for f in sorted(glob.glob(root + r'\*.json')):
    lang = os.path.basename(f)[:-5]
    d = json.load(open(f, encoding='utf8'))
    dirty = False
    for pn, p in d['parts'].items():
        for fld in ['briefingText', 'statementOfFactsText', 'studyGuideText']:
            t = p.get(fld)
            if not t:
                continue
            L = t.split('\n')
            out = []
            ch = False
            for i, ln in enumerate(L):
                hdr = out[-1] if out else ''
                if hdr.startswith('|') and not hdr.lstrip('|').lstrip().startswith('-'):
                    # glued separator + first row
                    m = re.match(r'^\|[\s:|-]+\|\|(.*)$', ln)
                    if m:
                        n = ncols(hdr)
                        out.append('|' + '|'.join(['---'] * n) + '|')
                        out.append('|' + m.group(1))
                        print(lang, pn, fld, 'glued sep+row, cols', n)
                        ch = True
                        continue
                    m = re.match(r'^>>\s*-{5,}[\s:-]*\.?\s*$', ln)
                    if m:
                        n = ncols(hdr)
                        out.append('|' + '|'.join(['---'] * n) + '|')
                        print(lang, pn, fld, '>> separator, cols', n)
                        ch = True
                        continue
                out.append(ln)
            if ch and apply:
                p[fld] = '\n'.join(out)
                dirty = True
    if dirty:
        json.dump(d, open(f, 'w', encoding='utf8', newline=''), ensure_ascii=False, separators=(',', ':'))
