"""Phrases whose Indonesian slot is missing or still English."""
import json
import re
from pathlib import Path

root = Path(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app")
# id is index 6 in _langs
ID = 6

def parse_maps(text):
    """Return {english: [translations]} for const maps of string -> list."""
    out = {}
    # Find 'English': [ ... ],
    for m in re.finditer(r"\n  '((?:\\'|[^'])*)': \[", text):
        en = m.group(1).replace("\\'", "'").replace("\\n", "\n")
        start = m.end()
        depth = 1
        j = start
        while j < len(text) and depth:
            if text[j] == "[":
                depth += 1
            elif text[j] == "]":
                depth -= 1
            j += 1
        block = text[start : j - 1]
        items = re.findall(r"'((?:\\'|[^'])*)'", block)
        items = [s.replace("\\'", "'").replace("\\n", "\n") for s in items]
        out[en] = items
    return out

maps = {}
for name in ("salah_phrases.dart", "salah_phrases_more.dart", "salah_phrases_extra.dart"):
    maps.update(parse_maps((root / "lib" / "l10n" / name).read_text(encoding="utf-8")))

pack = json.loads((root / "assets" / "i18n" / "id.json").read_text(encoding="utf-8"))
phrases = pack.get("phrases") or {}

bad = []
for en, items in maps.items():
    if len(items) <= ID:
        idt = ""
    else:
        idt = items[ID]
    if not idt or idt == en:
        ph = phrases.get(en)
        if ph and ph != en:
            continue
        bad.append((en[:90], idt[:40] if idt else "EMPTY", len(items)))

print("phrase entries", len(maps), "bad", len(bad))
for row in bad:
    print("---")
    print(row[0])
    print("id:", row[1], "len", row[2])
