import html
import re
import subprocess

page = subprocess.check_output(
    ["curl.exe", "-sL", "-A", "SeerahApp/1.0", "https://alasmaulhusna.org/hi/"],
    timeout=90,
).decode("utf-8", "replace")
chunks = re.split(r'(?=<h2 class="allah-meaning")', page)
rows = []
for chunk in chunks[1:]:
    m = re.search(r'class="allah-meaning"[^>]*>(.*?)</h2>', chunk, flags=re.S)
    link = re.search(r'href="https://alasmaulhusna.org/([a-z0-9-]+)/"', chunk)
    if not m:
        continue
    gloss = html.unescape(re.sub(r"<[^>]+>", "", m.group(1)))
    gloss = re.sub(r"\s+", " ", gloss).strip()
    rows.append((link.group(1) if link else "?", gloss))
print("rows", len(rows))
dev = re.compile(r"[\u0900-\u097F]")
eng = 0
for i, (slug, gloss) in enumerate(rows, 1):
    kind = "HI" if dev.search(gloss) else "EN"
    if kind == "EN":
        eng += 1
    if kind == "EN" or i <= 5 or i in (67, 99):
        print(f"{i:02d} {kind} {slug:16} {gloss[:50]}")
print("english", eng, "hindi", len(rows) - eng)
