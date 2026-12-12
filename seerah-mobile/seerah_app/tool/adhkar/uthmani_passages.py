"""Puts the official Uthmani text, with per-verse global ayah numbers, into
the four Quran passages, so the Morning adhkar screen can stream their audio
from the same CDN the Quran section uses and draw them the same way: one
card per verse, a numbered badge, no inline ayah-end sign.

Source:    quran-uthmani edition from https://alquran.cloud/api, the same
           one used by lib/features/salah/services/quran_api_service.dart.
Writes:    tool/adhkar/morning_adhkar.json
             part.arabic         - the whole passage, with marks, for data
                                    completeness (not what is drawn)
             part.quranBismillah - separate bismillah line, surahs only
             part.quranVerses    - [{number, globalNumber, arabic}, ...]
"""
import json
import os
import urllib.request

ROOT = os.path.dirname(os.path.abspath(__file__))
SOURCE = os.path.join(ROOT, 'morning_adhkar.json')
DIGITS = '٠١٢٣٤٥٦٧٨٩'


def get(url):
    with urllib.request.urlopen(url, timeout=30) as response:
        return json.load(response)


def ayah_mark(number):
    return '\u06dd' + ''.join(DIGITS[int(d)] for d in str(number))


def split_bismillah(text):
    # Every surah here opens its first verse with "Qul" right after the
    # basmala, so that word marks the split (robust to the alef-wasla glyph
    # variants that otherwise make an exact basmala string hard to match).
    mark = ' قُلْ'
    at = text.find(mark)
    if at < 0:
        raise SystemExit('bismillah not found in: ' + text)
    return text[:at].strip(), text[at:].strip()


def kursi_passage():
    ayah = get('https://api.alquran.cloud/v1/ayah/2:255/quran-uthmani')['data']
    return {
        'arabic': ayah['text'],
        'quranVerses': [
            {'number': 1, 'globalNumber': ayah['number'], 'arabic': ayah['text']}
        ],
    }


def surah_passage(number):
    ayahs = get(
        'https://api.alquran.cloud/v1/surah/%d/quran-uthmani' % number
    )['data']['ayahs']
    bismillah, first = split_bismillah(ayahs[0]['text'])
    verses = [
        {
            'number': ayahs[0]['numberInSurah'],
            'globalNumber': ayahs[0]['number'],
            'arabic': first,
        }
    ]
    for ayah in ayahs[1:]:
        verses.append(
            {
                'number': ayah['numberInSurah'],
                'globalNumber': ayah['number'],
                'arabic': ayah['text'],
            }
        )
    marked = [first + ' ' + ayah_mark(verses[0]['number'])]
    marked += [
        ayah['text'] + ' ' + ayah_mark(ayah['numberInSurah'])
        for ayah in ayahs[1:]
    ]
    return {
        'arabic': bismillah + '\n' + ' '.join(marked),
        'quranBismillah': bismillah,
        'quranVerses': verses,
    }


def main():
    passages = {
        'kursi': kursi_passage(),
        'ikhlas': surah_passage(112),
        'falaq': surah_passage(113),
        'nas': surah_passage(114),
    }
    with open(SOURCE, encoding='utf8') as handle:
        data = json.load(handle)
    for item in data['items']:
        for part in item['parts']:
            if part['id'] in passages:
                passage = passages[part['id']]
                part['arabic'] = passage['arabic']
                part['quran'] = True
                part['quranVerses'] = passage['quranVerses']
                if 'quranBismillah' in passage:
                    part['quranBismillah'] = passage['quranBismillah']
                elif 'quranBismillah' in part:
                    del part['quranBismillah']
    with open(SOURCE, 'w', encoding='utf8', newline='\n') as handle:
        handle.write(json.dumps(data, ensure_ascii=False, indent=2) + '\n')

    for part_id, passage in passages.items():
        print('---', part_id)
        print(passage['arabic'])
        for v in passage['quranVerses']:
            print(' ', v['number'], v['globalNumber'], v['arabic'])


if __name__ == '__main__':
    main()
