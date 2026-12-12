import json
p = r'C:\Users\abe\Documents\Websites\Seerah\data\i18n\tr.json'
d = json.load(open(p, encoding='utf8'))
t = d['parts']['12']['briefingText']
assert t.count('engellendi.-Sonrası:') == 1
d['parts']['12']['briefingText'] = t.replace('engellendi.-Sonrası:', 'engellendi.\n- Sonrası:')
open(p, 'wb').write(json.dumps(d, ensure_ascii=False, separators=(',', ':')).encode('utf8'))
print('ok')
