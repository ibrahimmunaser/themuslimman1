"""Download Wikipedia wikitext for the 99 names in each app language."""
import json
import subprocess
import urllib.parse
from pathlib import Path

OUT = Path(__file__).parent / "wikis"
OUT.mkdir(exist_ok=True)

PAGES = {
    "ar": ("ar", "أسماء الله الحسنى"),
    "bn": ("bn", "আল্লাহর ৯৯টি নাম"),
    "de": ("de", "Gottes schöne Namen"),
    "es": ("es", "99 nombres de Dios"),
    "fa": ("fa", "نام‌های خدا در اسلام"),
    "hi": ("hi", "इस्लाम में अल्लाह के नाम"),
    "ms": ("ms", "Asmaul Husna"),
    "ru": ("ru", "99 имён Аллаха"),
    "tr": ("tr", "Allah'ın isimleri"),
    "ur": ("ur", "اسماء اللہ الحسنیٰ"),
    "zh": ("zh", "真主的九十九個尊名"),
    "fr": ("fr", "Dénomination de Dieu dans l'islam"),
    "id": ("id", "Asmaulhusna"),
}


def fetch(lang, title):
    q = urllib.parse.urlencode(
        {"action": "parse", "page": title, "prop": "wikitext", "format": "json"}
    )
    url = f"https://{lang}.wikipedia.org/w/api.php?{q}"
    raw = subprocess.check_output(
        ["curl.exe", "-sL", "-A", "SeerahApp/1.0", url],
        timeout=90,
    )
    data = json.loads(raw.decode("utf-8"))
    if "error" in data:
        raise SystemExit(f"{lang}: {data['error']}")
    text = data["parse"]["wikitext"]["*"]
    path = OUT / f"{lang}.txt"
    path.write_text(text, encoding="utf-8")
    print(lang, len(text), path.name)


if __name__ == "__main__":
    for code, (lang, title) in PAGES.items():
        try:
            fetch(lang, title)
        except Exception as exc:
            print("FAIL", code, type(exc).__name__, exc)
