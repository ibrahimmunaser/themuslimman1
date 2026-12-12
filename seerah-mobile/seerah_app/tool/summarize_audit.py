"""Groups build/audit_results/*.json findings by signature.

Usage: python tool/summarize_audit.py [case ...]
Each signature lists how many language x theme combinations show it.
"""
import glob
import json
import os
import re
import sys
from collections import defaultdict

want = set(sys.argv[1:])
root = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'build', 'audit_results')
total = 0
for path in sorted(glob.glob(os.path.join(root, '*.json'))):
    case = os.path.basename(path)[:-5]
    if want and case not in want:
        continue
    rows = json.load(open(path, encoding='utf-8'))
    groups = defaultdict(list)
    for r in rows:
        for p in r['problems']:
            m = re.search(r'"([^"]*)"', p)
            # Icon glyphs sit in the private-use area; they are not text.
            if m and m.group(1) and all(0xE000 <= ord(c) <= 0xF8FF or ord(c) >= 0xF0000 for c in m.group(1)):
                continue
            sig = re.sub(r'fg=#\w+ bg=#\w+', '', p)
            sig = re.sub(r'x=-?\d+\.\.-?\d+', '', sig)
            sig = re.sub(r'CONTRAST [\d.]+<', 'CONTRAST <', sig)
            groups[sig].append((r['lang'], r['theme']))
    langs = {r['lang'] for r in rows}
    themes = {r['theme'] for r in rows}
    bad = sum(1 for r in rows if r['problems'])
    print(f'\n== {case}: {len(rows)} combos ({len(langs)} langs x {len(themes)} themes), {bad} with findings')
    total += bad
    for sig, hits in sorted(groups.items(), key=lambda kv: -len(kv[1])):
        ls = sorted({l for l, _ in hits})
        ts = sorted({t for _, t in hits})
        print(f'  [{len(hits):3}] {sig[:150]}  langs={",".join(ls) if len(ls) < 15 else "ALL"} themes={",".join(map(str, ts)) if len(ts) < 8 else "ALL"}')
print(f'\nCombos with findings: {total}')
