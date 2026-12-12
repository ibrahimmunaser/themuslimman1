import re
root = r"C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\lib"

# 1. Arabic hint: the du'a card no longer scrolls, so drop the second sentence.
p = root + r"\l10n\app_strings.dart"
t = open(p, encoding="utf-8").read()
start = t.index("'duaMyselfIndividualArabicHint': {")
end = t.index("},", start)
block = t[start:end]
new = {
    "en": "On each du\\'a.",
    "ar": "في كل دعاء.",
    "fr": "Sur chaque doua.",
    "id": "Pada setiap doa.",
    "ms": "Pada setiap doa.",
    "zh": "在每一句祈祷上。",
    "ru": "В каждой дуа.",
    "sw": "Kwenye kila dua.",
    "es": "En cada dua.",
    "de": "Bei jedem Bittgebet.",
    "tr": "Her duada.",
    "hi": "हर दुआ पर।",
    "ur": "ہر دعا پر۔",
    "bn": "প্রতিটি দোয়ায়।",
    "fa": "در هر دعا.",
}
for lang, s in new.items():
    block = re.sub(r"(\n    '%s': )'(?:\\'|[^'])*'," % lang, lambda m: m.group(1) + "'" + s + "',", block)
t = t[:start] + block + t[end:]
open(p, "w", encoding="utf-8").write(t)

# 2. Phrase fixes in the Indonesian column.
p = root + r"\l10n\salah_phrases_extra.dart"
t = open(p, encoding="utf-8").read()
reps = [
    ("'Widget menampilkan «Orang yang kamu sayangi» sebagai ganti nama.'",
     "'Widget menampilkan “Orang yang Anda sayangi” sebagai ganti nama.'"),
    ("'Saat mati, doa tetap sampai waktunya selesai.'",
     "'Saat dimatikan, doa tetap tampil sampai waktunya habis.'"),
    ("'Terbuka layar penuh sendiri, seperti layar panggilan salat.'",
     "'Terbuka sendiri dalam layar penuh, seperti layar panggilan salat.'"),
]
for a, b in reps:
    assert a in t, a
    t = t.replace(a, b)
open(p, "w", encoding="utf-8").write(t)

p = root + r"\features\home_widgets\home_widget_strings.dart"
t = open(p, encoding="utf-8").read()
a = "'Orang yang kamu sayangi', 'Orang yang anda sayangi'"
assert a in t
t = t.replace(a, "'Orang yang Anda sayangi', 'Orang yang anda sayangi'")
open(p, "w", encoding="utf-8").write(t)
print("ok")
