# -*- coding: utf-8 -*-
"""Step 6: compact side-by-side dump of the most visible strings for the manual wording review.
Writes work/review_app.txt, work/review_salah.txt, work/review_quran.txt
"""
import io, json, os
from dartlit import OUT, LANGS
from units import build

us = build()
usage = json.load(io.open(os.path.join(OUT, 'work', 'usage.json'), encoding='utf-8'))
VIS = ('app_shell.dart', 'login_screen.dart', 'signup_screen.dart', 'pricing_screen.dart', 'welcome_screen.dart', 'intro_screen.dart',
       'ui_kit.dart', 'dashboard_screen.dart', 'seerah_hub_screen.dart', 'profile_screen.dart', 'part_screen.dart', 'change_password_screen.dart',
       'dua_library_home_screen.dart', 'dua_entry_detail_screen.dart', 'landing_screen.dart', 'quiz_tab.dart', 'course_screen.dart')


def line(u):
    return '%s: %s' % (u['key'].replace('\n', '\\n'), ' ‖ '.join('%s=%s' % (l, (u['values'].get(l) or '∅').replace('\n', '\\n')) for l in LANGS if l in u['values']))


with io.open(os.path.join(OUT, 'work', 'review_app.txt'), 'w', encoding='utf-8') as f:
    n = 0
    for u in us:
        if u['source'] != 'app_strings':
            continue
        used = usage['used_app'].get(u['key'], [])
        files = set(x[1].split('/')[-1] for x in used)
        ind = [x for x in usage['indirect_app_keys'] if x['key'] == u['key']]
        if ind:
            files |= set(p.split('/')[-1] for p in ind[0]['files'])
        if not (files & set(VIS)):
            continue
        if len(u['en'] or '') > 46:
            continue
        f.write(line(u) + '\n')
        n += 1
    print('app', n)
with io.open(os.path.join(OUT, 'work', 'review_salah.txt'), 'w', encoding='utf-8') as f:
    n = 0
    for u in us:
        if u['source'] in ('salah._p', 'salah.notifPhrases', 'salah.templates') or (u['source'] in ('salah.morePhrases', 'salah.extraPhrases') and len(u['en']) <= 22):
            if len(u['en'] or '') > 44 and u['source'] != 'salah.notifPhrases':
                continue
            f.write(line(u) + '\n')
            n += 1
    print('salah', n)
with io.open(os.path.join(OUT, 'work', 'review_quran.txt'), 'w', encoding='utf-8') as f:
    n = 0
    for u in us:
        if u['source'] in ('quran_strings',) and len(u['en']) <= 40:
            f.write(line(u) + '\n')
            n += 1
        if u['source'] == 'dua_taxonomy' and n < 75:
            f.write(line(u) + '\n')
            n += 1
    print('quran', n)
