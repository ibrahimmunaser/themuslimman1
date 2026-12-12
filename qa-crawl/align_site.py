"""Pair each site heading with the name page it links to."""
import html
import re
import subprocess

URLS = {
    "fr": "https://alasmaulhusna.org/fr/",
    "tr": "https://alasmaulhusna.org/tr/",
    "bn": "https://alasmaulhusna.org/bn/",
    "fa": "https://alasmaulhusna.org/fa/",
    "zh": "https://alasmaulhusna.org/zh/",
}


def fetch(url):
    return subprocess.check_output(
        ["curl.exe", "-sL", "-A", "SeerahApp/1.0", url],
        timeout=90,
    ).decode("utf-8", "replace")


def pairs(page):
    # The name link sits just before or after the meaning heading.
    chunks = re.split(r'(?=<h2 class="allah-meaning")', page)
    out = []
    for chunk in chunks[1:]:
        m = re.search(r'class="allah-meaning"[^>]*>(.*?)</h2>', chunk, flags=re.S)
        link = re.search(r'href="https://alasmaulhusna.org/([a-z0-9-]+)/"', chunk)
        if not m:
            continue
        gloss = html.unescape(re.sub(r"<[^>]+>", "", m.group(1)))
        gloss = re.sub(r"\s+", " ", gloss).strip()
        out.append((link.group(1) if link else "?", gloss))
    return out


if __name__ == "__main__":
    for lang, url in URLS.items():
        try:
            page = fetch(url)
        except Exception as e:
            print(lang, "FAIL", e)
            continue
        rows = pairs(page)
        print(f"\n== {lang} {len(rows)} status-ish {page[:80]!r}")
        for i, (slug, gloss) in enumerate(rows, 1):
            if i in (1, 2, 3, 20, 21, 22, 42, 66, 67, 83, 91, 99) or "Généreux" in gloss:
                print(f"  {i:02d} {slug:24} {gloss[:70]}")
