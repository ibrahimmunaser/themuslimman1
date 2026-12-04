import json
ui = json.load(open(r"seerah-mobile/seerah_app/assets/i18n/id.json", encoding="utf-8"))["ui"]
for k, v in ui.items():
    if "visual" in k.lower() or v in ("Visual", "Visuals", "Gambar"):
        print(k, "=", v)
