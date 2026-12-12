"""Match published Wikipedia glosses to the app's 99 names."""
import re
from pathlib import Path

ROOT = Path(__file__).parent
WIKI = ROOT / "wikis"

APP = [
    "الرحمن", "الرحيم", "الملك", "القدوس", "السلام", "المؤمن", "المهيمن", "العزيز",
    "الجبار", "المتكبر", "الخالق", "البارئ", "المصور", "الغفار", "القهار", "الوهاب",
    "الرزاق", "الفتاح", "العليم", "القابض", "الباسط", "الخافض", "الرافع", "المعز",
    "المذل", "السميع", "البصير", "الحكم", "العدل", "اللطيف", "الخبير", "الحليم",
    "العظيم", "الغفور", "الشكور", "العلي", "الكبير", "الحفيظ", "المقيت", "الحسيب",
    "الجليل", "الكريم", "الرقيب", "المجيب", "الواسع", "الحكيم", "الودود", "المجيد",
    "الباعث", "الشهيد", "الحق", "الوكيل", "القوي", "المتين", "الولي", "الحميد",
    "المحصي", "المبدئ", "المعيد", "المحيي", "المميت", "الحي", "القيوم", "الواجد",
    "الماجد", "الواحد", "الأحد", "الصمد", "القادر", "المقتدر", "المقدم", "المؤخر",
    "الأول", "الآخر", "الظاهر", "الباطن", "الوالي", "المتعال", "البر", "التواب",
    "المنتقم", "العفو", "الرؤوف", "مالك الملك", "ذو الجلال والإكرام", "المقسط",
    "الجامع", "الغني", "المغني", "المانع", "الضار", "النافع", "النور", "الهادي",
    "البديع", "الباقي", "الوارث", "الرشيد", "الصبور",
]


def norm(s, dagger="alif"):
    if dagger == "alif":
        s = s.replace("\u0670", "ا")
    else:
        s = s.replace("\u0670", "")
    s = re.sub(r"[\u064B-\u0652\u0640\u06D6-\u06ED\u08D3-\u08FF]", "", s)
    s = s.replace("أ", "ا").replace("إ", "ا").replace("آ", "ا").replace("ٱ", "ا")
    s = s.replace("ى", "ي").replace("ی", "ي").replace("ة", "ه").replace("ک", "ك")
    s = s.replace("ؤ", "و").replace("ئ", "ي").replace("ء", "")
    s = s.replace("وو", "و")
    s = re.sub(r"[^\u0621-\u064A ]", "", s)
    return re.sub(r"\s+", " ", s).strip()


NORMS = {norm(a): i for i, a in enumerate(APP)}
NORMS[norm("المتعالي")] = APP.index("المتعال")


def clean(text):
    text = re.sub(r"<ref[^>]*>.*?</ref>", "", text, flags=re.S)
    text = re.sub(r"<ref[^/]*/>", "", text)
    text = re.sub(r"\{\{[^}]*\}\}", "", text)
    text = re.sub(r"\[\[(?:[^|\]]*\|)?([^\]]*)\]\]", r"\1", text)
    text = re.sub(r"'''+|''", "", text)
    text = text.replace("&lrm;", "").replace("<br>", " ").replace("<br/>", " ")
    text = text.replace("\u00ad", "")
    text = re.sub(r"\s+", " ", text).strip(" |*")
    return text


def _token_hits(blob, dagger):
    tokens = norm(blob, dagger).split()
    found = []
    for key, idx in NORMS.items():
        words = key.split()
        n = len(words)
        for i in range(len(tokens) - n + 1):
            if tokens[i : i + n] == words:
                found.append((len(key.replace(" ", "")), idx))
                break
    return found


def _flat_hits(blob, dagger):
    """Whole-string match for names that are written without the usual spaces."""
    flat = norm(blob, dagger).replace(" ", "")
    found = []
    for key, idx in NORMS.items():
        compact = key.replace(" ", "")
        if " " in key and compact in flat:
            found.append((len(compact), idx))
    return found


def match_arabic(blob):
    hits = _token_hits(blob, "alif") + _token_hits(blob, "strip")
    if not hits:
        hits = _flat_hits(blob, "alif") + _flat_hits(blob, "strip")
    if not hits:
        return None
    hits.sort(reverse=True)
    # Prefer the longest name so الملك is not taken from مالك الملك.
    if len(hits) > 1 and hits[0][0] == hits[1][0] and hits[0][1] != hits[1][1]:
        return None
    return hits[0][1]


def rows_of(text):
    parts = re.split(r"\n\|-", text)
    return parts


def report(lang, found):
    missing = [APP[i] for i in range(99) if i not in found]
    print(f"{lang}: {len(found)}/99 missing {missing[:8]}")


def parse_pipe_rows(text, meaning_index):
    found = {}
    for row in rows_of(text):
        cells = [c.strip() for c in row.split("||")]
        if len(cells) <= meaning_index:
            cells = [c.strip() for c in re.split(r"\n\|", row)]
        blob = " ".join(cells)
        idx = match_arabic(blob)
        if idx is None or idx in found:
            continue
        # meaning cell: last non-empty that is not mostly arabic
        if meaning_index < len(cells):
            meaning = clean(cells[meaning_index])
        else:
            continue
        if meaning and not re.fullmatch(r"[\u0600-\u06FF\s]+", meaning):
            found[idx] = meaning.split("<")[0].strip()
        elif meaning and meaning_index == -1:
            found[idx] = meaning
    return found


