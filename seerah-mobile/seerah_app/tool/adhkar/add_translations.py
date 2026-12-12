"""Puts a translation of every Morning adhkar part, in the 14 non-Arabic app
languages, into tool/adhkar/morning_adhkar.json (part.translations).

* The supplications: written by hand in tr_part1.py / tr_part2.py.
* The four Quran passages: the published translations from api.alquran.cloud,
  one per language (see QURAN_EDITIONS), joined verse by verse.

Run from the app root:  python tool/adhkar/add_translations.py
Then:                   python tool/adhkar/make_dart_data.py
"""
import json
import os
import sys
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tr_part1 import T as T1  # noqa: E402
from tr_part2 import T as T2  # noqa: E402

ROOT = os.path.dirname(os.path.abspath(__file__))
SOURCE = os.path.join(ROOT, 'morning_adhkar.json')

LANGS = ['en', 'fr', 'id', 'ms', 'zh', 'ru', 'sw', 'es', 'de', 'tr',
         'hi', 'ur', 'bn', 'fa']

QURAN_EDITIONS = {
    'en': 'en.sahih', 'fr': 'fr.hamidullah', 'id': 'id.indonesian',
    'ms': 'ms.basmeih', 'zh': 'zh.jian', 'ru': 'ru.kuliev',
    'sw': 'sw.barwani', 'es': 'es.cortes', 'de': 'de.bubenheim',
    'tr': 'tr.diyanet', 'hi': 'hi.hindi', 'ur': 'ur.jalandhry',
    'bn': 'bn.bengali', 'fa': 'fa.makarem',
}

# part id -> (surah, first ayah, last ayah)
QURAN_PARTS = {
    'kursi': (2, 255, 255),
    'ikhlas': (112, 1, 4),
    'falaq': (113, 1, 5),
    'nas': (114, 1, 6),
}


def get(url):
    with urllib.request.urlopen(url, timeout=30) as r:
        return json.load(r)


def quran_translation(lang, surah, first, last):
    data = get('https://api.alquran.cloud/v1/surah/%d/%s'
               % (surah, QURAN_EDITIONS[lang]))['data']['ayahs']
    verses = [a['text'].strip() for a in data
              if first <= a['numberInSurah'] <= last]
    assert len(verses) == last - first + 1, (lang, surah)
    return ' '.join(verses)


def main():
    all_tr = dict(T1)
    all_tr.update(T2)
    with open(SOURCE, encoding='utf8') as f:
        data = json.load(f)
    for item in data['items']:
        for part in item['parts']:
            pid = part['id']
            if part.get('quran'):
                surah, first, last = QURAN_PARTS[pid]
                tr = {lang: quran_translation(lang, surah, first, last)
                      for lang in LANGS}
            else:
                values = all_tr[pid]
                assert len(values) == len(LANGS), (pid, len(values))
                tr = dict(zip(LANGS, values))
            part['translations'] = tr
            print('ok', pid, sum(len(v) for v in tr.values()), 'chars')
    with open(SOURCE, 'w', encoding='utf8', newline='\n') as f:
        f.write(json.dumps(data, ensure_ascii=False, indent=2) + '\n')


if __name__ == '__main__':
    main()
