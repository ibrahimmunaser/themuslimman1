# -*- coding: utf-8 -*-
"""Appends Go-to-ayah strings, and the two layout strings missing in 14 languages."""
import io
import re

PATH = 'seerah-mobile/seerah_app/lib/l10n/quran_strings.dart'

LAYOUT = {
    'ar': ['فوق وتحت', 'جنبًا إلى جنب'],
    'fr': ["L'un sous l'autre", 'Côte à côte'],
    'es': ['Arriba y abajo', 'Lado a lado'],
    'de': ['Untereinander', 'Nebeneinander'],
    'tr': ['Alt alta', 'Yan yana'],
    'ur': ['اوپر نیچے', 'ساتھ ساتھ'],
    'id': ['Atas bawah', 'Berdampingan'],
    'ms': ['Atas bawah', 'Bersebelahan'],
    'hi': ['ऊपर नीचे', 'साथ साथ'],
    'bn': ['উপরে নিচে', 'পাশাপাশি'],
    'fa': ['بالا و پایین', 'کنار هم'],
    'ru': ['Друг под другом', 'Рядом'],
    'zh': ['上下排列', '并排'],
    'sw': ['Juu na chini', 'Kando kwa kando'],
}

GOTO = {
    'en': [
        'Go to ayah',
        'Ayah number',
        'Ayahs {from}–{to}',
        'Enter a number from {from} to {to}.',
    ],
    'ar': [
        'انتقل إلى آية',
        'رقم الآية',
        'الآيات {from}–{to}',
        'أدخل رقمًا من {from} إلى {to}.',
    ],
    'fr': [
        'Aller au verset',
        'Numéro du verset',
        'Versets {from}–{to}',
        'Entrez un nombre de {from} à {to}.',
    ],
    'es': [
        'Ir al versículo',
        'Número de versículo',
        'Versículos {from}–{to}',
        'Escribe un número del {from} al {to}.',
    ],
    'de': [
        'Zu einer Aya',
        'Aya-Nummer',
        'Ayas {from}–{to}',
        'Gib eine Zahl von {from} bis {to} ein.',
    ],
    'tr': [
        'Ayete git',
        'Ayet numarası',
        '{from}–{to}. ayetler',
        '{from} ile {to} arasında bir sayı girin.',
    ],
    'ur': [
        'آیت پر جائیں',
        'آیت نمبر',
        'آیت {from}–{to}',
        '{from} سے {to} تک نمبر لکھیں۔',
    ],
    'id': [
        'Loncat ke ayat',
        'Nomor ayat',
        'Ayat {from}–{to}',
        'Masukkan nomor dari {from} sampai {to}.',
    ],
    'ms': [
        'Pergi ke ayat',
        'Nombor ayat',
        'Ayat {from}–{to}',
        'Masukkan nombor dari {from} hingga {to}.',
    ],
    'hi': [
        'आयत पर जाएँ',
        'आयत संख्या',
        'आयत {from}–{to}',
        '{from} से {to} तक की संख्या लिखें।',
    ],
    'bn': [
        'আয়াতে যান',
        'আয়াত নম্বর',
        'আয়াত {from}–{to}',
        '{from} থেকে {to} পর্যন্ত একটি সংখ্যা লিখুন।',
    ],
    'fa': [
        'برو به آیه',
        'شماره آیه',
        'آیه‌های {from}–{to}',
        'عددی از {from} تا {to} وارد کنید.',
    ],
    'ru': [
        'К аяту',
        'Номер аята',
        'Аяты {from}–{to}',
        'Введите число от {from} до {to}.',
    ],
    'zh': [
        '跳到经文',
        '经文编号',
        '第 {from} 节至第 {to} 节',
        '请输入 {from} 到 {to} 之间的数字。',
    ],
    'sw': [
        'Nenda kwenye aya',
        'Namba ya aya',
        'Aya {from}–{to}',
        'Weka namba kutoka {from} hadi {to}.',
    ],
}


def dart(s):
    if "'" in s or '\\' in s:
        return '"' + s.replace('\\', '\\\\').replace('"', '\\"').replace('$', '\\$') + '"'
    return "'" + s + "'"


src = io.open(PATH, encoding='utf-8', newline='').read()
assert src.count("'goToAyah'") == 1
matches = list(re.finditer(r"'([a-z]{2})': \[(.*?)(\n  \],\n)", src, re.S))
assert len(matches) == 15, len(matches)
out = src
for m in reversed(matches):
    lang = m.group(1)
    body = m.group(2)
    items = re.findall(r"'(?:\\'|[^'])*'|\"(?:\\\"|[^\"])*\"", body)
    extra = ([] if len(items) == 61 else LAYOUT[lang]) + GOTO[lang]
    assert len(items) in (59, 61), (lang, len(items))
    lines = ',\n'.join('    %s' % dart(s) for s in extra)
    trimmed = body.rstrip()
    assert trimmed.endswith(','), (lang, trimmed[-20:])
    new_body = trimmed + '\n' + lines + ','
    out = out[:m.start(2)] + new_body + out[m.end(2):]

io.open(PATH, 'w', encoding='utf-8', newline='').write(out)
print('updated')
