# -*- coding: utf-8 -*-
import re
src = open('seerah-mobile/seerah_app/lib/l10n/quran_strings.dart', encoding='utf-8').read()
keys = re.search(r'const _keys = \[(.*?)\];', src, re.S).group(1)
key_count = len(re.findall(r"'[^']+'", keys))
print('keys', key_count)
# split language blocks
for m in re.finditer(r"'([a-z]{2})': \[(.*?)\],\n", src, re.S):
    body = m.group(2)
    # count string literals roughly by commas at top level is hard; count quotes pairs
    items = re.findall(r"'(?:\\'|[^'])*'|\"(?:\\\"|[^\"])*\"", body)
    print(m.group(1), len(items), items[-1] if items else '')
