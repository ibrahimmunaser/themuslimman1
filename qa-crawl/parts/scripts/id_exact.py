import os, sys, re
sys.path.insert(0, os.path.dirname(__file__))
from load_local import load_server_data
data = load_server_data("head")

def brief(lang, n):
    return data[lang][n].get("briefing") or ""

for n in (25, 26, 35, 36, 39, 71, 76, 84, 88, 92, 94):
    t = brief("id", n)
    print(f"\n==== ID p{n} pertobatan/ziarah headings ====")
    for line in t.splitlines():
        if re.search(r"Pertobatan|Ziarah|pertobatan", line) and (line.strip().startswith("#") or "Pertobatan" in line[:40]):
            print(line.strip()[:160])
