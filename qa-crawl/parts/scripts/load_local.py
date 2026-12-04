"""Loads every local (repository) source the app/server use for the 100 parts.

Nothing here touches the network. Sources and where each language comes from:

TITLES shown by the mobile app (all bundled, none from the API):
  en  -> lib/core/data/parts_data.dart  (PartModel.title / subtitle)
  ar  -> same file, titleAr / subtitleAr
  fr  -> lib/core/data/parts_titles_fr.dart (kPartTitlesFr)
  12 pack langs -> assets/i18n/<lang>.json  "phrases"[<English title>]  (English if missing),
                   then localizeNumerals()

LESSON TEXT / QUIZ / FLASHCARDS served by the API:
  en  -> lib/part-content-data.ts (briefing + facts); quiz & flashcards live in R2
         (local copies: scripts/ar-source/en-quizzes.json, en-flashcards.json)
  ar  -> lib/part-content-data-ar.ts, lib/ar-quizzes, lib/ar-flashcards (R2 fallback)
  fr  -> lib/part-content-data-fr.ts, lib/fr-quizzes, lib/fr-flashcards (null if missing)
  12 pack langs -> data/i18n/<lang>.json (English fallback if the part is missing)
"""
import json
import os
import re

from common import APP, LANGS, LOCAL, PACK_LANGS, ROOT

_NATIVE = {"ar": "٠١٢٣٤٥٦٧٨٩", "fa": "۰۱۲۳۴۵۶۷۸۹", "ur": "۰۱۲۳۴۵۶۷۸۹", "bn": "০১২৩৪৫৬৭৮৯", "hi": "०१२३४५६७८९"}
_ZH = "零一二三四五六七八九"


