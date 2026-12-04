"""Language/script/markup heuristics used by analyze.py. Pure functions, no I/O."""
import re
import unicodedata

EXPECTED_SCRIPT = {
    "en": "latin", "fr": "latin", "id": "latin", "ms": "latin", "sw": "latin", "es": "latin", "de": "latin",
    "tr": "latin", "ar": "arabic", "ur": "arabic", "fa": "arabic", "ru": "cyrillic", "zh": "han",
    "hi": "devanagari", "bn": "bengali",
}

STOP = {
    "en": "the and of was were with that which their from his had have this these those been would".split(),
    "fr": "le la les des et du une dans que qui est pour par sur avec au aux ses son".split(),
    "es": "el la los las de que y en una del por con para su sus se fue como".split(),
    "de": "der die das und den von mit des ein eine nicht dem zu im auf sich wurde als".split(),
    "tr": "ve bir bu için ile olarak olan da de daha onun gibi kadar sonra".split(),
    "id": "yang dan di dengan untuk dari ini itu tidak adalah pada dalam oleh para mereka".split(),
    "ms": "yang dan di dengan untuk dari ini itu tidak adalah pada dalam oleh para mereka".split(),
    "sw": "na ya wa kwa katika ni la za kuwa kama hii huo yake wake walikuwa alikuwa".split(),
}
ID_MARK = "karena bahwa tersebut ketika beliau bisa berbeda kemudian".split()
MS_MARK = "kerana bahawa apabila ialah daripada boleh berbeza kemudiannya".split()
ARABIC_LANG_MARK = {
    "ar": ["في", "من", "على", "التي", "الذي", "إلى", "كان", "هذا", "أن"],
    "fa": ["است", "را", "که", "می", "این", "برای", "بود", "از", "با"],
    "ur": ["کے", "ہے", "میں", "کی", "کو", "اور", "تھا", "نے", "سے"],
}

_WORD = re.compile(r"[^\W\d_]+", re.UNICODE)


def script_of(ch):
    o = ord(ch)
    if o < 0x250 or 0x1E00 <= o <= 0x1EFF:
        return "latin"
    if 0x400 <= o <= 0x52F:
        return "cyrillic"
    if 0x600 <= o <= 0x6FF or 0x750 <= o <= 0x77F or 0xFB50 <= o <= 0xFDFF or 0xFE70 <= o <= 0xFEFF:
        return "arabic"
    if 0x900 <= o <= 0x97F:
        return "devanagari"
    if 0x980 <= o <= 0x9FF:
        return "bengali"
    if 0x4E00 <= o <= 0x9FFF or 0x3400 <= o <= 0x4DBF:
        return "han"
    return "other"


def script_ratios(text):
    counts = {}
    total = 0
    for ch in text:
        if ch == "ﷺ" or not ch.isalpha():
            continue
        s = script_of(ch)
        counts[s] = counts.get(s, 0) + 1
        total += 1
    return {k: v / total for k, v in counts.items()} if total else {}


def expected_script_ratio(lang, text):
    return script_ratios(text).get(EXPECTED_SCRIPT[lang], 0.0)


def words(text):
    return [w.lower() for w in _WORD.findall(text)]


def stop_ratio(text, lang):
    ws = words(text)
    if not ws:
        return 0.0
    st = set(STOP[lang])
    return sum(1 for w in ws if w in st) / len(ws)


def english_ratio(text):
    return stop_ratio(text, "en")


def lang_verdict(lang, text):
    """-> (ok, note). Checks script and, where it can, that the text is the expected language."""
    if not text or not text.strip():
        return False, "empty"
    exp = EXPECTED_SCRIPT[lang]
    r = expected_script_ratio(lang, text)
    if exp != "latin":
        if r < 0.6:
            return False, "only %.0f%% of letters are %s script" % (r * 100, exp)
        if exp == "arabic":
            ws = words(text)
            if len(ws) >= 40:
                sc = {l: sum(1 for w in ws if w in set(m)) / len(ws) for l, m in ARABIC_LANG_MARK.items()}
                best = max(sc, key=sc.get)
                if best != lang and sc[best] > 1.5 * sc[lang] + 0.01:
                    return False, "reads as %s, not %s (function-word share %s)" % (
                        best, lang, {k: round(v, 3) for k, v in sc.items()})
        return True, "%.0f%% %s script" % (r * 100, exp)
    if r < 0.9:
        return False, "only %.0f%% Latin letters" % (r * 100)
    ws = words(text)
    if len(ws) < 25:
        return True, "short text; script ok"
    en = english_ratio(text)
    if lang == "en":
        return (en >= 0.08), "English function-word share %.2f" % en
    own = stop_ratio(text, lang)
    if en > 0.10 and en > own:
        return False, "reads as English (en function words %.2f vs %s %.2f)" % (en, lang, own)
    if own < 0.04:
        return False, "%s function-word share only %.2f" % (lang, own)
    if lang in ("id", "ms"):
        idm = sum(1 for w in ws if w in ID_MARK)
        msm = sum(1 for w in ws if w in MS_MARK)
        if lang == "ms" and idm > 3 * max(msm, 1) and idm >= 6:
            return True, "script ok; NOTE Indonesian-style vocabulary dominates (id markers %d vs ms %d)" % (idm, msm)
        if lang == "id" and msm > 3 * max(idm, 1) and msm >= 6:
            return True, "script ok; NOTE Malay-style vocabulary dominates (ms markers %d vs id %d)" % (msm, idm)
    return True, "%s function-word share %.2f, en %.2f" % (lang, own, en)


