"""Which repository revision does production serve?  Compares the live free part (15, all 15
languages) with origin/main ("prod") and the working tree ("head"), and summarises how the two
revisions differ across all 100 parts.  Output: cache/rev_compare.txt"""
import io
import json
import os

from common import CACHE, ENDPOINTS, FREE_PART, LANGS, PARTS, cache_file, endpoint_path
from load_local import load_server_data

out = io.StringIO()
revs = {"prod": load_server_data("prod"), "head": load_server_data("head")}


def live(e, lang):
    r = json.load(open(cache_file(endpoint_path(e, FREE_PART, lang)), encoding="utf-8"))
    return json.loads(r["body"])


def norm(s):
    return (s or "").replace("\r\n", "\n").strip()


out.write("LIVE part 15 vs revisions (True = identical)\n")
out.write("%-4s %-28s %-28s\n" % ("lang", "origin/main  brief facts quiz fc", "working tree brief facts quiz fc"))
tot = {"prod": 0, "head": 0}
for lang in LANGS:
    c, q, f = live("content", lang), live("quiz", lang), live("flashcards", lang)
    row = []
    for rev in ("prod", "head"):
        d = revs[rev][lang][FREE_PART]
        b_ok = norm(c.get("briefingText")) == norm(d["briefing"])
        f_ok = norm(c.get("statementOfFactsText")) == norm(d["facts"])
        q_ok = [(x.get("id"), x.get("question"), x.get("options")) for x in q.get("questions", [])] == \
               [(x.get("id"), x.get("question"), x.get("options")) for x in (d["quiz"] or {}).get("questions", [])]
        fc_ok = all([(x.get("id"), x.get("side1"), x.get("side2")) for x in f.get(k, [])] ==
                    [(x.get("id"), x.get("side1"), x.get("side2")) for x in (d["flashcards"] or {}).get(k, [])]
                    for k in ("easy", "medium", "full"))
        tot[rev] += sum([b_ok, f_ok, q_ok, fc_ok])
        row.append("%-5s %-5s %-5s %-5s" % (b_ok, f_ok, q_ok, fc_ok))
    out.write("%-4s %-28s %-28s\n" % (lang, row[0], row[1]))
out.write("matches out of %d: origin/main %d, working tree %d\n\n" % (len(LANGS) * 4, tot["prod"], tot["head"]))

out.write("HOW THE UNPUSHED COMMIT CHANGES THE DATA (parts whose text differs, origin/main -> working tree)\n")
for lang in LANGS:
    diff = {"briefing": [], "facts": [], "quiz": [], "flashcards": []}
    for n in PARTS:
        a, b = revs["prod"][lang][n], revs["head"][lang][n]
        for k in diff:
            if json.dumps(a.get(k), sort_keys=True, ensure_ascii=False) != json.dumps(b.get(k), sort_keys=True, ensure_ascii=False):
                diff[k].append(n)
    out.write("  %s: briefing %d parts, key facts %d parts, quiz %d parts, flashcards %d parts\n" % (
        lang, len(diff["briefing"]), len(diff["facts"]), len(diff["quiz"]), len(diff["flashcards"])))
open(os.path.join(CACHE, "rev_compare.txt"), "w", encoding="utf-8").write(out.getvalue())
print(out.getvalue())
