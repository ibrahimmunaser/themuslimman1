import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from load_local import load_server_data
data = load_server_data("head")
for n, needle in ((84, "Yusuf"), (95, "sincere"), (94, "widespread"), (94, "repent")):
    en = data["en"][n].get("briefing") or ""
    i = en.lower().find(needle.lower())
    print(f"\nEN p{n} {needle}:")
    print(en[max(0,i-60):i+140].replace("\n"," ") if i>=0 else "missing")
idn = data["id"][94].get("briefing") or ""
i = idn.lower().find("meluas")
print("\nID p94 meluas:", idn[max(0,i-80):i+80].replace("\n"," ") if i>=0 else "missing")
