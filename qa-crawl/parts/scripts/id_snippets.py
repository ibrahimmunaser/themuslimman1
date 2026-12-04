import os, sys, re
sys.path.insert(0, os.path.dirname(__file__))
from load_local import load_server_data
data = load_server_data("head")

def show(n, needle, field=None):
    p = data["id"][n]
    texts = []
    if field:
        texts = [(field, p.get(field) or "")]
    else:
        texts = [("briefing", p.get("briefing") or ""), ("facts", p.get("facts") or "")]
        q = p.get("quiz") or {}
        texts.append(("quiz", json_quiz(q)))
        texts.append(("cards", json_cards(p.get("flashcards") or {})))
    for name, text in texts:
        for m in re.finditer(needle, text, re.I):
            print(f"\n--- p{n} {name} ---\n{text[max(0,m.start()-80):m.end()+120]}")

def json_quiz(q):
    bits = []
    for qu in (q or {}).get("questions") or []:
        bits.append(qu.get("question") or "")
        bits += qu.get("options") or []
    return "\n".join(bits)

def json_cards(f):
    bits = []
    for deck in ("easy", "medium", "full"):
        for c in f.get(deck) or []:
            bits.append((c.get("side1") or "") + " || " + (c.get("side2") or ""))
    return "\n".join(bits)

show(15, "khitan|bidadari|menyendiri|Malaikat|jeda|AKU|III")
print("\n\n==== P16 CARD ====")
show(16, "bidadari")
print("\n\n==== P12 HEAD ====")
show(12, "Yayasan")
print("\n\n==== P40 HEAD ====")
show(40, "Yayasan")
