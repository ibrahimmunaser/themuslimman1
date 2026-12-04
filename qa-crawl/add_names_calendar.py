# -*- coding: utf-8 -*-
"""Adds period-mode phrases, calendar and names strings, and the 99 names."""
import io

APP = 'seerah-mobile/seerah_app'
LANGS = ['en', 'ar', 'fr', 'id', 'ms', 'zh', 'ru', 'sw', 'es', 'de', 'tr',
         'hi', 'ur', 'bn', 'fa']
PHRASE = ['ar', 'fr', 'es', 'de', 'tr', 'ur', 'id', 'ms', 'hi', 'bn', 'fa',
          'ru', 'zh', 'sw']

STRINGS = {
    'namesOfAllah': {
        'en': 'Names of Allah',
        'ar': 'أسماء الله',
        'fr': "Noms d'Allah",
        'id': 'Nama-nama Allah',
        'ms': 'Nama-nama Allah',
        'zh': '真主的尊名',
        'ru': 'Имена Аллаха',
        'sw': 'Majina ya Allah',
        'es': 'Los nombres de Allah',
        'de': 'Die Namen Allahs',
        'tr': "Allah'ın isimleri",
        'hi': 'अल्लाह के नाम',
        'ur': 'اللہ کے نام',
        'bn': 'আল্লাহর নামসমূহ',
        'fa': 'نام‌های الله',
    },
    'namesOfAllahSubtitle': {
        'en': 'The ninety-nine names, and what each one means.',
        'ar': 'الأسماء التسعة والتسعون، ومعنى كل اسم.',
        'fr': 'Les quatre-vingt-dix-neuf noms, et le sens de chacun.',
        'id': 'Sembilan puluh sembilan nama, dan arti masing-masing.',
        'ms': 'Sembilan puluh sembilan nama, dan makna setiap satu.',
        'zh': '九十九个尊名，以及每个名字的含义。',
        'ru': 'Девяносто девять имён и значение каждого.',
        'sw': 'Majina tisini na tisa, na maana ya kila moja.',
        'es': 'Los noventa y nueve nombres, y lo que significa cada uno.',
        'de': 'Die neunundneunzig Namen und was jeder bedeutet.',
        'tr': 'Doksan dokuz isim ve her birinin anlamı.',
        'hi': 'निन्यानवे नाम, और हर नाम का अर्थ।',
        'ur': 'ننانوے نام، اور ہر نام کا مطلب۔',
        'bn': 'নিরানব্বইটি নাম, আর প্রতিটির অর্থ।',
        'fa': 'نود و نه نام، و معنی هر یک.',
    },
    'namesSearch': {
        'en': 'Search the names',
        'ar': 'ابحث في الأسماء',
        'fr': 'Chercher un nom',
        'id': 'Cari nama',
        'ms': 'Cari nama',
        'zh': '搜索尊名',
        'ru': 'Найти имя',
        'sw': 'Tafuta jina',
        'es': 'Buscar un nombre',
        'de': 'Einen Namen suchen',
        'tr': 'İsim ara',
        'hi': 'नाम खोजें',
        'ur': 'نام تلاش کریں',
        'bn': 'নাম খুঁজুন',
        'fa': 'جستجوی نام',
    },
    'namesListed': {
        'en': "Listed in Jami' at-Tirmidhi 3507.",
        'ar': 'وردت في جامع الترمذي 3507.',
        'fr': "Citées dans Jami' at-Tirmidhi 3507.",
        'id': "Tercantum dalam Jami' at-Tirmidzi 3507.",
        'ms': "Tercatat dalam Jami' at-Tirmidzi 3507.",
        'zh': '记载于《提尔密济圣训集》3507。',
        'ru': "Приведены в Джами' ат-Тирмизи 3507.",
        'sw': "Zimeandikwa katika Jami' at-Tirmidhi 3507.",
        'es': "Citados en Jami' at-Tirmidhi 3507.",
        'de': "Aufgeführt in Dschami' at-Tirmidhi 3507.",
        'tr': "Cami' et-Tirmizi 3507'de geçer.",
        'hi': "जामि' अत-तिर्मिज़ी 3507 में आए हैं।",
        'ur': 'جامع الترمذی 3507 میں آئے ہیں۔',
        'bn': "জামি' আত-তিরমিযী ৩৫০৭-এ এসেছে।",
        'fa': 'در جامع ترمذی ۳۵۰۷ آمده است.',
    },
    'namesAlsoIn': {
        'en': "Also in the Qur'an, {ref}.",
        'ar': 'وورد في القرآن، {ref}.',
        'fr': 'Aussi dans le Coran, {ref}.',
        'id': "Juga dalam Al-Qur'an, {ref}.",
        'ms': 'Juga dalam Al-Quran, {ref}.',
        'zh': '亦见于《古兰经》{ref}。',
        'ru': 'Также в Коране, {ref}.',
        'sw': "Pia katika Qur'ani, {ref}.",
        'es': 'También en el Corán, {ref}.',
        'de': 'Auch im Koran, {ref}.',
        'tr': "Kur'an'da da geçer, {ref}.",
        'hi': 'क़ुरआन में भी है, {ref}।',
        'ur': 'قرآن میں بھی ہے، {ref}۔',
        'bn': 'কুরআনেও আছে, {ref}।',
        'fa': 'در قرآن هم آمده است، {ref}.',
    },
    'namesInThisDua': {
        'en': "Names in this du'a",
        'ar': 'أسماء في هذا الدعاء',
        'fr': 'Noms dans cette invocation',
        'id': 'Nama dalam doa ini',
        'ms': 'Nama dalam doa ini',
        'zh': '这段祈祷中的尊名',
        'ru': 'Имена в этом дуа',
        'sw': 'Majina katika dua hii',
        'es': 'Nombres en esta dua',
        'de': 'Namen in diesem Dua',
        'tr': 'Bu duadaki isimler',
        'hi': 'इस दुआ में नाम',
        'ur': 'اس دعا میں نام',
        'bn': 'এই দোয়ায় নাম',
        'fa': 'نام‌ها در این دعا',
    },
    'namesUsedIn': {
        'en': "Du'as that say this name",
        'ar': 'أدعية ورد فيها هذا الاسم',
        'fr': 'Invocations qui disent ce nom',
        'id': 'Doa yang menyebut nama ini',
        'ms': 'Doa yang menyebut nama ini',
        'zh': '提到这个尊名的祈祷',
        'ru': 'Дуа, в которых есть это имя',
        'sw': 'Dua zinazotaja jina hili',
        'es': 'Duas que dicen este nombre',
        'de': "Du'as, die diesen Namen nennen",
        'tr': 'Bu ismi söyleyen dualar',
        'hi': 'दुआएँ जिनमें यह नाम है',
        'ur': 'دعائیں جن میں یہ نام ہے',
        'bn': 'দোয়া যেখানে এই নাম আছে',
        'fa': 'دعاهایی که این نام در آن‌هاست',
    },
    'namesNone': {
        'en': "None of the saved du'as use this name.",
        'ar': 'لا يستخدم أي دعاء محفوظ هذا الاسم.',
        'fr': "Aucune invocation enregistrée n'utilise ce nom.",
        'id': 'Tidak ada doa tersimpan yang memakai nama ini.',
        'ms': 'Tiada doa tersimpan yang menggunakan nama ini.',
        'zh': '已保存的祈祷中没有用到这个尊名。',
        'ru': 'Ни одно сохранённое дуа не использует это имя.',
        'sw': 'Hakuna dua iliyohifadhiwa inayotumia jina hili.',
        'es': 'Ninguna dua guardada usa este nombre.',
        'de': 'Keines der gespeicherten Duas verwendet diesen Namen.',
        'tr': 'Kayıtlı duaların hiçbiri bu ismi kullanmıyor.',
        'hi': 'सहेजी हुई किसी दुआ में यह नाम नहीं है।',
        'ur': 'محفوظ دعاؤں میں سے کوئی یہ نام استعمال نہیں کرتی۔',
        'bn': 'সংরক্ষিত কোনো দোয়ায় এই নাম নেই।',
        'fa': 'هیچ‌کدام از دعاهای ذخیره‌شده این نام را ندارد.',
    },
    'hijriCalendarTitle': {
        'en': 'Islamic calendar',
        'ar': 'التقويم الهجري',
        'fr': 'Calendrier islamique',
        'id': 'Kalender Islam',
        'ms': 'Kalendar Islam',
        'zh': '伊斯兰历',
        'ru': 'Исламский календарь',
        'sw': 'Kalenda ya Kiislamu',
        'es': 'Calendario islámico',
        'de': 'Islamischer Kalender',
        'tr': 'İslami takvim',
        'hi': 'इस्लामी कैलेंडर',
        'ur': 'اسلامی کیلنڈر',
        'bn': 'ইসলামি বর্ষপঞ্জি',
        'fa': 'تقویم اسلامی',
    },
    'hijriUpcoming': {
        'en': 'Coming dates',
        'ar': 'تواريخ قادمة',
        'fr': 'Dates à venir',
        'id': 'Tanggal yang akan datang',
        'ms': 'Tarikh akan datang',
        'zh': '即将到来的日子',
        'ru': 'Ближайшие даты',
        'sw': 'Tarehe zijazo',
        'es': 'Fechas próximas',
        'de': 'Kommende Daten',
        'tr': 'Yaklaşan tarihler',
        'hi': 'आने वाली तारीखें',
        'ur': 'آنے والی تاریخیں',
        'bn': 'আসন্ন তারিখ',
        'fa': 'تاریخ‌های پیش رو',
    },
    'hijriComingDays': {
        'en': 'The next days',
        'ar': 'الأيام التالية',
        'fr': 'Les jours suivants',
        'id': 'Hari-hari berikutnya',
        'ms': 'Hari-hari seterusnya',
        'zh': '接下来的日子',
        'ru': 'Ближайшие дни',
        'sw': 'Siku zijazo',
        'es': 'Los próximos días',
        'de': 'Die nächsten Tage',
        'tr': 'Sonraki günler',
        'hi': 'आने वाले दिन',
        'ur': 'اگلے دن',
        'bn': 'পরের দিনগুলো',
        'fa': 'روزهای بعد',
    },
    'hijriAdjust': {
        'en': 'Local moon sighting',
        'ar': 'رؤية الهلال المحلية',
        'fr': 'Observation locale du croissant',
        'id': 'Rukyat setempat',
        'ms': 'Rukyah tempatan',
        'zh': '当地观月',
        'ru': 'Местное наблюдение луны',
        'sw': 'Kuona mwezi hapa kwenu',
        'es': 'Avistamiento local de la luna',
        'de': 'Örtliche Mondsichtung',
        'tr': 'Yerel hilal gözlemi',
        'hi': 'स्थानीय चाँद की رؤية',
        'ur': 'مقامی چاند کی رؤیت',
        'bn': 'স্থানীয় চাঁদ দেখা',
        'fa': 'رؤیت محلی هلال',
    },
    'hijriNewYear': {
        'en': 'Islamic new year',
        'ar': 'رأس السنة الهجرية',
        'fr': "Nouvel an de l'Hégire",
        'id': 'Tahun baru Hijriah',
        'ms': 'Tahun baharu Hijrah',
        'zh': '伊斯兰新年',
        'ru': 'Исламский новый год',
        'sw': 'Mwaka mpya wa Kiislamu',
        'es': 'Año nuevo islámico',
        'de': 'Islamisches Neujahr',
        'tr': 'Hicri yılbaşı',
        'hi': 'इस्लामी नया साल',
        'ur': 'اسلامی نیا سال',
        'bn': 'ইসলামি নববর্ষ',
        'fa': 'سال نو هجری',
    },
    'hijriAshura': {
        'en': 'Ashura',
        'ar': 'عاشوراء',
        'fr': 'Achoura',
        'id': 'Asyura',
        'ms': 'Asyura',
        'zh': '阿舒拉日',
        'ru': 'Ашура',
        'sw': 'Ashura',
        'es': 'Ashura',
        'de': 'Aschura',
        'tr': 'Aşure',
        'hi': 'आशूरा',
        'ur': 'عاشورہ',
        'bn': 'আশুরা',
        'fa': 'عاشورا',
    },
    'hijriRamadan': {
        'en': 'Ramadan begins',
        'ar': 'بداية رمضان',
        'fr': 'Début du Ramadan',
        'id': 'Ramadan dimulai',
        'ms': 'Ramadan bermula',
        'zh': '斋月开始',
        'ru': 'Начало Рамадана',
        'sw': 'Ramadhani inaanza',
        'es': 'Comienza el Ramadán',
        'de': 'Ramadan beginnt',
        'tr': 'Ramazan başlar',
        'hi': 'रमज़ान शुरू',
        'ur': 'رمضان کا آغاز',
        'bn': 'রমজান শুরু',
        'fa': 'آغاز رمضان',
    },
    'hijriLastTen': {
        'en': 'The last ten nights of Ramadan',
        'ar': 'العشر الأواخر من رمضان',
        'fr': 'Les dix dernières nuits du Ramadan',
        'id': 'Sepuluh malam terakhir Ramadan',
        'ms': 'Sepuluh malam terakhir Ramadan',
        'zh': '斋月的后十夜',
        'ru': 'Последние десять ночей Рамадана',
        'sw': 'Usiku kumi wa mwisho wa Ramadhani',
        'es': 'Las últimas diez noches de Ramadán',
        'de': 'Die letzten zehn Nächte des Ramadan',
        'tr': "Ramazan'ın son on gecesi",
        'hi': 'रमज़ान की आखिरी दस रातें',
        'ur': 'رمضان کی آخری دس راتیں',
        'bn': 'রমজানের শেষ দশ রাত',
        'fa': 'ده شب آخر رمضان',
    },
    'hijriEidFitr': {
        'en': 'Eid al-Fitr',
        'ar': 'عيد الفطر',
        'fr': "Aïd al-Fitr",
        'id': 'Idul Fitri',
        'ms': 'Aidilfitri',
        'zh': '开斋节',
        'ru': 'Ид аль-Фитр',
        'sw': 'Idd al-Fitr',
        'es': 'Eid al-Fitr',
        'de': 'Eid al-Fitr',
        'tr': 'Ramazan Bayramı',
        'hi': 'ईद अल-फ़ित्र',
        'ur': 'عید الفطر',
        'bn': 'ঈদুল ফিতর',
        'fa': 'عید فطر',
    },
    'hijriArafah': {
        'en': 'The Day of Arafah',
        'ar': 'يوم عرفة',
        'fr': "Le jour d'Arafa",
        'id': 'Hari Arafah',
        'ms': 'Hari Arafah',
        'zh': '阿拉法特日',
        'ru': 'День Арафа',
        'sw': 'Siku ya Arafa',
        'es': 'El día de Arafah',
        'de': 'Der Tag von Arafa',
        'tr': 'Arefe günü',
        'hi': 'अरफ़ा का दिन',
        'ur': 'یوم عرفہ',
        'bn': 'আরাফার দিন',
        'fa': 'روز عرفه',
    },
    'hijriEidAdha': {
        'en': 'Eid al-Adha',
        'ar': 'عيد الأضحى',
        'fr': "Aïd al-Adha",
        'id': 'Idul Adha',
        'ms': 'Aidiladha',
        'zh': '宰牲节',
        'ru': 'Ид аль-Адха',
        'sw': 'Idd al-Adha',
        'es': 'Eid al-Adha',
        'de': 'Eid al-Adha',
        'tr': 'Kurban Bayramı',
        'hi': 'ईद अल-अज़हा',
        'ur': 'عید الاضحی',
        'bn': 'ঈদুল আযহা',
        'fa': 'عید قربان',
    },
}

