"""Live anonymous crawl of the production API (read-only, GET only).

Stages (each one is cached to disk, re-runs do not re-fetch):
  free   : part 15 x 15 langs x 6 endpoints (what a guest can load)
  gate   : paid parts must be refused without a session
           - 6 endpoints x 99 paid parts x GATE_FULL_LANGS
           - content endpoint x 99 paid parts x every other language
  edge   : odd part numbers / odd lang values on every endpoint
  extras : sibling routes that could leak (signed-url, r2 proxy, thumbnails, preview, debug)
  media  : ranged GET (1 byte) of every media URL returned for part 15

Usage: python crawl_live.py [stage ...]     (default: all stages)
Politeness: <= 4 concurrent, 0.15 s delay per request, polite retry, aborts if
the server starts answering 429/5xx broadly.
"""
import json
import os
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import quote

import requests

from common import (API_CACHE, CACHE, ENDPOINTS, FREE_PART, LANGS, PARTS, QA, ServerUnhealthy, UA, body_json,
                    endpoint_path, get, url_key)

GATE_FULL_LANGS = ["en", "ar", "fr", "ur", "bn"]
LOG = os.path.join(CACHE, "crawl.log")


def log(msg):
    line = "%s %s" % (time.strftime("%H:%M:%S"), msg)
    with open(LOG, "a", encoding="utf-8") as f:
        f.write(line + "\n")
    print(line.encode("ascii", "replace").decode("ascii"), flush=True)


def run_many(paths, label, **kw):
    done = [0]
    stats = {}

    def one(p):
        r = get(p, **kw)
        stats[r["status"]] = stats.get(r["status"], 0) + 1
        done[0] += 1
        if done[0] % 250 == 0:
            log("  %s: %d/%d %s" % (label, done[0], len(paths), stats))
        return r

    with ThreadPoolExecutor(max_workers=4) as ex:
        res = list(ex.map(one, paths))
    log("%s: %d requests, status counts %s" % (label, len(paths), stats))
    return res


def stage_free():
    paths = [endpoint_path(e, FREE_PART, l) for l in LANGS for e in ENDPOINTS]
    run_many(paths, "free part 15")


def gate_plan():
    plan = []
    for part in PARTS:
        if part == FREE_PART:
            continue
        for lang in LANGS:
            eps = ENDPOINTS if lang in GATE_FULL_LANGS else ["content"]
            for e in eps:
                plan.append((e, part, lang))
    return plan


def stage_gate():
    plan = gate_plan()
    run_many([endpoint_path(e, p, l) for e, p, l in plan], "paid gate")


NUM_EDGE = ["0", "101", "-1", "abc", "15abc", "16abc", "1.5", "15.9", "015", "%2015", "1e2", "99999999999999999999",
            "0x0f", "15%00"]
ID_EDGE = ["part-0", "part-101", "part-abc", "15", "part-015", "PART-15", "part-15abc", "part-15%20", "part--15",
           "part-16abc", "part-1.5"]
LANG_EDGE = ["xx", "EN", "AR", "Fr", "en-US", "", "ar,en", "zh-CN", "zh_CN", "he", "%D8%B9%D8%B1%D8%A8%D9%8A",
             "ar%20", "x" * 300]


def edge_paths():
    paths = []
    for v in NUM_EDGE:
        paths += ["/api/part/%s/content" % v, "/api/part/%s/assets" % v, "/api/infographics/%s" % v]
    for v in ID_EDGE:
        paths += ["/api/slides/%s" % v, "/api/flashcards/%s" % v, "/api/quiz/%s" % v]
    for v in LANG_EDGE:
        for e in ENDPOINTS:
            base = endpoint_path(e, FREE_PART, "en")
            paths.append(base + "?lang=" + v)
    # duplicated lang param, both orders
    for e in ENDPOINTS:
        base = endpoint_path(e, FREE_PART, "en")
        paths.append(base + "?lang=ar&lang=en")
        paths.append(base + "?lang=en&lang=ar")
    # odd lang on a paid part must still be refused
    for v in ["xx", "EN", ""]:
        for e in ENDPOINTS:
            paths.append(endpoint_path(e, 16, "en") + "?lang=" + v)
    return paths


