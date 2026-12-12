import json
import re
from pathlib import Path

md = json.loads(
    Path(
        r"C:\Users\abe\.cursor\projects\c-Users-abe-Documents-Websites-Seerah"
        r"\agent-tools\eba6c02f-09f8-489f-8043-adaa61bb3d55.txt"
    ).read_text(encoding="utf-8")
)["markdown"]

# A name line starts with a transliteration token, then a short gloss in parens.
# The closing ) sometimes falls outside the bold marks.
pat = re.compile(
    r"\*\*\s*(?:al-|ar-|as-|az-|ad-|an-|at-|M-)[A-Za-z'’\- ]{2,24}"
    r"(?:\*\*)?\s*\(\s*(?:\*\*)?\s*([^)*]{2,60}?)\s*(?:\*\*)?\s*\)",
    re.I,
)
rows = [re.sub(r"\s+", " ", m.group(1)).strip(" *") for m in pat.finditer(md)]
print("count", len(rows))
for i in (0, 1, 2, 29, 65, 66, 87, 88, 94, 95, 98):
    if i < len(rows):
        print(f"{i+1:02d} {rows[i]}")
