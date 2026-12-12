"""Adds the translated "clear all selected verses" phrase to quran_strings.dart.

The phrase is the last key, so it goes at the end of each language's list.
The Full Quran screen accepts either this phrase or the English one.
"""
import re

PHRASES = {
    "ar": "امسح كل الآيات المحددة من القرآن كله",
    "fr": "effacer tous les versets sélectionnés de tout le coran",
    "es": "borrar todos los versículos seleccionados de todo el corán",
    "de": "alle ausgewählten verse im ganzen koran löschen",
    "tr": "kuranın tamamındaki seçili tüm ayetleri temizle",
    "ur": "پورے قرآن کی تمام منتخب آیات صاف کریں",
    "id": "hapus semua ayat terpilih dari seluruh quran",
    "ms": "padam semua ayat terpilih dari seluruh quran",
    "hi": "पूरे कुरआन की सभी चुनी हुई आयतें हटाएँ",
    "bn": "পুরো কুরআনের সব নির্বাচিত আয়াত মুছে ফেলুন",
    "fa": "همه آیات انتخاب شده در کل قرآن را پاک کن",
    "ru": "удалить все выбранные аяты из всего корана",
    "zh": "清除整本古兰经中所有已选经文",
    "sw": "futa aya zote zilizochaguliwa katika qurani nzima",
}

path = "lib/l10n/quran_strings.dart"
lines = open(path, encoding="utf-8").read().split("\n")
out, lang, added = [], None, 0
for line in lines:
    m = re.match(r"^  '([a-z]{2})': \[$", line)
    if m:
        lang = m.group(1)
    if line == "  ]," and lang in PHRASES:
        out.append(f"    '{PHRASES[lang]}',")
        added += 1
        lang = None
    out.append(line)
open(path, "w", encoding="utf-8", newline="\n").write("\n".join(out))
print("added", added)