def english_paragraphs(lang, text):
    """Paragraphs of >= 12 words that read as English inside a non-English Latin-script text."""
    if EXPECTED_SCRIPT[lang] != "latin" or lang == "en":
        # for other scripts: paragraphs that are mostly Latin letters
        out = []
        for para in re.split(r"\n\s*\n", text or ""):
            ws = words(para)
            if len(ws) >= 25 and script_ratios(para).get("latin", 0) > 0.8 and english_ratio(para) > 0.12:
                out.append(para.strip()[:120])
        return out
    out = []
    for para in re.split(r"\n\s*\n", text or ""):
        ws = words(para)
        if len(ws) >= 12 and english_ratio(para) > 0.18 and english_ratio(para) > 2 * stop_ratio(para, lang):
            out.append(para.strip()[:120])
    return out


# ── markup / placeholder / mojibake ───────────────────────────────────────────
_PATTERNS = [
    ("html_tag", re.compile(r"</?[a-zA-Z][a-zA-Z0-9]*(?:\s[^<>]{0,80})?/?>")),
    ("html_entity", re.compile(r"&(?:[a-zA-Z]{2,8}|#\d{2,5});")),
    ("literal_escape", re.compile(r"\\[nrt](?![a-zA-Z])|\\u[0-9a-fA-F]{4}")),
    ("placeholder", re.compile(r"\{\{|\}\}|\$\{|%[sd]\b|__[A-Z][A-Z_]+__|\[object Object\]|\bundefined\b|"
                               r"\bTODO\b|\bFIXME\b|[Ll]orem ipsum|XXX+|<<")),
    ("mojibake", re.compile("\ufffd|[ÃÂ][\u0080-\u00bf]|â€|Ø[§-¿]|Ù[\u0080-\u00bf]|Ð[\u0080-\u00bf]|à¤|à¦")),
    ("control_char", re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]")),
    ("zero_width", re.compile("[\u200b\ufeff\u00ad\u2060]")),
    ("heading_no_space", re.compile(r"(?m)^#{1,6}[^#\s]")),
    ("fullwidth_markdown", re.compile(r"(?m)^[＃]+|^[－—]\s|＊＊")),
    ("mt_refusal", re.compile(r"as an ai|i cannot translate|here is the translation|translation:|"
                              r"\bnote: the (?:above|following)", re.I)),
]


def markup_issues(text):
    """-> list of (kind, sample)."""
    out = []
    if not text:
        return out
    for kind, rx in _PATTERNS:
        m = rx.search(text)
        if m:
            s = max(0, m.start() - 25)
            out.append((kind, "%dx e.g. %r" % (len(rx.findall(text)), text[s:m.end() + 25])))
    # bold markers with inner padding do not render: "** text **"
    broken = 0
    sample = None
    for line in text.split("\n"):
        if line.count("**") >= 2:
            segs = line.split("**")
            for i in range(1, len(segs) - 1, 2):
                if segs[i] and (segs[i][0].isspace() or segs[i][-1].isspace()):
                    broken += 1
                    sample = sample or line.strip()[:80]
        if line.count("**") % 2 == 1:
            broken += 1
            sample = sample or line.strip()[:80]
    if broken:
        out.append(("broken_bold", "%dx e.g. %r" % (broken, sample)))
    return out


_ROMAN = re.compile(r"^(#{1,6})\s*((?:X{0,2})(?:IX|IV|V?I{0,3}))\.\s", re.M)
_REPEAT_HEAD = re.compile(r"(?m)^#{1,6}\s*(\S{1,12})(?:\s+\1){1,3}[.．。]?\s")


