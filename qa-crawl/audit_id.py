"""Scan Indonesian Seerah source for leftover English and known bad phrases."""
import json, re
from collections import Counter

path = r"C:\Users\abe\Documents\Websites\Seerah\data\i18n\id.json"
data = json.load(open(path, encoding="utf-8"))
parts = data["parts"]
print("top keys", list(data.keys())[:20])
print("part count", len(parts))
p1 = parts["1"]
print("part1 keys", list(p1.keys()))

BAD = [
    "Semenanjung Korea",
    "AKU AKU AKU",
    "bidadari",
    "XSawsx",
    "khitan Nabi",
    "Pecahnya wahyu",
    "##IV.",
    "## IV.",
    "[SAW]",
    "[saw]",
    "[pbuh]",
    "[PBUH]",
    "Lesson Overview",
    "Key Facts",
    "Briefing:",
    "Historical Note",
    "the Prophet",
    "Arabian Peninsula",
]
# English function words that should be rare in Indonesian prose
EN = re.compile(
    r"\b(the|and|of|to|in|was|were|with|for|from|his|her|that|this|which|their)\b",
    re.I,
)

fields = ["briefingText", "statementOfFactsText"]
print("--- field presence ---")
for f in fields:
    missing = [n for n in range(1, 101) if not (parts.get(str(n), {}).get(f) or "").strip()]
    print(f, "missing", missing)

print("--- bad phrases ---")
for phrase in BAD:
    hits = []
    for n in range(1, 101):
        blob = "\n".join(str(parts.get(str(n), {}).get(f) or "") for f in fields)
        c = blob.lower().count(phrase.lower()) if phrase not in ("the Prophet",) else blob.count(phrase)
        if phrase == "the Prophet":
            c = blob.count(phrase)
        if c:
            hits.append(f"{n}:{c}")
    if hits:
        print(phrase, hits)

print("--- english-heavy briefings (function-word share) ---")
heavy = []
for n in range(1, 101):
    text = parts.get(str(n), {}).get("briefingText") or ""
    words = re.findall(r"[A-Za-z']+", text)
    if len(words) < 40:
        heavy.append((n, 0, len(words), "SHORT"))
        continue
    share = len(EN.findall(text)) / len(words)
    if share > 0.08:
        heavy.append((n, round(share, 3), len(words), "EN"))
print("heavy", heavy)

print("--- quiz / flashcards ---")
q_missing, f_missing = [], []
q_en, f_en = [], []
q_bad, f_bad = [], []
for n in range(1, 101):
    part = parts.get(str(n), {})
    quiz = part.get("quiz")
    cards = part.get("flashcards")
    if not quiz:
        q_missing.append(n)
    else:
        blob = json.dumps(quiz, ensure_ascii=False)
        words = re.findall(r"[A-Za-z']+", blob)
        share = (len(EN.findall(blob)) / len(words)) if words else 0
        if share > 0.12:
            q_en.append((n, round(share, 3)))
        for phrase in ("[SAW]", "[saw]", "bidadari", "AKU AKU", "XSawsx"):
            if phrase.lower() in blob.lower():
                q_bad.append((n, phrase))
    if not cards:
        f_missing.append(n)
    else:
        blob = json.dumps(cards, ensure_ascii=False)
        words = re.findall(r"[A-Za-z']+", blob)
        share = (len(EN.findall(blob)) / len(words)) if words else 0
        if share > 0.12:
            f_en.append((n, round(share, 3)))
        for phrase in ("[SAW]", "[saw]", "bidadari", "AKU AKU", "XSawsx"):
            if phrase.lower() in blob.lower():
                f_bad.append((n, phrase))
print("quiz missing", q_missing)
print("quiz english", q_en)
print("quiz bad", q_bad)
print("cards missing", f_missing)
print("cards english", f_en)
print("cards bad", f_bad)

print("--- IV headings ---")
for n in [14, 15, 23, 24]:
    text = parts[str(n)].get("briefingText") or ""
    for line in text.splitlines():
        if "IV" in line or "SAW" in line or "saw" in line:
            if line.strip().startswith("#") or "SAW" in line or "[saw]" in line:
                print(n, line[:180])

print("--- english-heavy facts ---")
heavy_f = []
for n in range(1, 101):
    text = parts.get(str(n), {}).get("statementOfFactsText") or ""
    words = re.findall(r"[A-Za-z']+", text)
    if len(words) < 20:
        heavy_f.append((n, 0, len(words), "SHORT"))
        continue
    share = len(EN.findall(text)) / len(words)
    if share > 0.08:
        heavy_f.append((n, round(share, 3), len(words), "EN"))
print("heavy facts", heavy_f)
