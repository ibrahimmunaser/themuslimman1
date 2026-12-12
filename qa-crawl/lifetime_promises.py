import re, glob, os, sys
sys.stdout.reconfigure(encoding='utf8')
R = r'C:\Users\abe\Documents\Websites\Seerah'
pat = re.compile(r'(forever|for life|never expire|pay once|one-time|one time|lifetime access|access for life|lifetime|keep(?:s)? (?:your )?access|own(?:ership)?)', re.I)
skip = re.compile(r'hasLifetime|isLifetime|lifetime-|individualLifetime|familyLifetime|lifetimeQuote|lifetimePrice|\.lifetime|lifetime:|"individual-lifetime"|"family-lifetime"|plan=|import |//|^\s*\*', re.I)
roots = [R + r'\app', R + r'\components', R + r'\lib']
files = []
for r in roots:
    for dp, dn, fn in os.walk(r):
        if 'api' in dp.split(os.sep) or 'part-content' in dp:
            continue
        for f in fn:
            if f.endswith(('.ts', '.tsx')) and not f.startswith('part-content-data'):
                files.append(os.path.join(dp, f))
out = []
for f in files:
    try:
        for i, l in enumerate(open(f, encoding='utf8'), 1):
            if len(l) > 400:
                continue
            if pat.search(l) and not skip.search(l) and re.search(r'[A-Za-z]{4,} [A-Za-z]{3,} [A-Za-z]{3,}', l):
                out.append(f"{f.replace(R, '')}:{i}: {l.strip()[:230]}")
    except Exception:
        pass
print(len(out))
print('\n'.join(out[:90]))
