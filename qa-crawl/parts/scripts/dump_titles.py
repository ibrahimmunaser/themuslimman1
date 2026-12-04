"""Writes the title every language shows for every part, for manual reading. Output: cache/titles_review.txt"""
import io
import json
import os

from common import CACHE, LANGS, PARTS

res = json.load(open(os.path.join(CACHE, "results_prod.json"), encoding="utf-8"))
t = res["titles"]
o = io.StringIO()
for n in PARTS:
    o.write("%d en: %s\n" % (n, t["en"][str(n)]))
    o.write("  " + " | ".join("%s: %s" % (l, t[l][str(n)]) for l in LANGS if l != "en") + "\n")
open(os.path.join(CACHE, "titles_review.txt"), "w", encoding="utf-8").write(o.getvalue())
st = res["subtitles"]
o = io.StringIO()
for n in PARTS:
    o.write("%d en: %s\n" % (n, st["en"][str(n)]))
    o.write("  " + " | ".join("%s: %s" % (l, st[l][str(n)]) for l in LANGS if l != "en") + "\n")
open(os.path.join(CACHE, "subtitles_review.txt"), "w", encoding="utf-8").write(o.getvalue())
print("ok")
