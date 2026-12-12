import json
import re
from pathlib import Path

data = json.loads(
    Path(
        r"C:\Users\abe\.cursor\projects\c-Users-abe-Documents-Websites-Seerah"
        r"\agent-tools\0af31e9e-a37a-43ea-8080-c9fd25e6d169.txt"
    ).read_text(encoding="utf-8")
)
md = data["markdown"]
# **1\. अर-रहमान (الرحمن)** — gloss
found = re.findall(
    r"\*\*\d+\\?\.\s*[^*]*?\(([^)]+)\)\*\*\s*[—–-]\s*([^\n]+)",
    md,
)
print("found", len(found))
for ar, gloss in found[:8]:
    print(ar, "=>", gloss[:70])
print("--- last")
for ar, gloss in found[-4:]:
    print(ar, "=>", gloss[:70])

dart = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
    r"\lib\features\dua_library\data\allah_names.dart"
).read_text(encoding="utf-8")
names = re.findall(r"AllahName\(\d+, '([^']+)'", dart)
print("app", len(names))


def norm(s):
    s = re.sub(r"[\u064B-\u0652\u0670\u0640\u06D6-\u06ED]", "", s)
    for a, b in (
        ("أ", "ا"), ("إ", "ا"), ("آ", "ا"), ("ٱ", "ا"),
        ("ى", "ي"), ("ی", "ي"), ("ة", "ه"), ("ک", "ك"),
        ("ؤ", "و"), ("ئ", "ي"),
    ):
        s = s.replace(a, b)
    s = s.replace("ء", "")
    s = s.replace("وو", "و")
    return re.sub(r"\s+", " ", s).strip()

by = {}
for ar, gloss in found:
    by.setdefault(norm(ar), gloss.strip())
missing = []
for i, name in enumerate(names, 1):
    if norm(name) not in by:
        missing.append(f"{i} {name}")
print("missing", len(missing))
print("\n".join(missing[:40]))
