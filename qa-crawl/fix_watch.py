import json
p = r"seerah-mobile/seerah_app/assets/i18n/id.json"
pack = json.load(open(p, encoding="utf-8"))
ui = pack["ui"]
print("watch", ui.get("watch"))
print("visuals", ui.get("visuals"))
ui["watch"] = "Tonton"
ui["visuals"] = "Gambar"
for k, v in list(ui.items()):
    if isinstance(v, str) and "kartu flash" in v:
        ui[k] = v.replace("kartu flash", "kartu kilas")
        print("fixed", k)
pack["ui"] = ui
open(p, "w", encoding="utf-8", newline="\n").write(
    json.dumps(pack, ensure_ascii=False, separators=(",", ":"))
)
print("done", ui["watch"], ui["visuals"])