def stage_edge():
    run_many(edge_paths(), "edge cases")


def extras_paths():
    k16 = quote("videos/Part 16.mp4")
    k15 = quote("videos/Part 15.mp4")
    ar16 = quote("arabic/videos/016_Part 16_with_title.mp4")
    sl16 = quote("slides-presented/Part 16/Part_16_Slide_001_watermarked.png")
    trick = quote("videos/Part 15/../Part 16.mp4")
    trick2 = quote("videos/Part 15 Part 16.mp4")
    return [
        "/api/access/check",
        "/api/mobile-progress/get",
        "/api/preview/part1",
        "/api/preview/part1?lang=ar",
        "/api/preview/part1?lang=bn",
        "/api/preview/part1?lang=fr",
        "/api/thumbnails/15",
        "/api/thumbnails/16",
        "/api/thumbnails/1",
        "/api/part/16/warm",
        "/api/assets/signed-url?key=%s&partNumber=16" % k16,
        "/api/assets/signed-url?key=%s&partNumber=15" % k16,
        "/api/assets/signed-url?key=%s&partNumber=15" % k15,
        "/api/assets/signed-url?key=%s&partNumber=16" % ar16,
        "/api/assets/signed-url?key=%s&partNumber=16" % sl16,
        "/api/assets/signed-url?key=%s&partNumber=15" % trick,
        "/api/assets/signed-url?key=%s&partNumber=15" % trick2,
        "/api/r2/asset?key=%s" % k16,
        "/api/r2/asset?key=%s" % ar16,
        "/api/r2/asset?key=%s" % trick,
        "/api/r2/asset?key=%s" % trick2,
        "/api/media/video/16",
        "/api/media/audio/16",
        "/api/media/image?p=%s" % quote("mindmaps/Part 16 - Mindmap.png"),
        "/api/debug/part-content?partNumber=16",
        "/api/stress-test/all-parts?start=16&end=16",
        "/api/health",
    ]


def stage_extras():
    run_many(extras_paths(), "extras")


# ── media probes ──────────────────────────────────────────────────────────────

PROBE_FILE = os.path.join(CACHE, "media_probes.json")


def collect_media(max_age_s):
    """All media URLs the API returns for the free part, per language."""
    items = []  # (lang, kind, url)
    for lang in LANGS:
        a = body_json(get(endpoint_path("assets", FREE_PART, lang), max_age_s=max_age_s)) or {}
        for k in ("videoUrl", "audioUrl", "mindmapUrl", "thumbnailUrl"):
            if a.get(k):
                items.append((lang, k, a[k]))
        s = body_json(get(endpoint_path("slides", FREE_PART, lang), max_age_s=max_age_s)) or {}
        for deck in ("presented", "detailed", "facts"):
            for i, sl in enumerate(s.get(deck) or []):
                items.append((lang, "slide:%s:%03d:medium" % (deck, i + 1), sl.get("medium")))
                if sl.get("thumb") != sl.get("medium"):
                    items.append((lang, "slide:%s:%03d:thumb" % (deck, i + 1), sl.get("thumb")))
        g = body_json(get(endpoint_path("infographics", FREE_PART, lang), max_age_s=max_age_s)) or {}
        for k in ("concise", "standard", "bentoGrid"):
            if g.get(k):
                items.append((lang, "infographic:" + k, g[k]))
    return [(l, k, u) for l, k, u in items if u]


def probe(url, method="GET"):
    """1-byte ranged GET (or HEAD) straight to the storage host. Never downloads a file."""
    try:
        if method == "HEAD":
            r = requests.head(url, timeout=40, headers={"User-Agent": UA})
        else:
            r = requests.get(url, timeout=40, stream=True, headers={"User-Agent": UA, "Range": "bytes=0-0"})
        cr = r.headers.get("Content-Range", "")
        size = int(cr.split("/")[-1]) if "/" in cr and cr.split("/")[-1].isdigit() else None
        out = {"status": r.status_code, "content_type": r.headers.get("Content-Type"), "size": size,
               "snippet": "" if r.status_code in (200, 206) else r.text[:200] if method == "GET" else ""}
        r.close()
        return out
    except requests.RequestException as e:
        return {"status": 0, "content_type": None, "size": None, "snippet": repr(e)[:200]}


