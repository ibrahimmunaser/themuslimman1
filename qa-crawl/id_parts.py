"""Check Indonesian translations of the 100 part titles and subtitles."""
import json
import re
from pathlib import Path

root = Path(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app")
src = (root / "lib" / "core" / "data" / "parts_data.dart").read_text(encoding="utf-8")
pack = json.loads((root / "assets" / "i18n" / "id.json").read_text(encoding="utf-8"))
phrases = pack["phrases"]

items = re.findall(
    r"partNumber: (\d+), title: '((?:\\'|[^'])*)', subtitle: '((?:\\'|[^'])*)'",
    src,
)
print("parts", len(items))

eng = re.compile(r"\b[A-Za-z]{4,}\b")
# Words fine to keep inside an Indonesian title.
keep = {
    "islam", "nabi", "makkah", "madinah", "makkatul", "ka'bah", "quraisy",
    "quraysh", "yaman", "yemen", "syria", "syam", "persia", "bizantium",
    "byzantium", "ibrahim", "ismail", "hashim", "hasyim", "halimah",
    "jibril", "jibreel", "hira", "safa", "uhud", "badr", "khandaq",
    "hudaybiyah", "hudaibiyah", "tabuk", "khaybar", "thaif", "taif",
    "abyssinia", "habasyah", "ethiopia", "roma", "rome", "yatsrib",
    "yathrib", "anshar", "muhajirin", "hijrah", "hijra", "badar",
}

def leftover(en, idn):
    if not idn or idn == en:
        return "MISSING"
    words = [w for w in eng.findall(idn) if w.lower() not in keep]
    # Drop words that are Indonesian-looking (contain no... all latin).
    # Flag if 2+ English words from the source survive unchanged.
    src_words = {w.lower() for w in eng.findall(en)}
    survived = [w for w in words if w.lower() in src_words]
    if len(survived) >= 2 or (len(survived) == 1 and len(words) >= 3):
        return "PARTIAL " + " ".join(survived)
    return ""

bad = 0
for num, title, sub in items:
    title = title.replace("\\'", "'")
    sub = sub.replace("\\'", "'")
    for kind, en in (("title", title), ("sub", sub)):
        idn = phrases.get(en)
        why = leftover(en, idn)
        if why:
            bad += 1
            shown = (idn or "")[:110]
            print(f"{num} {kind}: {why}")
            print(f"  EN {en[:110]}")
            print(f"  ID {shown}")
print("bad", bad)
