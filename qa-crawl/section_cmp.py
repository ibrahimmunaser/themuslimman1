import re, sys, json, subprocess, collections
sys.argv = ['x']
sys.stdout.reconfigure(encoding='utf8')
exec(open(r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\glue_scan.py', encoding='utf8').read().split('PATS =')[0])

def profile(t):
    """list of (heading_level, bullets_depth0, bullets_depth1+) per section"""
    secs = [[0, 0, 0]]
    for l in t.replace('\r', '').split('\n'):
        m = re.match(r'(#{1,6}) ', l)
        if m:
            secs.append([len(m.group(1)), 0, 0]); continue
        b = re.match(r'(\s*)[-*] ', l)
        if b:
            secs[-1][1 if len(b.group(1)) < 2 else 2] += 1
    return [tuple(s) for s in secs]

en = {p: profile(v['briefingText']) for p, v in data['en'].items() if v.get('briefingText')}

def load_old(lang):
    raw = subprocess.run(['git', 'show', f'HEAD:data/i18n/{lang}.json'], cwd=r'C:\Users\abe\Documents\Websites\Seerah', capture_output=True).stdout
    d = json.loads(raw.decode('utf8'))['parts']
    return {int(k): v.get('briefingText') for k, v in d.items()}

print('lang  parts_ok_old/new  sections_with_wrong_bullet_split old->new   examples(new)')
for lang in 'id ms zh ru sw es de tr hi ur bn fa'.split():
    old = load_old(lang)
    res = {}
    for label, getter in (('old', lambda p: old.get(p)), ('new', lambda p: data[lang][p].get('briefingText'))):
        ok = 0; badsec = 0; tot = 0; ex = []
        for p, e in en.items():
            t = getter(p)
            if not t: continue
            pr = profile(t)
            tot += 1
            if pr == e: ok += 1
            elif len(pr) == len(e):
                for i, (a, b) in enumerate(zip(pr, e)):
                    if a != b:
                        badsec += 1
                        if len(ex) < 3: ex.append((p, i, a, b))
            else:
                badsec += abs(len(pr) - len(e)); ex.append((p, 'LEN', len(pr), len(e)))
        res[label] = (ok, tot, badsec, ex)
    print(lang, f"{res['old'][0]}/{res['old'][1]} -> {res['new'][0]}/{res['new'][1]}", f"{res['old'][2]} -> {res['new'][2]}", res['new'][3][:2])