def zh_num(n):
    if n < 0 or n > 9999:
        return str(n)
    if n < 10:
        return _ZH[n]
    if n < 20:
        return "十" if n == 10 else "十" + _ZH[n % 10]
    if n < 100:
        return _ZH[n // 10] + "十" + ("" if n % 10 == 0 else _ZH[n % 10])
    if n < 1000:
        h, rest = divmod(n, 100)
        if rest == 0:
            return _ZH[h] + "百"
        if rest < 10:
            return _ZH[h] + "百零" + _ZH[rest]
        return _ZH[h] + "百" + zh_num(rest)
    t, rest = divmod(n, 1000)
    if rest == 0:
        return _ZH[t] + "千"
    if rest < 100:
        return _ZH[t] + "千零" + zh_num(rest)
    return _ZH[t] + "千" + zh_num(rest)


def localize_numerals(lang, text):
    """Port of lib/l10n/course_numbers.dart localizeNumerals()."""
    if lang == "zh":
        return re.sub(r"\d+", lambda m: zh_num(int(m.group(0))) if int(m.group(0)) <= 9999 else m.group(0), text)
    d = _NATIVE.get(lang)
    if not d:
        return text
    return re.sub(r"[0-9]", lambda m: d[int(m.group(0))], text)


def _dart_str(s):
    return s.replace("\\'", "'").replace('\\"', '"').replace("\\\\", "\\")


def load_app_parts():
    """Parse PARTS from parts_data.dart -> {n: {title, subtitle, titleAr, subtitleAr, era, description}}"""
    src = open(os.path.join(APP, "lib", "core", "data", "parts_data.dart"), encoding="utf-8").read()
    parts = {}
    s = r"'((?:[^'\\]|\\.)*)'"
    rx = re.compile(
        r"PartModel\(partNumber:\s*(\d+),\s*title:\s*" + s + r",\s*subtitle:\s*" + s + r",\s*titleAr:\s*" + s
        + r",\s*subtitleAr:\s*" + s + r",\s*era:\s*" + s + r",\s*description:\s*" + s
    )
    for m in rx.finditer(src):
        n = int(m.group(1))
        parts[n] = {
            "title": _dart_str(m.group(2)), "subtitle": _dart_str(m.group(3)),
            "titleAr": _dart_str(m.group(4)), "subtitleAr": _dart_str(m.group(5)),
            "era": m.group(6), "description": _dart_str(m.group(7)),
        }
    raw_count = len(re.findall(r"PartModel\(partNumber:", src))
    return parts, raw_count


def load_app_titles_fr():
    src = open(os.path.join(APP, "lib", "core", "data", "parts_titles_fr.dart"), encoding="utf-8").read()
    out = {}
    s = r"'((?:[^'\\]|\\.)*)'"
    for m in re.finditer(r"^\s*(\d+):\s*\(title:\s*" + s + r",\s*subtitle:\s*" + s + r"\)", src, re.M):
        out[int(m.group(1))] = {"title": _dart_str(m.group(2)), "subtitle": _dart_str(m.group(3))}
    return out


def load_app_pack(lang):
    fp = os.path.join(APP, "assets", "i18n", lang + ".json")
    if not os.path.exists(fp):
        return None
    return json.load(open(fp, encoding="utf-8"))


def load_web_parts():
    """English titles the website/server uses (lib/content.ts makePart calls)."""
    src = open(os.path.join(ROOT, "lib", "content.ts"), encoding="utf-8").read()
    out = {}
    s = r'"((?:[^"\\]|\\.)*)"'
    for m in re.finditer(r"makePart\(\s*(\d+),\s*" + s + r",\s*" + s, src):
        out[int(m.group(1))] = {"title": m.group(2).replace('\\"', '"'), "subtitle": m.group(3).replace('\\"', '"')}
    return out


def load_web_shell(lang):
    fp = os.path.join(ROOT, "data", "i18n", "shell", lang + ".json")
    return json.load(open(fp, encoding="utf-8")) if os.path.exists(fp) else None


def app_title(lang, n, parts, fr, packs):
    """Exactly what PartModel.localizedTitle(lang) returns. -> (text, source, fell_back_to_english)"""
    p = parts[n]
    en = p["title"]
    if lang == "en":
        return en, "parts_data.dart", False
    if lang == "ar":
        return (p["titleAr"] or en), "parts_data.dart titleAr", not p["titleAr"]
    if lang == "fr":
        hit = fr.get(n)
        return (hit["title"] if hit else en), "parts_titles_fr.dart", hit is None
    pack = packs.get(lang) or {}
    hit = (pack.get("phrases") or {}).get(en)
    if not hit:
        return localize_numerals(lang, en), "assets/i18n/%s.json (MISSING -> English)" % lang, True
    return localize_numerals(lang, hit), "assets/i18n/%s.json phrases" % lang, False


def app_subtitle(lang, n, parts, fr, packs):
    p = parts[n]
    en = p["subtitle"]
    if lang == "en":
        return en, False
    if lang == "ar":
        return (p["subtitleAr"] or en), not p["subtitleAr"]
    if lang == "fr":
        hit = fr.get(n)
        return (hit["subtitle"] if hit else en), hit is None
    hit = ((packs.get(lang) or {}).get("phrases") or {}).get(en)
    if not hit:
        return localize_numerals(lang, en), True
    return localize_numerals(lang, hit), False


# "prod" = origin/main, the revision production serves (verified against the live free part);
# "head" = the working tree, which is one unpushed commit ahead and rewrites the lesson data.
REV = os.environ.get("QA_REV", "prod")


def _j(name, rev=None):
    return json.load(open(os.path.join(LOCAL, rev or REV, name), encoding="utf-8"))


def pack_path(lang, rev=None):
    if (rev or REV) == "prod":
        return os.path.join(LOCAL, "rev_origin_main", "data", "i18n", lang + ".json")
    return os.path.join(ROOT, "data", "i18n", lang + ".json")


def load_server_data(rev=None):
    """-> data[lang][n] = {briefing, facts, studyGuide, quiz, flashcards, src}"""
    data = {l: {} for l in LANGS}
    en_c, ar_c, fr_c = _j("content_en.json", rev), _j("content_ar.json", rev), _j("content_fr.json", rev)
    en_q = json.load(open(os.path.join(ROOT, "scripts", "ar-source", "en-quizzes.json"), encoding="utf-8"))
    en_f = json.load(open(os.path.join(ROOT, "scripts", "ar-source", "en-flashcards.json"), encoding="utf-8"))
    ar_q, fr_q, ar_f, fr_f = (_j("quiz_ar.json", rev), _j("quiz_fr.json", rev), _j("flashcards_ar.json", rev),
                              _j("flashcards_fr.json", rev))

    def pick(d, n):
        if isinstance(d, dict):
            return d.get(str(n))
        if isinstance(d, list):
            for it in d:
                if isinstance(it, dict) and it.get("part") == n:
                    return it
        return None

    for n in range(1, 101):
        k = str(n)
        data["en"][n] = {
            "briefing": (en_c.get(k) or {}).get("briefingText"), "facts": (en_c.get(k) or {}).get("statementOfFactsText"),
            "quiz": pick(en_q, n), "flashcards": pick(en_f, n),
            "src": "lib/part-content-data.ts + R2 copy scripts/ar-source/en-quizzes.json, en-flashcards.json",
        }
        data["ar"][n] = {
            "briefing": (ar_c.get(k) or {}).get("briefingText"), "facts": (ar_c.get(k) or {}).get("statementOfFactsText"),
            "quiz": ar_q.get(k), "flashcards": ar_f.get(k),
            "src": "lib/part-content-data-ar.ts, lib/ar-quizzes, lib/ar-flashcards",
        }
        data["fr"][n] = {
            "briefing": (fr_c.get(k) or {}).get("briefingText"), "facts": (fr_c.get(k) or {}).get("statementOfFactsText"),
            "quiz": fr_q.get(k), "flashcards": fr_f.get(k),
            "src": "lib/part-content-data-fr.ts, lib/fr-quizzes, lib/fr-flashcards",
        }
    for lang in PACK_LANGS:
        pack = json.load(open(pack_path(lang, rev), encoding="utf-8"))["parts"]
        for n in range(1, 101):
            p = pack.get(str(n))
            if p is None:
                data[lang][n] = {"briefing": None, "facts": None, "quiz": None, "flashcards": None,
                                 "src": "data/i18n/%s.json (PART MISSING)" % lang, "missing": True}
                continue
            data[lang][n] = {
                "briefing": p.get("briefingText"), "facts": p.get("statementOfFactsText"),
                "studyGuide": p.get("studyGuideText"), "quiz": p.get("quiz"), "flashcards": p.get("flashcards"),
                "src": "data/i18n/%s.json" % lang,
            }
    return data


def load_revised_key_facts():
    src = open(os.path.join(APP, "lib", "features", "course", "data", "revised_key_facts.dart"), encoding="utf-8").read()
    m = re.search(r"r'''(\{.*\})'''", src, re.S)
    return {int(k): v for k, v in json.loads(m.group(1)).items()}


if __name__ == "__main__":
    parts, raw = load_app_parts()
    print("app parts parsed", len(parts), "raw", raw)
    print("fr titles", len(load_app_titles_fr()), "web parts", len(load_web_parts()))
    d = load_server_data()
    for l in LANGS:
        print(l, sum(1 for n in d[l] if d[l][n].get("briefing")), sum(1 for n in d[l] if d[l][n].get("quiz")),
              sum(1 for n in d[l] if d[l][n].get("flashcards")))
    print("revised facts", len(load_revised_key_facts()))
    q = d["en"][15]["quiz"]
    print(type(q).__name__, list(q.keys()) if isinstance(q, dict) else None)
    f = d["en"][15]["flashcards"]
    print(type(f).__name__, list(f.keys()) if isinstance(f, dict) else None)
