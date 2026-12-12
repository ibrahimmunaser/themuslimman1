import json, re, subprocess, sys, os
lang, part, field = sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else 'briefingText'
root = r'C:\Users\abe\Documents\Websites\Seerah'
nu = json.load(open(f'{root}/data/i18n/{lang}.json', encoding='utf8'))['parts'][part][field]
# English source via node
js = f"""
import {{ PART_CONTENT }} from 'file:///{root.replace(os.sep,'/')}/lib/part-content-data.ts';
process.stdout.write(PART_CONTENT[{part}]['{field}']);
"""
open(root + r'\qa-crawl\_en.mjs', 'w', encoding='utf8').write(js)
en = subprocess.run(['node', '--experimental-strip-types', root + r'\qa-crawl\_en.mjs'], capture_output=True, cwd=root).stdout.decode('utf8')

def table_blocks(text):
    lines = text.split('\n')
    blocks, cur, start = [], [], None
    for i, l in enumerate(lines):
        if l.strip().startswith('|') or '\t' in l:
            if not cur: start = i
            cur.append(l)
        else:
            if cur: blocks.append((start, cur)); cur = []
    if cur: blocks.append((start, cur))
    return blocks, lines

eb, el = table_blocks(en)
nb, nl = table_blocks(nu)
print('EN tables:', [(s, len(b)) for s, b in eb], ' TR tables:', [(s, len(b)) for s, b in nb])
print('=== EN ===')
for s, b in eb:
    print(f'-- table at line {s}')
    for l in b: print(l[:160])
print('=== TR ===')
for s, b in nb:
    print(f'-- table at line {s} (context before: {nl[s-2][:80]!r})')
    for l in b: print(l[:200])
    print('-- context after:', [x[:100] for x in nl[s+len(b):s+len(b)+6]])
