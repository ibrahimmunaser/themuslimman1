"""One-off fetch of Al-Baqarah 2:285-286 (Uthmani + the 14 app-language
translations) for the Evening adhkar's new "last two verses" item. Prints
JSON to stdout; evening_adhkar_build.py consumes it.
"""
import json
import urllib.request

QURAN_EDITIONS = {
    'en': 'en.sahih', 'fr': 'fr.hamidullah', 'id': 'id.indonesian',
    'ms': 'ms.basmeih', 'zh': 'zh.jian', 'ru': 'ru.kuliev',
    'sw': 'sw.barwani', 'es': 'es.cortes', 'de': 'de.bubenheim',
    'tr': 'tr.diyanet', 'hi': 'hi.hindi', 'ur': 'ur.jalandhry',
    'bn': 'bn.bengali', 'fa': 'fa.makarem',
}
LANGS = list(QURAN_EDITIONS)


def get(url):
    with urllib.request.urlopen(url, timeout=30) as r:
        return json.load(r)


def main():
    out = {'verses': [], 'translations': {}}
    for ayah in (285, 286):
        a = get('https://api.alquran.cloud/v1/ayah/2:%d/quran-uthmani' % ayah)['data']
        out['verses'].append({
            'number': a['numberInSurah'],
            'globalNumber': a['number'],
            'arabic': a['text'],
        })
    for lang, edition in QURAN_EDITIONS.items():
        data = get('https://api.alquran.cloud/v1/surah/2/%s' % edition)['data']['ayahs']
        verses = [a['text'].strip() for a in data if a['numberInSurah'] in (285, 286)]
        assert len(verses) == 2, (lang, len(verses))
        out['translations'][lang] = ' '.join(verses)
    print(json.dumps(out, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    main()
