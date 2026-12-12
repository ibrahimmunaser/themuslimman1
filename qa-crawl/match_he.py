import json
from pathlib import Path

rows = json.loads(
    Path(r"c:\Users\abe\Documents\Websites\Seerah\qa-crawl\he-adhkar.json").read_text(
        encoding="utf-8"
    )
)
needles = [
    "die and i live",
    "gave us life",
    "no god but allah alone",
    "fright",
    "dream",
    "clothed me",
    "new garment",
    "beginning and",
    "bless them",
    "thirst",
    "perfect words",
    "reached the evening",
    "reached the morning",
    "my lord",
    "you are my lord",
    "al-ikhlas",
    "nothing",
    "cause harm",
    "peace",
    "withhold",
    "kursi",
    "disappointed",
    "thirty-three",
    "sleep",
    "waking",
    "bismika",
    "name",
]
for n in needles:
    hits = [r for r in rows if n in r["title"].lower()]
    print(f"\n== {n} ({len(hits)})")
    for r in hits[:8]:
        id_ok = "id" in r["langs"]
        print(f"  {r['id']} id={id_ok} cat={r['cat']} {r['title'][:140]}")
