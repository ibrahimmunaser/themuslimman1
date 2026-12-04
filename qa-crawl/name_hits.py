# -*- coding: utf-8 -*-
import re
import pathlib

root = pathlib.Path('seerah-mobile/seerah_app')
text = '\n'.join(
    p.read_text(encoding='utf-8')
    for p in (root / 'lib/features/dua_library/data/content').glob('*.dart')
)
stripped = re.sub(r'[\u064B-\u0652\u0670\u0640]', '', text)
for a, b in (('أ', 'ا'), ('إ', 'ا'), ('آ', 'ا')):
    stripped = stripped.replace(a, b)
src = (root / 'lib/features/dua_library/data/allah_names.dart').read_text(encoding='utf-8')
names = re.findall(r"AllahName\(\d+, '([^']+)'", src)
hits = [n for n in names if n in stripped]
print(len(names), 'names,', len(hits), 'found')
print('\n'.join(hits))