MONTHS = {
    1: {
        'en': 'Muharram', 'ar': 'محرم', 'fr': 'Mouharram', 'id': 'Muharam',
        'ms': 'Muharam', 'zh': '穆哈兰月', 'ru': 'Мухаррам', 'sw': 'Muharram',
        'es': 'Muharram', 'de': 'Muharram', 'tr': 'Muharrem', 'hi': 'मुहर्रम',
        'ur': 'محرم', 'bn': 'মুহাররম', 'fa': 'محرم',
    },
    2: {
        'en': 'Safar', 'ar': 'صفر', 'fr': 'Safar', 'id': 'Safar',
        'ms': 'Safar', 'zh': '色法尔月', 'ru': 'Сафар', 'sw': 'Safar',
        'es': 'Safar', 'de': 'Safar', 'tr': 'Safer', 'hi': 'सफ़र',
        'ur': 'صفر', 'bn': 'সফর', 'fa': 'صفر',
    },
    3: {
        'en': "Rabi' Al-Awwal", 'ar': 'ربيع الأول', 'fr': 'Rabi al-Awwal',
        'id': 'Rabiul Awal', 'ms': 'Rabiulawal', 'zh': '赖比尔·奥沃鲁月',
        'ru': "Раби аль-Авваль", 'sw': "Rabi' al-Awwal", 'es': "Rabi' al-Awwal",
        'de': "Rabi' al-Awwal", 'tr': 'Rebiülevvel', 'hi': 'रबी उल-अव्वल',
        'ur': 'ربیع الاول', 'bn': 'রবিউল আউয়াল', 'fa': 'ربیع‌الاول',
    },
    4: {
        'en': "Rabi' Al-Thani", 'ar': 'ربيع الآخر', 'fr': 'Rabi ath-Thani',
        'id': 'Rabiul Akhir', 'ms': 'Rabiulakhir', 'zh': '赖比尔·阿黑尔月',
        'ru': "Раби ас-Сани", 'sw': "Rabi' ath-Thani", 'es': "Rabi' al-Thani",
        'de': "Rabi' ath-Thani", 'tr': 'Rebiülahir', 'hi': 'रबी उस-सानी',
        'ur': 'ربیع الثانی', 'bn': 'রবিউস সানি', 'fa': 'ربیع‌الثانی',
    },
    5: {
        'en': 'Jumada Al-Awwal', 'ar': 'جمادى الأولى', 'fr': 'Joumada al-Oula',
        'id': 'Jumadil Awal', 'ms': 'Jamadilawal', 'zh': '主马达·乌拉月',
        'ru': 'Джумада аль-Уля', 'sw': 'Jumada al-Ula', 'es': 'Yumada al-Awwal',
        'de': 'Dschumada al-Ula', 'tr': 'Cemaziyelevvel', 'hi': 'जुमादा अल-अव्वल',
        'ur': 'جمادی الاول', 'bn': 'জমাদিউল আউয়াল', 'fa': 'جمادی‌الاول',
    },
    6: {
        'en': 'Jumada Al-Thani', 'ar': 'جمادى الآخرة', 'fr': 'Joumada ath-Thania',
        'id': 'Jumadil Akhir', 'ms': 'Jamadilakhir', 'zh': '主马达·阿黑赖月',
        'ru': 'Джумада ас-Сани', 'sw': 'Jumada ath-Thani', 'es': 'Yumada al-Thani',
        'de': 'Dschumada ath-Thaniya', 'tr': 'Cemaziyelahir', 'hi': 'जुमादा अस-सानी',
        'ur': 'جمادی الثانی', 'bn': 'জমাদিউস সানি', 'fa': 'جمادی‌الثانی',
    },
    7: {
        'en': 'Rajab', 'ar': 'رجب', 'fr': 'Rajab', 'id': 'Rajab',
        'ms': 'Rejab', 'zh': '莱哲卜月', 'ru': 'Раджаб', 'sw': 'Rajab',
        'es': 'Rayab', 'de': 'Radschab', 'tr': 'Recep', 'hi': 'रजब',
        'ur': 'رجب', 'bn': 'রজব', 'fa': 'رجب',
    },
    8: {
        'en': "Sha'aban", 'ar': 'شعبان', 'fr': 'Chaabane', 'id': "Sya'ban",
        'ms': 'Syaaban', 'zh': '舍尔邦月', 'ru': 'Шабан', 'sw': "Sha'ban",
        'es': "Sha'ban", 'de': "Scha'ban", 'tr': 'Şaban', 'hi': 'शाबान',
        'ur': 'شعبان', 'bn': 'শাবান', 'fa': 'شعبان',
    },
    9: {
        'en': 'Ramadan', 'ar': 'رمضان', 'fr': 'Ramadan', 'id': 'Ramadan',
        'ms': 'Ramadan', 'zh': '斋月', 'ru': 'Рамадан', 'sw': 'Ramadhani',
        'es': 'Ramadán', 'de': 'Ramadan', 'tr': 'Ramazan', 'hi': 'रमज़ान',
        'ur': 'رمضان', 'bn': 'রমজান', 'fa': 'رمضان',
    },
    10: {
        'en': 'Shawwal', 'ar': 'شوال', 'fr': 'Chawwal', 'id': 'Syawal',
        'ms': 'Syawal', 'zh': '闪瓦鲁月', 'ru': 'Шавваль', 'sw': 'Shawwal',
        'es': 'Shawwal', 'de': 'Schawwal', 'tr': 'Şevval', 'hi': 'शव्वाल',
        'ur': 'شوال', 'bn': 'শাওয়াল', 'fa': 'شوال',
    },
    11: {
        'en': "Dhu Al-Qi'dah", 'ar': 'ذو القعدة', 'fr': "Dhou al-Qi'da",
        'id': 'Dzulqadah', 'ms': 'Zulkaedah', 'zh': '都尔喀尔德月',
        'ru': 'Зу-ль-Када', 'sw': "Dhul-Qa'dah", 'es': "Dhu al-Qi'dah",
        'de': "Dhu l-Qa'da", 'tr': 'Zilkade', 'hi': "ज़ुल-क़ादा",
        'ur': 'ذوالقعدہ', 'bn': 'জিলকদ', 'fa': 'ذی‌القعده',
    },
    12: {
        'en': 'Dhu Al-Hijjah', 'ar': 'ذو الحجة', 'fr': 'Dhou al-Hijja',
        'id': 'Dzulhijjah', 'ms': 'Zulhijjah', 'zh': '都尔黑哲月',
        'ru': 'Зу-ль-Хиджа', 'sw': 'Dhul-Hijjah', 'es': 'Dhu al-Hiyyah',
        'de': 'Dhu l-Hiddscha', 'tr': 'Zilhicce', 'hi': 'ज़ुल-हिज्जा',
        'ur': 'ذوالحجہ', 'bn': 'জিলহজ', 'fa': 'ذی‌الحجه',
    },
}

