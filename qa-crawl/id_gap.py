"""Find UI strings that have no real Indonesian translation."""
import json
import re
from pathlib import Path

root = Path(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app")
src = (root / "lib" / "l10n" / "app_strings.dart").read_text(encoding="utf-8")
# Cut off at the closing of _kStrings
end = src.find("};\n\n/// Looks up")
body = src[:end]

# Keys: 'key': { ... },
# Parse by finding 'key': { then the matching brace.
keys = {}
i = 0
while True:
    m = re.search(r"\n  '([A-Za-z0-9_]+)': \{", body[i:])
    if not m:
        break
    key = m.group(1)
    start = i + m.end()
    depth = 1
    j = start
    while j < len(body) and depth:
        if body[j] == "{":
            depth += 1
        elif body[j] == "}":
            depth -= 1
        j += 1
    block = body[start : j - 1]
    langs = {}
    for lm in re.finditer(r"'([a-z]{2})':\s*'((?:\\'|[^'])*)'", block):
        langs[lm.group(1)] = lm.group(2).replace("\\'", "'").replace("\\n", "\n")
    keys[key] = langs
    i = j

pack = json.loads((root / "assets" / "i18n" / "id.json").read_text(encoding="utf-8"))
ui = pack.get("ui") or {}
phrases = pack.get("phrases") or {}
print("keys", len(keys), "ui", len(ui), "phrases", len(phrases))
print("pack top", list(pack.keys())[:20])

missing = []
same = []
for key, langs in keys.items():
    en = langs.get("en", "")
    hand = langs.get("id")
    if hand and hand != en:
        continue
    hit = ui.get(key)
    if hit and hit != en:
        continue
    # phrase fallback
    ph = phrases.get(en) if en else None
    if ph and ph != en:
        continue
    if not en:
        missing.append((key, "NO_EN", ""))
    elif not hand and not hit and not ph:
        missing.append((key, "MISSING", en[:80]))
    else:
        same.append((key, en[:80]))

print("\n=== MISSING", len(missing))
for k, why, en in missing:
    print(f"{k}\t{why}\t{en}")
print("\n=== SAME AS ENGLISH", len(same))
for k, en in same:
    print(f"{k}\t{en}")
