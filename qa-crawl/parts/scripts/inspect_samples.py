"""Dumps targeted samples for manual reading. Output: cache/inspect_samples.txt"""
import io
import json
import os
import re

import textchecks as tc
from common import APP, CACHE, LANGS, PACK_LANGS, PARTS, ROOT
from load_local import load_app_pack, load_server_data, load_web_shell

d = load_server_data("prod")
h = load_server_data("head")
o = io.StringIO()

o.write("== A. heading lines (levels 1-3, incl. malformed) part 15 and 34 ==\n")
for n in (15, 34):
    for lang in LANGS:
        b = d[lang][n]["briefing"] or ""
        heads = [l.strip()[:60] for l in b.replace("\r", "").split("\n") if re.match(r"^\s*[#＃]", l)]
        o.write("p%d %s: %s\n" % (n, lang, " | ".join(heads)))

o.write("\n== B. broken bold lines ==\n")
for lang in ("id", "ms", "ur", "bn", "fa", "sw"):
    c = 0
    for n in PARTS:
        for line in (d[lang][n]["briefing"] or "").split("\n"):
            if line.count("**") >= 2:
                segs = line.split("**")
                if any(segs[i] and (segs[i][0].isspace() or segs[i][-1].isspace()) for i in range(1, len(segs) - 1, 2)) or line.count("**") % 2:
                    if c < 3:
                        o.write("  %s p%d: %r\n" % (lang, n, line.strip()[:150]))
                    c += 1
            elif line.count("**") == 1 and c < 3:
                o.write("  %s p%d (single **): %r\n" % (lang, n, line.strip()[:150]))
                c += 1
    o.write("  %s total lines %d\n" % (lang, c))

o.write("\n== C. '>>' contexts ==\n")
for lang, n in (("en", 73), ("id", 73), ("sw", 2), ("sw", 6), ("sw", 34), ("es", 2), ("en", 2)):
    b = d[lang][n]["briefing"] or ""
    for m in list(re.finditer(r"(?m)^.*(>>|\|\s*-{3}).*$", b))[:3]:
        s = max(0, m.start() - 120)
        o.write("  %s p%d: %r\n" % (lang, n, b[s:m.end() + 80]))

o.write("\n== D. tails ==\n")
for lang, n in (("zh", 75), ("en", 75), ("tr", 31), ("en", 31), ("bn", 90), ("en", 90), ("fa", 92), ("en", 92)):
    b = d[lang][n]["briefing"] or ""
    o.write("  %s p%d len %d tail: %r\n" % (lang, n, len(b), b[-260:]))

o.write("\n== E. tr quiz 45 / 74 / 28 / 31, bn 46, tr fc 14 ==\n")
for lang, n in (("tr", 45), ("tr", 74)):
    q = d[lang][n]["quiz"]["questions"][:2]
    o.write("  %s p%d: %s\n" % (lang, n, json.dumps(q, ensure_ascii=False)[:600]))
for lang, n in (("tr", 28), ("tr", 31), ("bn", 46), ("bn", 76), ("bn", 83), ("bn", 84)):
    for i, x in enumerate(d[lang][n]["quiz"]["questions"], 1):
        if any(not str(op).strip() for op in x.get("options", [])) or not str(x.get("question", "")).strip():
            o.write("  %s p%d Q%d id=%s q=%r opts=%r correct=%r\n" % (lang, n, i, x.get("id"), x.get("question"), x.get("options"), x.get("correct_answer")))
o.write("  tr fc p14 full[:3]: %s\n" % json.dumps(d["tr"][14]["flashcards"]["full"][:3], ensure_ascii=False)[:500])
for lang, n in (("id", 10), ("tr", 28), ("tr", 32), ("tr", 53)):
    f = d[lang][n]["flashcards"]
    for c in f["full"]:
        if not str(c.get("side1") or "").strip() or not str(c.get("side2") or "").strip():
            o.write("  %s p%d card %s side1=%r side2=%r\n" % (lang, n, c.get("id"), c.get("side1"), c.get("side2")))

