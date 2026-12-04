"""Shared constants + a polite, disk-cached, anonymous HTTP GET helper.

Read-only QA tooling. Never sends cookies or credentials, never POSTs.
"""
import hashlib
import json
import os
import threading
import time
from collections import deque

import requests

ROOT = r"C:\Users\abe\Documents\Websites\Seerah"
APP = os.path.join(ROOT, "seerah-mobile", "seerah_app")
QA = os.path.join(ROOT, "qa-crawl", "parts")
CACHE = os.path.join(QA, "cache")
LOCAL = os.path.join(CACHE, "local")
API_CACHE = os.path.join(CACHE, "api")
BASE = "https://themuslimman.com"

LANGS = ["en", "ar", "fr", "id", "ms", "zh", "ru", "sw", "es", "de", "tr", "hi", "ur", "bn", "fa"]
PACK_LANGS = ["id", "ms", "zh", "ru", "sw", "es", "de", "tr", "hi", "ur", "bn", "fa"]
FREE_PART = 15
PARTS = list(range(1, 101))
ENDPOINTS = ["content", "assets", "slides", "flashcards", "quiz", "infographics"]

UA = "TMM-QA-parts-crawl/1.0 (read-only QA; anonymous GET only)"
MAX_CONCURRENCY = 4
DELAY_S = 0.15

_sem = threading.Semaphore(MAX_CONCURRENCY)
_recent = deque(maxlen=60)
_recent_lock = threading.Lock()
_tls = threading.local()


class ServerUnhealthy(RuntimeError):
    pass


def lang_q(lang):
    """Mirror of the app's courseLangQuery(): English sends no param."""
    return "" if lang == "en" else "?lang=" + lang


def endpoint_path(endpoint, part, lang):
    q = lang_q(lang)
    if endpoint == "content":
        return "/api/part/%s/content%s" % (part, q)
    if endpoint == "assets":
        return "/api/part/%s/assets%s" % (part, q)
    if endpoint == "infographics":
        return "/api/infographics/%s%s" % (part, q)
    if endpoint in ("slides", "flashcards", "quiz"):
        return "/api/%s/part-%s%s" % (endpoint, part, q)
    raise ValueError(endpoint)


def _session():
    s = getattr(_tls, "s", None)
    if s is None:
        s = requests.Session()
        s.headers.update({"User-Agent": UA, "Accept": "application/json"})
        _tls.s = s
    return s


def _note(status):
    with _recent_lock:
        _recent.append(status)
        bad = sum(1 for x in _recent if x == 429 or x >= 500 or x == 0)
        if len(_recent) >= 30 and bad >= 15:
            raise ServerUnhealthy(
                "%d of the last %d live responses were 429/5xx/network errors - stopping" % (bad, len(_recent))
            )


def cache_file(path):
    h = hashlib.sha1(path.encode("utf-8")).hexdigest()[:16]
    safe = "".join(c if c.isalnum() or c in "-_." else "_" for c in path)[:90]
    return os.path.join(API_CACHE, safe + "__" + h + ".json")


def get(path, max_age_s=None, allow_redirects=False, extra_headers=None):
    """Anonymous GET against production with on-disk cache.

    Returns dict: {path, status, headers, body, fetched_at, cached}
    status 0 == network failure after retries.
    """
    os.makedirs(API_CACHE, exist_ok=True)
    fp = cache_file(path)
    if os.path.exists(fp):
        with open(fp, encoding="utf-8") as f:
            rec = json.load(f)
        if max_age_s is None or time.time() - rec["fetched_at"] < max_age_s:
            rec["cached"] = True
            return rec
    rec = None
    for attempt in range(4):
        with _sem:
            time.sleep(DELAY_S)
            try:
                r = _session().get(
                    BASE + path, timeout=45, allow_redirects=allow_redirects, headers=extra_headers or {}
                )
                status = r.status_code
                body = r.text
                headers = {k.lower(): v for k, v in r.headers.items()}
            except requests.RequestException as e:
                status, body, headers = 0, "NETWORK ERROR: %r" % (e,), {}
        if status == 429 or status >= 500 or status == 0:
            _note(status)
            wait = 2.0 * (attempt + 1)
            ra = headers.get("retry-after")
            if ra and ra.isdigit():
                wait = min(60, max(wait, int(ra)))
            if attempt < 3:
                time.sleep(wait)
                continue
        else:
            _note(status)
        rec = {
            "path": path,
            "status": status,
            "headers": {
                k: headers[k]
                for k in ("content-type", "cache-control", "location", "retry-after", "x-vercel-cache", "vary")
                if k in headers
            },
            "body": body,
            "fetched_at": time.time(),
        }
        break
    if rec is None:
        rec = {"path": path, "status": status, "headers": {}, "body": body, "fetched_at": time.time()}
    with open(fp, "w", encoding="utf-8") as f:
        json.dump(rec, f, ensure_ascii=False)
    rec["cached"] = False
    return rec


def body_json(rec):
    try:
        return json.loads(rec["body"])
    except Exception:
        return None


def url_key(url):
    """Object key of a signed R2 URL (path without bucket host / query)."""
    from urllib.parse import urlsplit, unquote

    p = urlsplit(url)
    return unquote(p.path).lstrip("/")
