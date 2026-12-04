"""Runs every source-level and live check and writes:
  cache/results.json       per part x language check results + issue list
  cache/issues_summary.txt issue types aggregated (for writing findings.md)

No network access: live data is read from the on-disk cache written by crawl_live.py.
"""
import difflib
import io
import json
import os
import re
import statistics
import sys

import textchecks as tc
from common import (API_CACHE, CACHE, ENDPOINTS, FREE_PART, LANGS, PACK_LANGS, PARTS, cache_file, endpoint_path,
                    url_key)
from load_local import (app_subtitle, app_title, load_app_pack, load_app_parts, load_app_titles_fr,
                        load_revised_key_facts, load_server_data, load_web_parts, load_web_shell, localize_numerals)

# Which revision of the server data to check:
#   prod (default) = origin/main, which is byte-identical to what production served for the free
#                    part in all 15 languages (see compare_revs.py)
#   head           = the working tree (one unpushed commit ahead; rewrites key facts + Indonesian text)
REV = os.environ.get("QA_REV", "prod")

issues = []  # dicts: type, lang, part, sev, detail

# Recurring machine-translation meaning errors found by reading samples; searched for in every part.
# (regex in the translation, what it means, regex that must NOT be in the English text for it to count)
_ISR = r"Israel|Isr[aā][ʾ’'`]?[iī]l"  # English really talks about (Banu) Israel -> not a mistranslation
MT_ERRORS = {
    "es": [(r"Apocalipsis", "'revelation' (wahy) rendered as 'Apocalipsis' (the Apocalypse)", r"Apocalyp"),
           (r"\bd\.\s?C\.", "Hijri year rendered as 'd.C.' (AD)", r"\bCE\b|\bAD\b|C\.E\.")],
    "zh": [(r"启示录", "'revelation' rendered as 启示录 (the Book of Revelation)", r"Apocalyp|Book of Revelation"),
           (r"以色列", "'Isra' (Night Journey) rendered as 以色列 (Israel)", _ISR)],
    "hi": [(r"इज़राइल|इजराइल|इसराइल", "'Isra' rendered as Israel", _ISR),
           (r"हिजड़ा|हिजड़े", "'Hijrah' rendered as 'हिजड़ा' (hijra = eunuch, a slur) instead of हिजरत", r"eunuch"),
           (r"चाबी छीनना", "'Key Takeaways' rendered as 'snatching the key'", r"$^"),
           (r"कॉल करने वाल", "'callers to Islam' rendered as telephone callers", r"$^")],
    "ur": [(r"مکاشفہ", "'revelation' rendered as مکاشفہ (Book of Revelation / mystical unveiling) instead of وحی", r"unveil"),
           (r"کال کرنے وال", "'callers to Islam' rendered as telephone callers", r"$^"),
           (r"اسرائیل", "'Isra' rendered as Israel", _ISR)],
    "fa": [(r"مکاشفه", "'revelation' rendered as مکاشفه (Book of Revelation / mystical unveiling) instead of وحی", r"unveil"),
           (r"اسرائیل", "'Isra' rendered as Israel", _ISR)],
    "bn": [(r"ইসরায়েল|ইজরায়েল|ইস্রায়েল", "'Isra' rendered as Israel", _ISR)],
    "ru": [(r"Израил", "'Isra' rendered as Israel", _ISR), (r"н\.\s?э\.", "Hijri year rendered as 'н.э.' (CE)", r"\bCE\b|\bAD\b|C\.E\.")],
    "de": [(r"n\.\s?Chr\.", "Hijri year 'A.H.' rendered as 'n. Chr.' (AD)", r"\bCE\b|\bAD\b|C\.E\.|A\.D\."),
           (r"\bIsrael", "'Isra' rendered as Israel", _ISR)],
    "tr": [(r"İsrail", "'Isra' rendered as Israel", _ISR), (r"\bM\.S\.", "Hijri year rendered as 'M.S.' (AD)", r"\bCE\b|\bAD\b|C\.E\.")],
    "id": [(r"bidadari", "'angel' rendered as 'bidadari' (nymph/houri)", r"houri|maiden"),
           (r"khitan", "'seclusion' rendered as 'khitan' (circumcision)", r"circumcis"),
           (r"AKU AKU AKU", "Roman numeral III rendered as 'AKU AKU AKU' (I I I)", r"$^"),
           (r"penelepon", "'callers to Islam' rendered as telephone callers", r"$^"),
           (r"\bIsrael", "'Isra' rendered as Israel", _ISR)],
    "ms": [(r"bidadari", "'angel' rendered as 'bidadari' (nymph/houri)", r"houri|maiden"),
           (r"\bIsrael", "'Isra' rendered as Israel", _ISR)],
    "sw": [(r"wapigaji simu|wapiga simu", "'callers to Islam' rendered as telephone callers", r"$^"),
           (r"\bIsraeli?\b", "'Isra' rendered as Israel", _ISR), (r"Apocalypse|Apokalipsi", "'revelation' rendered as Apocalypse", r"Apocalyp")],
    "fr": [(r"\bIsraël", "'Isra' rendered as Israel", _ISR), (r"Apocalypse", "'revelation' rendered as Apocalypse", r"Apocalyp")],
    "ar": [],
}
_ERA_GUARD = r"\bCE\b|\bAD\b|C\.E\.|A\.D\.|B\.C\.|\bBCE?\b|Gregorian|Christian era"
for _l in ("es", "ru", "de", "tr"):
    MT_ERRORS[_l] = [(rx, d, _ERA_GUARD if "Hijri" in d else g) for rx, d, g in MT_ERRORS[_l]]


def mt_sev(desc):
    if "snatching" in desc:
        return "Low"
    if "telephone" in desc or "AKU" in desc:
        return "Medium"
    return "High"


PLACEHOLDER_TOKENS = re.compile(r"\bX[A-Z][a-z]{2,10}x\b|\[\[[^\]\n]{1,20}\]\]|\[[Rr]\]|\[SAW\]|\[(?:pbuh|PBUH|saw|as|AS|ra|RA)\]")
HONORIFIC_TOKENS = {"[R]", "[r]", "[pbuh]", "[PBUH]", "[SAW]", "[saw]", "[as]", "[AS]", "[ra]", "[RA]"}
GLUE_RX = r"[^\s|>#-][.!?۔।؟。:：][ \t]?[-*•][ \t]?\*\*|[^\s|>#-][.!?۔।؟。][ \t]?[-•] (?=\S)|\|\|"


def issue(typ, lang, part, sev, detail):
    issues.append({"type": typ, "lang": lang, "part": part, "sev": sev, "detail": detail})


def cached(path):
    fp = cache_file(path)
    if not os.path.exists(fp):
        return None
    return json.load(open(fp, encoding="utf-8"))


def cached_json(path):
    r = cached(path)
    if not r:
        return None, None
    try:
        return r["status"], json.loads(r["body"])
    except Exception:
        return r["status"], None


# ── load everything ───────────────────────────────────────────────────────────
parts, raw_count = load_app_parts()
fr_titles = load_app_titles_fr()
packs = {l: load_app_pack(l) for l in PACK_LANGS + ["fr"]}
web_parts = load_web_parts()
web_ar = json.load(open(os.path.join(CACHE, "local", "head", "web_titles_ar.json"), encoding="utf-8"))
web_fr = json.load(open(os.path.join(CACHE, "local", "head", "web_titles_fr.json"), encoding="utf-8"))
shells = {l: load_web_shell(l) for l in PACK_LANGS}
data = load_server_data(REV)
revised = load_revised_key_facts()


def all_headings(text):
    """Heading lines the author intended, including ones that will not render (no space, full-width #)."""
    return [l for l in (text or "").replace("\r", "").split("\n") if re.match(r"^\s{0,3}[#＃]{1,6}", l)]