# number, arabic, transliteration, meaning, quran or ''
NAMES = [
(1, 'الرحمن', 'Ar-Rahman', 'The Most Merciful', '59:22'),
(2, 'الرحيم', 'Ar-Rahim', 'The Most Compassionate', '59:22'),
(3, 'الملك', 'Al-Malik', 'The King', '59:23'),
(4, 'القدوس', 'Al-Quddus', 'The Holy', '59:23'),
(5, 'السلام', 'As-Salam', 'The Source of Peace', '59:23'),
(6, 'المؤمن', "Al-Mu'min", 'The Granter of Security', '59:23'),
(7, 'المهيمن', 'Al-Muhaymin', 'The Guardian', '59:23'),
(8, 'العزيز', 'Al-Aziz', 'The Almighty', '59:23'),
(9, 'الجبار', 'Al-Jabbar', 'The Compeller', '59:23'),
(10, 'المتكبر', 'Al-Mutakabbir', 'The Supreme', '59:23'),
(11, 'الخالق', 'Al-Khaliq', 'The Creator', '59:24'),
(12, 'البارئ', "Al-Bari'", 'The Maker', '59:24'),
(13, 'المصور', 'Al-Musawwir', 'The Fashioner', '59:24'),
(14, 'الغفار', 'Al-Ghaffar', 'The Ever-Forgiving', '20:82'),
(15, 'القهار', 'Al-Qahhar', 'The Subduer', '13:16'),
(16, 'الوهاب', 'Al-Wahhab', 'The Bestower', '3:8'),
(17, 'الرزاق', 'Ar-Razzaq', 'The Provider', '51:58'),
(18, 'الفتاح', 'Al-Fattah', 'The Opener', '34:26'),
(19, 'العليم', "Al-'Alim", 'The All-Knowing', '34:26'),
(20, 'القابض', 'Al-Qabid', 'The Withholder', ''),
(21, 'الباسط', 'Al-Basit', 'The Expander', ''),
(22, 'الخافض', 'Al-Khafid', 'The Abaser', ''),
(23, 'الرافع', "Ar-Rafi'", 'The Exalter', ''),
(24, 'المعز', "Al-Mu'izz", 'The Giver of Honor', ''),
(25, 'المذل', 'Al-Mudhill', 'The Humiliator', ''),
(26, 'السميع', "As-Sami'", 'The All-Hearing', '17:1'),
(27, 'البصير', 'Al-Basir', 'The All-Seeing', '17:1'),
(28, 'الحكم', 'Al-Hakam', 'The Judge', ''),
(29, 'العدل', "Al-'Adl", 'The Just', ''),
(30, 'اللطيف', 'Al-Latif', 'The Subtle', '6:103'),
(31, 'الخبير', 'Al-Khabir', 'The All-Aware', '6:103'),
(32, 'الحليم', 'Al-Halim', 'The Forbearing', '2:225'),
(33, 'العظيم', "Al-'Azim", 'The Magnificent', '2:255'),
(34, 'الغفور', 'Al-Ghafur', 'The Forgiving', '2:173'),
(35, 'الشكور', 'Ash-Shakur', 'The Appreciative', '35:30'),
(36, 'العلي', "Al-'Ali", 'The Most High', '2:255'),
(37, 'الكبير', 'Al-Kabir', 'The Greatest', '22:62'),
(38, 'الحفيظ', 'Al-Hafiz', 'The Preserver', '34:21'),
(39, 'المقيت', 'Al-Muqit', 'The Sustainer', '4:85'),
(40, 'الحسيب', 'Al-Hasib', 'The Reckoner', '4:86'),
(41, 'الجليل', 'Al-Jalil', 'The Majestic', ''),
(42, 'الكريم', 'Al-Karim', 'The Generous', '27:40'),
(43, 'الرقيب', 'Ar-Raqib', 'The Watchful', '4:1'),
(44, 'المجيب', 'Al-Mujib', 'The Responsive', '11:61'),
(45, 'الواسع', "Al-Wasi'", 'The All-Encompassing', '2:247'),
(46, 'الحكيم', 'Al-Hakim', 'The Wise', '2:32'),
(47, 'الودود', 'Al-Wadud', 'The Loving', '85:14'),
(48, 'المجيد', 'Al-Majid', 'The Glorious', '11:73'),
(49, 'الباعث', "Al-Ba'ith", 'The Resurrector', ''),
(50, 'الشهيد', 'Ash-Shahid', 'The Witness', '4:79'),
(51, 'الحق', 'Al-Haqq', 'The Truth', '22:62'),
(52, 'الوكيل', 'Al-Wakil', 'The Trustee', '3:173'),
(53, 'القوي', 'Al-Qawi', 'The Strong', '22:40'),
(54, 'المتين', 'Al-Matin', 'The Firm', '51:58'),
(55, 'الولي', 'Al-Waliyy', 'The Protecting Friend', '42:9'),
(56, 'الحميد', 'Al-Hamid', 'The Praiseworthy', '22:64'),
(57, 'المحصي', 'Al-Muhsi', 'The Accounter', ''),
(58, 'المبدئ', "Al-Mubdi'", 'The Originator', ''),
(59, 'المعيد', "Al-Mu'id", 'The Restorer', ''),
(60, 'المحيي', 'Al-Muhyi', 'The Giver of Life', ''),
(61, 'المميت', 'Al-Mumit', 'The Bringer of Death', ''),
(62, 'الحي', 'Al-Hayy', 'The Ever-Living', '2:255'),
(63, 'القيوم', 'Al-Qayyum', 'The Self-Sustaining', '2:255'),
(64, 'الواجد', 'Al-Wajid', 'The Finder', ''),
(65, 'الماجد', 'Al-Maajid', 'The All-Glorious', ''),
(66, 'الواحد', 'Al-Wahid', 'The One', '13:16'),
(67, 'الأحد', 'Al-Ahad', 'The Unique', '112:1'),
(68, 'الصمد', 'As-Samad', 'The Eternal', '112:2'),
(69, 'القادر', 'Al-Qadir', 'The Able', '6:65'),
(70, 'المقتدر', 'Al-Muqtadir', 'The Determiner', '18:45'),
(71, 'المقدم', 'Al-Muqaddim', 'The Expediter', ''),
(72, 'المؤخر', "Al-Mu'akhkhir", 'The Delayer', ''),
(73, 'الأول', 'Al-Awwal', 'The First', '57:3'),
(74, 'الآخر', 'Al-Akhir', 'The Last', '57:3'),
(75, 'الظاهر', 'Az-Zahir', 'The Manifest', '57:3'),
(76, 'الباطن', 'Al-Batin', 'The Hidden', '57:3'),
(77, 'الوالي', 'Al-Wali', 'The Governor', ''),
(78, 'المتعال', "Al-Muta'ali", 'The Most Exalted', '13:9'),
(79, 'البر', 'Al-Barr', 'The Source of Goodness', '52:28'),
(80, 'التواب', 'At-Tawwab', 'The Accepter of Repentance', '2:37'),
(81, 'المنتقم', 'Al-Muntaqim', 'The Avenger', ''),
(82, 'العفو', "Al-'Afuww", 'The Pardoner', '4:149'),
(83, 'الرؤوف', "Ar-Ra'uf", 'The Kind', '2:143'),
(84, 'مالك الملك', 'Malik al-Mulk', 'Owner of all Sovereignty', '3:26'),
(85, 'ذو الجلال والإكرام', 'Dhul-Jalali wal-Ikram', 'Lord of Majesty and Honor', '55:27'),
(86, 'المقسط', 'Al-Muqsit', 'The Equitable', ''),
(87, 'الجامع', "Al-Jami'", 'The Gatherer', ''),
(88, 'الغني', 'Al-Ghani', 'The Self-Sufficient', '22:64'),
(89, 'المغني', 'Al-Mughni', 'The Enricher', ''),
(90, 'المانع', "Al-Mani'", 'The Preventer', ''),
(91, 'الضار', 'Ad-Darr', 'The Harmer', ''),
(92, 'النافع', "An-Nafi'", 'The Benefiter', ''),
(93, 'النور', 'An-Nur', 'The Light', '24:35'),
(94, 'الهادي', 'Al-Hadi', 'The Guide', ''),
(95, 'البديع', "Al-Badi'", 'The Originator', '2:117'),
(96, 'الباقي', 'Al-Baqi', 'The Everlasting', ''),
(97, 'الوارث', 'Al-Warith', 'The Inheritor', ''),
(98, 'الرشيد', 'Ar-Rashid', 'The Guide to what is right', ''),
(99, 'الصبور', 'As-Sabur', 'The Patient', ''),
]


