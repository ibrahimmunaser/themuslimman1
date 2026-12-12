import json, sys
R = r'C:\Users\abe\Documents\Websites\Seerah\data\i18n'
for l in 'id ms zh ru sw es de tr hi ur bn fa'.split():
    raw = open(f'{R}/{l}.json', 'rb').read()
    s = raw.decode('utf8')
    d = json.loads(s)
    ok = {}
    for ind in (None, 2):
        for ea in (False, True):
            for eol in ('', '\n'):
                out = json.dumps(d, ensure_ascii=ea, indent=ind) + eol
                if out.encode('utf8') == raw:
                    ok[(ind, ea, eol)] = True
    print(l, raw[:60], ok, b'\r\n' in raw[:2000])
