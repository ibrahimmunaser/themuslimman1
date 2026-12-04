"""Summarize Indonesian part fields and hunt known mistranslation tokens."""
import json
import os
import re

ROOT = r"C:\Users\abe\Documents\Websites\Seerah"
path = os.path.join(ROOT, "data", "i18n", "id.json")
data = json.load(open(path, encoding="utf-8"))
parts = data["parts"]
print("parts", len(parts))
p1 = parts["1"]
print("keys", sorted(p1.keys()))
for k, v in p1.items():
    if isinstance(v, str):
        print(f"  {k}: {len(v)} chars")
    elif isinstance(v, list):
        print(f"  {k}: list {len(v)} {type(v[0]).__name__ if v else '-'}")
        if v and isinstance(v[0], dict):
            print("    item keys", sorted(v[0].keys()))
    elif isinstance(v, dict):
        print(f"  {k}: dict keys {sorted(v.keys())[:12]}")

# flashcards / quiz shape
for key in ("flashcards", "quiz", "quizData"):
    if key in p1:
        print("SAMPLE", key, json.dumps(p1[key], ensure_ascii=False)[:500])

needles = [
    "khitan", "bidadari", "AKU AKU", "Semenanjung Korea", "Korea",
    "penelepon", "telepon", "XSawsx", "Pecahnya wahyu", "Apokalips",
    "Israel", "sunat", "nabi SAW",
]
blob_fields = []
for n, p in parts.items():
    for k, v in p.items():
        if isinstance(v, str):
            blob_fields.append((n, k, v))
        elif isinstance(v, (list, dict)):
            blob_fields.append((n, k, json.dumps(v, ensure_ascii=False)))

print("--- hits ---")
for needle in needles:
    hits = []
    for n, k, v in blob_fields:
        c = v.lower().count(needle.lower())
        if c:
            hits.append((n, k, c))
    print(needle, "parts", len(hits), "occ", sum(c for _, _, c in hits))
