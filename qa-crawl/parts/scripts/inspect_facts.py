"""Key-facts versions side by side for a few parts. Output: cache/inspect_facts.txt"""
import io
import os

from common import CACHE
from load_local import load_revised_key_facts, load_server_data

p, h, rev = load_server_data("prod"), load_server_data("head"), load_revised_key_facts()
o = io.StringIO()
for n in (1, 15):
    for label, txt in (("PROD en", p["en"][n]["facts"]), ("PROD id", p["id"][n]["facts"]), ("PROD ar", p["ar"][n]["facts"]),
                       ("HEAD en", h["en"][n]["facts"]), ("HEAD id", h["id"][n]["facts"]), ("HEAD ar", h["ar"][n]["facts"]),
                       ("APP revised en", rev[n])):
        lines = [x.strip() for x in txt.split("\n") if x.strip()]
        o.write("== p%d %s: %d lines, %d chars\n" % (n, label, len(lines), len(txt)))
        for x in lines[:14]:
            o.write("   %s\n" % x[:150])
import collections
for revname, d in (("PROD", p), ("HEAD", h)):
    o.write("\n%s fact line counts per language (sum over 100 parts): %s\n" % (revname, {l: sum(len([x for x in (d[l][n]["facts"] or "").split("\n") if x.strip()]) for n in range(1, 101)) for l in d}))
    o.write("%s HEAD en == app revised for %d parts\n" % (revname, sum(1 for n in range(1, 101) if (d["en"][n]["facts"] or "").strip() == rev[n].strip())))
    dup = sum(1 for n in range(1, 101) for l in ["en"] for c in collections.Counter([x.strip() for x in (d[l][n]["facts"] or "").split("\n") if x.strip()]).values() if c > 1)
    o.write("%s en duplicate fact lines: %d\n" % (revname, dup))
open(os.path.join(CACHE, "inspect_facts.txt"), "w", encoding="utf-8").write(o.getvalue())
print("ok")
