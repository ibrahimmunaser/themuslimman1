import json, re
p = r"data/i18n/id.json"
data = json.load(open(p, encoding="utf-8"))
pat = re.compile(r"\.([A-ZÁÉÍÓÚĀ])")
n = 0
for part in data["parts"].values():
    text = part.get("statementOfFactsText")
    if not text:
        continue
    fixed = pat.sub(r".\n\1", text)
    if fixed != text:
        part["statementOfFactsText"] = fixed
        n += 1
open(p, "w", encoding="utf-8", newline="\n").write(
    json.dumps(data, ensure_ascii=False, separators=(",", ":"))
)
print("parts unglued", n)