def stage_media():
    probes = {}
    if os.path.exists(PROBE_FILE):
        probes = json.load(open(PROBE_FILE, encoding="utf-8"))
    items = collect_media(max_age_s=None)
    todo = [(l, k, u) for l, k, u in items if "%s|%s" % (l, url_key(u)) not in probes]
    if todo:
        # signed URLs live 2-4 h; refresh the API responses if our cached copy is old
        items = collect_media(max_age_s=75 * 60)
        todo = [(l, k, u) for l, k, u in items if "%s|%s" % (l, url_key(u)) not in probes]
    log("media: %d urls listed, %d to probe" % (len(items), len(todo)))

    def one(it):
        l, k, u = it
        time.sleep(0.05)
        res = probe(u)
        res.update({"lang": l, "kind": k, "key": url_key(u)})
        return res

    with ThreadPoolExecutor(max_workers=4) as ex:
        for res in ex.map(one, todo):
            probes["%s|%s" % (res["lang"], res["key"])] = res
    # record kind listing for every language even when probe came from cache
    listing = {}
    for l, k, u in items:
        listing.setdefault(l, []).append({"kind": k, "key": url_key(u)})
    json.dump(probes, open(PROBE_FILE, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    json.dump(listing, open(os.path.join(CACHE, "media_listing.json"), "w", encoding="utf-8"), ensure_ascii=False,
              indent=1)

    # URL-pattern / guessing checks. HEAD only for anything that names a paid part.
    guess_file = os.path.join(CACHE, "media_guess.json")
    if not os.path.exists(guess_file):
        guess = []
        fresh = body_json(get(endpoint_path("assets", FREE_PART, "en"), max_age_s=60 * 60)) or {}
        v = fresh.get("videoUrl")
        if v:
            unsigned15 = v.split("?")[0]
            guess.append({"test": "free part URL, signed, ranged GET (control)", "result": probe(v)})
            guess.append({"test": "free part URL with query string removed (unsigned), HEAD", "url": unsigned15,
                          "result": probe(unsigned15, "HEAD")})
            guess.append({"test": "free part URL with query string removed (unsigned), ranged GET",
                          "url": unsigned15, "result": probe(unsigned15)})
            guess.append({"test": "free part signed URL, HEAD (control: signature is bound to GET)",
                          "result": probe(v, "HEAD")})
            swapped = v.replace("Part%2015", "Part%2016")
            guess.append({"test": "part 15 signature re-used on the Part 16 key, HEAD only",
                          "url": swapped.split("?")[0] + "?<part-15 signature>", "result": probe(swapped, "HEAD")})
            unsigned16 = unsigned15.replace("Part%2015", "Part%2016")
            guess.append({"test": "guessed Part 16 key, unsigned, HEAD only", "url": unsigned16,
                          "result": probe(unsigned16, "HEAD")})
        json.dump(guess, open(guess_file, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    statuses = {}
    for p in probes.values():
        statuses[p["status"]] = statuses.get(p["status"], 0) + 1
    log("media probes status counts: %s" % statuses)


STAGES = {"free": stage_free, "gate": stage_gate, "edge": stage_edge, "extras": stage_extras, "media": stage_media}

if __name__ == "__main__":
    os.makedirs(API_CACHE, exist_ok=True)
    wanted = sys.argv[1:] or ["free", "media", "extras", "edge", "gate"]
    try:
        for s in wanted:
            log("=== stage %s ===" % s)
            STAGES[s]()
        log("ALL DONE")
    except ServerUnhealthy as e:
        log("ABORTED: %s" % e)
        sys.exit(2)
