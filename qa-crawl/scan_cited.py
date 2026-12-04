import pathlib, re
root = pathlib.Path(r'c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\lib\features\dua_library\data\content')
for p in root.glob('*.dart'):
    text = p.read_text(encoding='utf-8')
    parts = text.split('citedDua(')
    for i, part in enumerate(parts[1:], 1):
        block = part.split('\n  ),')[0]
        missing = 'idTransliteration' not in block
        dups = block.count('subcategoryIds')
        if missing or dups != 1:
            title = re.search(r"title: '([^']+)'", block)
            print(p.name, i, 'missing' if missing else '', 'sub', dups, title.group(1) if title else '?')