def roman_headings(text):
    return [m.group(2) for m in _ROMAN.finditer(text or "") if m.group(2)]


def repeated_token_heading(text):
    m = _REPEAT_HEAD.search(text or "")
    return m.group(0).strip() if m else None


def headings(text, level=None):
    out = []
    for line in (text or "").split("\n"):
        m = re.match(r"^(#{1,6})\s+(.*\S)\s*$", line)
        if m and (level is None or len(m.group(1)) == level):
            out.append((len(m.group(1)), m.group(2)))
    return out


def block_signature(text):
    """One letter per markdown block: H/h/3 heading levels, b bullet, q quote, p paragraph, r rule."""
    sig = []
    for line in (text or "").replace("\r", "").split("\n"):
        s = line.strip()
        if not s:
            continue
        if s.startswith("# "):
            sig.append("H")
        elif s.startswith("## "):
            sig.append("h")
        elif s.startswith("#"):
            sig.append("3")
        elif re.match(r"^[-*•]\s", s):
            sig.append("b")
        elif s.startswith(">"):
            sig.append("q")
        elif re.match(r"^(-{3,}|\*{3,}|_{3,})$", s):
            sig.append("r")
        elif re.match(r"^\d+[.)]\s", s):
            sig.append("n")
        else:
            sig.append("p")
    return "".join(sig)


TERMINAL = set(".!?…。！？।۔؟»”\")）]*›’'`：:؛;|॥」』")


def ends_cleanly(text):
    t = (text or "").rstrip()
    if not t:
        return False
    return t[-1] in TERMINAL or unicodedata.category(t[-1]).startswith("P")


_DIG = {}
for _s in ("٠١٢٣٤٥٦٧٨٩", "۰۱۲۳۴۵۶۷۸۹", "০১২৩৪৫৬৭৮৯", "०१२३४५६७८९"):
    for _i, _c in enumerate(_s):
        _DIG[_c] = str(_i)


def ascii_digits(text):
    return "".join(_DIG.get(c, c) for c in text)


def numbers(text):
    return set(re.findall(r"(?<![\d.])\d{2,4}(?![\d])", ascii_digits(text or "")))


def ngrams(text, n):
    t = re.sub(r"[\W_]+", " ", (text or "").lower(), flags=re.UNICODE)
    t = re.sub(r"\s+", " ", t).strip()
    return {t[i:i + n] for i in range(max(0, len(t) - n + 1))}


def containment(needle, hay, n=3):
    a = ngrams(needle, n)
    if not a:
        return 0.0
    return len(a & ngrams(hay, n)) / len(a)


def fold(s):
    s = unicodedata.normalize("NFKD", s)
    s = "".join(c for c in s if not unicodedata.combining(c))
    return re.sub(r"[^a-z0-9 ]+", "", s.lower().replace("ʿ", "").replace("ʾ", "").replace("’", "").replace("'", ""))


_COMMON_CAP = set("""the this these those lesson overview purpose historical note notes understand recognize key
briefing prophet messenger muslims muslim islamic islam arabs arab arabian arabia peninsula god lord companions
companion angel jews jewish christians christian persian persians byzantine byzantines roman romans empire his
he they their when after before during according although however while because many some most among early
later first second third part section summary conclusion introduction see also for and but with from that
there what why how who which one two three four five day year years night battle treaty pledge mosque book
revelation divine sacred holy house city king kingdom tribe tribes clan mother father uncle son daughter
quran qur east west north south red sea gulf mount cave""".split())


def proper_nouns(en_text, top=12):
    """Capitalised mid-sentence words in the English text, most frequent first."""
    cnt = {}
    for m in re.finditer(r"(?<=[a-z,;] )([A-Z][A-Za-zʿʾ’'āīūḥṣḍṭẓĀĪŪḤṢḌṬẒ-]{3,})", en_text or ""):
        w = m.group(1).strip("’'-")
        if w.lower() in _COMMON_CAP:
            continue
        cnt[w] = cnt.get(w, 0) + 1
    ranked = sorted((w for w in cnt if cnt[w] >= 2), key=lambda w: -cnt[w])
    return ranked[:top]


def proper_noun_recall(en_text, loc_text):
    pn = proper_nouns(en_text)
    if len(pn) < 4:
        return None, pn, []
    hay = fold(loc_text or "")
    missing = [w for w in pn if fold(w)[:4] not in hay]
    return 1 - len(missing) / len(pn), pn, missing


def norm_answer(s):
    """Port of lib/progress.ts normalizeQuizAnswer()."""
    return re.sub(r"\s+", " ", unicodedata.normalize("NFKC", s).strip()).lower()
