import json, re
p = json.load(open(r"C:\Users\abe\Documents\Websites\Seerah\data\i18n\id.json", encoding="utf-8"))["parts"]
raw = open(r"C:\Users\abe\Documents\Websites\Seerah\data\i18n\id.json", encoding="utf-8").read()
print("Jazirah Arab Arab", raw.count("Jazirah Arab Arab"))
print("Semenanjung contexts:")
for m in re.finditer(r".{25}Semenanjung.{20}", raw):
    print(" ", m.group(0).replace("\\n", " ")[:80])
print("pertobatan left:")
for n, part in p.items():
    for field in ("briefingText", "statementOfFactsText"):
        t = part.get(field) or ""
        for m in re.finditer(r".{35}[Pp]ertobatan.{50}", t):
            print(f" p{n}: {m.group(0).replace(chr(10),' ')}")
