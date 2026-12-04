# -*- coding: utf-8 -*-
"""Builds the flat list of translation units from work/data.json.

unit = {source, key, line, en, kind, values:{lang: text|None}, origin:{lang: how the value is reached}}
`values` is what the app would actually show for that language (after the
documented fallback chain), `origin` says where it came from.
"""
import io
import json
import os

from dartlit import OUT, LANGS

ORDER14 = ['ar', 'fr', 'es', 'de', 'tr', 'ur', 'id', 'ms', 'hi', 'bn', 'fa', 'ru', 'zh', 'sw']
# keys whose call site wraps t() in translateSalah(): lib/features/shell/app_shell.dart:153-163
WRAPPED_BY_TRANSLATE_SALAH = {'navQuran', 'navSalah'}
MEANING = ['en', 'fr', 'id', 'ms', 'zh', 'ru', 'sw', 'es', 'de', 'tr', 'hi', 'ur', 'bn', 'fa']


def load():
    with io.open(os.path.join(OUT, 'work', 'data.json'), encoding='utf-8') as f:
        return json.load(f)


def resolve_app(data, key, lang):
    """Mirror of t() in lib/l10n/app_strings.dart (numerals not localized here).
    Returns (text, origin)."""
    entry = data['app_strings'].get(key)
    vals = entry['values'] if entry else {}
    en = vals.get('en')
    if lang == 'en':
        return (en if en is not None else key), ('hand' if en is not None else 'RAW-KEY')
    if lang == 'ar':
        if vals.get('ar') is not None:
            return vals['ar'], 'hand'
        return (en if en is not None else key), 'FALLBACK-EN'
    pack = data['packs'].get(lang, {'ui': {}, 'phrases': {}})
    hand = vals.get(lang)
    if hand is not None and hand != '' and hand != en:
        return hand, 'hand'
    ui = pack['ui'].get(key)
    if ui:
        return ui, ('pack.ui' if ui != en else 'pack.ui==EN')
    if en is not None:
        ph = pack['phrases'].get(en)
        if ph and ph != en:
            return ph, 'pack.phrase'
    if entry is None:
        return key, 'RAW-KEY'
    if hand is not None:
        return hand, 'hand==EN'
    return (en if en is not None else key), 'FALLBACK-EN'


def resolve_template(data, key, lang):
    """Mirror of tv()/_template(): no phrase-pack fallback."""
    entry = data['app_strings'].get(key)
    if entry is None:
        return key, 'RAW-KEY'
    vals = entry['values']
    en = vals.get('en')
    if lang in ('en', 'ar'):
        if vals.get(lang) is not None:
            return vals[lang], 'hand'
        return (en if en is not None else key), 'FALLBACK-EN'
    hand = vals.get(lang)
    if not (hand is not None and hand != '' and hand != en):
        ui = data['packs'].get(lang, {'ui': {}})['ui'].get(key)
        if ui:
            return ui, ('pack.ui' if ui != en else 'pack.ui==EN')
    if hand is not None:
        return hand, ('hand' if hand != en else 'hand==EN')
    return (en if en is not None else key), 'FALLBACK-EN'