o.write("\n== F. placeholder tokens (X....x etc.) in app packs, web shells and lesson packs ==\n")
rx = re.compile(r"\bX[A-Za-z]{2,10}x\b|ZX[A-Z]+|__[A-Za-z0-9]+__|⟦|⟧|@@\w+|\[\[|\{\d+\}|<\d+>|\bSAW[Sx]\b")
for lang in PACK_LANGS + ["fr"]:
    pack = load_app_pack(lang) or {}
    for sect in ("ui", "phrases"):
        for k, v in (pack.get(sect) or {}).items():
            m = rx.search(v or "")
            if m and not rx.search(k):
                o.write("  app assets/i18n/%s.json %s[%r] = %r\n" % (lang, sect, k[:60], v[:90]))
    sh = load_web_shell(lang) or {}
    for sect in ("ui", "phrases"):
        for k, v in (sh.get(sect) or {}).items():
            m = rx.search(v or "")
            if m and not rx.search(k):
                o.write("  web data/i18n/shell/%s.json %s[%r] = %r\n" % (lang, sect, k[:60], v[:90]))
for lang in LANGS:
    hits = {}
    for n in PARTS:
        blob = json.dumps({k: d[lang][n].get(k) for k in ("briefing", "facts", "quiz", "flashcards")}, ensure_ascii=False)
        for m in rx.finditer(blob):
            hits.setdefault(m.group(0), []).append(n)
    if hits:
        o.write("  lesson data %s: %s\n" % (lang, {k: sorted(set(v))[:12] for k, v in list(hits.items())[:12]}))

o.write("\n== G. known Indonesian errors the app patches on screen; same strings in prod/head packs ==\n")
needles = {"id": ["khitan Nabi SAW", "muncullah bidadari", "melihat bidadari", "AKU AKU AKU", "Pecahnya wahyu", "bidadari", "khitan"],
           "ms": ["bidadari", "khatan", "berkhatan", "SAYA SAYA SAYA", "AKU AKU AKU"],
           "de": ["ICH ICH ICH"], "es": ["YO YO YO"], "tr": ["BEN BEN BEN"], "sw": ["MIMI MIMI MIMI"],
           "ru": ["Я Я Я"], "zh": ["我我我", "我 我 我"], "hi": ["मैं मैं मैं"], "bn": ["আমি আমি আমি"], "ur": ["میں میں میں"], "fa": ["من من من"]}
for lang, ns in needles.items():
    for nd in ns:
        for rev, dd in (("prod", d), ("head", h)):
            ps = [n for n in PARTS if nd in json.dumps({k: dd[lang][n].get(k) for k in ("briefing", "facts", "quiz", "flashcards")}, ensure_ascii=False)]
            if ps:
                o.write("  %s %r in %s: parts %s\n" % (lang, nd, rev, ps[:30]))
# generic: a heading that is a single very short token repeated / pronoun instead of roman numeral
o.write("  -- headings where English has a Roman numeral but the translation starts with something else (part 15):\n")
for lang in LANGS:
    eb, lb = d["en"][15]["briefing"], d[lang][15]["briefing"]
    eh = [x for x in eb.split("\n") if re.match(r"^##\s*[IVX]+\.", x)]
    lh = [x for x in lb.replace("\r", "").split("\n") if re.match(r"^\s*[#＃]{2}(?![#＃])", x)]
    o.write("     %s: %s\n" % (lang, [x[:28] for x in lh]))

o.write("\n== H. sample reading: part 15 (free), 50, 88 - first 420 chars of lesson + 2 key facts + quiz Q1 ==\n")
for n in (15, 50, 88):
    for lang in LANGS:
        b = (d[lang][n]["briefing"] or "").replace("\r", "")
        f = [x for x in (d[lang][n]["facts"] or "").split("\n") if x.strip()][:2]
        q = d[lang][n]["quiz"]["questions"][0]
        o.write("--- p%d %s ---\n%s\nFACTS: %s\nQ1: %s %s -> %s\n" % (n, lang, b[:420], f, q.get("question"), q.get("options"), q.get("correct_answer")))
open(os.path.join(CACHE, "inspect_samples.txt"), "w", encoding="utf-8").write(o.getvalue())
print(len(o.getvalue()))
