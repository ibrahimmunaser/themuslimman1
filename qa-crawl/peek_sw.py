import json
import re
from pathlib import Path

p = Path(
    r"C:\Users\abe\.cursor\projects\c-Users-abe-Documents-Websites-Seerah"
    r"\agent-tools\eba6c02f-09f8-489f-8043-adaa61bb3d55.txt"
)
md = json.loads(p.read_text(encoding="utf-8"))["markdown"]
bolds = re.findall(r"\*\*([^*]{1,80})\*\*", md)
for b in bolds:
    if "RAHMAN" in b or not re.search(r"[A-Z]{3,}", b):
        continue
    if "(" not in b:
        print("NO PAREN", b)
print("bolds", len(bolds), "with paren", sum("(" in b for b in bolds))
