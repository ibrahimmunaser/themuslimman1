"""Targeted evidence snippets quoted in findings.md. Output: cache/evidence.txt (no network)."""
import io
import json
import os
import re

from common import CACHE, LANGS, PARTS
from load_local import load_server_data

p, h = load_server_data("prod"), load_server_data("head")
o = io.StringIO()


def ctx(text, rx, w=70, n=1):
    out = []
    for m in list(re.finditer(rx, text or ""))[:n]:
        out.append((text[max(0, m.start() - w):m.end() + w]).replace("\n", "\\n"))
    return out


def blob(d, lang, n):
    return json.dumps({k: d[lang][n].get(k) for k in ("briefing", "facts", "quiz", "flashcards")}, ensure_ascii=False)


def parts_with(d, lang, rx, guard=None):
    out = []
    for n in PARTS:
        if re.search(rx, blob(d, lang, n)) and not (guard and re.search(guard, blob(d, "en", n))):
            out.append(n)
    return out


o.write("== sw p20 Q7 vs en ==\n")
for lang in ("en", "sw"):
    q = p[lang][20]["quiz"]["questions"][6]
    o.write("  %s: %s | %s | correct=%r\n" % (lang, q["question"], q["options"], q["correct_answer"]))
o.write("== zh duplicate-option questions vs en ==\n")
for n, qi in ((3, 9), (15, 12), (19, 1)):
    for lang in ("en", "zh"):
        q = p[lang][n]["quiz"]["questions"][qi]
        o.write("  p%d Q%d %s: %s | %s | correct=%r\n" % (n, qi + 1, lang, q["question"], q["options"], q["correct_answer"]))
o.write("== bn p46 Q7 en ==\n  %s\n" % json.dumps(p["en"][46]["quiz"]["questions"][6], ensure_ascii=False)[:400])
o.write("== tr p28 Q9 en ==\n  %s\n" % json.dumps(p["en"][28]["quiz"]["questions"][8], ensure_ascii=False)[:300])
o.write("== counts of empty quiz fields per lang/part (prod) ==\n")
for lang in LANGS:
    for n in PARTS:
        qs = p[lang][n]["quiz"]["questions"]
        eo = sum(1 for q in qs for op in q["options"] if not str(op).strip())
        eq = sum(1 for q in qs if not str(q.get("question", "")).strip())
        ec = sum(1 for q in qs if not str(q.get("correct_answer", "")).strip())
        if eo or eq or ec:
            o.write("  %s p%d: %d questions; empty options %d, empty question text %d, empty correct_answer %d\n" % (lang, n, len(qs), eo, eq, ec))
o.write("== empty flashcard sides per lang/part (prod, full deck) ==\n")
for lang in LANGS:
    for n in PARTS:
        f = p[lang][n]["flashcards"]
        e1 = sum(1 for c in f["full"] if not str(c.get("side1") or "").strip())
        e2 = sum(1 for c in f["full"] if not str(c.get("side2") or "").strip())
        if e1 or e2:
            o.write("  %s p%d: %d cards; empty front %d, empty back %d\n" % (lang, n, len(f["full"]), e1, e2))
o.write("== mojibake ==\n")
for lang, n, key in (("fr", 56, "flashcards"), ("sw", 78, "flashcards"), ("sw", 78, "facts"), ("sw", 79, "facts"), ("sw", 100, "facts")):
    t = json.dumps(p[lang][n][key], ensure_ascii=False) if key != "facts" else p[lang][n][key]
    o.write("  %s p%d %s: %d x U+FFFD; %s\n" % (lang, n, key, t.count("\ufffd"), ctx(t, "\ufffd+", 45, 2)))
    te = json.dumps(p["en"][n][key], ensure_ascii=False) if key != "facts" else p["en"][n][key]
    o.write("      head rev has %d x U+FFFD\n" % (json.dumps(h[lang][n][key], ensure_ascii=False).count("\ufffd")))
o.write("  en p78 facts verse line: %s\n" % ctx(p["en"][78]["facts"], "﴿|﴾|Qur", 60, 1))
o.write("== honorific tokens in English ==\n")
for tok in (r"\[pbuh\]", r"\[R\]", r"\[r\]", r"\[as\]"):
    ps = parts_with(p, "en", tok)
    o.write("  %s: prod %d parts %s | head %d parts\n" % (tok, len(ps), ps, len(parts_with(h, "en", tok))))
o.write("  e.g. %s\n  e.g. %s\n" % (ctx(p["en"][38]["facts"], r"\[pbuh\]", 60), ctx(p["en"][38]["briefing"], r"\[R\]", 60)))
o.write("  XSawsx id prod parts %s head parts %s e.g. %s\n" % (parts_with(p, "id", "XSawsx"), parts_with(h, "id", "XSawsx"), ctx(blob(p, "id", 100), "XSawsx", 50)))
o.write("== hi hijra ==\n")
ps = parts_with(p, "hi", "हिजड़ा|हिजड़े")
o.write("  prod %d parts %s; head %d; total occurrences %d e.g. %s\n" % (len(ps), ps[:50], len(parts_with(h, "hi", "हिजड़ा|हिजड़े")), sum(len(re.findall("हिजड़ा|हिजड़े", blob(p, "hi", n))) for n in PARTS), ctx(p["hi"][50]["briefing"], "हिजड़ा", 50)))
o.write("== de n. Chr. ==\n  de: %s\n  en: %s\n" % (ctx(p["de"][88]["briefing"], r"n\. ?Chr\.", 60), ctx(p["en"][88]["briefing"], r"A\.H\.", 60)))
o.write("== Isra -> Israel ==\n")
for lang, rx in (("zh", "以色列"), ("hi", "इज़राइल|इजराइल"), ("ur", "اسرائیل"), ("tr", "İsrail"), ("fa", "اسرائیل"), ("ru", "Израил")):
    ps = parts_with(p, lang, rx, "Israel")
    if ps:
        o.write("  %s parts %s: %s\n" % (lang, ps, ctx(blob(p, lang, ps[0]), rx, 45)))
