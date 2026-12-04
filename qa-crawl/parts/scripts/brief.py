"""Compact comparison of issue types for the production revision vs the working tree.
Output: cache/brief.txt"""
import io
import json
import os
import sys

from common import CACHE, LANGS

o = io.StringIO()
res = {r: json.load(open(os.path.join(CACHE, "results_%s.json" % r), encoding="utf-8")) for r in ("prod", "head")}


def agg(r):
    by = {}
    for i in res[r]["issues"]:
        by.setdefault(i["type"], []).append(i)
    return by


a, b = agg("prod"), agg("head")
o.write("%-46s %-14s %6s %6s  per-language combos (prod)\n" % ("issue type", "sev", "prod", "head"))
for t in sorted(set(a) | set(b), key=lambda t: -len({(i["lang"], i["part"]) for i in a.get(t, [])})):
    pa = {(i["lang"], i["part"]) for i in a.get(t, [])}
    pb = {(i["lang"], i["part"]) for i in b.get(t, [])}
    sev = "/".join(sorted({i["sev"] for i in a.get(t, []) + b.get(t, [])}))
    per = {}
    for l, _ in pa:
        per[l] = per.get(l, 0) + 1
    o.write("%-46s %-14s %6d %6d  %s\n" % (t, sev, len(pa), len(pb), " ".join("%s:%d" % (l, per[l]) for l in LANGS if l in per)))

o.write("\nSTATUS COUNTS prod vs head\n")
for r in ("prod", "head"):
    sc = {}
    for key, checks in res[r]["combos"].items():
        for chk, (st, _) in checks.items():
            sc.setdefault(chk, {}).setdefault(st, 0)
            sc[chk][st] += 1
    o.write(" %s: %s\n" % (r, {k: sc[k] for k in ("title", "subtitle", "lesson", "key_facts", "quiz", "flashcards")}))

want = sys.argv[1:] or ["lesson_glued_lines", "lesson_heading_fused_with_body", "lesson_empty_sections", "lesson_truncated",
                        "facts_wrong_language", "facts_length_outlier", "lesson_structure_mismatch", "lesson_numbers_missing"]
for t in want:
    o.write("\n== examples %s (prod) ==\n" % t)
    seen = {}
    for i in a.get(t, []):
        if seen.get(i["lang"], 0) >= 2:
            continue
        seen[i["lang"]] = seen.get(i["lang"], 0) + 1
        o.write("  [%s p%s] %s\n" % (i["lang"], i["part"], i["detail"][:300]))
o.write("\n== mistranslation classes (prod), combos per language ==\n")
cls = {}
for t in ("lesson_mistranslation", "facts_mistranslation", "quiz_mistranslation", "flashcards_mistranslation"):
    for i in a.get(t, []):
        d = i["detail"].split(";")[0]
        cls.setdefault((i["lang"], d), set()).add(i["part"])
for (l, d), ps in sorted(cls.items()):
    o.write("  %s | %s | %d parts: %s\n" % (l, d, len(ps), sorted(ps)[:40]))
o.write("\n== placeholder tokens (prod) by token ==\n")
tok = {}
import re
for t in ("lesson_placeholder_token", "facts_placeholder_token", "quiz_placeholder_token", "flashcards_placeholder_token"):
    for i in a.get(t, []):
        for m in re.findall(r"'(\[[^']+\]|X\w+x)'", i["detail"]):
            tok.setdefault((m, i["lang"]), set()).add(i["part"])
for (m, l), ps in sorted(tok.items()):
    o.write("  %s %s: %d parts %s\n" % (m, l, len(ps), sorted(ps)))
open(os.path.join(CACHE, "brief.txt"), "w", encoding="utf-8").write(o.getvalue())
print(len(o.getvalue()))