def empty_sections(text):
    """Headings followed by no body text before the next heading / end of text."""
    lines = [l.strip() for l in (text or "").replace("\r", "").split("\n")]
    out = []
    cur, has_body = None, False
    for l in lines:
        if re.match(r"^[#＃]{1,6}", l):
            if cur is not None and not has_body and re.match(r"^[#＃]{2,6}", cur):
                out.append(cur[:50])
            cur, has_body = l, False
        elif l and not re.match(r"^(-{3,}|\*{3,}|_{3,})$", l):
            has_body = True
            # a level-1/2 heading directly followed by a sub-heading is fine; handled by resetting on next heading
    if cur is not None and not has_body and re.match(r"^[#＃]{2,6}", cur):
        out.append(cur[:50])
    return out


def empty_sections_strict(text, en_text):
    """Only sections that are empty in the translation but not in English."""
    e = len(empty_sections(en_text))
    l = empty_sections(text)
    return l if len(l) > e else []

R = {}  # "part|lang" -> {check: [status, note]}


def setr(part, lang, check, status, note=""):
    R.setdefault("%d|%s" % (part, lang), {})[check] = [status, note]


# ══ 1. TITLES ═════════════════════════════════════════════════════════════════
titles = {l: {} for l in LANGS}
subtitles = {l: {} for l in LANGS}
for lang in LANGS:
    for n in PARTS:
        t, src, fb = app_title(lang, n, parts, fr_titles, packs)
        st, sfb = app_subtitle(lang, n, parts, fr_titles, packs)
        titles[lang][n] = (t, src, fb)
        subtitles[lang][n] = (st, sfb)

en_title_dups = {}
for n in PARTS:
    en_title_dups.setdefault(parts[n]["title"], []).append(n)

for lang in LANGS:
    by_text = {}
    for n in PARTS:
        by_text.setdefault(titles[lang][n][0].strip().lower(), []).append(n)
    for n in PARTS:
        t, src, fb = titles[lang][n]
        en = parts[n]["title"]
        notes, fail = [], False
        if not t.strip():
            fail = True
            notes.append("empty title")
            issue("title_empty", lang, n, "High", "source " + src)
        if lang != "en":
            if fb:
                fail = True
                notes.append("no translation -> app shows English title")
                issue("title_missing_translation", lang, n, "Medium", "%s: %r" % (src, en))
            elif t.strip() == en.strip():
                fail = True
                notes.append("identical to English")
                issue("title_identical_to_english", lang, n, "Medium", repr(t))
            ok, why = tc.lang_verdict(lang, t)
            exp = tc.EXPECTED_SCRIPT[lang]
            if exp != "latin" and tc.expected_script_ratio(lang, t) < 0.5:
                fail = True
                notes.append("mostly Latin letters (names left untranslated): " + why)
                issue("title_wrong_script", lang, n, "Low", "%r (%s)" % (t, why))
            ph = PLACEHOLDER_TOKENS.search(t)
            if ph:
                fail = True
                notes.append("placeholder token %r shown to the user" % ph.group(0))
                issue("title_placeholder_token", lang, n, "High", "%r (English %r)" % (t, en))
            # truncation heuristics
            ratio = len(t) / max(1, len(en))
            lim = 0.1 if lang == "zh" else 0.25
            if ratio < lim or re.search(r"[,:;،(\-–—]$|…$|\.\.\.$", t.strip()):
                fail = True
                notes.append("looks truncated (%.0f%% of English length)" % (ratio * 100))
                issue("title_truncated", lang, n, "Medium", "%r vs en %r" % (t, en))
            if t.count("(") != t.count(")") or t.count("«") != t.count("»"):
                notes.append("unbalanced brackets")
                issue("title_unbalanced", lang, n, "Low", repr(t))
            if "ﷺ" in en and "ﷺ" not in t and not re.search(r"صلی|صلى|\(ص\)|SAW|s\.a\.w", t):
                notes.append("ﷺ dropped")
                issue("title_honorific_dropped", lang, n, "Low", "%r vs en %r" % (t, en))
            mk = tc.markup_issues(t)
            if mk:
                fail = True
                notes.append("markup: %s" % mk[0][0])
                issue("title_markup", lang, n, "Medium", "%r %s" % (t, mk))
        dup = [m for m in by_text[t.strip().lower()] if m != n and parts[m]["title"] != en]
        if dup and t.strip():
            fail = True
            notes.append("same title as part(s) %s" % dup)
            issue("title_duplicate", lang, n, "Medium", "%r also used for part(s) %s (English titles differ)" % (t, dup))
        setr(n, lang, "title", "FAIL" if fail else "PASS", "; ".join(notes) or ("%s" % src))
        # subtitle
        st, sfb = subtitles[lang][n]
        if lang != "en" and (sfb or st.strip() == parts[n]["subtitle"].strip()):
            setr(n, lang, "subtitle", "FAIL", "no translation -> English subtitle shown")
            issue("subtitle_missing_translation", lang, n, "Low", repr(parts[n]["subtitle"]))
        elif lang != "en" and tc.EXPECTED_SCRIPT[lang] != "latin" and tc.expected_script_ratio(lang, st) < 0.3:
            setr(n, lang, "subtitle", "FAIL", "wrong script")
            issue("subtitle_wrong_script", lang, n, "Low", repr(st))
        elif PLACEHOLDER_TOKENS.search(st):
            setr(n, lang, "subtitle", "FAIL", "placeholder token in subtitle")
            issue("subtitle_placeholder_token", lang, n, "High", repr(st))
        else:
            setr(n, lang, "subtitle", "PASS", "")

# web vs app title parity (mirrors that are supposed to be identical)
for n in PARTS:
    if web_parts.get(n, {}).get("title") != parts[n]["title"]:
        issue("title_web_app_mismatch", "en", n, "Low", "web %r vs app %r" % (web_parts.get(n, {}).get("title"), parts[n]["title"]))
    if web_ar.get(str(n), {}).get("title") != parts[n]["titleAr"]:
        issue("title_web_app_mismatch", "ar", n, "Low", "web %r vs app %r" % (web_ar.get(str(n), {}).get("title"), parts[n]["titleAr"]))
    if web_fr.get(str(n), {}).get("title") != fr_titles.get(n, {}).get("title"):
        issue("title_web_app_mismatch", "fr", n, "Low", "web %r vs app %r" % (web_fr.get(str(n), {}).get("title"), fr_titles.get(n, {}).get("title")))
    for lang in PACK_LANGS:
        wt = ((shells[lang] or {}).get("phrases") or {}).get(parts[n]["title"])
        at = ((packs[lang] or {}).get("phrases") or {}).get(parts[n]["title"])
        if wt != at:
            issue("title_web_app_mismatch", lang, n, "Low", "web %r vs app %r" % (wt, at))


# ══ 2. LESSON TEXT + KEY FACTS ════════════════════════════════════════════════
def first_h1(text):
    for line in (text or "").replace("\r", "").split("\n"):
        if line.startswith("# "):
            return line[2:].strip()
    return ((text or "").strip().split("\n") or [""])[0][:120]


len_ratio = {l: {} for l in LANGS}
facts_ratio = {l: {} for l in LANGS}
for lang in LANGS:
    for n in PARTS:
        b = data[lang][n].get("briefing")
        f = data[lang][n].get("facts")
        eb = data["en"][n].get("briefing") or ""
        ef = data["en"][n].get("facts") or ""
        if b and eb:
            len_ratio[lang][n] = len(b) / len(eb)
        if f and ef:
            facts_ratio[lang][n] = len(f) / len(ef)
