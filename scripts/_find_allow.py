import re, sys
data = open(sys.argv[1] if len(sys.argv) > 1 else '_ui.xml', encoding='utf-8').read()
for m in re.finditer(r'text="([^"]*)"[^>]*bounds="(\[[0-9,\[\]]+\])"', data):
    if m.group(1):
        print(repr(m.group(1)), m.group(2))
for m in re.finditer(r'content-desc="([^"]*)"[^>]*clickable="true"[^>]*bounds="(\[[0-9,\[\]]+\])"', data):
    print('CLICK[cd-first]', repr(m.group(1)), m.group(2))
for m in re.finditer(r'class="android.widget.Button"[^>]*content-desc="([^"]*)"[^>]*bounds="(\[[0-9,\[\]]+\])"', data):
    print('BUTTON', repr(m.group(1)), m.group(2))
