"""Build the Dart name-meaning tables from the published lists already checked."""
import html
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).parent
OUT = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app"
    r"\lib\features\dua_library\data\allah_name_meanings.dart"
)
GLOSSES = json.loads((ROOT / "name-glosses.json").read_text(encoding="utf-8"))

SOURCES = {
    "fr": "https://alasmaulhusna.org/fr/",
    "ur": "https://alasmaulhusna.org/ur/",
    "ms": "https://alasmaulhusna.org/ms/",
    "fa": "https://alasmaulhusna.org/fa/",
    "ar": "https://alasmaulhusna.org/ar/",
}


def fetch(url):
    return subprocess.check_output(
        ["curl.exe", "-sL", "-A", "SeerahApp/1.0", url],
        timeout=90,
    ).decode("utf-8", "replace")


def unescape(text):
    text = html.unescape(text)
    text = text.replace("\u00ad", "").replace("\xa0", " ")
    text = re.sub(r"\s+", " ", text).strip()
    # Drop a leading English label left on one Urdu heading.
    text = re.sub(r"^(?:The|El|Al|Ar|As)\s+[A-Za-z'’\- ]+\s+(?=[\u0600-\u06FF])", "", text)
    return text.strip(" .")


def headings(page):
    found = re.findall(r'class="allah-meaning"[^>]*>(.*?)</h2>', page, flags=re.S)
    return [unescape(re.sub(r"<[^>]+>", "", item)) for item in found]


def chinese():
    raw = json.loads((ROOT / "wikis" / "zh-raw.json").read_text(encoding="utf-8"))
    text = raw["parse"]["wikitext"]["*"]
    found = {}
    for row in re.split(r"\n\|-", text):
        m = re.search(r"Audio\|(\d{2})", row)
        if not m:
            continue
        idx = int(m.group(1)) - 1
        cells = [c.strip() for c in row.split("||")]
        if len(cells) < 4:
            continue
        gloss = cells[3]
        gloss = re.sub(r"\{\{[^}]*\}\}", "", gloss)
        gloss = re.sub(r"\[\[(?:[^|\]]*\|)?([^\]]*)\]\]", r"\1", gloss)
        gloss = re.sub(r"<[^>]+>", "", gloss)
        gloss = unescape(gloss)
        if gloss and idx not in found and 0 <= idx <= 98:
            found[idx] = gloss
    rows = [found.get(i, "") for i in range(99)]
    if any(not row for row in rows):
        missing = [i + 1 for i, row in enumerate(rows) if not row]
        raise SystemExit(f"zh missing {missing}")
    try:
        import zhconv

        rows = [zhconv.convert(row, "zh-cn") for row in rows]
    except ImportError:
        print("zhconv missing; keeping traditional Chinese")
    return rows


def swahili():
    path = Path(
        r"C:\Users\abe\.cursor\projects\c-Users-abe-Documents-Websites-Seerah"
        r"\agent-tools\eba6c02f-09f8-489f-8043-adaa61bb3d55.txt"
    )
    md = json.loads(path.read_text(encoding="utf-8"))["markdown"]
    # **ar-RAHMAN (Mwingi wa rehema)**
    rows = re.findall(r"\*\*[^*]{0,40}\(([^)]+)\)\*\*", md)
    rows = [unescape(row) for row in rows]
    return rows


def dart_list(rows):
    lines = []
    for row in rows:
        escaped = row.replace("\\", r"\\").replace("'", r"\'")
        lines.append(f"    '{escaped}',")
    return "\n".join(lines)


def main():
    tables = {}
    for lang in ("de", "es", "bn", "ru", "tr"):
        rows = GLOSSES[lang]
        if lang == "tr":
            # Turkish Wikipedia omits Al-Ahad. The same name is "Tek"
            # on the published Turkish list (alasmaulhusna.org/tr).
            empty = [i for i, row in enumerate(rows) if not row]
            if empty != [66]:
                raise SystemExit(f"tr gaps {empty}")
            rows[66] = "Tek"
        if len(rows) != 99 or any(not row for row in rows):
            raise SystemExit(f"{lang} incomplete")
        tables[lang] = rows

    for lang, url in SOURCES.items():
        rows = headings(fetch(url))
        print(lang, len(rows), rows[0], rows[-1])
        if len(rows) != 99:
            raise SystemExit(f"{lang} has {len(rows)}")
        tables[lang] = rows

    tables["zh"] = chinese()
    print("zh", tables["zh"][0], tables["zh"][-1])

    sw = swahili()
    print("sw", len(sw), sw[:3], sw[-3:] if sw else None)
    if len(sw) == 99:
        tables["sw"] = sw

    order = ["ar", "fr", "ms", "zh", "ru", "sw", "es", "de", "tr", "ur", "bn", "fa"]
    order = [lang for lang in order if lang in tables]
    body = []
    for lang in order:
        body.append(f"  '{lang}': [\n{dart_list(tables[lang])}\n  ],")
    source_note = """/// Short meanings of the 99 names, in the same order as [kAllahNames].
///
/// Each list is a published gloss in that language, in the Tirmidhi order
/// the app uses (Ar-Rahman first, As-Sabur last). English stays on
/// [AllahName.meaning]. Indonesian stays in allah_name_meanings_id.dart.
/// Hindi and any language missing here still show the English meaning.
const kAllahNameMeanings = <String, List<String>>{
"""
    text = source_note + "\n".join(body) + "\n};\n"
    OUT.write_text(text, encoding="utf-8")
    print("wrote", OUT, "langs", order)


if __name__ == "__main__":
    main()
