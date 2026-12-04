"""Re-derives the specific numbers quoted in findings.md. Output: cache/verify_claims.txt (no network)."""
import io
import json
import os
import re

from common import CACHE, LANGS, PACK_LANGS, PARTS, cache_file, endpoint_path
from load_local import load_server_data, load_web_shell

p, h = load_server_data("prod"), load_server_data("head")
o = io.StringIO()
sh = load_web_shell("id")
o.write("XSawsx in web shell id phrases: %d, ui: %d\n" % (sum(1 for v in sh["phrases"].values() if "XSawsx" in v), sum(1 for v in sh["ui"].values() if "XSawsx" in v)))
pairs = set()
for l in LANGS:
    for n in PARTS:
        b = p[l][n]["briefing"] or ""
        if re.search(r"(?m)^#{1,6}[^#\s]", b) or re.search(r"(?m)^＃+", b):
            pairs.add((l, n))
o.write("heading-not-rendered pairs (no space or fullwidth #): %d; per lang %s\n" % (len(pairs), {l: sum(1 for x in pairs if x[0] == l) for l in LANGS if any(x[0] == l for x in pairs)}))
o.write("free part 15 langs affected: %s\n" % sorted(l for l, n in pairs if n == 15))
diff = [n for n in PARTS if json.dumps(p["id"][n]["flashcards"], sort_keys=True) != json.dumps(h["id"][n]["flashcards"], sort_keys=True)]
o.write("id flashcards differing in working tree: %s; empty backs p10 prod %d head %d\n" % (
    diff, sum(1 for c in p["id"][10]["flashcards"]["full"] if not c["side2"].strip()), sum(1 for c in h["id"][10]["flashcards"]["full"] if not c["side2"].strip())))
for key in ("facts", "briefing"):
    t = p["en"][38][key]
    o.write("en p38 %s markers: %s\n" % (key, {tok: len(re.findall(re.escape(tok), t)) for tok in ("[pbuh]", "[R]", "[r]")}))
probes = json.load(open(os.path.join(CACHE, "media_probes.json"), encoding="utf-8"))
tot = {}
for k, v in probes.items():
    l = k.split("|")[0]
    if "slide" in v["kind"] and v["kind"].startswith("slide:presented") and v["kind"].endswith("medium"):
        tot[l] = tot.get(l, 0) + (v["size"] or 0)
o.write("presented deck total bytes per lang (MB): %s\n" % {l: round(tot[l] / 1e6, 1) for l in LANGS if l in tot})
o.write("en p78 Israel-like words: %s\n" % re.findall(r".{30}Isr\S+.{20}", json.dumps({k: p["en"][78].get(k) for k in ("briefing", "facts", "quiz", "flashcards")}, ensure_ascii=False))[:3])
o.write("hi p78 context: %s\n" % re.findall(r".{40}इज़राइल.{30}", json.dumps({k: p["hi"][78].get(k) for k in ("briefing", "facts", "quiz", "flashcards")}, ensure_ascii=False))[:2])
r = json.load(open(cache_file(endpoint_path("content", 16, "en")), encoding="utf-8"))
o.write("401 body %r length %d\n" % (r["body"], len(r["body"].encode("utf-8"))))
o.write("fact lines prod: %s\n" % {l: sum(len([x for x in (p[l][n]["facts"] or "").split("\n") if x.strip()]) for n in PARTS) for l in ("en", "ar", "id", "tr")})
o.write("zh p15 Q13 live: %s\n" % json.loads(json.load(open(cache_file(endpoint_path("quiz", 15, "zh")), encoding="utf-8"))["body"])["questions"][12]["options"])
for l in ("id", "ur"):
    for n in (34,):
        t = json.dumps({k: p[l][n].get(k) for k in ("briefing", "facts", "quiz", "flashcards")}, ensure_ascii=False)
        o.write("%s p%d caller ctx: %s\n" % (l, n, re.findall(r".{50}(?:penelepon|کال کرنے وال).{30}", t)[:1]))
o.write("en p34 caller ctx: %s\n" % re.findall(r".{50}\bcaller.{30}", json.dumps({k: p["en"][34].get(k) for k in ("briefing", "facts", "quiz", "flashcards")}, ensure_ascii=False))[:2])
open(os.path.join(CACHE, "verify_claims.txt"), "w", encoding="utf-8").write(o.getvalue())
print("ok")
