import re, sys
path = sys.argv[1] if len(sys.argv) > 1 else '_ui_v1.xml'
data = open(path, encoding='utf-8').read()
for m in re.finditer(r'text="([^"]*)"[^>]*bounds="(\[[0-9,\[\]]+\])"', data):
    if m.group(1).strip():
        print(m.group(1), '|', m.group(2))
