import json, sys
p = json.load(open(r"C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\assets\i18n\id.json", encoding="utf-8"))
pats = sys.argv[1:]
for sec in ("ui", "phrases"):
    for k, v in p[sec].items():
        if not isinstance(v, str):
            continue
        for pat in pats:
            if pat.lower() in v.lower() or pat.lower() in k.lower():
                print(f"[{sec}] {k!r}\n    -> {v!r}")
                break
