/// Words the home-screen widgets show, in the 15 app languages.
///
/// Every list is in this order:
/// en ar fr es de tr ur id ms hi bn fa ru zh sw
library;

const _order = [
  'en', 'ar', 'fr', 'es', 'de', 'tr', 'ur', 'id', 'ms', 'hi', 'bn', 'fa',
  'ru', 'zh', 'sw',
];

const Map<String, List<String>> _words = {
  'nextPrayer': [
    'Next prayer', 'الصلاة القادمة', 'Prochaine prière', 'Próxima oración',
    'Nächstes Gebet', 'Sonraki namaz', 'اگلی نماز', 'Salat berikutnya',
    'Solat seterusnya', 'अगली नमाज़', 'পরবর্তী নামাজ', 'نماز بعدی',
    'Следующий намаз', '下一次礼拜', 'Swala lijalo',
  ],
  'setLocation': [
    'Set your location', 'حدّد موقعك', 'Choisissez votre position',
    'Elige tu ubicación', 'Standort festlegen', 'Konumunu ayarla',
    'اپنا مقام منتخب کریں', 'Atur lokasimu', 'Tetapkan lokasi anda',
    'अपनी जगह चुनें', 'আপনার অবস্থান ঠিক করুন', 'موقعیت خود را تنظیم کنید',
    'Укажите местоположение', '设置你的位置', 'Weka mahali ulipo',
  ],
  'openApp': [
    'Open the app to refresh', 'افتح التطبيق للتحديث',
    'Ouvrez l\u2019app pour actualiser', 'Abre la app para actualizar',
    'App öffnen zum Aktualisieren', 'Yenilemek için uygulamayı aç',
    'تازہ کرنے کے لیے ایپ کھولیں', 'Buka aplikasi untuk memperbarui',
    'Buka aplikasi untuk muat semula', 'रीफ़्रेश करने के लिए ऐप खोलें',
    'রিফ্রেশ করতে অ্যাপ খুলুন', 'برای تازه‌سازی برنامه را باز کنید',
    'Откройте приложение для обновления', '打开应用以刷新',
    'Fungua programu kusasisha',
  ],
  'startReading': [
    'Start reading', 'ابدأ القراءة', 'Commencer la lecture',
    'Empezar a leer', 'Mit dem Lesen beginnen', 'Okumaya başla',
    'پڑھنا شروع کریں', 'Mulai membaca', 'Mula membaca', 'पढ़ना शुरू करें',
    'পড়া শুরু করুন', 'شروع خواندن', 'Начать чтение', '开始阅读',
    'Anza kusoma',
  ],
  'duaToday': [
    'Du\u2019a for today', 'دعاء اليوم', 'Invocation du jour',
    'Súplica del día', 'Bittgebet des Tages', 'Günün duası', 'آج کی دعا',
    'Doa hari ini', 'Doa hari ini', 'आज की दुआ', 'আজকের দোয়া', 'دعای امروز',
    'Дуа дня', '今日祈祷词', 'Dua ya leo',
  ],
  'makeDuaFor': [
    'Make du\u2019a for', 'ادعُ لـ', 'Priez pour', 'Haz du\u2019a por',
    'Bete für', 'Dua et:', 'دعا کریں', 'Doakan', 'Doakan', 'दुआ करें',
    'দোয়া করুন', 'دعا کن برای', 'Помолитесь за', '为TA祈祷', 'Mwombee',
  ],
  'someoneYouLove': [
    'Someone you love', 'شخص تحبه', 'Un être cher', 'Alguien que amas',
    'Ein lieber Mensch', 'Sevdiğin biri', 'کوئی پیارا',
    'Orang yang kamu sayangi', 'Orang yang anda sayangi', 'कोई अपना',
    'প্রিয় কেউ', 'یکی از عزیزانت', 'Близкий человек', '你所爱的人',
    'Mtu unayempenda',
  ],
  'addSomeone': [
    'Add someone you love', 'أضف شخصًا تحبه', 'Ajoutez un proche',
    'Añade a alguien que amas', 'Lieben Menschen hinzufügen',
    'Sevdiğin birini ekle', 'کسی پیارے کو شامل کریں', 'Tambah orang tersayang',
    'Tambah insan tersayang', 'किसी अपने को जोड़ें', 'প্রিয়জন যোগ করুন',
    'عزیزی را اضافه کنید', 'Добавьте близкого', '添加你所爱的人',
    'Ongeza mpendwa',
  ],
  'tapToPray': [
    'Tap to make du\u2019a', 'المس لتدعو', 'Touchez pour prier',
    'Toca para hacer du\u2019a', 'Tippen zum Beten', 'Dua için dokun',
    'دعا کے لیے ٹیپ کریں', 'Ketuk untuk berdoa', 'Ketik untuk berdoa',
    'दुआ के लिए टैप करें', 'দোয়া করতে ট্যাপ করুন', 'برای دعا بزنید',
    'Нажмите, чтобы помолиться', '点按开始祈祷', 'Gusa kuomba dua',
  ],
  'nameOfAllah': [
    'Name of Allah', 'اسم من أسماء الله', 'Nom d\u2019Allah',
    'Nombre de Allah', 'Name Allahs', 'Allah\u2019ın ismi', 'اللہ کا نام',
    'Nama Allah', 'Nama Allah', 'अल्लाह का नाम', 'আল্লাহর নাম', 'نام خدا',
    'Имя Аллаха', '真主之名', 'Jina la Allah',
  ],
  'dailySeerah': [
    'Daily Seerah', 'السيرة اليومية', 'Sîra du jour', 'Sîra diaria',
    'Tägliche Sira', 'Günlük Siyer', 'روزانہ سیرت', 'Sirah harian',
    'Sirah harian', 'रोज़ की सीरत', 'প্রতিদিনের সীরাত', 'سیره روزانه',
    'Сира на каждый день', '每日先知传记', 'Sira ya kila siku',
  ],
  'part': [
    'Part', 'الجزء', 'Partie', 'Parte', 'Teil', 'Bölüm', 'حصہ', 'Bagian',
    'Bahagian', 'भाग', 'অংশ', 'بخش', 'Часть', '课程', 'Sehemu',
  ],
  'completed': [
    'completed', 'مكتمل', 'terminées', 'completadas', 'abgeschlossen',
    'tamamlandı', 'مکمل', 'selesai', 'selesai', 'पूरे', 'সম্পন্ন',
    'کامل شده', 'пройдено', '已完成', 'zimekamilika',
  ],
  'tasbeeh': [
    'Tasbeeh', 'التسبيح', 'Tasbih', 'Tasbih', 'Tasbih', 'Tesbih', 'تسبیح',
    'Tasbih', 'Tasbih', 'तस्बीह', 'তাসবিহ', 'تسبیح', 'Тасбих', '赞念',
    'Tasbihi',
  ],
  'verse': [
    'Verse', 'الآية', 'Verset', 'Versículo', 'Vers', 'Ayet', 'آیت', 'Ayat',
    'Ayat', 'आयत', 'আয়াত', 'آیه', 'Аят', '经文', 'Aya',
  ],
};

/// [key] in [lang]. English is the fallback.
String hw(String lang, String key) {
  final list = _words[key];
  if (list == null) return key;
  final i = _order.indexOf(lang);
  return list[i < 0 ? 0 : i];
}
