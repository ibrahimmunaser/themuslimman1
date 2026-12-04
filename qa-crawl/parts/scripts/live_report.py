"""Summarises the live crawl (free part media, edge cases, sibling routes, gate). Output: cache/live_report.txt
No network: reads the cache only."""
import io
import json
import os
import re

from common import CACHE, ENDPOINTS, FREE_PART, LANGS, body_json, cache_file, endpoint_path, url_key
from crawl_live import edge_paths, extras_paths, gate_plan
from load_local import load_app_parts, load_server_data

o = io.StringIO()


def c(path):
    fp = cache_file(path)
    return json.load(open(fp, encoding="utf-8")) if os.path.exists(fp) else None


def strip_sig(s):
    return re.sub(r"\?X-Amz-[^\"\s]+", "?<sig>", s)


o.write("== FREE PART (15) MEDIA PER LANGUAGE ==\n")
probes = json.load(open(os.path.join(CACHE, "media_probes.json"), encoding="utf-8"))
listing = json.load(open(os.path.join(CACHE, "media_listing.json"), encoding="utf-8"))
for lang in LANGS:
    items = listing.get(lang, [])
    row = {}
    for it in items:
        kind = it["kind"]
        k = kind.split(":")[0] + (":" + kind.split(":")[1] if kind.startswith("slide") else "") + (":" + kind.split(":")[-1] if kind.startswith("slide") else "")
        if kind.startswith("infographic"):
            k = kind
        pr = probes.get("%s|%s" % (lang, it["key"]), {})
        row.setdefault(k, []).append((it["key"], pr.get("status"), pr.get("content_type"), pr.get("size")))
    o.write("%s:\n" % lang)
    for k, v in row.items():
        sizes = [x[3] or 0 for x in v]
        bad = [x for x in v if x[1] not in (200, 206)]
        o.write("   %-26s n=%-3d ok=%-3d type=%s bytes(min/max)=%s/%s first=%s\n" % (k, len(v), len(v) - len(bad), v[0][2], min(sizes), max(sizes), v[0][0]))

o.write("\n== URL GUESSING CHECKS ==\n")
for g in json.load(open(os.path.join(CACHE, "media_guess.json"), encoding="utf-8")):
    o.write("  %s -> %s %s %s\n" % (g["test"], g["result"]["status"], g["result"].get("content_type"), (g["result"].get("snippet") or "")[:120].replace("\n", " ")))
    if g.get("url"):
        o.write("      %s\n" % g["url"][:200])

o.write("\n== SIBLING ROUTES (anonymous) ==\n")
for p in extras_paths():
    r = c(p)
    if not r:
        continue
    o.write("  %-3s %s\n       %s | %s\n" % (r["status"], p[:150], r["headers"].get("content-type"), strip_sig(r["body"][:260]).replace("\n", " ")))
    if r["headers"].get("location"):
        o.write("       Location: %s\n" % strip_sig(r["headers"]["location"])[:200])

o.write("\n== EDGE CASES ==\n")
base = {e: c(endpoint_path(e, FREE_PART, "en")) for e in ENDPOINTS}
ar = {e: c(endpoint_path(e, FREE_PART, "ar")) for e in ENDPOINTS}


def fingerprint(js):
    """language-identifying fingerprint of a 200 body (object keys / first text)"""
    if not isinstance(js, dict):
        return str(js)[:40]
    for k in ("briefingText",):
        if js.get(k):
            return js[k][:40].replace("\n", " ")
    for k in ("videoUrl", "concise"):
        if js.get(k):
            return url_key(js[k])
    if js.get("presented"):
        return url_key(js["presented"][0]["medium"])
    if js.get("questions"):
        return js["questions"][0]["question"][:40]
    for k in ("easy", "medium", "full"):
        if js.get(k):
            return js[k][0]["side1"][:40]
    return str(js)[:60]


for p in edge_paths():
    r = c(p)
    if not r:
        continue
    js = body_json(r)
    note = ""
    if r["status"] == 200:
        fp = fingerprint(js)
        which = "?"
        for e in ENDPOINTS:
            if base[e] and fingerprint(body_json(base[e])) == fp:
                which = "== English response"
            if ar[e] and fingerprint(body_json(ar[e])) == fp:
                which = "== Arabic response"
        note = "%s [%s]" % (fp[:50], which)
    else:
        note = r["body"][:90].replace("\n", " ")
    disp = p if len(p) < 90 else p[:60] + "...(%d chars)" % len(p)
    o.write("  %-3s %-62s %s\n" % (r["status"], disp, note))

