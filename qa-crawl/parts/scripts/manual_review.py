"""Reviewer judgement from reading all 1,500 app titles (cache/titles_review.txt).

These are not machine checks: they record where the reviewer read a title as a mistranslation,
an untranslated string or a wrong term. Severity: M = changes or loses the meaning,
L = awkward / inconsistent but understandable. Native-speaker confirmation is recommended.
No shifted titles (title of part N+1 on part N) and no cross-part duplicates were found in any language.
"""

# part -> {lang: (severity, note)}
TITLE_REVIEW = {
    9: {"hi": ("L", "English transliterated rather than translated ('प्री-इस्लामिक अरेबियन सोसाइटी')")},
    15: {"fa": ("M", "'اولین مکاشفه' = first unveiling/Apocalypse; the term for revelation is وحی"),
         "hi": ("M", "'रहस्योद्घाटन' = exposé/disclosure, not divine revelation (वह़्य)"),
         "bn": ("M", "'উদ্ঘাটন' = uncovering/inauguration, not revelation (ওহী)")},
    16: {"zh": ("M", "'预言启示' = 'prediction revelation'; 'Prophetic' read as fortune-telling"),
         "hi": ("M", "'भविष्यवाणी रहस्योद्घाटन' = 'prediction disclosure'"),
         "bn": ("M", "'ভবিষ্যদ্বাণীমূলক প্রকাশ' = 'predictive disclosure'")},
    19: {"sw": ("M", "'Kufungua Mahubiri' = 'opening the sermon', not open/public preaching"),
         "fa": ("L", "'موعظه باز' is a literal calque"), "ur": ("L", "title ends with a full stop '۔'")},
    21: {"fa": ("M", "'راهبردهای مخالف قریش' reads as 'strategies opposed to Quraysh' (meaning inverted)")},
    26: {"id": ("M", "'Pertobatan' = repentance; the event is embracing Islam"),
         "tr": ("M", "'Dönüşümleri' = transformations"), "hi": ("M", "'रूपांतरण' = transformation"),
         "ur": ("M", "'تبدیلی' = change; honorific changed to singular"), "fa": ("M", "'تبدیل' = change"),
         "bn": ("M", "honorific corrupted: 'رضي الله عنهMA' (Latin 'MA' inside the Arabic)"),
         "zh": ("L", "honorific رضي الله عنهما dropped")},
    27: {"sw": ("M", "'Mikakati ya Kuhama' = migration strategies, not shifting strategies")},
    28: {"ur": ("L", "rendered as a sentence ending in '۔'"), "ru": ("L", "rendered as a sentence, not a title")},
    32: {"hi": ("M", "'हिजड़ा' (hijra = eunuch, a slur) used for Hijrah and 'दावा' (claim) for Da'wah"),
         "es": ("L", "left in English: 'Pre-Hijrah Da'wah'"), "de": ("L", "left in English: 'Pre-Hijrah Da'wah'")},
    39: {"id": ("M", "'Yayasan' = a charitable foundation (organisation), not founding"),
         "ms": ("M", "'Yayasan' = a charitable foundation (organisation)"),
         "zh": ("M", "'基金会' = a fund/foundation (organisation)"), "ru": ("M", "'Фонд' = a fund"),
         "tr": ("M", "'Vakfı' = an endowment/foundation (organisation)")},
    40: {"id": ("M", "'Yayasan' = a charitable foundation (organisation)"),
         "ms": ("M", "'Yayasan' = a charitable foundation (organisation)"),
         "zh": ("M", "'基金会' = a fund/foundation (organisation)"), "ru": ("M", "'Фонд' = a fund"),
         "tr": ("M", "'Vakfı' = an endowment/foundation (organisation)"),
         "bn": ("L", "'ফাউন্ডেশন' / 'সোসাইটি' transliterated English")},
    41: {"ur": ("L", "title ends with a full stop '۔'")},
    43: {"ur": ("L", "title ends with a full stop '۔'")},
    51: {"ru": ("M", "'на третьем курсе' = in the third year of university"),
         "zh": ("L", "'AH' (Hijri) dropped"), "bn": ("L", "'AH' left in Latin letters"),
         "tr": ("L", "'AH' left untranslated")},
    55: {"id": ("M", "'Disposisi Paksa' = forced disposition"), "ms": ("M", "'Perangai Paksa' = forced temperament"),
         "sw": ("M", "'Misimamo ya Nguvu' = stances of strength"), "de": ("L", "left in English: 'Force-Dispositionen'"),
         "tr": ("M", "'Kuvvet Mevzuatı' = force legislation"), "ur": ("M", "'زبردستی ڈسپوزیشن' = coercive + transliterated English"),
         "bn": ("M", "'ফোর্স ডিসপোজিশন' is English in Bengali letters"), "fa": ("M", "'انحرافات زور' = deviations of force")},
    57: {"sw": ("M", "'Mapinduzi' = revolution/coup"), "ru": ("M", "'переворот' = coup")},
    58: {"zh": ("M", "'辩护' = legal defence/plea"), "ur": ("L", "ﷺ placed after the wrong word")},
    61: {"sw": ("M", "'Mazungumzo ya Kijeshi' = military talks"), "es": ("M", "'Compromisos' = commitments"),
         "tr": ("M", "'Görevler' = duties"), "ur": ("M", "'مصروفیات' = busyness"), "bn": ("M", "'ব্যস্ততা' = busyness"),
         "zh": ("L", "'Post-' dropped: reads 'military activity in the Uhud period'")},
    63: {"zh": ("M", "'同盟国之战' = battle of the Allied Powers (al-Ahzab)"),
         "ur": ("L", "'کنفیڈریٹ' transliterated; the known name is غزوہ احزاب"),
         "fa": ("L", "'کنفدراسیون ها'; the known name is غزوه احزاب"), "tr": ("L", "'Konfederasyonların'; known as Hendek/Ahzab")},
    66: {"zh": ("M", "'战后 六 小时' = 'six hours after the war' for '6 AH'"), "ru": ("L", "'в 6 хиджре' is ungrammatical")},
    70: {"ms": ("L", "English article left: 'The Muqawqas'"), "id": ("L", "title of a ruler pluralised: 'Para Muqawqas'"),
         "es": ("L", "pluralised: 'Los Muqawqas'"), "ru": ("L", "pluralised: 'Мукавки'")},
    72: {"zh": ("M", "'预言信' = letter of prediction"), "hi": ("M", "'भविष्यवाणी पत्र' = prediction letter"),
         "bn": ("M", "'ভবিষ্যদ্বাণীমূলক চিঠি' = predictive letter")},
    76: {"zh": ("M", "'预言性外交' = predictive diplomacy"), "hi": ("M", "'भविष्यवाणी कूटनीति' = prediction diplomacy"),
         "bn": ("M", "'ভবিষ্যদ্বাণীমূলক কূটনীতি' = predictive diplomacy")},
    77: {"tr": ("M", "'Keşif Gezisi' = sightseeing/exploration trip"), "zh": ("M", "'探险队' = exploration team")},
    82: {"de": ("M", "'8. Jahr n. Chr' = year 8 AD (should be Hijri)"), "tr": ("M", "'Keşif Gezileri' = exploration trips")},
    88: {"zh": ("L", "'AH' left in Latin letters"), "tr": ("L", "'AH' left untranslated")},
    90: {"zh": ("M", "'探险队' = exploration team; rest left in Latin letters")},
    91: {"ru": ("M", "'разоблачения' = exposés"), "hi": ("M", "'खुलासे' = disclosures"),
         "ms": ("M", "'Pendedahan' = exposure"), "fa": ("L", "'مکاشفات' for Qur'anic revelations"),
         "ar": ("L", "'الكشوف' is an unusual word for the verses revealed")},
    92: {"zh": ("L", "'巴拉' loses Bara'ah"), "fa": ("L", "'برائه' misspelt (برائت)")},
    94: {"sw": ("M", "'Misa ya Kukumbatia' = (church) Mass of hugging"), "id": ("M", "'Pelukan' = a physical hug"),
         "ms": ("M", "'Pelukan' = a physical hug"), "zh": ("M", "'拥抱' = hug"), "de": ("M", "'Massenumarmung' = mass hug"),
         "tr": ("M", "'Kucaklaşması' = hugging"), "hi": ("M", "'आलिंगन' = hug"), "bn": ("M", "'আলিঙ্গন' = hug"),
         "fa": ("M", "'آغوش جمعی' = collective bosom")},
    97: {"id": ("M", "'Ziarah' = visitation; the established term is Haji Wada'"),
         "ms": ("M", "'Ziarah' = visitation; the established term is Haji Wada'"),
         "bn": ("L", "'তীর্থযাত্রা'; the established term is বিদায় হজ")},
}
# Uhud is spelt seven different ways in the Chinese titles
for _n in (52, 53, 54, 55, 56, 57, 58, 59, 61):
    TITLE_REVIEW.setdefault(_n, {}).setdefault(
        "zh", ("L", "Uhud transliterated inconsistently across titles (吴候德/伍胡德/吴侯德/武候德/伍侯德/乌候德/乌胡德)"))
# honorific placed after the wrong word
for _n, _l in ((11, "zh"), (13, "zh"), (99, "zh"), (100, "zh"), (11, "tr"), (100, "tr")):
    TITLE_REVIEW.setdefault(_n, {}).setdefault(_l, ("L", "ﷺ placed at the end of the title instead of after 'Prophet'"))


def counts():
    m = sum(1 for p in TITLE_REVIEW.values() for s, _ in p.values() if s == "M")
    l = sum(1 for p in TITLE_REVIEW.values() for s, _ in p.values() if s == "L")
    return m, l


if __name__ == "__main__":
    print(counts())
