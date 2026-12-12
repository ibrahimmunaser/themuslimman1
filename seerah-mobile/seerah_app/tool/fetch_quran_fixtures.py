"""Downloads the real AlQuran Cloud responses the Quran tests read.

Writes test/fixtures/quran_cache/ with the same file names QuranApiService
uses for its on-disk cache, so the tests exercise the real parsing code.
It also checks every edition the app asks for: HTTP 200, the same number of
verses as the Arabic, no empty translation, and the expected script.

Run from the app folder:  python tool/fetch_quran_fixtures.py
"""
import json
import os
import re
import sys
import urllib.request

BASE = "https://api.alquran.cloud/v1"
# Must match QuranApiService._editions and _translitEdition.
EDITIONS = {
    "en": "en.sahih", "ar": "ar.muyassar", "fr": "fr.hamidullah",
    "es": "es.cortes", "de": "de.aburida", "tr": "tr.diyanet",
    "ur": "ur.jalandhry", "id": "id.indonesian", "ms": "ms.basmeih",
    "hi": "hi.hindi", "bn": "bn.bengali", "fa": "fa.makarem",
    "ru": "ru.kuliev", "zh": "zh.jian", "sw": "sw.barwani",
}
TRANSLIT = {"ru": "ru.transliteration", "tr": "tr.transliteration"}
NO_TRANSLIT = {"ar", "ur", "fa", "zh"}
SURAHS = [1, 2, 112, 113, 114]
SCRIPT = {
    "ar": r"[\u0600-\u06FF]", "ur": r"[\u0600-\u06FF]", "fa": r"[\u0600-\u06FF]",
    "hi": r"[\u0900-\u097F]", "bn": r"[\u0980-\u09FF]", "ru": r"[\u0400-\u04FF]",
    "zh": r"[\u4E00-\u9FFF]",
}

out = os.path.join("test", "fixtures", "quran_cache")
os.makedirs(out, exist_ok=True)


def get(url):
    with urllib.request.urlopen(url, timeout=30) as r:
        status = r.status
        body = json.loads(r.read().decode("utf-8"))
    return status, body


problems = []
status, surahs = get(f"{BASE}/surah")
assert status == 200 and len(surahs["data"]) == 114
with open(os.path.join(out, "surah_list.json"), "w", encoding="utf-8") as f:
    json.dump(surahs["data"], f, ensure_ascii=False)

status, meta = get(f"{BASE}/meta")
refs = meta["data"]["juzs"]["references"]
if len(refs) != 30:
    problems.append(f"juz references: {len(refs)}")
with open(os.path.join(out, "juz_list.json"), "w", encoding="utf-8") as f:
    json.dump(refs, f, ensure_ascii=False)

for lang, edition in EDITIONS.items():
    translit = TRANSLIT.get(lang)
    if lang not in NO_TRANSLIT and translit is None:
        translit = "en.transliteration"
    for n in SURAHS:
        url = f"{BASE}/surah/{n}/editions/quran-uthmani,{edition}"
        if translit:
            url += f",{translit}"
        try:
            status, body = get(url)
        except Exception as e:  # noqa: BLE001
            problems.append(f"{lang} surah {n}: request failed {e}")
            continue
        if status != 200 or body.get("code") != 200:
            problems.append(f"{lang} surah {n}: status {status}")
            continue
        eds = body["data"]
        counts = {len(e["ayahs"]) for e in eds}
        if len(counts) != 1:
            problems.append(f"{lang} surah {n}: verse counts differ {counts}")
        empty = [a["numberInSurah"] for a in eds[1]["ayahs"] if not a["text"].strip()]
        if empty:
            problems.append(f"{lang} surah {n}: empty translation verses {empty}")
        pat = SCRIPT.get(lang)
        if pat and not all(re.search(pat, a["text"]) for a in eds[1]["ayahs"]):
            problems.append(f"{lang} surah {n}: translation not in expected script")
        name = f"surah_{n}.json" if lang == "en" else f"surah_{n}_{lang}_v3.json"
        with open(os.path.join(out, name), "w", encoding="utf-8") as f:
            json.dump(body, f, ensure_ascii=False)
    print("ok", lang, edition, translit or "-")

print("PROBLEMS:" if problems else "no problems")
for p in problems:
    print(" ", p)
sys.exit(1 if problems else 0)
