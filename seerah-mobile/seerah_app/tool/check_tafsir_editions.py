"""Checks that every native tafsir edition the app uses exists on the pinned
CDN commit, and how many verses fall under the app's 80-character floor
(those fall back to translated English). Samples a spread of verses."""
import json
import sys
import urllib.request

BASE = ('https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@'
        '311a038bf532fa84566ca1bb2cdbeb210da3d5ed/tafsir')
EDITIONS = {
    'ar': 'ar-tafsir-ibn-kathir', 'ur': 'ur-tafseer-ibn-e-kaseer',
    'ru': 'ru-tafsir-ibne-kahtir', 'tr': 'tr-tafsir-ibne-kathir',
    'bn': 'bn-tafseer-ibn-e-kaseer', 'fr': 'french-mokhtasar',
    'es': 'spanish-mokhtasar', 'fa': 'persian-mokhtasar',
    'id': 'indonesian-mokhtasar', 'hi': 'hindi-mokhtasar',
    'zh': 'chinese-mokhtasar', 'en': 'en-tafisr-ibn-kathir',
}
SAMPLE = [(1, 1), (1, 2), (1, 7), (2, 255), (2, 286), (18, 10), (36, 1),
          (55, 13), (67, 1), (93, 1), (97, 1), (112, 1), (112, 4), (113, 1),
          (114, 1), (114, 6)]


def fetch(edition, s, v):
    try:
        with urllib.request.urlopen(f'{BASE}/{edition}/{s}/{v}.json', timeout=20) as r:
            return len(json.load(r).get('text', '').strip())
    except Exception as e:  # noqa: BLE001
        return f'ERR {type(e).__name__}'


for lang, ed in EDITIONS.items():
    out = [fetch(ed, s, v) for s, v in SAMPLE]
    short = [x for x in out if isinstance(x, int) and x <= 80]
    err = [x for x in out if not isinstance(x, int)]
    print(f'{lang} {ed}: ok={len(out) - len(err)}/{len(out)} '
          f'under80={len(short)} lens={out}')
    sys.stdout.flush()
