import json, sys
lang, part, field, ln = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
t = json.load(open(rf'C:\Users\abe\Documents\Websites\Seerah\data\i18n\{lang}.json', encoding='utf8'))['parts'][part][field]
L = t.split('\n')
sys.stdout.reconfigure(encoding='utf8')
print(len(L[ln]))
print(L[ln])