def cells_of(row):
    if "||" in row:
        return [c.strip() for c in row.split("||")]
    return [c.strip() for c in re.split(r"\n\|", row)]


def first_gloss(text, limit=90):
    text = re.split(r"<br\s*/?>", text, maxsplit=1)[0]
    text = clean(text)
    text = re.split(r"<", text)[0].strip(" .")
    # Keep the first clause when the source wrote a paragraph.
    piece = re.split(r"[.۔]", text)[0].strip()
    if len(piece) > limit:
        piece = re.split(r"[,،]", piece)[0].strip()
    return piece


def parse_column(path, arabic_i, meaning_i):
    found = {}
    for row in rows_of(path.read_text(encoding="utf-8")):
        cells = cells_of(row)
        if len(cells) <= max(arabic_i, meaning_i):
            continue
        idx = match_arabic(cells[arabic_i])
        if idx is None or idx in found:
            continue
        gloss = first_gloss(cells[meaning_i])
        if gloss:
            found[idx] = gloss
    return found


def parse_multiline(path, meaning_after_arabic=True):
    """Spanish and Malay: Arabic sits on its own line, gloss is the next cell."""
    found = {}
    for row in rows_of(path.read_text(encoding="utf-8")):
        cells = cells_of(row)
        for i, cell in enumerate(cells):
            idx = match_arabic(cell)
            if idx is None or idx in found:
                continue
            # Skip a cell that is only a number or a latin name.
            if not re.search(r"[\u0621-\u064A]", cell):
                continue
            nxt = cells[i + 1] if i + 1 < len(cells) else ""
            gloss = first_gloss(nxt)
            if gloss and not re.search(r"[\u0621-\u064A]", gloss):
                found[idx] = gloss
                break
    return found


def parse_hi():
    found = {}
    text = (WIKI / "hi.txt").read_text(encoding="utf-8")
    for row in rows_of(text):
        m = re.search(r"Audio\|(\d{2})-", row)
        if not m:
            continue
        idx = int(m.group(1)) - 1
        if not 0 <= idx <= 98 or idx in found:
            continue
        glosses = []
        for cell in cells_of(row):
            g = re.sub(r"</?big>", "", clean(cell))
            for run in re.findall(r"[\u0900-\u097F][\u0900-\u097F \-’']{0,50}", g):
                run = run.strip(" -’'")
                if len(run) < 2 or len(run) > 40:
                    continue
                if re.match(r"^(अर|अल|आल|अस|अज|अन|अह|अम|अक|अफ़|अफ|अत|अध|अब|अश|अव|अज़|अद|अथ|अख|अग|अच|अप|अय|अज़)-", run):
                    continue
                if re.search(r"शास्त्रीय|लिखित|कुरान|सूर|अध्याय", run):
                    continue
                glosses.append(run)
        if glosses:
            found[idx] = glosses[0]
    return found


def parse_ar():
    found = {}
    text = (WIKI / "ar.txt").read_text(encoding="utf-8")
    section = text.split("== حسب رواية الوليد بن مسلم ==")[1].split("\n==")[0]
    for line in section.splitlines():
        if ":" not in line:
            continue
        head, _, tail = line.partition(":")
        names = re.findall(r"\[\[(?:[^|\]]*\|)?([^\]]+)\]\]", head)
        idxs = []
        for name in names:
            idx = match_arabic(name)
            if idx is not None and idx not in idxs and idx not in found:
                idxs.append(idx)
        if not idxs:
            continue
        # One short clause per name when the source explains a pair.
        clauses = [c.strip() for c in re.split(r"،|؛", clean(tail)) if c.strip()]
        if len(idxs) == 1:
            found[idxs[0]] = clauses[0] if clauses else first_gloss(tail, 60)
        else:
            for n, idx in enumerate(idxs):
                found[idx] = clauses[n] if n < len(clauses) else clauses[-1]
    return found


def main():
    import json

    all_found = {
        "de": parse_column(WIKI / "de.txt", 1, 3),
        "fa": parse_column(WIKI / "fa.txt", 1, 2),
        "tr": parse_column(WIKI / "tr.txt", 2, 3),
        "bn": parse_column(WIKI / "bn.txt", 1, 3),
        "ru": parse_column(WIKI / "ru.txt", 2, 4),
        "es": parse_multiline(WIKI / "es.txt"),
        "ms": parse_multiline(WIKI / "ms.txt"),
        "hi": parse_hi(),
        "ar": parse_ar(),
    }
    out = {}
    for lang, found in all_found.items():
        report(lang, found)
        print("  ", [found.get(i, "—") for i in (0, 1, 19, 54, 82, 98)])
        out[lang] = [found.get(i, "") for i in range(99)]
    (ROOT / "name-glosses.json").write_text(
        json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8"
    )


if __name__ == "__main__":
    main()
