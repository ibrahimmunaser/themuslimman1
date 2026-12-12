import json, sys
sys.stdout.reconfigure(encoding='utf8')
lang, part, field = sys.argv[1], sys.argv[2], sys.argv[3]
t = json.load(open(rf'C:\Users\abe\Documents\Websites\Seerah\data\i18n\{lang}.json', encoding='utf8'))['parts'][part][field]
for i, ln in enumerate(t.split('\n')):
    if ln.startswith('|') and '||' in ln:
        rows = ln.split('||')
        print('line', i, 'rows', len(rows))
        for r in rows:
            c = r.strip('|').split('|')
            print(len(c), [x.strip()[:40] for x in c])
