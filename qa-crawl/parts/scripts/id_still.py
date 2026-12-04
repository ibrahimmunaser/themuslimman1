import json, os
ROOT = r"C:\Users\abe\Documents\Websites\Seerah"
files = [
    r"seerah-mobile\seerah_app\assets\i18n\id.json",
    r"data\i18n\shell\id.json",
    r"data\i18n\id.json",
]
for rel in files:
    t = open(os.path.join(ROOT, rel), encoding="utf-8").read()
    print(rel)
    for tok in ("XSawsx", "Semenanjung Korea", "penelepon", "wujud bidadari", "Yayasan", "Pertobatan", "Pelukan"):
        print(f"  {tok}: {t.count(tok)}")
pack = json.load(open(os.path.join(ROOT, r"seerah-mobile\seerah_app\assets\i18n\id.json"), encoding="utf-8"))
phrases = pack.get("phrases") or {}
want = [
    "The Conversion of Hamzah and Umar",
    "The Foundation of the Islamic Society",
    "The Year of Delegations",
    "The Household of the Prophet ﷺ",
]
# print any phrase value containing those tokens
for k, v in phrases.items():
    if any(s in v for s in ("XSawsx", "Yayasan", "Pertobatan", "Pelukan", "Disposisi")):
        print(" PHRASE:", k[:80], "=>", v[:120])
