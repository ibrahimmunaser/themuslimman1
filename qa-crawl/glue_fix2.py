"""Second pass: English-guided repair of list structure in the translated lessons.

Safe rules first (bullet marker typos), then, only for parts whose block structure
lines up with the English lesson, copy the English list markers/indentation.
"""
import re, sys, json, collections
sys.stdout.reconfigure(encoding='utf8')
ROOT = r'C:\Users\abe\Documents\Websites\Seerah'
APPLY = '--apply' in sys.argv
sys.argv = ['x']
exec(open(ROOT + r'\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])
LANGS = 'id ms zh ru sw es de tr hi ur bn fa'.split()
LI = re.compile(r'^(\s*)([-*]|\d+\.)\s+(.*)$')
stats = collections.Counter()
report = collections.defaultdict(list)

def cls(l):
    s = l.strip()
    if s.startswith('#'): return 'H' + str(len(s) - len(s.lstrip('#')))
    if s.startswith('|'): return 'T'
    if s.startswith('>'): return 'Q'
    if s.startswith('---'): return 'R'
    return 'X'  # list item or paragraph (translations lose markers)

def nonblank(lines):
    return [i for i, l in enumerate(lines) if l.strip()]

def safe_rules(lang, t):
    def a(m):
        stats[(lang, 'marker_no_space')] += 1
        return m.group(1) + '- '
    t = re.sub(r'(?m)^([ \t]*)-(?=[^\s\-])', a, t)
    def b(m):
        stats[(lang, 'alt_bullet')] += 1
        return m.group(1) + '- '
    t = re.sub(r'(?m)^([ \t]*)[–—•·▪●◦] ', b, t)
    if lang in ('id', 'ms', 'ru', 'sw', 'es', 'de', 'tr'):
        # bullet glued to the previous one ("Bakr dan Taghlib- Gencatan ...")
        out = []
        for line in t.split('\n'):
            if LI.match(line):
                while True:
                    m = None
                    for mm in re.finditer(r'(?<=[^\s\-|*#>])- (?=\S)', line):
                        if line[mm.end()].isupper():
                            m = mm; break
                    if not m: break
                    stats[(lang, 'upper_glue')] += 1
                    indent = re.match(r'\s*', line).group(0)
                    out.append(line[:m.start()].rstrip())
                    line = indent + '- ' + line[m.end():]
            out.append(line)
        t = '\n'.join(out)
    return t

def split_cands(line):
    """positions of a probable glued bullet inside a list line"""
    if not LI.match(line): return []
    out = []
    for m in re.finditer(r'(?<=[^\s\-|*#>])- (?=\S)', line):
        out.append(m.start())
    return out

def do_part(lang, p, tt, et):
    t = safe_rules(lang, tt)
    E = et.replace('\r', '').split('\n')
    T = t.replace('\r', '').split('\n')
    ne, nt = len(nonblank(E)), len(nonblank(T))
    # split glued bullets when the number of candidates equals the missing lines
    if nt < ne:
        cands = [(i, c) for i, l in enumerate(T) for c in split_cands(l)]
        if len(cands) == ne - nt:
            for i, c in sorted(cands, reverse=True):
                l = T[i]
                T[i:i + 1] = [l[:c].rstrip(), '- ' + l[c + 2:]]
            stats[(lang, 'forced_split')] += len(cands)
            nt = len(nonblank(T))
    ie, it = nonblank(E), nonblank(T)
    if len(ie) != len(it):
        stats[(lang, 'unaligned_parts')] += 1
        return '\n'.join(T), False
    # class check: structural lines must agree one to one
    for a_, b_ in zip(ie, it):
        ca, cb = cls(E[a_]), cls(T[b_])
        if ca != cb and not (ca == 'X' and cb == 'X') and not (ca == 'Q' and cb == 'X') \
                and not (ca.startswith('H') and (cb == 'X' or cb.startswith('H'))):
            stats[(lang, 'class_mismatch_parts')] += 1
            if len(report[lang]) < 5: report[lang].append((p, E[a_][:60], T[b_][:60]))
            return '\n'.join(T), False
    changed = 0
    for a_, b_ in zip(ie, it):
        if cls(E[a_]).startswith('H') and cls(T[b_]) != cls(E[a_]) and len(E[a_]) < 140 and len(T[b_]) < 140:
            hm = re.match(r'^(#+)\s', E[a_])
            body = re.sub(r'^\s*#+\s*', '', T[b_]).strip()
            T[b_] = hm.group(1) + ' ' + body
            stats[(lang, 'heading_level_restored')] += 1
            continue
        if cls(E[a_]) == 'Q' and cls(T[b_]) == 'X':
            qm = re.match(r'^(\s*(?:>\s*)+)(?:([-*]|\d+\.)\s+)?', E[a_])
            body = T[b_].strip()
            lm = LI.match(T[b_])
            if lm and qm.group(2): body = lm.group(3)
            T[b_] = qm.group(0) + body
            stats[(lang, 'quote_marker_restored')] += 1
            continue
        m = LI.match(E[a_])
        if not m or cls(E[a_]) != 'X': continue
        tm = LI.match(T[b_])
        body = tm.group(3) if tm else T[b_].strip()
        # numbered items keep the translation's own numeral text
        new = m.group(1) + (m.group(2)) + ' ' + body
        if new != T[b_]:
            changed += 1
            T[b_] = new
    stats[(lang, 'aligned_parts')] += 1
    stats[(lang, 'marker_lines_changed')] += changed
    return '\n'.join(T), True

for lang in LANGS:
    path = f'{ROOT}/data/i18n/{lang}.json'
    d = json.load(open(path, encoding='utf8'))
    for p, part in d['parts'].items():
        v = part.get('briefingText')
        et = data['en'].get(int(p), {}).get('briefingText')
        if v and et:
            nv, ok = do_part(lang, int(p), v, et)
            if nv != v: part['briefingText'] = nv
    if APPLY:
        open(path, 'wb').write(json.dumps(d, ensure_ascii=False, separators=(',', ':')).encode('utf8'))
    print(lang, {k[1]: v for k, v in stats.items() if k[0] == lang})
for lang, r in report.items():
    print(lang, r[:3])