def build(data=None):
    data = data or load()
    units = []

    # 1. app_strings
    for key, e in data['app_strings'].items():
        u = {'source': 'app_strings', 'file': 'lib/l10n/app_strings.dart', 'key': key, 'line': e['line'],
             'en': e['values'].get('en'), 'values': {}, 'origin': {}}
        for l in LANGS:
            v, o = resolve_app(data, key, l)
            if key in WRAPPED_BY_TRANSLATE_SALAH and o == 'FALLBACK-EN' and l in ORDER14:
                for t in data['salah_tables'].values():
                    if v in t['entries']:
                        v = t['entries'][v]['values'][ORDER14.index(l)]
                        o = 'salah-table(via translateSalah at call site)'
                        break
            u['values'][l] = v
            u['origin'][l] = o
        units.append(u)

    # 2. pack ui keys that no _kStrings entry owns
    all_ui = set()
    for l, p in data['packs'].items():
        all_ui |= set(p['ui'])
    for key in sorted(all_ui - set(data['app_strings'])):
        u = {'source': 'pack.ui-orphan', 'file': 'assets/i18n/<lang>.json#ui', 'key': key, 'line': 0, 'en': None, 'values': {}, 'origin': {}}
        for l in LANGS:
            v = data['packs'].get(l, {'ui': {}})['ui'].get(key)
            u['values'][l] = v
            u['origin'][l] = 'pack.ui' if v else 'ABSENT'
        units.append(u)

    # 3. phrase packs (keyed by English). en itself, ar handled by the callers (Arabic fields).
    all_ph = []
    seen = set()
    for l in sorted(data['packs']):
        for k in data['packs'][l]['phrases']:
            if k not in seen:
                seen.add(k)
                all_ph.append(k)
    for en in all_ph:
        u = {'source': 'pack.phrases', 'file': 'assets/i18n/<lang>.json#phrases', 'key': en, 'line': 0, 'en': en, 'values': {'en': en}, 'origin': {'en': 'hand'}}
        for l in LANGS:
            if l in ('en', 'ar'):
                continue
            v = data['packs'].get(l, {'phrases': {}})['phrases'].get(en)
            u['values'][l] = v if v else en
            u['origin'][l] = 'pack.phrase' if v and v != en else ('pack.phrase==EN' if v else 'FALLBACK-EN')
        units.append(u)

    # 4. salah phrase tables
    for name, t in data['salah_tables'].items():
        for en, e in t['entries'].items():
            u = {'source': 'salah.' + name, 'file': t['file'], 'key': en, 'line': e['line'], 'en': en, 'values': {'en': en}, 'origin': {'en': 'hand'}}
            for i, l in enumerate(ORDER14):
                v = e['values'][i] if i < len(e['values']) else None
                u['values'][l] = v
                u['origin'][l] = 'hand' if v not in (None, '') else 'ABSENT'
            units.append(u)

    # 5. templates
    TPL_EN = {
        'more._minWord': 'minutes', 'more._verWord': 'Version', 'more._guardedTpl': '{n} apps guarded',
        'more._selectedTpl': '{n} selected — quick pick still replaces the list',
        'more._snoozeTpl': 'We will remind you again in {n} minutes, in shaa Allah.',
        'more._duaForTpl': "Take a moment to make du'a for {p}.", 'more._duaCountTpl': 'On — {n} people',
        'more._enteredTpl': '{p} has entered', 'more._returnTpl': 'Return for {p}.', 'more._openTpl': '{p} time is still open.',
        'more._kWord': 'K', 'more._mWord': 'M', 'more._hWord': 'h', 'more._minShort': 'm',
        'more.used': '{n} — used when a prayer is set to adhan', 'more.tpl': '{n} min before {p}',
        'extra._batteryTpl': '{m} devices may silence scheduled reminders to save battery. Look for “Battery” or “Background activity” in this app’s system settings and remove restrictions.',
        'extra._permStatusTpl': 'Alarm permission: {s}', 'extra._egWord': 'e.g.',
        'extra._guardTpl': '{a} will stay closed until you answer or decline.', 'extra._noMatchTpl': 'No offline match for "{q}".',
    }
    for name, en in TPL_EN.items():
        lst = data['salah_templates'][name]
        f = 'lib/l10n/salah_phrases_%s.dart' % name.split('.')[0]
        u = {'source': 'salah.templates', 'file': f, 'key': name.split('.')[1], 'line': 0, 'en': en, 'values': {'en': en}, 'origin': {'en': 'hand'}}
        for i, l in enumerate(ORDER14):
            u['values'][l] = lst[i] if i < len(lst) else None
            u['origin'][l] = 'hand' if i < len(lst) else 'ABSENT'
        units.append(u)
    TPL_MAP_EN = {'base._inTpl': 'in {t}', 'base._didTpl': 'Did you complete {p}?', 'base._kmTpl': '{n} km to the Kaaba, Makkah',
                  'base._bearTpl': 'Qibla is {n}° {p} of true North'}
    for name, en in TPL_MAP_EN.items():
        m = data['salah_templates'][name]
        u = {'source': 'salah.templates', 'file': 'lib/l10n/salah_phrases.dart', 'key': name.split('.')[1], 'line': 0, 'en': en, 'values': {'en': en}, 'origin': {'en': 'hand'}}
        for l in ORDER14:
            u['values'][l] = m.get(l, en)
            u['origin'][l] = 'hand' if l in m else 'FALLBACK-EN'
        units.append(u)
    for pn, lst in data['salah_templates']['more._prayerNames'].items():
        u = {'source': 'salah.templates', 'file': 'lib/l10n/salah_phrases_more.dart', 'key': '_prayerNames.' + pn, 'line': 0, 'en': pn, 'values': {'en': pn}, 'origin': {'en': 'hand'}}
        for i, l in enumerate(ORDER14):
            u['values'][l] = lst[i]
            u['origin'][l] = 'hand'
        units.append(u)
    for sub, idxs, ens in (('_units', range(3), ['h', 'm', 's']), ('_ampm', range(2), ['AM', 'PM'])):
        m = data['salah_templates']['base.' + sub]
        for i in idxs:
            u = {'source': 'salah.templates', 'file': 'lib/l10n/salah_phrases.dart', 'key': '%s[%d]' % (sub, i), 'line': 0, 'en': ens[i], 'values': {'en': ens[i]}, 'origin': {'en': 'hand'}}
            for l in ORDER14:
                if l in m:
                    u['values'][l] = m[l][i]
                    u['origin'][l] = 'hand'
                else:
                    u['values'][l] = ens[i]
                    u['origin'][l] = 'FALLBACK-EN'
            units.append(u)
    m = data['salah_templates']['base._ah']
    u = {'source': 'salah.templates', 'file': 'lib/l10n/salah_phrases.dart', 'key': '_ah', 'line': 1705, 'en': 'AH', 'values': {'en': 'AH'}, 'origin': {'en': 'hand'}}
    for l in ORDER14:
        u['values'][l] = m.get(l, 'AH')
        u['origin'][l] = 'hand' if l in m else 'FALLBACK-EN'
    units.append(u)
    HIJRI = ['Muharram', 'Safar', "Rabi' al-Awwal", "Rabi' al-Thani", 'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', "Sha'aban", 'Ramadan', 'Shawwal', "Dhu al-Qa'da", 'Dhu al-Hijjah']
    m = data['salah_templates']['base._hijriOther']
    for i, en in enumerate(HIJRI):
        u = {'source': 'salah.templates', 'file': 'lib/l10n/salah_phrases.dart', 'key': '_hijriMonth[%d]' % i, 'line': 1538, 'en': en, 'values': {'en': en}, 'origin': {'en': 'hand'}}
        for l in ORDER14:
            if l in m:
                u['values'][l] = m[l][i]
                u['origin'][l] = 'hand'
            elif l in ('ar', 'ur', 'fa'):
                u['values'][l] = '(Arabic month name)'
                u['origin'][l] = 'hand'
            else:
                u['values'][l] = en
                u['origin'][l] = 'FALLBACK-EN'
        units.append(u)

    # 6. quran strings
    keys = data['quran']['keys']
    tr = data['quran']['tr']
    for i, k in enumerate(keys):
        en = tr['en'][i]
        u = {'source': 'quran_strings', 'file': 'lib/l10n/quran_strings.dart', 'key': k, 'line': 0, 'en': en, 'values': {}, 'origin': {}}
        for l in LANGS:
            lst = tr.get(l)
            if lst is None or i >= len(lst):
                u['values'][l] = en
                u['origin'][l] = 'FALLBACK-EN'
            else:
                u['values'][l] = lst[i]
                u['origin'][l] = 'hand'
        units.append(u)

    # 7. dua taxonomy
    titles = {n['id']: n['title'] for n in data['dua_taxonomy_nodes']}
    for nid in sorted(set(titles) | set(data['dua_taxonomy'])):
        e = data['dua_taxonomy'].get(nid)
        en = (e['values'].get('en') if e else None) or titles.get(nid)
        u = {'source': 'dua_taxonomy', 'file': 'lib/l10n/dua_taxonomy_strings.dart', 'key': nid, 'line': e['line'] if e else 0, 'en': en, 'values': {}, 'origin': {}}
        for l in LANGS:
            v = e['values'].get(l) if e else None
            if v is None:
                u['values'][l] = (e['values'].get('en') if e else None) or titles.get(nid)
                u['origin'][l] = 'FALLBACK-EN' if l != 'en' else 'hand'
            else:
                u['values'][l] = v
                u['origin'][l] = 'hand'
        u['node_title'] = titles.get(nid)
        units.append(u)

    # 8. composed dua wording (English lives in salah/models/dua.dart)
    FIELDS = ['bless', 'blessMore', 'protect', 'protectMore', 'accept', 'helpShort', 'helpLong']
    for f in FIELDS:
        u = {'source': 'dua_composed', 'file': 'lib/l10n/dua_composed_phrases.dart', 'key': f, 'line': 0, 'en': '(composed du\u2019a: %s)' % f, 'values': {'en': '(English source in salah/models/dua.dart)'}, 'origin': {'en': 'hand'}, 'no_en_compare': True}
        for i, l in enumerate(ORDER14):
            u['values'][l] = data['composed']['wording'][i].get(f)
            u['origin'][l] = 'hand' if data['composed']['wording'][i].get(f) else 'ABSENT'
        units.append(u)
    for rel, lst in data['composed']['relation'].items():
        u = {'source': 'dua_composed', 'file': 'lib/l10n/dua_composed_phrases.dart', 'key': '_relation.' + rel, 'line': 0, 'en': 'my ' + rel, 'values': {'en': 'my ' + rel}, 'origin': {'en': 'hand'}}
        for i, l in enumerate(ORDER14):
            u['values'][l] = lst[i] if i < len(lst) else None
            u['origin'][l] = 'hand' if i < len(lst) else 'ABSENT'
        units.append(u)

    # 9. dua library entries (meaning per language; UI falls back to English + "pending" badge)
    for e in data['dua_entries']:
        u = {'source': 'dua_entries', 'file': e['file'], 'key': e['id'], 'line': e['line'], 'en': e['texts'].get('en'), 'values': {}, 'origin': {}, 'title': e['title'], 'scripture': True}
        ver = set(e['verified'] or [])
        for l in LANGS:
            v = e['texts'].get(l)
            if v is not None and l in ver:
                u['values'][l] = v
                u['origin'][l] = 'hand'
            elif v is not None:
                u['values'][l] = v
                u['origin'][l] = 'PRESENT-UNVERIFIED(pending badge)'
            else:
                u['values'][l] = e['texts'].get('en')
                u['origin'][l] = 'FALLBACK-EN(pending badge)'
        units.append(u)

    # 10. facts
    fi = data['facts_i18n']

    def facts_unit(src, key, en, ar, fr):
        u = {'source': src, 'file': 'assets/facts', 'key': key, 'line': 0, 'en': en, 'values': {'en': en}, 'origin': {'en': 'hand'}}
        u['values']['ar'] = ar if ar else en
        u['origin']['ar'] = 'hand' if ar else 'FALLBACK-EN'
        u['values']['fr'] = fr if fr else en
        u['origin']['fr'] = 'hand' if fr else 'FALLBACK-EN'
        for l in LANGS:
            if l in ('en', 'ar', 'fr'):
                continue
            v = fi.get(l, {}).get(en)
            u['values'][l] = v if v is not None else en
            u['origin'][l] = 'hand' if v is not None else 'FALLBACK-EN'
        return u

    F = data['facts']
    for n, fields in (('facts', ['clean_fact', 'category']), ('miracles', ['fact', 'type']), ('prophecies', ['fact', 'fulfillment'])):
        ar = {x['id']: x for x in F[n + '-ar']}
        fr = {x['id']: x for x in F[n + '-fr']}
        seen_small = set()
        for x in F[n]:
            for fld in fields:
                en = x.get(fld) or ''
                if not en:
                    continue
                if fld in ('category', 'type'):
                    if en in seen_small:
                        continue
                    seen_small.add(en)
                units.append(facts_unit('facts.' + n, '%s#%s.%s' % (n, x['id'], fld), en, (ar.get(x['id']) or {}).get(fld), (fr.get(x['id']) or {}).get(fld)))
    for h in ['Did You Know?', 'Miracles of the Prophet ﷺ', 'Prophecies of the Prophet ﷺ']:
        u = facts_unit('facts.headings', h, h, '(hardcoded in widget)', '(hardcoded in widget)')
        units.append(u)

    # 11. parts + reference content -> phrase pack (ar uses *Ar fields, fr uses parts_titles_fr for titles)
    ph = {l: data['packs'][l]['phrases'] for l in data['packs']}
    frt = data['parts_titles_fr']
    fre = data['era_names_fr']
    for c in data['parts']:
        for fld, v in c.items():
            if fld not in ('title', 'subtitle', 'name'):
                continue      # description/mood/atmosphere/themeWords are never rendered (description is only searched)
            vals = v if isinstance(v, list) else [v]
            for en in vals:
                key = '%s:%s.%s' % (c['_ctor'], c.get('partNumber', c.get('id', '')) or c['_line'], fld)
                u = {'source': 'parts_data', 'file': 'lib/core/data/parts_data.dart', 'key': key, 'line': c['_line'], 'en': en, 'values': {'en': en}, 'origin': {'en': 'hand'}, 'field': fld}
                arv = c.get(fld + 'Ar')
                u['values']['ar'] = arv if arv else en
                u['origin']['ar'] = 'hand' if arv else 'FALLBACK-EN'
                for l in LANGS:
                    if l in ('en', 'ar'):
                        continue
                    if l == 'fr':
                        if c['_ctor'] == 'PartModel':
                            v2 = (frt.get(str(c.get('partNumber'))) or frt.get(c.get('partNumber')) or {}).get(fld)
                        else:
                            v2 = fre.get(c.get('id'))
                        u['values'][l] = v2 if v2 else en
                        u['origin'][l] = 'hand' if v2 and v2 != en else ('hand==EN' if v2 else 'FALLBACK-EN')
                        continue
                    v2 = ph.get(l, {}).get(en)
                    u['values'][l] = v2 if v2 else en
                    u['origin'][l] = 'pack.phrase' if v2 and v2 != en else ('pack.phrase==EN' if v2 else 'FALLBACK-EN')
                units.append(u)
    for c in data['reference']:
        for fld, v in c.items():
            if fld.startswith('_') or fld.endswith('Ar') or fld in ('id', 'arabic', 'transliteration') or not isinstance(v, (str, list)):
                continue
            vals = v if isinstance(v, list) else [v]
            for en in vals:
                key = '%s@L%s.%s' % (c['_ctor'], c['_line'], fld)
                u = {'source': 'reference_data', 'file': 'lib/features/reference/data/reference_data.dart', 'key': key, 'line': c['_line'], 'en': en, 'values': {'en': en}, 'origin': {'en': 'hand'}, 'field': fld}
                arv = c.get(fld + 'Ar')
                u['values']['ar'] = arv if arv else en
                u['origin']['ar'] = 'hand' if arv else 'FALLBACK-EN'
                for l in LANGS:
                    if l in ('en', 'ar'):
                        continue
                    v2 = ph.get(l, {}).get(en)
                    u['values'][l] = v2 if v2 else en
                    u['origin'][l] = 'pack.phrase' if v2 and v2 != en else ('pack.phrase==EN' if v2 else 'FALLBACK-EN')
                units.append(u)

    # 12. surah names
    sn = data['surah_names']
    for i in range(114):
        u = {'source': 'surah_names', 'file': 'lib/l10n/surah_names.dart', 'key': 'surah %d' % (i + 1), 'line': 0, 'en': '(API englishName #%d)' % (i + 1), 'values': {}, 'origin': {}, 'no_en_compare': True}
        for l in LANGS:
            if l in sn:
                u['values'][l] = sn[l][i]
                u['origin'][l] = 'hand'
            elif l in ('ar', 'ur', 'fa'):
                u['values'][l] = '(Arabic name from API)'
                u['origin'][l] = 'hand'
            else:
                u['values'][l] = '(Latin transliteration from API)'
                u['origin'][l] = 'hand' if l == 'en' else 'TRANSLIT-EN'
        units.append(u)
    return units


if __name__ == '__main__':
    us = build()
    with io.open(os.path.join(OUT, 'work', 'units.json'), 'w', encoding='utf-8') as f:
        json.dump(us, f, ensure_ascii=False)
    from collections import Counter
    print(Counter(u['source'] for u in us))
