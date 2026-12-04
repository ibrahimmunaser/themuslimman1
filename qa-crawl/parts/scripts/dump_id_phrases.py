import json, os
ROOT = r"C:\Users\abe\Documents\Websites\Seerah"
keys = [
    "The Conversions of Hamzah and Umar رضي الله عنهما",
    "Two Giants Embrace Islam",
    "The Foundation of the Madinan Community",
    "Building a New Civilization",
    "The Foundation of Islamic Society in Madinah",
    "Brotherhood, Mosque, and Market",
    "Force Dispositions at Uhud",
    "Strategy at the Foot of the Mountain",
    "The Mass Embrace of Islam",
    "All of Arabia Enters the Faith",
    "The Farewell Pilgrimage",
    "The Final Hajj of the Prophet ﷺ",
    "The Household of the Prophet ﷺ",
    "Those He Left Behind",
]
files = [
    r"seerah-mobile\seerah_app\assets\i18n\id.json",
    r"data\i18n\shell\id.json",
]
for rel in files:
    data = json.load(open(os.path.join(ROOT, rel), encoding="utf-8"))
    phrases = data.get("phrases") or {}
    ui = data.get("ui") or {}
    print("\n==", rel)
    for k in keys:
        if k in phrases:
            print("P", k, "=>", phrases[k])
        if k in ui:
            print("U", k, "=>", ui[k])
    print("XSawsx phrase keys:")
    for bucket, name in ((phrases, "P"), (ui, "U")):
        for k, v in bucket.items():
            if "XSawsx" in v or "XSawsx" in k:
                print(f"  {name} {k[:90]} => {v[:140]}")
