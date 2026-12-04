import json
p = r"seerah-mobile/seerah_app/assets/facts/i18n/id.json"
data = json.load(open(p, encoding="utf-8"))
bad = [(k, v) for k, v in data.items() if "XSawsx" in v or "XSawsx" in k]
print("bad", len(bad))
for k, v in bad[:8]:
    print("V:", v[:160])
print("--- short values ---")
seen = set()
for k, v in data.items():
    if len(v) < 28 and v not in seen:
        seen.add(v)
        print(repr(k)[:40], "=>", v)
print("--- worship ---")
for k, v in data.items():
    if k in ("Worship", "Did You Know?", "Character", "Daily Life") or v == "Memuja":
        print(repr(k), "=>", v)
