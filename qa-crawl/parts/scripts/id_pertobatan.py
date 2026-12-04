import json, re
p = json.load(open(r"C:\Users\abe\Documents\Websites\Seerah\data\i18n\id.json", encoding="utf-8"))["parts"]
for n, part in p.items():
    for field in ("briefingText", "statementOfFactsText"):
        t = part.get(field) or ""
        if "Pertobatan" in t or "pertobatan" in t:
            for m in re.finditer(r".{40}[Pp]ertobatan.{40}", t):
                print(f"p{n} {field}: {m.group(0).replace(chr(10),' ')}")
