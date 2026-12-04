"""One-off structure probe (read-only). Writes to qa-crawl/parts/explore_structure.txt"""
import json, os, io, re
ROOT = r"C:\Users\abe\Documents\Websites\Seerah"
OUT = os.path.join(ROOT, "qa-crawl", "parts", "explore_structure.txt")
out = io.StringIO()

def p(*a):
    out.write(" ".join(str(x) for x in a) + "\n")

def shape(v, depth=0, maxd=4):
    if isinstance(v, dict):
        ks = list(v.keys())
        s = "dict(%d) keys=%s" % (len(ks), ks[:8])
        if depth < maxd and ks:
            s += " | first-> " + shape(v[ks[0]], depth + 1, maxd)
        return s
    if isinstance(v, list):
        s = "list(%d)" % len(v)
        if v and depth < maxd:
            s += " | [0]-> " + shape(v[0], depth + 1, maxd)
        return s
    if isinstance(v, str):
        return "str(%d) %r" % (len(v), v[:70])
    return repr(v)

for lang in ["id", "bn"]:
    d = json.load(open(os.path.join(ROOT, "data", "i18n", lang + ".json"), encoding="utf-8"))
    p("== data/i18n/%s.json top keys:" % lang, list(d.keys()))
    for k, v in d.items():
        p("  ", k, "->", shape(v))
    part = d["parts"]["15"]
    for k, v in part.items():
        p("   part15.", k, "->", shape(v))
    p("  parts count", len(d["parts"]), "keys sample", list(d["parts"].keys())[:5])

sh = os.path.join(ROOT, "data", "i18n", "shell")
p("== shell dir:", [(f, os.path.getsize(os.path.join(sh, f))) for f in os.listdir(sh)][:40])
for f in os.listdir(sh)[:2]:
    fp = os.path.join(sh, f)
    if f.endswith(".json"):
        d = json.load(open(fp, encoding="utf-8"))
        p("  ", f, shape(d))

ad = os.path.join(ROOT, "seerah-mobile", "seerah_app", "assets", "i18n")
for lang in ["id", "fr"]:
    d = json.load(open(os.path.join(ad, lang + ".json"), encoding="utf-8"))
    p("== app assets/i18n/%s.json:" % lang, shape(d))
    for k, v in d.items():
        p("  ", k, "->", shape(v))
    ph = d.get("phrases", {})
    for t in ["The First Revelation", "The Pre-Islamic Arabian Context", "Setting the Stage"]:
        p("   phrase[%r] = %r" % (t, ph.get(t)))

for sub in ["ar-quizzes", "fr-quizzes", "ar-flashcards", "fr-flashcards"]:
    dp = os.path.join(ROOT, "lib", sub)
    if os.path.isdir(dp):
        p("== lib/%s:" % sub, [(f, os.path.getsize(os.path.join(dp, f))) for f in os.listdir(dp)])
        f0 = os.path.join(dp, sorted(os.listdir(dp))[0])
        p(open(f0, encoding="utf-8").read()[:1500])
    else:
        p("== lib/%s: MISSING" % sub)

for f in ["part-content-data.ts", "part-content-data-ar.ts", "part-content-data-fr.ts", "part-titles-ar.ts", "part-titles-fr.ts"]:
    t = open(os.path.join(ROOT, "lib", f), encoding="utf-8").read()
    p("== lib/%s len=%d" % (f, len(t)))
    p(t[:1200])
    p("   ... numeric keys:", len(re.findall(r"^\s{0,4}(\d+):\s*\{", t, re.M)))

sd = os.path.join(ROOT, "scripts")
p("== scripts dir:", sorted(os.listdir(sd))[:200])
fs = os.path.join(sd, "fr-source")
if os.path.isdir(fs):
    p("== scripts/fr-source:", [(f, os.path.getsize(os.path.join(fs, f))) for f in sorted(os.listdir(fs))][:80])
open(OUT, "w", encoding="utf-8").write(out.getvalue())
print("ok", len(out.getvalue()))
