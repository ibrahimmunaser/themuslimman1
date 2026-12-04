import json, io, os
APP = r'C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app'
out = io.open(os.path.join(os.path.dirname(__file__), '..', 'work', 'peek_facts.txt'), 'w', encoding='utf-8')
def show(p, depth=0):
    d = json.load(io.open(os.path.join(APP, p), encoding='utf-8'))
    out.write('== %s %s\n' % (p, type(d).__name__))
    def walk(x, ind, lim=3):
        if isinstance(x, dict):
            for i, (k, v) in enumerate(x.items()):
                if i >= lim: out.write(' '*ind + '... (%d keys)\n' % len(x)); break
                out.write(' '*ind + repr(k)[:120] + ': ' + type(v).__name__ + (' len=%d' % len(v) if hasattr(v, '__len__') else '') + '\n')
                if isinstance(v, (dict, list)): walk(v, ind+2, lim)
                else: out.write(' '*(ind+2) + repr(v)[:200] + '\n')
        elif isinstance(x, list):
            for i, v in enumerate(x[:2]):
                out.write(' '*ind + '[%d] %s\n' % (i, type(v).__name__))
                if isinstance(v, (dict, list)): walk(v, ind+2, 8)
                else: out.write(' '*(ind+2) + repr(v)[:200] + '\n')
    walk(d, 2, 6)
for p in ['assets/facts/facts.json','assets/facts/facts-ar.json','assets/facts/miracles.json','assets/facts/miracles-ar.json','assets/facts/prophecies.json','assets/facts/i18n/id.json','assets/i18n/id.json','assets/i18n/fr.json']:
    show(p)
out.close()
