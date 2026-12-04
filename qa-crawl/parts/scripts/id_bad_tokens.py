import os, sys, re
sys.path.insert(0, os.path.dirname(__file__))
from load_local import load_server_data
data = load_server_data("head")

def blob(lang, n):
    p = data[lang][n]
    bits = [p.get("briefing") or "", p.get("facts") or ""]
    q = p.get("quiz") or {}
    for qu in q.get("questions") or []:
        bits.append(qu.get("question") or "")
        bits += qu.get("options") or []
        bits.append(qu.get("explanation") or "")
    f = p.get("flashcards") or {}
    for deck in ("easy", "medium", "full"):
        for c in f.get(deck) or []:
            bits.append((c.get("side1") or "") + " || " + (c.get("side2") or ""))
    return "\n".join(bits)

tokens = [r"\[kanan\]", r"\[kiri\]", r"\[pbuh\]", r"\[R\]", r"\[r\]", r"Khalifah Quraisy", r"\[SAW\]"]
for rx in tokens:
    print("\n==", rx)
    for n in range(1, 101):
        t = blob("id", n)
        if re.search(rx, t):
            m = re.search(r".{30}" + rx + r".{40}", t)
            print(f" p{n}: {m.group(0).replace(chr(10),' ') if m else 'hit'}")

# English around the conversion headings
for n, needle in (
    (25, "Important"),
    (26, "Hamzah"),
    (35, "tribal"),
    (36, "Abdullah"),
    (39, "Salam"),
    (42, "Disposition"),
    (55, "disposition"),
    (71, "Yemen"),
    (76, "Negus"),
    (84, "Abu Sufyan"),
    (85, "disposition"),
    (88, "Adi"),
    (92, "pilgrimage"),
    (14, "Disposition"),
):
    en = blob("en", n)
    print(f"\n## EN p{n} {needle}")
    i = en.lower().find(needle.lower())
    if i < 0:
        # try first heading-like
        print("  not found")
    else:
        print(" ", en[max(0,i-40):i+120].replace("\n"," "))