o.write("  en p34: %s\n  en p18: %s\n" % (ctx(p["en"][34]["briefing"], r"\(Isra\)", 50), ctx(blob(p, "en", 18), r"al-Isr\w+|Isra", 50)))
o.write("== Apocalypse ==\n  es p15: %s\n  zh p15: %s\n" % (ctx(p["es"][15]["briefing"], "Apocalipsis", 50, 2), ctx(p["zh"][15]["briefing"], "启示录", 30, 2)))
o.write("== id part 15 (free) errors, prod vs head ==\n")
for nd in ("khitan Nabi SAW", "muncullah bidadari", "AKU AKU AKU", "##IV"):
    o.write("  %r prod: %s | head: %s\n" % (nd, ctx(p["id"][15]["briefing"], re.escape(nd), 50), ctx(h["id"][15]["briefing"], re.escape(nd), 50)))
o.write("  en: %s\n" % ctx(p["en"][15]["briefing"], "seclusion, the first|the angel appeared|angel", 50, 2))
o.write("== headings without space / fullwidth: totals ==\n")
for rev, d in (("prod", p), ("head", h)):
    tot = {l: sum(len(re.findall(r"(?m)^#{1,6}[^#\s]", d[l][n]["briefing"] or "")) for n in PARTS) for l in LANGS}
    fw = {l: sum(len(re.findall(r"(?m)^＃+", d[l][n]["briefing"] or "")) for n in PARTS) for l in LANGS}
    o.write("  %s no-space headings: %s\n  %s fullwidth headings: %s\n" % (rev, {k: v for k, v in tot.items() if v}, rev, {k: v for k, v in fw.items() if v}))
o.write("== 'Important Terms' heading translations (part 15) ==\n")
for l in LANGS:
    hs = [x for x in (p[l][15]["briefing"] or "").replace("\r", "").split("\n") if x.startswith("## ")]
    o.write("  %s: %s | %s\n" % (l, hs[-2] if len(hs) > 1 else "", hs[-1] if hs else ""))
o.write("== tr p31 ==\n  tr lines %d chars %d; en lines %d chars %d; tr facts lines %d vs en %d; tail=%r\n" % (
    len([x for x in p["tr"][31]["briefing"].split("\n") if x.strip()]), len(p["tr"][31]["briefing"]),
    len([x for x in p["en"][31]["briefing"].split("\n") if x.strip()]), len(p["en"][31]["briefing"]),
    len([x for x in p["tr"][31]["facts"].split("\n") if x.strip()]), len([x for x in p["en"][31]["facts"].split("\n") if x.strip()]),
    p["tr"][31]["briefing"][-120:]))
o.write("  blank-line runs in tr briefings (>=6 newlines) parts: %s\n" % [n for n in PARTS if re.search(r"\n{8,}", p["tr"][n]["briefing"] or "")])
for l in LANGS:
    bad = [n for n in PARTS if re.search(r"\n{8,}", p[l][n]["briefing"] or "")]
    if bad:
        o.write("  %s parts with long blank runs: %s\n" % (l, bad))
o.write("== quiz: all-A parts in English ==\n")
for n in (5, 10, 11, 14, 16, 21, 28, 65, 74, 76, 84, 96, 98):
    qs = p["en"][n]["quiz"]["questions"]
    o.write("  p%d: %d questions, correct positions %s\n" % (n, len(qs), "".join("ABCD"[q["options"].index(q["correct_answer"])] for q in qs)))
o.write("== mobile regrade simulation examples ==\n")
res = json.load(open(os.path.join(CACHE, "results_prod.json"), encoding="utf-8"))
for l in ("ar", "fr", "de", "bn"):
    o.write("  %s part15=%s%% part1=%s%% ; " % (l, res["mobile_grade"][l]["15"], res["mobile_grade"][l]["1"]))
o.write("\n  fr best part: %s\n" % max(res["mobile_grade"]["fr"].items(), key=lambda kv: kv[1] or 0).__repr__())
o.write("== glued facts example p15 id (live) ==\n  %s\n" % ctx(p["id"][15]["facts"], r"bekalnya\.Menurut", 60))
o.write("== broken table sw p6 ==\n  %s\n  en: %s\n" % (ctx(p["sw"][6]["briefing"], r"\n>>\n", 60), ctx(p["en"][6]["briefing"], r"\n\|[- |]+\|\n", 60)))
o.write("== lesson glued list items: count per lang (prod) ==\n")
a = {}
for i in res["issues"]:
    if i["type"] == "lesson_glued_lines":
        a[i["lang"]] = a.get(i["lang"], 0) + 1
o.write("  %s\n" % a)
open(os.path.join(CACHE, "evidence.txt"), "w", encoding="utf-8").write(o.getvalue())
print(len(o.getvalue()))
