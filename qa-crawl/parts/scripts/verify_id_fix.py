import json, os
ROOT = r"C:\Users\abe\Documents\Websites\Seerah"
files = [
    r"seerah-mobile\seerah_app\assets\i18n\id.json",
    r"data\i18n\shell\id.json",
    r"data\i18n\id.json",
]
bad = ["XSawsx", "Pertobatan Hamzah", "Yayasan Komunitas", "Yayasan Masyarakat", "Disposisi Paksa", "Pelukan Islam", "Ziarah Perpisahan", "air lumpur"]
keys = [
    "The Conversions of Hamzah and Umar رضي الله عنهما",
    "The Foundation of the Madinan Community",
    "The Foundation of Islamic Society in Madinah",
    "Force Dispositions at Uhud",
    "The Mass Embrace of Islam",
    "The Farewell Pilgrimage",
    "The Household of the Prophet ﷺ",
]
for rel in files:
    data = json.load(open(os.path.join(ROOT, rel), encoding="utf-8"))
    raw = open(os.path.join(ROOT, rel), encoding="utf-8").read()
    print("\n", rel)
    for b in bad:
        print(f"  {b}: {raw.count(b)}")
    phrases = data.get("phrases") or {}
    for k in keys:
        if k in phrases:
            print(" ", phrases[k][:90])
