"""Apply the Indonesian corrections found while reading every screen."""
import json
from pathlib import Path

root = Path(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app")
path = root / "assets" / "i18n" / "id.json"
pack = json.loads(path.read_text(encoding="utf-8"))
ui = pack["ui"]

fixes = {
    "play": "Putar",
    "pause": "Jeda",
    "attempted": "Percobaan",
    "quizHistoryTitle": "Riwayat Kuis",
    "guest": "Tamu",
    "save": "Simpan",
    "delete": "Hapus",
    "clear": "Bersihkan",
    "claim": "Klaim",
    "searchEllipsis": "Cari…",
    "ok": "Oke",
    "featurePracticeReview": "Latihan dan ulasan",
    "featurePracticeReviewDetail": "Kartu kilas · Kuis · Slide",
    "includedNotes": "Catatan bacaan & pengarahan",
    "includedReadingNotes": "Catatan bacaan & pengarahan",
    "noAccountRequired": "Tidak perlu akun untuk membeli. Ketuk paket untuk membeli.",
    "oneLearnerCancelAnytime": "1 pelajar • batalkan kapan saja",
    "email": "Email",
    "andConnector": "dan",
    "answer": "JAWABAN",
    "hard": "Sulit",
    "keepGoing": "Teruskan!",
    "slideN": "Slide {n}",
    "swipeToNavigate": "Geser untuk berpindah",
    "spacedRepetitionCards": "Kartu pengulangan berkala",
    "reviewFlipCards": "Ulas fakta penting dengan kartu balik",
    "nPassed": "{n} lulus",
    "support": "Dukungan",
    "legal": "Hukum",
    "add": "Tambah",
    "goHome": "Ke beranda",
    "learnerName": "Nama pelajar",
    "prophetLineageAndTribes": "Silsilah Nabi ﷺ dan suku-suku besar Arab",
    "prophetLineageSummary": "Silsilah Nabi ﷺ (Ringkasan)",
    "partsStudiedOfTotal": "{viewed} dari {total} bagian dipelajari",
    "completeSeerahOfProphet": "Seerah Lengkap Nabi ﷺ",
    "completedCourseShareText": "Saya menyelesaikan kursus Seerah Lengkap Nabi ﷺ! 🎓",
    "preparingEllipsis": "Menyiapkan…",
    "spacedRepFlipCards": "Kartu balik dengan pengulangan berkala untuk setiap pelajaran",
    "searchTermsEllipsis": "Cari istilah…",
    "bentoGrid": "Petak bento",
    "resourceTypesStat": "{n} jenis sumber daya • {parts} bagian masing-masing",
    "iapPlansLoadedCount": "{loaded} dari {total} paket dimuat dari toko",
}

# Longer sentences: replace a wrong word, keep the rest.
subs = {
    "unlockFullAccessBody": ("Sirah", "Seerah"),
    "unlockFullAccessBodyPlain": ("Sirah", "Seerah"),
    "iapCouldNotLoadPlans": ("rencana", "paket"),
    "verifyEmailSentBody": (
        "Wahyu Pertama bebas untuk dijelajahi segera. Jika Anda membeli paket sebelum memverifikasi, kami akan memverifikasi email Anda secara otomatis — jika tidak, klik tautan sehingga Anda juga dapat masuk dari perangkat lain.",
        "Wahyu Pertama bisa langsung dijelajahi. Jika Anda membeli paket sebelum memverifikasi, kami akan memverifikasi email Anda secara otomatis — jika tidak, ketuk tautan agar Anda juga bisa masuk dari perangkat lain.",
    ),
}

missing = []
for key, value in fixes.items():
    if key not in ui:
        missing.append(key)
        continue
    ui[key] = value
for key, (old, new) in subs.items():
    cur = ui.get(key, "")
    if old not in cur:
        missing.append(f"{key} (no {old!r})")
        continue
    ui[key] = cur.replace(old, new, 1)

phrase = "The Heart of Arabia Addressed"
if pack["phrases"].get(phrase):
    pack["phrases"][phrase] = "Jantung Jazirah Arab Diseru"
else:
    missing.append("phrase heart")

path.write_text(
    json.dumps(pack, ensure_ascii=False, separators=(",", ":")),
    encoding="utf-8",
)
print("updated", len(fixes) + len(subs))
print("missing", missing)
