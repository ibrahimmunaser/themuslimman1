"""Correct confirmed Indonesian mistranslations in data/i18n/id.json.

Replacements are meaning fixes checked against the English source.
Circumcision (khitan) in part 13 is left alone: the English says he was circumcised.
Banu Israel in part 34 is left alone: the English says the Children of Israel.
"""
import json
import os
import re

PATH = r"C:\Users\abe\Documents\Websites\Seerah\data\i18n\id.json"

ANSWERS = {
    "Part_10__16": "Serangan dan peperangan.",
    "Part_10__4": "Permusuhan itu dihentikan.",
    "Part_10__22": "Membanggakan diri.",
    "Part_10__6": "Ukāẓ.",
    "Part_10__9": "Terbatas.",
    "Part_10__18": "Suku-suku gurun.",
}

# Longer phrases first.
REPLACEMENTS = [
    ("Semenanjung Korea", "Jazirah Arab"),
    ("dalam wujud bidadari", "dalam wujud malaikatnya yang asli"),
    ("Yayasan Hasyim: Hashim bin Abd Manaf", "Cikal Bakal Hasyimiyah: Hasyim bin Abd Manaf"),
    ("Yayasan Masyarakat Islam di Madinah", "Pembentukan Masyarakat Islam di Madinah"),
    ("Aku sendiri yang mengkhawatirkannya.", "Aku takut akan diriku sendiri."),
    ("Lindungi aku, lindungi aku", "Selimuti aku, selimuti aku"),
    ("“Lindungi aku, lindungi aku.”", "“Selimuti aku, selimuti aku.”"),
    ("Crucible of War", "Ujian Perang"),
    ("XSawsx", "ﷺ"),
    ("penelepon", "penyeru"),
    ("Penelepon", "Penyeru"),
]


def fix_text(text):
    if not isinstance(text, str) or not text:
        return text, 0
    n = 0
    for old, new in REPLACEMENTS:
        c = text.count(old)
        if c:
            text = text.replace(old, new)
            n += c
    # "#IV." and "#Title" -> a space after the hashes. Do not touch mid-line #.
    def heading(m):
        return m.group(1) + " " + m.group(2)
    new_text, c = re.subn(r"(?m)^(#{1,6})([^\s#])", heading, text)
    return new_text, n + c


def walk(obj, stats):
    if isinstance(obj, dict):
        # empty flashcard answers, matched by id
        if obj.get("id") in ANSWERS and not (obj.get("side2") or "").strip():
            obj["side2"] = ANSWERS[obj["id"]]
            stats["cards"] += 1
        for k, v in list(obj.items()):
            if isinstance(v, str):
                nv, c = fix_text(v)
                if c:
                    obj[k] = nv
                    stats["repl"] += c
            else:
                walk(v, stats)
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            if isinstance(v, str):
                nv, c = fix_text(v)
                if c:
                    obj[i] = nv
                    stats["repl"] += c
            else:
                walk(v, stats)


def main():
    raw = open(PATH, encoding="utf-8").read()
    data = json.loads(raw)
    stats = {"repl": 0, "cards": 0}
    walk(data["parts"], stats)
    # Keep it compact. The source file is one JSON document.
    out = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    # The source uses a space after ":" and "," in the minified style? Check.
    # Preserve a trailing newline if the source had one.
    if raw.endswith("\n") and not out.endswith("\n"):
        out += "\n"
    open(PATH, "w", encoding="utf-8", newline="\n").write(out)
    print(stats)
    # confirm the bad tokens are gone, and circumcision remains
    text = open(PATH, encoding="utf-8").read()
    for token in ("Semenanjung Korea", "XSawsx", "penelepon", "wujud bidadari", "Yayasan Hasyim", "Yayasan Masyarakat", "Crucible of War", "Lindungi aku"):
        print(f"  left {token!r}: {text.count(token)}")
    print("  khitan still present:", text.lower().count("khitan"))
    print("  Bani Israel still present:", "Bani Israel" in text)


if __name__ == "__main__":
    main()
