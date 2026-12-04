import json, re
parts = json.load(open(r"data/i18n/id.json", encoding="utf-8"))["parts"]
pat = re.compile(r"\.[A-ZÁÉÍÓÚĀ]")
hits = []
for n in range(1, 101):
    text = parts[str(n)].get("statementOfFactsText") or ""
    found = pat.findall(text)
    if found:
        hits.append((n, len(found), found[:3]))
print("glued facts", hits[:30], "count", len(hits))
