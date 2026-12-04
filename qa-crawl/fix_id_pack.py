"""Write Indonesian honorifics into the course pack and fix Seerah chrome."""
import json

content_path = r"data/i18n/id.json"
raw = open(content_path, encoding="utf-8").read()
raw2 = (
    raw.replace("[SAW]", "ﷺ")
    .replace("[saw]", "ﷺ")
    .replace("[AS]", "ʿalaihissalām")
    .replace("[as]", "ʿalaihissalām")
)
print("content changed", raw != raw2, "saw left", raw2.count("[saw]"), raw2.count("[SAW]"))
open(content_path, "w", encoding="utf-8", newline="\n").write(raw2)

ui_path = r"seerah-mobile/seerah_app/assets/i18n/id.json"
pack = json.load(open(ui_path, encoding="utf-8"))
ui = pack["ui"]
ui["navHome"] = "Beranda"
ui["studied"] = "Dipelajari"
ui["cancel"] = "Batal"
ui["close"] = "Tutup"
ui["retry"] = "Coba lagi"
ui["continueLabel"] = "Lanjutkan"
ui["welcomeTitleLine1"] = "Seerah Lengkap"
ui["briefing"] = "Pengarahan"
ui["quizHistory"] = "Riwayat kuis"
ui["quizzesPassed"] = "Kuis yang lulus"
ui["deepenUnderstanding"] = "Perdalam pemahaman tentang Seerah"
ui["freeSample"] = "Contoh gratis"
ui["listen"] = "Dengarkan"
ui["read"] = "Baca"
for key, value in list(ui.items()):
    if isinstance(value, str):
        ui[key] = value.replace("Kartu flash", "Kartu kilas")
pack["ui"] = ui
open(ui_path, "w", encoding="utf-8", newline="\n").write(
    json.dumps(pack, ensure_ascii=False, separators=(",", ":"))
)
print("ui written", ui["flashcards"], ui["briefing"], ui["cancel"])
