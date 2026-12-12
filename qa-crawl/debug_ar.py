import re
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location("p", "qa-crawl/parse_name_wikis.py")
p = importlib.util.module_from_spec(spec)
spec.loader.exec_module(p)
found = p.parse_hi()
missing = [i for i in range(99) if i not in found]
print("missing", missing)
text = Path("qa-crawl/wikis/hi.txt").read_text(encoding="utf-8")
want = set(missing[:8])
for row in p.rows_of(text):
    m = re.search(r"Audio\|(\d{2})-", row)
    if not m or int(m.group(1)) - 1 not in want:
        continue
    print("NUM", m.group(1))
    runs = re.findall(r"[\u0900-\u097F][\u0900-\u097F \-’']{0,40}", row)
    print(runs[:12])
    print("---")
for row in []:
    if "Audio|05-" not in row and "Audio|04-" not in row:
        continue
    cells = p.cells_of(row)
    arab = re.search(r"[\u0600-\u06FF]+", cells[1] if len(cells) > 1 else "")
    print("HEX", [hex(ord(c)) for c in arab.group(0)] if arab else None)
    print("NORMCELL", repr(p.norm(cells[1] if len(cells) > 1 else "")))
    print("ROW IDX", p.match_arabic(row), "NCELLS", len(cells))
    for i, c in enumerate(cells):
        g = p.clean(c)
        if re.search(r"[\u0900-\u097F]", g):
            print(i, repr(g[:80]))
    print("---")
