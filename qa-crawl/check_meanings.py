import re
from pathlib import Path

text = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
    r"\lib\features\dua_library\data\allah_name_meanings.dart"
).read_text(encoding="utf-8")
blocks = re.findall(r"'([a-z]{2})': \[(.*?)\n  \],", text, flags=re.S)
spots = [0, 1, 2, 19, 20, 65, 66, 82, 90, 98]
for lang, body in blocks:
    rows = re.findall(r"^\s+'((?:\\'|[^'])*)',", body, flags=re.M)
    print(f"\n== {lang} {len(rows)}")
    dups = [i + 1 for i in range(len(rows) - 1) if rows[i] == rows[i + 1]]
    if dups:
        print("  adjacent dupes", dups)
    empty = [i + 1 for i, r in enumerate(rows) if not r.strip()]
    if empty:
        print("  empty", empty)
    eng = [
        i + 1
        for i, r in enumerate(rows)
        if re.search(r"\bThe [A-Z]", r) or re.search(r"\b(Most|All)\b", r)
    ]
    if eng:
        print("  englishish", eng[:8], rows[eng[0] - 1][:60])
    for i in spots:
        print(f"  {i+1:02d} {rows[i][:90]}")
