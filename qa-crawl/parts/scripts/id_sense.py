"""Find Indonesian lines that likely say the wrong thing about the Seerah."""
import os, re, sys
sys.path.insert(0, os.path.dirname(__file__))
from load_local import load_server_data

data = load_server_data("head")
out = []

# (id regex, label, english regex that makes the hit a false alarm)
SUSPECT = [
    (r"\b[Kk]orea\b", "Korea"),
    (r"\b[Ii]srael\b", "Israel"),
    (r"[Bb]idadari", "nymph"),
    (r"\bkhitan\b|\bmengkhitan\b|\bdisunat\b", "circumcision"),
    (r"penelepon|telepon", "phone"),
    (r"XSawsx|XRadiallah|XPNX|XPP", "token"),
    (r"\bYayasan\b", "charity-foundation"),
    (r"\b[Pp]ertobatan\b", "repentance"),
    (r"\b[Pp]elukan\b|\bmemeluk\b", "hug/embrace"),
    (r"\b[Zz]iarah\b", "visitation"),
    (r"[Dd]isposisi", "disposition"),
    (r"[Aa]pokali", "apocalypse"),
    (r"air lumpur", "mud-water"),
    (r"gereja|misa\b", "church"),
    (r"Semenanjung (?!Arab)", "wrong peninsula"),
    (r"\bjam tangan\b", "wristwatch"),
    (r"AKU AKU", "roman III"),
    (r"(?m)^#{1,6}[^\s#]", "heading stuck"),
]

def pieces(lang, n):
    p = data[lang][n]
    items = []
    for key in ("briefing", "facts", "studyGuide"):
        if p.get(key):
            items.append((key, p[key]))
    q = p.get("quiz") or {}
    bits = []
    for qu in q.get("questions") or []:
        bits.append(qu.get("question") or "")
        bits.append(qu.get("explanation") or "")
        bits += qu.get("options") or []
        bits.append(qu.get("correct_answer") or "")
    if bits:
        items.append(("quiz", "\n".join(bits)))
    f = p.get("flashcards") or {}
    cards = []
    for deck in ("easy", "medium", "full"):
        for c in f.get(deck) or []:
            cards.append((c.get("side1") or "") + " || " + (c.get("side2") or ""))
    if cards:
        items.append(("cards", "\n".join(cards)))
    return items

def en_text(n):
    return "\n".join(t for _, t in pieces("en", n))

# structural
for n in range(1, 101):
    en, idn = data["en"][n], data["id"][n]
    ef = [ln.strip() for ln in (en.get("facts") or "").splitlines() if ln.strip()]
    idf = [ln.strip() for ln in (idn.get("facts") or "").splitlines() if ln.strip()]
    if abs(len(ef) - len(idf)) >= 3:
        out.append(f"FACTS COUNT p{n} en {len(ef)} id {len(idf)}")
    eq = (en.get("quiz") or {}).get("questions") or []
    iq = (idn.get("quiz") or {}).get("questions") or []
    if len(eq) != len(iq):
        out.append(f"QUIZ COUNT p{n} en {len(eq)} id {len(iq)}")
    for i, (a, b) in enumerate(zip(eq, iq), 1):
        if len(a.get("options") or []) != len(b.get("options") or []):
            out.append(f"QUIZ OPTS p{n} Q{i} en {len(a.get('options') or [])} id {len(b.get('options') or [])}")
        # correct answer must be one of the options
        ca = (b.get("correct_answer") or "").strip()
        opts = [o.strip() for o in (b.get("options") or [])]
        if ca and ca not in opts:
            out.append(f"QUIZ KEY p{n} Q{i} correct not in options: {ca[:80]!r}")
        if not (b.get("question") or "").strip() or any(not (o or "").strip() for o in opts):
            out.append(f"QUIZ EMPTY p{n} Q{i}")
    for deck in ("easy", "medium", "full"):
        ec = (en.get("flashcards") or {}).get(deck) or []
        ic = (idn.get("flashcards") or {}).get(deck) or []
        if len(ec) != len(ic):
            out.append(f"CARDS COUNT p{n} {deck} en {len(ec)} id {len(ic)}")
        for c in ic:
            if not (c.get("side1") or "").strip() or not (c.get("side2") or "").strip():
                out.append(f"CARD EMPTY p{n} {deck} {c.get('id')}")

out.append("--- SUSPECT ---")
for n in range(1, 101):
    en = en_text(n).lower()
    for field, text in pieces("id", n):
        for rx, label in SUSPECT:
            for m in re.finditer(rx, text):
                ctx = text[max(0, m.start()-50):m.end()+60].replace("\n", " ")
                out.append(f"p{n} {field} [{label}] {ctx}")

path = r"C:\Users\abe\Documents\Websites\Seerah\qa-crawl\parts\cache\id_sense.txt"
open(path, "w", encoding="utf-8").write("\n".join(out))
print("lines", len(out))
