import json, glob, sys, subprocess
sys.stdout.reconfigure(encoding='utf8')
R = r'C:\Users\abe\Documents\Websites\Seerah'
open(R + r'\qa-crawl\_all_en.mjs', 'w').write(
    'import { PART_CONTENT } from "file:///C:/Users/abe/Documents/Websites/Seerah/lib/part-content-data.ts";'
    'process.stdout.write(JSON.stringify(Object.fromEntries(Object.entries(PART_CONTENT).map(([k,v])=>[k,v.briefingText]))));')
en = json.loads(subprocess.run(['node', '--experimental-strip-types', R + r'\qa-crawl\_all_en.mjs'], capture_output=True, cwd=R).stdout.decode('utf8'))

def pre(t):
    n = 0
    for l in t.split('\n'):
        if l.startswith('## '):
            break
        if l.strip() and not l.startswith('#'):
            n += 1
    return n

for f in sorted(glob.glob(R + r'\data\i18n\*.json')):
    d = json.load(open(f, encoding='utf8'))['parts']
    bad = [(pn, pre(en[pn]), pre(p['briefingText'])) for pn, p in d.items()
           if pn in en and en[pn] and p.get('briefingText') and pre(en[pn]) != pre(p['briefingText'])]
    print(f[-7:-5], bad)
