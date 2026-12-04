"""Flag Indonesian UI strings that are still English or awkward for Seerah chrome."""
import json, re

ui_path = r"C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\assets\i18n\id.json"
pack = json.load(open(ui_path, encoding="utf-8"))
ui = pack.get("ui", {})
phrases = pack.get("phrases", {})
print("ui", len(ui), "phrases", len(phrases))

EN = re.compile(
    r"\b(the|and|of|to|in|with|for|from|your|this|that|lesson|quiz|flashcards|progress|reference|briefing|settings)\b",
    re.I,
)
keys = [
    k for k in ui
    if re.search(r"lesson|progress|refer|quiz|flash|brief|part|seerah|home|resource|setting|study|fact|card", k, re.I)
]
print("--- seerah-ish ui ---")
for k in sorted(keys):
    v = ui[k]
    flag = ""
    if EN.search(v) and not re.search(r"[āīūḥṣḍṭẓ]", v):
        # still has english function words
        words = re.findall(r"[A-Za-z']+", v)
        if words and len(EN.findall(v)) / max(len(words), 1) > 0.15:
            flag = " EN"
    if v.strip() in {"Rumah", "Membatalkan", "Menutup", "Mencoba kembali", "Melanjutkan", "Complete Seerah"}:
        flag = " AWKWARD"
    if flag:
        print(f"{flag} {k} = {v[:140]}")

same = [(k, v) for k, v in phrases.items() if v.strip() == k.strip() and re.search(r"[A-Za-z]", k)]
print("phrases identical to english", len(same))
for k, v in same[:40]:
    print(" =", k[:120])
