import json, re, sys, collections
sys.argv = ['x']
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])
APPLY = '--apply' in sys.argv_orig if 'sys.argv_orig' in globals() else False
import os
APPLY = os.environ.get('APPLY') == '1'
LANGS = 'id ms zh ru sw es de tr hi ur bn fa'.split()
FIELDS = ('briefingText', 'statementOfFactsText', 'studyGuideText')

def positions(line):
    return [m.start() for m in re.finditer(r'\*\*', line)]

def is_bad(line):
    pos = positions(line)
    if len(pos) % 2: return 'odd'
    for k, p in enumerate(pos):
        if k % 2 == 0 and line[p + 2:p + 3].isspace(): return 'open_space'
        if k % 2 == 1 and p > 0 and line[p - 1].isspace(): return 'close_space'
    return None

def fix_even(line):
    parts = line.split('**')
    if len(parts) % 2 == 0: return None
    for i in range(1, len(parts), 2):
        inner = parts[i]
        lead = inner[:len(inner) - len(inner.lstrip())]
        trail = inner[len(inner.rstrip()):]
        parts[i] = inner.strip()
        if not parts[i]: return None
        if lead and parts[i - 1] and not parts[i - 1][-1].isspace():
            parts[i - 1] += ' '
        if trail and parts[i + 1] and not parts[i + 1][0].isspace():
            parts[i + 1] = ' ' + parts[i + 1]
    return '**'.join(parts)

HAND = {
    ('id', '8'): [("menunaikan ibadah haji**, berdiri", "menunaikan ibadah **haji**, berdiri"),
                  ("melakukan tawaf** dengan", "melakukan **tawaf** dengan")],
    ('id', '22'): [("seruan Tauhid** yang", "seruan **Tauhid** yang")],
    ('ms', '8'): [("mengerjakan haji **haji, berdiri", "mengerjakan **haji**, berdiri")],
    ('de', '8'): [("war der \u201eSchirk\u201c (Polytheismus)**.", "war der **\u201eSchirk\u201c (Polytheismus)**.")],
    ('tr', '8'): [("ve **Kabe'yi tavaf etmek", "ve Kabe'yi tavaf etmek")],
    ('ur', '8'): [("\u0637\u0648\u0627\u0641 \u06a9\u0639\u0628\u06c1** (", "\u0637\u0648\u0627\u0641 **\u06a9\u0639\u0628\u06c1** (")],
    ('fa', '8'): [("\u062f\u0631 **\u0639\u0631\u0641\u0647 \u0645\u06cc", "\u062f\u0631 **\u0639\u0631\u0641\u0647** \u0645\u06cc")],
    ('fa', '54'): [("\u0648 *\u062e\u0632\u0631\u062c**.", "\u0648 **\u062e\u0632\u0631\u062c**.")],
    ('hi', '77'): [("- **\u0905\u0932-\u0905\u0926\u092c\u093e'*:", "- **\u0905\u0932-\u0905\u0926\u092c\u093e'**:")],
    ('bn', '6'): [("- **\u0995\u09be\u09ac\u09be*:", "- **\u0995\u09be\u09ac\u09be**:")],
    ('bn', '26'): [("- **\u0995\u09be\u09ac\u09be*:", "- **\u0995\u09be\u09ac\u09be**:")],
}
UNCLOSED = re.compile(r'^(\s*- )\*\*([^*:]+?)\s*(:)(\s.*)$')
report = collections.defaultdict(list)
changes = collections.Counter()
newdata = {}
for lang in LANGS:
    path = f'{ROOT}/data/i18n/{lang}.json'
    d = json.load(open(path, encoding='utf8'))
    for p, part in d['parts'].items():
        for f in FIELDS:
            t = part.get(f)
            if not t: continue
            for a, b in HAND.get((lang, p), []):
                if f == 'briefingText':
                    t = t.replace(a, b)
            out = []
            for line in t.split('\n'):
                if line.count('**') == 1:
                    mm = UNCLOSED.match(line)
                    if mm:
                        report['closed'].append((lang, p, f, line, mm.group(1) + '**' + mm.group(2) + '**' + mm.group(3) + mm.group(4)))
                        line = report['closed'][-1][4]
                kind = is_bad(line)
                if kind == 'odd':
                    report['odd'].append((lang, p, f, line))
                elif kind:
                    nl = fix_even(line)
                    if nl is None or is_bad(nl):
                        report['unfixed'].append((lang, p, f, line))
                    else:
                        report['fixed'].append((lang, p, f, line, nl))
                        changes[lang] += 1
                        line = nl
                out.append(line)
            nt = '\n'.join(out)
            if nt != part[f]: part[f] = nt
    newdata[lang] = (path, d)

mode = sys.argv[1] if len(sys.argv) > 1 else ''
for kind in ('odd', 'unfixed'):
    print('###', kind, len(report[kind]))
    for r in report[kind]: print(r[0], r[1], r[2], '|', r[3][:200])
print('### fixed', len(report['fixed']), dict(changes))
for r in report['fixed'][:int(os.environ.get('SHOW', '8'))]:
    print(r[0], r[1], '\n  -', r[3][:160], '\n  +', r[4][:160])
if APPLY:
    for lang, (path, d) in newdata.items():
        open(path, 'wb').write(json.dumps(d, ensure_ascii=False, separators=(',', ':')).encode('utf8'))
    print('APPLIED')

print('### closed', len(report['closed']), dict(collections.Counter(r[0] for r in report['closed'])))
for r in report['closed'][::6][:8]: print(r[0], r[1], r[3][:100], ' => ', r[4][:100])