med_ratio = {l: (statistics.median(len_ratio[l].values()) if len_ratio[l] else None) for l in LANGS}
med_facts = {l: (statistics.median(facts_ratio[l].values()) if facts_ratio[l] else None) for l in LANGS}

for lang in LANGS:
    ngram_n = 2 if lang == "zh" else 3
    for n in PARTS:
        d = data[lang][n]
        b = d.get("briefing")
        eb = data["en"][n].get("briefing") or ""
        notes, fail = [], False
        if d.get("missing"):
            setr(n, lang, "lesson", "FAIL", "part missing from language pack -> server silently serves English")
            issue("lesson_missing_english_fallback", lang, n, "High", d["src"])
        elif not b or not b.strip():
            setr(n, lang, "lesson", "FAIL", "briefingText missing/empty")
            issue("lesson_missing", lang, n, "High", d["src"])
        else:
            if lang != "en" and b.strip() == eb.strip():
                fail = True
                notes.append("identical to English text")
                issue("lesson_identical_to_english", lang, n, "High", "len %d" % len(b))
            ok, why = tc.lang_verdict(lang, b)
            if not ok:
                fail = True
                notes.append("language: " + why)
                issue("lesson_wrong_language", lang, n, "High", why)
            elif "NOTE" in why:
                issue("lesson_language_note", lang, n, "Low", why)
            eng = tc.english_paragraphs(lang, b) if lang != "en" else []
            if eng:
                fail = True
                notes.append("%d untranslated English paragraph(s)" % len(eng))
                issue("lesson_english_paragraphs", lang, n, "Medium", "%d e.g. %r" % (len(eng), eng[0]))
            ratio = len_ratio[lang].get(n)
            if lang != "en" and ratio is not None:
                rel = ratio / med_ratio[lang] if med_ratio[lang] else 1
                if ratio < 0.5 or ratio > 2.0:
                    # the brief's rule; relative ratio tells apart a script effect from a real loss
                    if rel < 0.6 or rel > 1.6:
                        fail = True
                        notes.append("length %.0f%% of English (language median %.0f%%)" % (ratio * 100, med_ratio[lang] * 100))
                        issue("lesson_length_outlier", lang, n, "Medium", "%d vs en %d chars = %.0f%%; %s median %.0f%%" % (len(b), len(eb), ratio * 100, lang, med_ratio[lang] * 100))
                    else:
                        notes.append("length %.0f%% of English, in line with %s median %.0f%% (script density)" % (ratio * 100, lang, med_ratio[lang] * 100))
                        issue("lesson_length_rule_script_effect", lang, n, "Info", "%.0f%% (median %.0f%%)" % (ratio * 100, med_ratio[lang] * 100))
                elif rel < 0.6 or rel > 1.6:
                    fail = True
                    notes.append("length %.0f%% of English but language median is %.0f%%" % (ratio * 100, med_ratio[lang] * 100))
                    issue("lesson_length_outlier", lang, n, "Medium", "%d vs en %d chars = %.0f%%; %s median %.0f%%" % (len(b), len(eb), ratio * 100, lang, med_ratio[lang] * 100))
            # truncation: compare the tail with English (reference lists legitimately end without a full stop)
            e_clean, l_clean = tc.ends_cleanly(eb), tc.ends_cleanly(b)
            if lang == "en":
                last = eb.rstrip().split("\n")[-1].strip()
                if not e_clean and not re.match(r"^(-|\d+\.|\|)", last):
                    fail = True
                    notes.append("ends mid-sentence: %r" % eb.rstrip()[-40:])
                    issue("lesson_truncated", lang, n, "High", "tail %r" % eb.rstrip()[-80:])
            elif e_clean and not l_clean:
                fail = True
                notes.append("ends mid-sentence: %r" % b.rstrip()[-40:])
                issue("lesson_truncated", lang, n, "High", "tail %r" % b.rstrip()[-80:])
            if lang != "en":
                emp = [x for x in empty_sections_strict(b, eb) if len(x) < 50]
                if emp:
                    fail = True
                    notes.append("%d section heading(s) with no text under them (English has text)" % len(emp))
                    issue("lesson_empty_sections", lang, n, "High", "%d empty sections e.g. %s; %d chars vs en %d" % (len(emp), emp[:3], len(b), len(eb)))
            mk = tc.markup_issues(b)
            hard_kinds = ("html_tag", "html_entity", "literal_escape", "placeholder", "mojibake", "control_char",
                          "mt_refusal", "heading_no_space", "fullwidth_markdown")
            hard = [m for m in mk if m[0] in hard_kinds]
            soft = [m for m in mk if m not in hard]
            if hard:
                fail = True
                notes.append("markup: " + ", ".join(m[0] for m in hard))
                for m in hard:
                    issue("lesson_markup_" + m[0], lang, n, "Medium", m[1])
            for m in soft:
                issue("lesson_markup_" + m[0], lang, n, "Low", m[1])
            ph = PLACEHOLDER_TOKENS.findall(b)
            if ph:
                fail = True
                notes.append("placeholder token(s) %s" % sorted(set(ph))[:3])
                issue("lesson_placeholder_token", lang, n, "Medium" if set(ph) <= HONORIFIC_TOKENS else "High", "%dx %s e.g. %r" % (len(ph), sorted(set(ph))[:3], b[max(0, b.find(ph[0]) - 40):b.find(ph[0]) + 20]))
            if lang != "en":
                # broken table: separator row lost
                e_sep = len(re.findall(r"(?m)^\s*\|?\s*:?-{3,}", eb))
                l_sep = len(re.findall(r"(?m)^\s*\|?\s*:?-{3,}.*\|", b)) + len(re.findall(r"(?m)^\s*\|\s*:?-{3,}", b))
                gt = len(re.findall(r"(?m)^>>\s*$", b))
                if gt:
                    fail = True
                    notes.append("%d table(s) broken: separator row replaced by '>>'" % gt)
                    issue("lesson_broken_table", lang, n, "Medium", "%d table separator row(s) replaced by '>>' -> table renders as raw pipes" % gt)
                for rx, desc, guard in MT_ERRORS.get(lang, []):
                    hits = re.findall(rx, b)
                    if hits and not re.search(guard, eb):
                        fail = True
                        m0 = re.search(rx, b)
                        notes.append("mistranslation: " + desc.split(" rendered")[0] + " (x%d)" % len(hits))
                        issue("lesson_mistranslation", lang, n, mt_sev(desc), "%s; %dx e.g. %r" % (desc, len(hits), b[max(0, m0.start() - 50):m0.end() + 40]))
            # list items / paragraphs glued onto the previous line (line break lost in translation)
            if lang != "en":
                e_lines = len([x for x in eb.replace("\r", "").split("\n") if x.strip()])
                l_lines = len([x for x in b.replace("\r", "").split("\n") if x.strip()])
                glued = re.findall(GLUE_RX, b)
                e_glued = re.findall(GLUE_RX, eb)
                long_heads = [x for x in all_headings(b) if len(x) > 170]
                e_long = [x for x in all_headings(eb) if len(x) > 170]
                if len(long_heads) > len(e_long):
                    fail = True
                    notes.append("%d heading(s) fused with the paragraph that follows (whole paragraph renders as a heading)" % len(long_heads))
                    issue("lesson_heading_fused_with_body", lang, n, "Medium", "%d heading line(s) of %s chars e.g. %r" % (len(long_heads), [len(x) for x in long_heads], long_heads[0][:110]))
                if len(glued) > len(e_glued) and l_lines < e_lines:
                    notes.append("%d list item(s)/row(s) glued onto the previous line" % (len(glued) - len(e_glued)))
                    m0 = re.search(GLUE_RX, b)
                    issue("lesson_glued_lines", lang, n, "Low", "%d line break(s) lost (%d lines vs en %d) e.g. %r" % (e_lines - l_lines, l_lines, e_lines, b[max(0, m0.start() - 40):m0.end() + 30]))
            # structure vs English
            if lang != "en":
                es, ls = tc.block_signature(eb), tc.block_signature(b)
                sim = difflib.SequenceMatcher(None, es, ls, autojunk=False).ratio()
                eh, lh = len(all_headings(eb)), len(all_headings(b))
                if sim < 0.7 or abs(eh - lh) > max(1, eh // 5):
                    fail = True
                    notes.append("structure differs from English (similarity %.2f, headings %d vs %d)" % (sim, lh, eh))
                    issue("lesson_structure_mismatch", lang, n, "Medium", "block similarity %.2f; headings %d vs en %d; blocks %d vs en %d" % (sim, lh, eh, len(ls), len(es)))
                # numbers carried over
                en_nums, lo_nums = tc.numbers(eb), tc.numbers(b)
                if lang != "zh" and len(en_nums) >= 6:
                    rec = len(en_nums & lo_nums) / len(en_nums)
                    if rec < 0.34:
                        # informational: numbers are often written out as words in translation
                        issue("lesson_numbers_missing", lang, n, "Info", "en %s; missing %s" % (sorted(en_nums), sorted(en_nums - lo_nums)))
                # proper nouns (Latin-script languages only) - informational, transliteration varies
                if tc.EXPECTED_SCRIPT[lang] == "latin":
                    rec, pn, missing = tc.proper_noun_recall(eb, b)
                    if rec is not None and rec < 0.25:
                        issue("lesson_proper_nouns_low_recall", lang, n, "Info", "expected %s; not found %s" % (pn, missing))
                # ﷺ parity
                e_s, l_s = eb.count("ﷺ"), b.count("ﷺ")
                if e_s >= 4 and l_s < e_s * 0.5:
                    issue("lesson_honorific_dropped", lang, n, "Low", "ﷺ %d vs en %d" % (l_s, e_s))
            # title <-> lesson heading, same language
            title = titles[lang][n][0]
            head = first_h1(b)
            own = tc.containment(title, head, ngram_n)
            best_m, best = n, own
            for m in (n - 2, n - 1, n + 1, n + 2):
                if m < 1 or m > 100:
                    continue
                sc = tc.containment(titles[lang][m][0], head, ngram_n)
                if sc > best:
                    best_m, best = m, sc
            if best_m != n and best - own > 0.35 and best > 0.75 and parts[best_m]["title"] != parts[n]["title"]:
                # confirm with English to avoid penalising near-identical neighbouring topics
                en_head = first_h1(eb)
                en_own = tc.containment(parts[n]["title"], en_head, 3)
                en_other = tc.containment(parts[best_m]["title"], en_head, 3)
                if not (en_other - en_own > 0.2):
                    issue("lesson_heading_closer_to_neighbour_title", lang, n, "Info", "title %r scores %.2f; part %d title %r scores %.2f against heading %r" % (title, own, best_m, titles[lang][best_m][0], best, first_h1(b)))
            setr(n, lang, "lesson", "FAIL" if fail else "PASS",
                 "; ".join(notes) or ("%d chars (%.0f%% of en); %s" % (len(b), 100 * len(b) / max(1, len(eb)), why)))

        # ── key facts ──
        f = d.get("facts")
        ef = data["en"][n].get("facts") or ""
        notes, fail = [], False
        if d.get("missing") or not f or not f.strip():
            setr(n, lang, "key_facts", "FAIL", "statementOfFactsText missing/empty")
            issue("facts_missing", lang, n, "High", d["src"])
            continue
        lines = [x.strip() for x in f.split("\n") if x.strip()]
        elines = [x.strip() for x in ef.split("\n") if x.strip()]
        rlines = [x.strip() for x in revised.get(n, "").split("\n") if x.strip()]
        if lang == "en":
            if n not in revised:
                fail = True
                notes.append("no bundled revised facts")
                issue("facts_revised_missing", "en", n, "Medium", "revised_key_facts.dart has no entry")
            elif revised[n].strip() != f.strip():
                notes.append("server text differs from the app's bundled revision (app shows the bundled one): %d vs %d facts" % (len(elines), len(rlines)))
                issue("facts_en_server_differs_from_app_revision", "en", n, "Low", "server %d facts, app revision %d facts" % (len(elines), len(rlines)))
        else:
            if f.strip() == ef.strip() or (rlines and f.strip() == revised[n].strip()):
                fail = True
                notes.append("identical to English")
                issue("facts_identical_to_english", lang, n, "High", "")
            ok, why = tc.lang_verdict(lang, f)
            if not ok and "function-word share only" not in why and not (lang == "zh" and tc.expected_script_ratio(lang, f) > 0.35):
                fail = True
                notes.append("language: " + why)
                issue("facts_wrong_language", lang, n, "High", why)
            eng = tc.english_paragraphs(lang, f.replace("\n", "\n\n"))
            if eng:
                fail = True
                notes.append("%d English fact line(s)" % len(eng))
                issue("facts_english_lines", lang, n, "Medium", "%d e.g. %r" % (len(eng), eng[0]))
            # the app shows the revised English facts; translations should have the same number of facts as one of them
            base = len(rlines) if rlines else len(elines)
            which = "app revision" if len(lines) == len(rlines) else "server English" if len(lines) == len(elines) else None
            if which is None:
                # compare with the English text of the same server revision
                dev = abs(len(lines) - len(elines)) / max(1, len(elines))
                if dev > 0.2:
                    fail = True
                    notes.append("%d facts vs English %d (server) / %d (app revision)" % (len(lines), len(elines), len(rlines)))
                    issue("facts_count_mismatch", lang, n, "Medium", "%d facts; en server %d; en app revision %d" % (len(lines), len(elines), len(rlines)))
                elif len(lines) < len(elines):
                    fail = True
                    glue = re.search(r"[^\s]{3}[.!?۔।؟][\"”»]?[^\s\d.,;:!?)\"”»\]،۔]{2}.{0,30}", f) if lang != "zh" else None
                    notes.append("%d fact(s) run into the previous card (line break lost): %d lines vs %d in English" % (len(elines) - len(lines), len(lines), len(elines)))
                    issue("facts_glued_lines", lang, n, "Medium", "%d lines vs en %d -> %d fact(s) glued onto the previous line%s" % (len(lines), len(elines), len(elines) - len(lines), (" e.g. %r" % glue.group(0)) if glue else ""))
                else:
                    notes.append("%d facts vs %d in the English served by the same revision" % (len(lines), len(elines)))
                    issue("facts_count_differs_slightly", lang, n, "Low", "%d facts; en server %d; en app revision %d" % (len(lines), len(elines), len(rlines)))
                if REV == "prod" and len(rlines) != len(lines):
                    issue("facts_differ_from_app_english_revision", lang, n, "Low", "%d facts vs %d in the English revision bundled in the app" % (len(lines), len(rlines)))
            elif which == "server English" and len(elines) != len(rlines):
                notes.append("%d facts like the server's English; the app shows a different English revision (%d facts)" % (len(elines), len(rlines)))
                issue("facts_differ_from_app_english_revision", lang, n, "Low", "%d facts vs %d in the English revision bundled in the app" % (len(lines), len(rlines)))
            ref = ef
            r = len(f) / max(1, len(ref))
            rel = r / med_facts[lang] if med_facts[lang] else 1
            if (r < 0.5 or r > 2.0) and (rel < 0.6 or rel > 1.6):
                fail = True
                notes.append("length %.0f%% of English" % (r * 100))
                issue("facts_length_outlier", lang, n, "Medium", "%d vs %d chars" % (len(f), len(ref)))
        if not tc.ends_cleanly(f):
            fail = True
            notes.append("ends mid-sentence: %r" % f.rstrip()[-30:])
            issue("facts_truncated", lang, n, "Medium", "tail %r" % f.rstrip()[-60:])
        mk_all = [m for m in tc.markup_issues(f) if m[0] not in ("broken_bold",)]
        for m in mk_all:
            if m[0] == "zero_width":
                issue("facts_markup_zero_width", lang, n, "Low", m[1])
        mk = [m for m in mk_all if m[0] != "zero_width"]
        if mk:
            fail = True
            notes.append("markup: " + ", ".join(m[0] for m in mk))
            for m in mk:
                issue("facts_markup_" + m[0], lang, n, "Medium", m[1])
        ph = PLACEHOLDER_TOKENS.findall(f)
        if ph:
            fail = True
            notes.append("placeholder token(s) %s" % sorted(set(ph))[:3])
            issue("facts_placeholder_token", lang, n, "Medium" if set(ph) <= HONORIFIC_TOKENS else "High", "%dx %s e.g. %r" % (len(ph), sorted(set(ph))[:3], f[max(0, f.find(ph[0]) - 40):f.find(ph[0]) + 20]))
        if lang != "en":
            for rx, desc, guard in MT_ERRORS.get(lang, []):
                hits = re.findall(rx, f)
                if hits and not re.search(guard, ef + revised.get(n, "")):
                    fail = True
                    m0 = re.search(rx, f)
                    notes.append("mistranslation: " + desc.split(" rendered")[0])
                    issue("facts_mistranslation", lang, n, mt_sev(desc), "%s; %dx e.g. %r" % (desc, len(hits), f[max(0, m0.start() - 50):m0.end() + 40]))
        if re.search(r"(?m)^\s*(#{1,6}\s|[-*]\s|\d+[.)]\s)", f):
            notes.append("markdown markers in facts (rendered literally as cards)")
            issue("facts_markdown_markers", lang, n, "Low", repr(re.search(r"(?m)^\s*(#{1,6}\s|[-*]\s|\d+[.)]\s).{0,40}", f).group(0)))
        empties = sum(1 for x in lines if len(x) < 8)
        if empties:
            issue("facts_tiny_lines", lang, n, "Low", "%d fact line(s) shorter than 8 chars e.g. %r" % (empties, [x for x in lines if len(x) < 8][:3]))
        setr(n, lang, "key_facts", "FAIL" if fail else "PASS", "; ".join(notes) or "%d facts" % len(lines))


# ══ 4. QUIZ + FLASHCARDS ══════════════════════════════════════════════════════
def server_correct_index(q):
    ca = q.get("correct_answer")
    if not isinstance(ca, str):
        return -1, 0
    opts = [o if isinstance(o, str) else "" for o in (q.get("options") or [])]
    na = tc.norm_answer(ca)
    hits = [i for i, o in enumerate(opts) if tc.norm_answer(o) == na]
    return (hits[0] if hits else -1), len(hits)


mobile_grade = {l: {} for l in LANGS}  # score a perfect attempt in lang L gets from /api/mobile-progress/track
pos_hist = {l: {} for l in LANGS}

for lang in LANGS:
    for n in PARTS:
        q = data[lang][n].get("quiz")
        eq = data["en"][n].get("quiz") or {}
        notes, fail = [], False
        if not isinstance(q, dict) or not q.get("questions"):
            setr(n, lang, "quiz", "FAIL", "quiz missing/empty")
            issue("quiz_missing", lang, n, "High", data[lang][n]["src"])
        else:
            qs = q["questions"]
            eqs = eq.get("questions") or []
            if q.get("part") != n:
                fail = True
                notes.append("part field %r" % q.get("part"))
                issue("quiz_wrong_part_field", lang, n, "High", "part=%r" % q.get("part"))
            if q.get("question_count") != len(qs):
                notes.append("question_count %r != %d" % (q.get("question_count"), len(qs)))
                issue("quiz_count_field_mismatch", lang, n, "Low", "question_count=%r, actual %d" % (q.get("question_count"), len(qs)))
            if lang != "en" and len(qs) != len(eqs):
                fail = True
                notes.append("%d questions vs English %d" % (len(qs), len(eqs)))
                issue("quiz_count_vs_english", lang, n, "Medium", "%d vs en %d" % (len(qs), len(eqs)))
            ids = [x.get("id") for x in qs]
            eids = [x.get("id") for x in eqs]
            if len(set(ids)) != len(ids) or any(not i for i in ids):
                fail = True
                notes.append("duplicate/missing question ids")
                issue("quiz_bad_ids", lang, n, "High", "ids %s" % ids[:6])
            if lang != "en" and ids != eids:
                notes.append("question ids differ from English")
                issue("quiz_ids_differ_from_english", lang, n, "Medium", "%s vs en %s" % (ids[:4], eids[:4]))
            if any(not re.match(r"Part_0*%d__" % n, str(i or "")) for i in ids):
                issue("quiz_id_part_prefix", lang, n, "Medium", "ids not prefixed with this part: %s" % [i for i in ids if not re.match(r"Part_0*%d__" % n, str(i or ""))][:4])
            eby = {x.get("id"): x for x in eqs}
            cidx = []
            perfect = 0
            for qi, x in enumerate(qs, 1):
                opts = x.get("options")
                tag = "Q%d" % qi
                if not isinstance(x.get("question"), str) or not x["question"].strip():
                    fail = True
                    issue("quiz_empty_question", lang, n, "High", tag)
                if not isinstance(opts, list) or len(opts) != 4:
                    fail = True
                    notes.append("%s has %s options" % (tag, len(opts) if isinstance(opts, list) else "no"))
                    issue("quiz_option_count", lang, n, "High", "%s has %s options (expected 4)" % (tag, len(opts) if isinstance(opts, list) else None))
                    if not isinstance(opts, list):
                        continue
                if any((not isinstance(o, str)) or not o.strip() for o in opts):
                    fail = True
                    notes.append("%s empty option" % tag)
                    issue("quiz_empty_option", lang, n, "High", "%s options %r" % (tag, opts))
                normed = [tc.norm_answer(o) for o in opts if isinstance(o, str)]
                if len(set(normed)) != len(normed):
                    fail = True
                    notes.append("%s duplicate options" % tag)
                    issue("quiz_duplicate_options", lang, n, "High", "%s (%s): %r" % (tag, x.get("id"), opts))
                ci, hits = server_correct_index(x)
                cidx.append(ci)
                if ci < 0:
                    fail = True
                    notes.append("%s correct answer matches no option" % tag)
                    issue("quiz_correct_answer_unmatched", lang, n, "High", "%s (%s): correct_answer %r not in options %r -> API sends correctIndex -1" % (tag, x.get("id"), x.get("correct_answer"), opts))
                elif hits > 1:
                    fail = True
                    issue("quiz_correct_answer_ambiguous", lang, n, "High", "%s matches %d options" % (tag, hits))
                if lang != "en":
                    ex = eby.get(x.get("id"))
                    if ex:
                        eci, _ = server_correct_index(ex)
                        if ci >= 0 and eci >= 0 and ci != eci:
                            fail = True
                            notes.append("%s answer key position %d vs English %d" % (tag, ci, eci))
                            issue("quiz_answer_key_differs_from_english", lang, n, "High", "%s (%s): correct option index %d (%r) but English index %d (%r)" % (tag, x.get("id"), ci, opts[ci] if ci < len(opts) else None, eci, (ex.get("options") or [None] * 4)[eci]))
                        # how the mobile progress API would grade a correct answer given in this language
                        if ci >= 0 and tc.norm_answer(opts[ci]) == tc.norm_answer(ex.get("correct_answer") or ""):
                            perfect += 1
                        if isinstance(x.get("question"), str) and x["question"].strip() == (ex.get("question") or "").strip():
                            issue("quiz_question_untranslated", lang, n, "Medium", "%s identical to English: %r" % (tag, x["question"][:80]))
                        if x.get("explanation") in (None, "") and ex.get("explanation"):
                            issue("quiz_explanation_missing", lang, n, "Low", tag)
                else:
                    if ci >= 0:
                        perfect += 1
            if lang != "en":
                txt = " ".join((x.get("question") or "") + " " + " ".join(o for o in (x.get("options") or []) if isinstance(o, str)) for x in qs)
                ok, why = tc.lang_verdict(lang, txt)
                if not ok and "function-word share only" not in why:
                    fail = True
                    notes.append("language: " + why)
                    issue("quiz_wrong_language", lang, n, "High", why)
                blob = json.dumps(qs, ensure_ascii=False)
                eblob = json.dumps(eqs, ensure_ascii=False)
                for rx, desc, guard in MT_ERRORS.get(lang, []):
                    hits = re.findall(rx, blob)
                    if hits and not re.search(guard, eblob):
                        fail = True
                        m0 = re.search(rx, blob)
                        notes.append("mistranslation: " + desc.split(" rendered")[0])
                        issue("quiz_mistranslation", lang, n, mt_sev(desc), "%s; %dx e.g. %r" % (desc, len(hits), blob[max(0, m0.start() - 50):m0.end() + 40]))
            ph = PLACEHOLDER_TOKENS.findall(json.dumps(qs, ensure_ascii=False))
            if ph:
                fail = True
                notes.append("placeholder token(s) %s" % sorted(set(ph))[:3])
                issue("quiz_placeholder_token", lang, n, "Medium" if set(ph) <= HONORIFIC_TOKENS else "High", "%dx %s" % (len(ph), sorted(set(ph))[:3]))
            if lang != "en":
                eng_opts = 0
                for x in qs:
                    ex = eby.get(x.get("id"))
                    if ex and (x.get("options") == ex.get("options")):
                        eng_opts += 1
                if eng_opts:
                    issue("quiz_options_identical_to_english", lang, n, "Info", "%d question(s) whose 4 options are identical to English (may be names/numbers)" % eng_opts)
            valid = [c for c in cidx if c >= 0]
            for c in valid:
                pos_hist[lang][c] = pos_hist[lang].get(c, 0) + 1
            if len(valid) >= 4 and len(set(valid)) == 1:
                fail = True
                notes.append("every correct answer is option #%d" % (valid[0] + 1))
                issue("quiz_answers_same_position", lang, n, "Medium", "all %d answers at index %d" % (len(valid), valid[0]))
            elif len(valid) >= 8 and max(valid.count(c) for c in set(valid)) / len(valid) > 0.7:
                issue("quiz_answers_skewed", lang, n, "Low", "position counts %s" % {c: valid.count(c) for c in sorted(set(valid))})
            mobile_grade[lang][n] = round(100 * perfect / len(eqs)) if eqs else None
            mk = tc.markup_issues(json.dumps(qs, ensure_ascii=False).replace("\\n", " ").replace('\\"', '"'))
            mk = [m for m in mk if m[0] in ("html_tag", "html_entity", "placeholder", "mojibake", "mt_refusal")]
            if mk:
                fail = True
                notes.append("markup: " + ", ".join(m[0] for m in mk))
                for m in mk:
                    issue("quiz_markup_" + m[0], lang, n, "Medium", m[1])
            setr(n, lang, "quiz", "FAIL" if fail else "PASS", "; ".join(notes[:4]) or "%d questions, answer positions %s" % (len(qs), "".join(str(c + 1) for c in cidx)))

        # ── flashcards ──
        f = data[lang][n].get("flashcards")
        ef = data["en"][n].get("flashcards") or {}
        notes, fail = [], False
        if not isinstance(f, dict) or not any(f.get(k) for k in ("easy", "medium", "full")):
            setr(n, lang, "flashcards", "FAIL", "flashcards missing/empty")
            issue("flashcards_missing", lang, n, "High", data[lang][n]["src"])
            continue
        for deck in ("easy", "medium", "full"):
            cards = f.get(deck) or []
            ecards = ef.get(deck) or []
            if not cards:
                fail = True
                notes.append("%s deck empty" % deck)
                issue("flashcards_deck_empty", lang, n, "Medium", "%s deck empty (English has %d)" % (deck, len(ecards)))
                continue
            cnt = (f.get("counts") or {}).get(deck)
            if cnt is not None and cnt != len(cards):
                notes.append("counts.%s=%s but %d cards" % (deck, cnt, len(cards)))
                issue("flashcards_counts_field_mismatch", lang, n, "Low", "counts.%s=%s, actual %d" % (deck, cnt, len(cards)))
            if lang != "en" and len(cards) != len(ecards):
                fail = True
                notes.append("%s: %d cards vs English %d" % (deck, len(cards), len(ecards)))
                issue("flashcards_count_vs_english", lang, n, "Medium", "%s deck %d vs en %d" % (deck, len(cards), len(ecards)))
            bad = [c.get("id") for c in cards if not str(c.get("side1") or "").strip() or not str(c.get("side2") or "").strip()]
            if bad:
                fail = True
                notes.append("%s: %d card(s) with an empty side" % (deck, len(bad)))
                issue("flashcards_empty_side", lang, n, "High", "%s deck ids %s" % (deck, bad[:5]))
            same = [c.get("id") for c in cards if str(c.get("side1") or "").strip() and c.get("side1") == c.get("side2")]
            if same:
                fail = True
                issue("flashcards_same_sides", lang, n, "Medium", "%s deck ids %s" % (deck, same[:5]))
            q1 = [tc.norm_answer(str(c.get("side1") or "")) for c in cards]
            if len(set(q1)) != len(q1):
                issue("flashcards_duplicate_front", lang, n, "Low", "%s deck has %d duplicate fronts" % (deck, len(q1) - len(set(q1))))
            if lang != "en" and ecards:
                eby = {c.get("id"): c for c in ecards}
                if [c.get("id") for c in cards] != [c.get("id") for c in ecards] and deck == "full":
                    issue("flashcards_ids_differ_from_english", lang, n, "Low", "%s deck id order differs" % deck)
                untr = [c.get("id") for c in cards if eby.get(c.get("id")) and c.get("side1") == eby[c.get("id")].get("side1") and len(str(c.get("side1"))) > 15]
                if untr:
                    fail = True
                    notes.append("%s: %d card(s) still English" % (deck, len(untr)))
                    issue("flashcards_untranslated", lang, n, "Medium", "%s deck ids %s" % (deck, untr[:5]))
        if lang != "en":
            txt = " ".join(str(c.get("side1") or "") + " " + str(c.get("side2") or "") for c in (f.get("full") or f.get("medium") or f.get("easy") or []))
            ok, why = tc.lang_verdict(lang, txt)
            if not ok and "function-word share only" not in why:
                fail = True
                notes.append("language: " + why)
                issue("flashcards_wrong_language", lang, n, "High", why)
            eblob = json.dumps(ef, ensure_ascii=False)
            for rx, desc, guard in MT_ERRORS.get(lang, []):
                hits = re.findall(rx, txt)
                if hits and not re.search(guard, eblob):
                    fail = True
                    m0 = re.search(rx, txt)
                    notes.append("mistranslation: " + desc.split(" rendered")[0])
                    issue("flashcards_mistranslation", lang, n, mt_sev(desc), "%s; %dx e.g. %r" % (desc, len(hits), txt[max(0, m0.start() - 50):m0.end() + 40]))
        ph = PLACEHOLDER_TOKENS.findall(json.dumps(f, ensure_ascii=False))
        if ph:
            fail = True
            notes.append("placeholder token(s) %s" % sorted(set(ph))[:3])
            issue("flashcards_placeholder_token", lang, n, "Medium" if set(ph) <= HONORIFIC_TOKENS else "High", "%dx %s" % (len(ph), sorted(set(ph))[:3]))
        if f.get("part") != n:
            fail = True
            issue("flashcards_wrong_part_field", lang, n, "High", "part=%r" % f.get("part"))
        mk = tc.markup_issues(json.dumps(f, ensure_ascii=False).replace("\\n", " ").replace('\\"', '"'))
        mk = [m for m in mk if m[0] in ("html_tag", "html_entity", "placeholder", "mojibake", "mt_refusal")]
        if mk:
            fail = True
            notes.append("markup: " + ", ".join(m[0] for m in mk))
            for m in mk:
                issue("flashcards_markup_" + m[0], lang, n, "Medium", m[1])
        setr(n, lang, "flashcards", "FAIL" if fail else "PASS", "; ".join(notes[:4]) or "easy %d / medium %d / full %d" % (len(f.get("easy") or []), len(f.get("medium") or []), len(f.get("full") or [])))

# ══ live: free part vs source, media, gate ════════════════════════════════════
probes = {}
pf = os.path.join(CACHE, "media_probes.json")
if os.path.exists(pf):
    probes = json.load(open(pf, encoding="utf-8"))
listing = {}
lf = os.path.join(CACHE, "media_listing.json")
if os.path.exists(lf):
    listing = json.load(open(lf, encoding="utf-8"))

live15 = {}
for lang in LANGS:
    notes, fail = [], False
    live15[lang] = {}
    for e in ENDPOINTS:
        st, js = cached_json(endpoint_path(e, FREE_PART, lang))
        live15[lang][e] = (st, js)
        if st != 200 or js is None:
            fail = True
            notes.append("%s -> HTTP %s" % (e, st))
            issue("free_part_blocked_or_error", lang, FREE_PART, "Critical", "%s -> HTTP %s" % (endpoint_path(e, FREE_PART, lang), st))
    c = live15[lang]["content"][1] or {}
    d = data[lang][FREE_PART]
    for key, loc in (("briefingText", d.get("briefing")), ("statementOfFactsText", d.get("facts"))):
        if (c.get(key) or "").replace("\r\n", "\n").strip() != (loc or "").replace("\r\n", "\n").strip():
            fail = True
            notes.append("live %s differs from repository copy" % key)
            issue("live_differs_from_source", lang, FREE_PART, "Low", "%s: live %d chars vs repo %d chars" % (key, len(c.get(key) or ""), len(loc or "")))
    if lang != "en":
        for key in ("studyGuideText", "reportText"):
            v = c.get(key)
            if v and tc.english_ratio(v) > 0.08 and tc.EXPECTED_SCRIPT[lang] == "latin" or (v and tc.EXPECTED_SCRIPT[lang] != "latin" and tc.script_ratios(v).get("latin", 0) > 0.8):
                issue("live_english_field_in_translated_response", lang, FREE_PART, "Low", "%s is English (%d chars) in ?lang=%s response" % (key, len(v), lang))
    lq = live15[lang]["quiz"][1] or {}
    sq = d.get("quiz") or {}
    lqs, sqs = lq.get("questions") or [], sq.get("questions") or []
    if [(x.get("id"), x.get("question"), x.get("options")) for x in lqs] != [(x.get("id"), x.get("question"), x.get("options")) for x in sqs]:
        fail = True
        notes.append("live quiz differs from repository copy")
        issue("live_differs_from_source", lang, FREE_PART, "Low", "quiz: live %d questions vs repo %d" % (len(lqs), len(sqs)))
    for x, y in zip(lqs, sqs):
        ci, _ = server_correct_index(y)
        if x.get("correctIndex") != ci:
            fail = True
            issue("live_correct_index_mismatch", lang, FREE_PART, "High", "%s live correctIndex %r vs computed %r" % (x.get("id"), x.get("correctIndex"), ci))
        if "correct_answer" in x:
            issue("live_quiz_leaks_answer_text", lang, FREE_PART, "Low", x.get("id"))
        if not isinstance(x.get("correctIndex"), int) or not (0 <= x.get("correctIndex") < len(x.get("options") or [])):
            fail = True
            issue("live_correct_index_out_of_range", lang, FREE_PART, "High", "%s correctIndex %r" % (x.get("id"), x.get("correctIndex")))
    lfc = live15[lang]["flashcards"][1] or {}
    sfc = d.get("flashcards") or {}
    for deck in ("easy", "medium", "full"):
        a = [(c1.get("id"), c1.get("side1"), c1.get("side2")) for c1 in (lfc.get(deck) or [])]
        b2 = [(c1.get("id"), c1.get("side1"), c1.get("side2")) for c1 in (sfc.get(deck) or [])]
        if a != b2:
            fail = True
            notes.append("live flashcards (%s) differ from repository copy" % deck)
            issue("live_differs_from_source", lang, FREE_PART, "Low", "flashcards %s: live %d vs repo %d cards" % (deck, len(a), len(b2)))
    setr(FREE_PART, lang, "live_matches_source", "FAIL" if fail else "PASS", "; ".join(notes) or "content, quiz and flashcards served by production are identical to the repository copy")

    # media for the free part
    items = listing.get(lang, [])
    kinds = {}
    for it in items:
        pr = probes.get("%s|%s" % (lang, it["key"]))
        kinds.setdefault(it["kind"].split(":")[0] if not it["kind"].startswith("slide") else "slide:" + it["kind"].split(":")[1], []).append((it, pr))

    def media_check(name, kind, expect_prefixes, want_type):
        got = kinds.get(kind) or []
        if not got:
            return "FAIL", "no %s URL returned" % name
        bad = [(it["key"], pr and pr["status"]) for it, pr in got if not pr or pr["status"] not in (200, 206)]
        if bad:
            return "FAIL", "%d/%d not reachable e.g. %s" % (len(bad), len(got), bad[0])
        wrong_type = [(it["key"], pr["content_type"]) for it, pr in got if want_type not in (pr["content_type"] or "")]
        key = got[0][0]["key"]
        note = "%d file(s) reachable, e.g. %s (%s, %s bytes)" % (len(got), key, got[0][1]["content_type"], got[0][1]["size"])
        if wrong_type:
            return "FAIL", "content-type %s for %s" % (wrong_type[0][1], wrong_type[0][0])
        if expect_prefixes and not any(key.startswith(p) for p in expect_prefixes):
            return "FAIL", "falls back to another language's file: %s" % key
        return "PASS", note

    folder = {"en": "", "ar": "arabic/", "fr": "french/", "id": "Indonesian/", "ms": "Malaysian/", "zh": "chinese/",
              "ru": "russian/", "sw": "Kiswahili/", "es": "spanish/", "de": "german/", "tr": "Turkish/",
              "hi": "hindi/", "ur": "urdu/", "bn": "bengali/", "fa": "Persian/"}[lang]
    st, note = media_check("video", "videoUrl", [folder + "videos/"], "video")
    setr(FREE_PART, lang, "media_video", st, note)
    if st == "FAIL":
        issue("media_video", lang, FREE_PART, "High", note)
    st, note = media_check("audio", "audioUrl", [folder + "audio/"], "audio")
    setr(FREE_PART, lang, "media_audio", st, note)
    if st == "FAIL":
        issue("media_audio", lang, FREE_PART, "Medium" if "falls back" in note else "High", note)
    st, note = media_check("thumbnail", "thumbnailUrl", [folder + "thumbnails/"], "image")
    setr(FREE_PART, lang, "media_thumbnail", st, note)
    if st == "FAIL":
        issue("media_thumbnail", lang, FREE_PART, "Medium", note)
    st, note = media_check("presented slides", "slide:presented", [folder + ("slides" if lang in ("ar", "fr") else "slidedecks" if lang != "en" else "slides-presented")], "image")
    n_en = len((kinds.get("slide:presented") or []))
    setr(FREE_PART, lang, "media_slides", st, note)
    if st == "FAIL":
        issue("media_slides", lang, FREE_PART, "High", note)
    st, note = media_check("infographic", "infographic", [folder + "infographics/"] if lang != "en" else ["Infographics-"], "image")
    setr(FREE_PART, lang, "media_infographic", st, note)
    if st == "FAIL":
        issue("media_infographic", lang, FREE_PART, "High", note)
    mm = kinds.get("mindmapUrl")
    if lang == "en":
        st, note = media_check("mindmap", "mindmapUrl", ["mindmaps/"], "image")
        setr(FREE_PART, lang, "media_mindmap", st, note)
        if st == "FAIL":
            issue("media_mindmap", lang, FREE_PART, "Medium", note)
    else:
        if mm:
            setr(FREE_PART, lang, "media_mindmap", "PASS", "English mind map returned for this language: %s (app shows it; English-only artwork)" % mm[0][0]["key"])
            issue("media_mindmap_english_for_translated", lang, FREE_PART, "Low", mm[0][0]["key"])
        else:
            setr(FREE_PART, lang, "media_mindmap", "PASS", "no mind map for this language (by design: English only; app hides the tab)")

# paid parts: everything live is blocked
for lang in LANGS:
    for n in PARTS:
        if n == FREE_PART:
            continue
        for chk in ("live_matches_source", "media_video", "media_audio", "media_thumbnail", "media_slides", "media_infographic", "media_mindmap"):
            setr(n, lang, chk, "BLOCKED", "paid part: API answers 401 without a paid session")

# gate
gate_stats = {"checked": 0, "refused": 0, "leak": 0, "missing": 0, "other": 0}
from crawl_live import GATE_FULL_LANGS  # noqa: E402

for lang in LANGS:
    for n in PARTS:
        if n == FREE_PART:
            ok = all(live15[lang][e][0] == 200 for e in ENDPOINTS)
            setr(n, lang, "access", "PASS" if ok else "FAIL", "free part: 6/6 endpoints return 200 to an anonymous caller" if ok else "free part refused: %s" % {e: live15[lang][e][0] for e in ENDPOINTS})
            continue
        eps = ENDPOINTS if lang in GATE_FULL_LANGS else ["content"]
        res = {}
        for e in eps:
            r = cached(endpoint_path(e, n, lang))
            res[e] = r["status"] if r else None
            if r is None:
                gate_stats["missing"] += 1
                continue
            gate_stats["checked"] += 1
            if r["status"] in (401, 403):
                gate_stats["refused"] += 1
                if len(r["body"]) > 200:
                    issue("gate_refusal_body_large", lang, n, "Medium", "%s body %d bytes" % (e, len(r["body"])))
            elif r["status"] == 200:
                gate_stats["leak"] += 1
                issue("paid_content_leak", lang, n, "Critical", "%s -> 200, body %r" % (endpoint_path(e, n, lang), r["body"][:160]))
            else:
                gate_stats["other"] += 1
                issue("gate_unexpected_status", lang, n, "Medium", "%s -> %s %r" % (endpoint_path(e, n, lang), r["status"], r["body"][:120]))
        if any(v is None for v in res.values()):
            setr(n, lang, "access", "BLOCKED", "not crawled yet: %s" % [e for e, v in res.items() if v is None])
        elif all(v in (401, 403) for v in res.values()):
            setr(n, lang, "access", "PASS", "anonymous refused on %d/6 endpoints checked (%s)" % (len(res), ",".join("%s=%s" % kv for kv in res.items())))
        else:
            setr(n, lang, "access", "FAIL", "%s" % res)

# ── mobile quiz grading simulation summary ──
grade_summary = {}
for lang in LANGS:
    vals = [v for v in mobile_grade[lang].values() if v is not None]
    if vals:
        grade_summary[lang] = {"parts": len(vals), "min": min(vals), "median": statistics.median(vals), "max": max(vals),
                               "parts_below_80": sum(1 for v in vals if v < 80), "parts_at_0": sum(1 for v in vals if v == 0)}

out = {"combos": R, "issues": issues, "gate_stats": gate_stats, "mobile_grade_summary": grade_summary,
       "mobile_grade": mobile_grade, "median_len_ratio": med_ratio, "median_facts_ratio": med_facts,
       "pos_hist": pos_hist, "raw_part_count": raw_count,
       "titles": {l: {str(n): titles[l][n][0] for n in PARTS} for l in LANGS},
       "subtitles": {l: {str(n): subtitles[l][n][0] for n in PARTS} for l in LANGS}}
out["rev"] = REV
json.dump(out, open(os.path.join(CACHE, "results_%s.json" % REV), "w", encoding="utf-8"), ensure_ascii=False)

# ── human summary ──
s = io.StringIO()
s.write("parts parsed from parts_data.dart: %d\n" % raw_count)
s.write("median briefing length ratio vs English: %s\n" % {k: round(v, 2) for k, v in med_ratio.items() if v})
s.write("median key-facts length ratio vs English(server): %s\n" % {k: round(v, 2) for k, v in med_facts.items() if v})
s.write("gate stats: %s\n" % gate_stats)
s.write("mobile grade of a PERFECT attempt (graded against English quiz, as /api/mobile-progress/track does):\n")
for l, v in grade_summary.items():
    s.write("   %s %s\n" % (l, v))
s.write("answer position histogram: %s\n\n" % {l: dict(sorted(h.items())) for l, h in pos_hist.items()})
status_counts = {}
for key, checks in R.items():
    for chk, (st, _) in checks.items():
        status_counts.setdefault(chk, {}).setdefault(st, 0)
        status_counts[chk][st] += 1
s.write("STATUS COUNTS\n")
for chk, c in status_counts.items():
    s.write("  %-22s %s\n" % (chk, c))
by = {}
for i in issues:
    by.setdefault(i["type"], []).append(i)
s.write("\nISSUES BY TYPE (%d total)\n" % len(issues))
for typ in sorted(by, key=lambda t: (-len(by[t]))):
    L = by[typ]
    per_lang = {}
    for i in L:
        per_lang.setdefault(i["lang"], []).append(i["part"])
    s.write("\n### %s  x%d  sev=%s\n" % (typ, len(L), sorted({i["sev"] for i in L})))
    s.write("   combos: %d | %s\n" % (len({(i["lang"], i["part"]) for i in L}),
                                    ", ".join("%s:%d" % (l, len(set(per_lang[l]))) for l in LANGS if l in per_lang)))
    sets = {}
    for l in LANGS:
        if l in per_lang:
            sets.setdefault(tuple(sorted(set(per_lang[l]))), []).append(l)
    for ps, ls in sets.items():
        if len(ps) <= 45:
            s.write("   %s -> parts %s\n" % ("/".join(ls), list(ps)))
        else:
            s.write("   %s -> %d parts (%s ... %s)\n" % ("/".join(ls), len(ps), list(ps[:8]), list(ps[-3:])))
    seen_l = set()
    shown = 0
    for i in L:
        if i["lang"] in seen_l and shown >= 3:
            continue
        seen_l.add(i["lang"])
        s.write("      e.g. [%s p%s] %s\n" % (i["lang"], i["part"], i["detail"][:330]))
        shown += 1
        if shown >= 7:
            break
open(os.path.join(CACHE, "issues_summary_%s.txt" % REV), "w", encoding="utf-8").write(s.getvalue())
print("combos", len(R), "issues", len(issues))
