"""Writes tool/adhkar/evening_adhkar.json by combining:

* 13 items reused verbatim (same Arabic, same translations, same audio) from
  tool/adhkar/morning_adhkar.json, since the evening wording for these is
  identical to the morning wording.
* 4 new non-Quran items, whose Arabic the user supplied and whose
  translations are in evening_tr_new.py.
* 1 new Quran item (the last two verses of Al-Baqarah, 2:285-286), from
  tool/adhkar/baqarah_285_286.json (fetched by fetch_baqarah_285_286.py).

Run from the app root: python tool/adhkar/build_evening_json.py
Then:                  python tool/adhkar/add_translations.py  (not needed;
                        translations are already filled in here)
                        python tool/adhkar/make_dart_data.py --source
                          evening_adhkar.json --target evening_adhkar.dart
                          --const-name kEveningAdhkar
                          --import-classes-from morning_adhkar.dart
"""
import copy
import json
import os
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ROOT)
from evening_tr_new import T as NEW_T, LANGS  # noqa: E402

MORNING = os.path.join(ROOT, 'morning_adhkar.json')
BAQARAH = os.path.join(ROOT, 'baqarah_285_286.json')
TARGET = os.path.join(ROOT, 'evening_adhkar.json')

# Items reused verbatim from morning_adhkar.json (same id, same Arabic,
# same translations -> same audio, zero regeneration cost).
REUSE_IDS = [
    'kursi', 'quls', 'sayyid_istighfar', 'pardon_wellbeing', 'abu_bakr',
    'ya_hayyu', 'bismillah_protection', 'radhitu', 'afini', 'kufr_faqr',
    'tahlil', 'tasbih_hamd',
]

NEW_ITEMS = [
    {
        'id': 'bika_amsayna',
        'title': 'By You we enter the evening',
        'parts': [{
            'id': 'bika_amsayna',
            'count': 1,
            'arabic': 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ '
                      'نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.',
        }],
    },
    {
        'id': 'amsayna_mulk',
        'title': 'We have entered the evening',
        'parts': [{
            'id': 'amsayna_mulk',
            'count': 1,
            'arabic': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ '
                      'لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ '
                      'لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ '
                      'شَيْءٍ قَدِيرٌ. رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ '
                      'اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ '
                      'شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا. '
                      'رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، '
                      'رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ '
                      'فِي الْقَبْرِ.',
        }],
    },
    {
        'id': 'kalimat_tammat',
        'title': "Refuge in Allah's perfect words",
        'parts': [{
            'id': 'kalimat_tammat',
            'count': 3,
            'arabic': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا '
                      'خَلَقَ.',
        }],
    },
    {
        'id': 'amsaytu_uthni',
        'title': 'Evening praise and testimony',
        'parts': [{
            'id': 'amsaytu_uthni',
            'count': 3,
            'arabic': 'أَمْسَيْتُ أُثْنِي عَلَيْكَ حَمْدًا، وَأَشْهَدُ أَنْ لَا '
                      'إِلَهَ إِلَّا اللَّهُ.',
        }],
    },
]


def main():
    with open(MORNING, encoding='utf8') as f:
        morning = json.load(f)
    by_id = {item['id']: item for item in morning['items']}

    items = []
    for pid in REUSE_IDS:
        items.append(copy.deepcopy(by_id[pid]))

    for item in NEW_ITEMS:
        values = NEW_T[item['parts'][0]['id']]
        assert len(values) == len(LANGS), item['id']
        item['parts'][0]['translations'] = dict(zip(LANGS, values))
        items.append(item)

    # before_sunrise -> before_sunset: same 4 parts (ids unchanged, so the
    # audio and translations for subhanallah/alhamdulillah/allahu_akbar/
    # la_ilaha_wahdahu carry over), new container id/title.
    before = copy.deepcopy(by_id['before_sunrise'])
    before['id'] = 'before_sunset'
    before['title'] = 'Four forms of dhikr before sunset'
    items.append(before)

    # New Quran item: the last two verses of Al-Baqarah.
    with open(BAQARAH, encoding='utf-8-sig') as f:
        baq = json.load(f)
    verses = baq['verses']
    items.append({
        'id': 'baqarah_last_two',
        'title': 'The last two verses of Al-Baqarah',
        'parts': [{
            'id': 'baqarah_last_two',
            'count': 1,
            'arabic': ' '.join(v['arabic'] for v in verses),
            'quran': True,
            'quranVerses': [
                {
                    'number': v['number'],
                    'globalNumber': v['globalNumber'],
                    'arabic': v['arabic'],
                }
                for v in verses
            ],
            'translations': baq['translations'],
        }],
    })

    data = {'items': items}
    with open(TARGET, 'w', encoding='utf8', newline='\n') as f:
        f.write(json.dumps(data, ensure_ascii=False, indent=2) + '\n')
    print('wrote', TARGET, 'with', len(items), 'items')


if __name__ == '__main__':
    main()
