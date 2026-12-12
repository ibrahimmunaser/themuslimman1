import json, sys
sys.stdout.reconfigure(encoding='utf8')
lang, part, field, a, b = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5])
t = json.load(open(rf'C:\Users\abe\Documents\Websites\Seerah\data\i18n\{lang}.json', encoding='utf8'))['parts'][part][field]
for i, l in enumerate(t.split('\n')[a:b], a):
    print(i, repr(l))