def dart(s):
    if "'" in s or '\\' in s:
        return '"' + s.replace('\\', '\\\\').replace('"', '\\"').replace('$', '\\$') + '"'
    return "'" + s + "'"


def write_strings():
    path = APP + '/lib/l10n/app_strings.dart'
    src = io.open(path, encoding='utf-8', newline='').read()
    assert 'namesOfAllah' not in src
    mark = '  // ── Iman heart'
    assert src.count(mark) == 1
    lines = ['  // ── Names of Allah and the Islamic calendar ─────────────────────']
    items = dict(STRINGS)
    for n, langs in MONTHS.items():
        items['hijriMonth%d' % n] = langs
    for key, langs in items.items():
        assert list(langs) == LANGS, key
        lines.append("  '%s': {" % key)
        for lang in LANGS:
            lines.append('    %s: %s,' % (dart(lang), dart(langs[lang])))
        lines.append('  },')
    lines.append('')
    block = '\n'.join(lines) + '\n'
    if '\r\n' in src:
        block = block.replace('\n', '\r\n')
    src = src.replace(mark, block + mark, 1)
    io.open(path, 'w', encoding='utf-8', newline='').write(src)


def write_phrases():
    path = APP + '/lib/l10n/salah_phrases.dart'
    src = io.open(path, encoding='utf-8', newline='').read()
    assert "'Period mode'" not in src
    mark = "  'Hijri Date Adjustment': ["
    assert src.count(mark) == 1
    # Insert the two new phrases just before that entry.
    title = {
        'ar': 'وضع الدورة', 'fr': 'Mode règles', 'es': 'Modo de período',
        'de': 'Periodenmodus', 'tr': 'Regl modu', 'ur': 'پیروڈ موڈ',
        'id': 'Mode haid', 'ms': 'Mod haid', 'hi': 'मासिक धर्म मोड',
        'bn': 'পিরিয়ড মোড', 'fa': 'حالت قاعدگی', 'ru': 'Режим цикла',
        'zh': '经期模式', 'sw': 'Hali ya hedhi',
    }
    sub = {
        'ar': 'تتوقف تذكيرات الصلاة. القرآن والدعاء والسيرة تبقى متاحة.',
        'fr': 'Les rappels de prière s’arrêtent. Le Coran, les invocations et la Sîra restent ouverts.',
        'es': 'Los avisos de oración se pausan. El Corán, las dua y la Sira siguen abiertos.',
        'de': 'Gebetserinnerungen pausieren. Koran, Dua und Sira bleiben offen.',
        'tr': 'Namaz hatırlatmaları durur. Kur’an, dua ve Siyer açık kalır.',
        'ur': 'نماز کی یاددہانی رک جاتی ہے۔ قرآن، دعا اور سیرت کھلے رہتے ہیں۔',
        'id': 'Pengingat salat dijeda. Al-Qur’an, doa, dan Sirah tetap terbuka.',
        'ms': 'Peringatan solat dijeda. Al-Quran, doa, dan Sirah kekal terbuka.',
        'hi': 'नमाज़ की याद दिलाना रुक जाता है। क़ुरआन, दुआ और सीरह खुले रहते हैं।',
        'bn': 'নামাজের স্মরণ বন্ধ থাকে। কুরআন, দোয়া ও সীরাহ খোলা থাকে।',
        'fa': 'یادآوری نماز متوقف می‌شود. قرآن، دعا و سیره باز می‌مانند.',
        'ru': 'Напоминания о намазе на паузе. Коран, дуа и Сира остаются открыты.',
        'zh': '礼拜提醒会暂停。古兰经、祈祷和先知传记仍然可以打开。',
        'sw': 'Vikumbusho vya swala vinasimama. Qur’ani, dua, na Sira hubaki wazi.',
    }
    lines = ["  'Period mode': ["]
    for lang in PHRASE:
        lines.append('    %s,' % dart(title[lang]))
    lines.append('  ],')
    lines.append("  'Prayer reminders pause. Qur\\'an, du\\'a, and Seerah stay open.': [")
    for lang in PHRASE:
        lines.append('    %s,' % dart(sub[lang]))
    lines.append('  ],')
    block = '\n'.join(lines) + '\n'
    if '\r\n' in src:
        block = block.replace('\n', '\r\n')
    src = src.replace(mark, block + mark, 1)
    io.open(path, 'w', encoding='utf-8', newline='').write(src)


