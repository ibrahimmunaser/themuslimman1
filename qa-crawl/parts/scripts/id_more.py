import os, sys, re
sys.path.insert(0, os.path.dirname(__file__))
from load_local import load_server_data
data = load_server_data("head")

def grab(lang, n, needle, nshow=2):
    p = data[lang][n]
    texts = [p.get("briefing") or "", p.get("facts") or ""]
    q = p.get("quiz") or {}
    for qu in q.get("questions") or []:
        texts.append((qu.get("question") or "") + " | " + " / ".join(qu.get("options") or []))
    f = p.get("flashcards") or {}
    for deck in ("easy", "medium", "full"):
        for c in f.get(deck) or []:
            texts.append((c.get("side1") or "") + " || " + (c.get("side2") or ""))
    blob = "\n".join(texts)
    print(f"\n##### {lang} p{n} {needle}")
    c = 0
    for m in re.finditer(needle, blob, re.I):
        print(blob[max(0, m.start()-70):m.end()+90].replace("\n", " "))
        c += 1
        if c >= nshow:
            break
    if c == 0:
        print("  (none)")

grab("en", 15, r"Cover me|fear for myself|Wrap")
grab("en", 16, r"six hundred|600|wings")
grab("en", 93, r"Crucible")
# leftover latin headings that look English
p = data["id"]
print("\n##### leftover English-looking headings")
for n in range(1, 101):
    text = p[n].get("briefing") or ""
    for line in text.split("\n"):
        if re.match(r"^#{1,6}\s*[A-Z][a-z]+ [A-Za-z]", line) and re.search(r"\b(the|of|and|in|War|Study|Case)\b", line):
            print(n, line[:140])