o.write("\n== PAID GATE ==\n")
st = {}
bodies = {}
ctrl = {}
for e, p, l in gate_plan():
    r = c(endpoint_path(e, p, l))
    if not r:
        st["missing"] = st.get("missing", 0) + 1
        continue
    st[(e, r["status"])] = st.get((e, r["status"]), 0) + 1
    bodies[r["body"]] = bodies.get(r["body"], 0) + 1
    ctrl[r["headers"].get("cache-control")] = ctrl.get(r["headers"].get("cache-control"), 0) + 1
o.write("  status by endpoint: %s\n  distinct bodies: %s\n  cache-control: %s\n" % (st, bodies, ctrl))

o.write("\n== LIVE PART 15: counts per language ==\n")
for lang in LANGS:
    q = body_json(c(endpoint_path("quiz", FREE_PART, lang))) or {}
    f = body_json(c(endpoint_path("flashcards", FREE_PART, lang))) or {}
    s = body_json(c(endpoint_path("slides", FREE_PART, lang))) or {}
    g = body_json(c(endpoint_path("infographics", FREE_PART, lang))) or {}
    a = body_json(c(endpoint_path("assets", FREE_PART, lang))) or {}
    ct = body_json(c(endpoint_path("content", FREE_PART, lang))) or {}
    o.write("  %s quiz=%d cidx=%s fc=%d/%d/%d slides=%d/%d/%d infog=%s assets=%s content(brief/facts/guide/report)=%s/%s/%s/%s factLines=%d\n" % (
        lang, len(q.get("questions", [])), "".join(str(x.get("correctIndex")) for x in q.get("questions", [])),
        len(f.get("easy", [])), len(f.get("medium", [])), len(f.get("full", [])),
        len(s.get("presented", [])), len(s.get("detailed", [])), len(s.get("facts", [])),
        "".join(k[0] if g.get(k) else "-" for k in ("concise", "standard", "bentoGrid")),
        ",".join(k for k in ("videoUrl", "audioUrl", "mindmapUrl", "thumbnailUrl") if a.get(k)),
        len(ct.get("briefingText") or ""), len(ct.get("statementOfFactsText") or ""), len(ct.get("studyGuideText") or "") if ct.get("studyGuideText") else None,
        len(ct.get("reportText") or "") if ct.get("reportText") else None,
        len([x for x in (ct.get("statementOfFactsText") or "").split("\n") if x.strip()])))
pv = [c("/api/preview/part1"), c("/api/preview/part1?lang=ar"), c("/api/preview/part1?lang=bn"), c("/api/preview/part1?lang=fr")]
for r in pv:
    if r:
        js = body_json(r) or {}
        o.write("  preview: lang=%s title=%r subtitle=%r video=%s\n" % (js.get("lang"), js.get("title"), js.get("subtitle"), url_key(js.get("videoUrl") or "")))

o.write("\n== ENGLISH title vs lesson H1 (shift check) ==\n")
parts, _ = load_app_parts()
d = load_server_data("prod")
for n in range(1, 101):
    b = d["en"][n]["briefing"] or ""
    h1 = next((l[2:].strip() for l in b.split("\n") if l.startswith("# ")), b[:60])
    o.write("  %3d %-58s | %s\n" % (n, parts[n]["title"][:58], h1[:90]))
q_tot = sum(len(d["en"][n]["quiz"]["questions"]) for n in range(1, 101))
o.write("\nEnglish totals: %d quiz questions; flashcards easy/medium/full %s; questions per part min/max %s/%s\n" % (
    q_tot, [sum(len(d["en"][n]["flashcards"][k]) for n in range(1, 101)) for k in ("easy", "medium", "full")],
    min(len(d["en"][n]["quiz"]["questions"]) for n in range(1, 101)), max(len(d["en"][n]["quiz"]["questions"]) for n in range(1, 101))))
open(os.path.join(CACHE, "live_report.txt"), "w", encoding="utf-8").write(o.getvalue())
print(len(o.getvalue()))