def write_names():
    assert len(NAMES) == 99
    assert [n[0] for n in NAMES] == list(range(1, 100))
    path = APP + '/lib/features/dua_library/data/allah_names.dart'
    out = []
    out.append("/// The ninety-nine names in the hadith recorded in")
    out.append("/// Jami' at-Tirmidhi 3507, in that order.")
    out.append("///")
    out.append("/// [AllahName.meaning] is the established English gloss of the")
    out.append("/// name. [AllahName.quran] is a verse where that name itself")
    out.append("/// appears. Names without one are still in the hadith; no")
    out.append("/// verse is guessed for them.")
    out.append("class AllahName {")
    out.append("  final int number;")
    out.append("  final String arabic;")
    out.append("  final String transliteration;")
    out.append("  final String meaning;")
    out.append("  final String? quran;")
    out.append("  const AllahName(")
    out.append("    this.number,")
    out.append("    this.arabic,")
    out.append("    this.transliteration,")
    out.append("    this.meaning, [")
    out.append("    this.quran,")
    out.append("  ]);")
    out.append("}")
    out.append("")
    out.append("const kAllahNames = <AllahName>[")
    for number, arabic, say, meaning, quran in NAMES:
        q = 'null' if not quran else dart(quran)
        out.append(
            '  AllahName(%d, %s, %s, %s, %s),'
            % (number, dart(arabic), dart(say), dart(meaning), q)
        )
    out.append('];')
    out.append('')
    out.append("final _arabicLetter = RegExp('[\\u0621-\\u064A]');")
    out.append('')
    out.append('/// Drops vowel marks and unifies the alef forms, so a name')
    out.append("/// still matches a du'a that is written with marks.")
    out.append('String normalizeArabic(String input) {')
    out.append("  final stripped = input.replaceAll(")
    out.append("    RegExp('[\\u064B-\\u0652\\u0670\\u0640]'),")
    out.append("    '',")
    out.append('  );')
    out.append("  return stripped")
    out.append("      .replaceAll('أ', 'ا')")
    out.append("      .replaceAll('إ', 'ا')")
    out.append("      .replaceAll('آ', 'ا');")
    out.append('}')
    out.append('')
    out.append('/// True when [name] stands on its own inside [text], not as')
    out.append('/// part of a longer word.')
    out.append('bool arabicContainsName(String text, String name) {')
    out.append('  final hay = normalizeArabic(text);')
    out.append('  final needle = normalizeArabic(name);')
    out.append('  if (needle.isEmpty) return false;')
    out.append('  var start = 0;')
    out.append('  while (true) {')
    out.append('    final i = hay.indexOf(needle, start);')
    out.append('    if (i < 0) return false;')
    out.append('    final beforeOk = i == 0 || !_arabicLetter.hasMatch(hay[i - 1]);')
    out.append('    final after = i + needle.length;')
    out.append('    final afterOk =')
    out.append('        after >= hay.length || !_arabicLetter.hasMatch(hay[after]);')
    out.append('    if (beforeOk && afterOk) return true;')
    out.append('    start = i + 1;')
    out.append('  }')
    out.append('}')
    out.append('')
    out.append('/// The names of Allah that appear in [arabic].')
    out.append('List<AllahName> namesInArabic(String arabic) => [')
    out.append('  for (final name in kAllahNames)')
    out.append('    if (arabicContainsName(arabic, name.arabic)) name,')
    out.append('];')
    out.append('')
    text = '\n'.join(out) + '\n'
    io.open(path, 'w', encoding='utf-8', newline='\n').write(text)
    print('names', len(NAMES))


write_strings()
write_phrases()
write_names()
print('done')
