import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from load_local import load_server_data
data = load_server_data("head")

def en_all(n):
    p = data["en"][n]
    bits = [p.get("briefing") or "", p.get("facts") or ""]
    q = p.get("quiz") or {}
    if isinstance(q, dict):
        for qu in q.get("questions") or []:
            bits.append(qu.get("question") or "")
            bits += qu.get("options") or []
            bits.append(qu.get("explanation") or "")
    f = p.get("flashcards") or {}
    if isinstance(f, dict):
        for deck in ("easy", "medium", "full"):
            for c in f.get(deck) or []:
                bits.append((c.get("side1") or "") + " || " + (c.get("side2") or ""))
    return "\n".join(bits)

needles = {
    1: ["Arabian Peninsula", "peninsula"],
    12: ["Hashim", "Found"],
    13: ["circumcis", "khitān", "khitan"],
    15: ["seclusion", "angel", "III", "pause"],
    16: ["angel", "houri", "form"],
    34: ["caller", "Israel", "Isra"],
    40: ["Found", "society", "community"],
    88: ["caller"],
    96: ["peninsula", "Arab"],
}
for n, words in needles.items():
    text = en_all(n)
    print(f"\n===== PART {n} =====")
    low = text.lower()
    for w in words:
        i = 0
        c = 0
        while c < 3:
            j = low.find(w.lower(), i)
            if j < 0:
                break
            print(f"  [{w}] …{text[max(0,j-50):j+80].replace(chr(10),' ')}…")
            i = j + len(w)
            c += 1

# empty card english answers for part 10
en_f = data["en"][10]["flashcards"]
id_f = data["id"][10]["flashcards"]
print("\n===== P10 EMPTY =====")
for deck in ("easy", "medium", "full"):
    for c in id_f.get(deck) or []:
        if (c.get("side2") or "").strip():
            continue
        # match by id
        hit = None
        for ec in en_f.get(deck) or []:
            if ec.get("id") == c.get("id"):
                hit = ec
                break
        print(deck, c.get("id"))
        print("  ID Q:", c.get("side1"))
        if hit:
            print("  EN Q:", hit.get("side1"))
            print("  EN A:", hit.get("side2"))
        else:
            print("  no en match")
