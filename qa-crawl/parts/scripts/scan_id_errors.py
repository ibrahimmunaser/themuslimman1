"""Dump Indonesian meaning-error contexts against the English source."""
import json, os, re, sys
sys.path.insert(0, os.path.dirname(__file__))
os.environ["QA_REV"] = "head"
from load_local import load_server_data

data = load_server_data("head")
out = []

def blob(n):
    p = data["id"][n]
    chunks = []
    for key in ("briefing", "facts", "studyGuide"):
        if p.get(key):
            chunks.append((key, p[key]))
    q = p.get("quiz") or {}
    for qu in q.get("questions") or []:
        bits = [qu.get("question") or "", qu.get("explanation") or "", qu.get("correct_answer") or ""]
        bits += qu.get("options") or []
        chunks.append(("quiz", "\n".join(bits)))
    f = p.get("flashcards") or {}
    for deck in ("easy", "medium", "full"):
        for c in f.get(deck) or []:
            chunks.append(("flash:" + deck, (c.get("side1") or "") + "\n" + (c.get("side2") or "")))
    return chunks

PATS = [
    ("khitan", "circumcision for seclusion"),
    ("bidadari", "nymph for angel"),
    ("Semenanjung Korea", "Korean peninsula"),
    ("Korea", "Korea"),
    ("penelepon", "telephone caller"),
    ("XSawsx", "broken honorific"),
    ("XRadiallah", "broken honorific"),
    ("AKU AKU", "III as I I I"),
    (r"#{1,6}(?![\s#])", "heading missing space"),
    ("Israel", "Israel"),
    ("Yayasan", "foundation org"),
    ("sunat", "circumcision"),
    ("wahyu pecah", "revelation broke"),
    ("Pecahnya", "break/pause"),
]

def en_blob(n):
    p = data["en"][n]
    parts = [p.get("briefing") or "", p.get("facts") or ""]
    q = p.get("quiz") or {}
    if isinstance(q, dict):
        for qu in q.get("questions") or []:
            parts.append(qu.get("question") or "")
            parts.append(qu.get("explanation") or "")
            parts += qu.get("options") or []
    f = p.get("flashcards") or {}
    if isinstance(f, dict):
        for deck in ("easy", "medium", "full"):
            for c in f.get(deck) or []:
                parts.append((c.get("side1") or "") + " " + (c.get("side2") or ""))
    return "\n".join(parts)

# empty cards / questions
for n in range(1, 101):
    f = data["id"][n].get("flashcards") or {}
    for deck in ("easy", "medium", "full"):
        for c in f.get(deck) or []:
            if not (c.get("side1") or "").strip() or not (c.get("side2") or "").strip():
                out.append(f"EMPTY card p{n} {deck} {c.get('id')} s1={c.get('side1')!r:.80} s2={c.get('side2')!r:.80}")
    q = data["id"][n].get("quiz") or {}
    for qu in q.get("questions") or []:
        opts = qu.get("options") or []
        if not (qu.get("question") or "").strip() or any(not (o or "").strip() for o in opts):
            out.append(f"EMPTY quiz p{n} Q{qu.get('question_number')} q={qu.get('question')!r:.60} opts={opts}")

out.append("--- patterns ---")
for n in range(1, 101):
    en = en_blob(n)
    for field, text in blob(n):
        for pat, label in PATS:
            if pat.startswith("##"):
                for m in re.finditer(pat, text):
                    line = text[max(0, m.start()-20):m.start()+60].replace("\n", " ")
                    out.append(f"p{n} {field} [{label}] {line}")
            else:
                for m in re.finditer(pat, text, re.I):
                    ctx = text[max(0, m.start()-40):m.end()+50].replace("\n", " ")
                    out.append(f"p{n} {field} [{label}] …{ctx}…")

path = r"C:\Users\abe\Documents\Websites\Seerah\qa-crawl\parts\cache\id_errors.txt"
open(path, "w", encoding="utf-8").write("\n".join(out))
print("lines", len(out), "bytes", os.path.getsize(path))
