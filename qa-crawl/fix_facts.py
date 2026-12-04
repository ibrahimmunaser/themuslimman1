import json
p = r"seerah-mobile/seerah_app/assets/facts/i18n/id.json"
data = json.load(open(p, encoding="utf-8"))
repl = {
    "Worship": "Ibadah",
    "Wives": "Istri",
    "Mercy": "Kasih sayang",
    "Answered Duʿāʾ": "Doa yang dikabulkan",
    "Food Multiplication": "Makanan yang dilipatgandakan",
    "Food Blessing": "Berkah makanan",
    "Water Blessing": "Berkah air",
    "Water Miracle": "Mukjizat air",
    "Healing Miracle": "Mukjizat kesembuhan",
    "Tree Miracle": "Mukjizat pohon",
    "Eternal Miracle": "Mukjizat yang kekal",
    "Cosmic Sign": "Tanda di langit",
    "Night Journey": "Isra",
    "Divine Gift": "Anugerah Ilahi",
    "Divine Protection": "Perlindungan Allah",
    "Speech and Communication": "Tutur kata",
    "Special Qualities": "Sifat istimewa",
    "Qur'an Descriptions": "Gambaran dalam Al-Qur'an",
    "Children": "Anak-anak",
}
n = 0
for k, v in list(data.items()):
    nv = v.replace("XSawsx", "ﷺ")
    if k in repl:
        nv = repl[k]
    if nv != v:
        data[k] = nv
        n += 1
open(p, "w", encoding="utf-8", newline="\n").write(
    json.dumps(data, ensure_ascii=False, separators=(",", ":"))
)
print("updated", n, "xsaws left", sum(1 for v in data.values() if "XSawsx" in v))
