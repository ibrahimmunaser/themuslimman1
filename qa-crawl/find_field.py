import re
xml = open('uidump.xml', encoding='utf-8', errors='ignore').read()
for node in xml.split('<node '):
    if 'EditText' not in node and 'Search' not in node:
        continue
    bounds = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node)
    hint = re.search(r'hint="([^"]*)"', node)
    klass = re.search(r'class="([^"]*)"', node)
    text = re.search(r'text="([^"]*)"', node)
    if bounds:
        print(
            klass.group(1).split('.')[-1] if klass else '',
            'text=', text.group(1) if text else '',
            'hint=', hint.group(1) if hint else '',
            bounds.group(0),
        )
