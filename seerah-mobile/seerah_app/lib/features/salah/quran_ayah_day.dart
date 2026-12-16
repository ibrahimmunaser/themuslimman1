/// A complete ayah chosen from the day of the year. The Arabic is the
/// ayah itself. [meaning] is a short rendering in each course language.
class DailyAyah {
  final int surah;
  final int verse;
  final String arabic;
  final Map<String, String> meaning;

  const DailyAyah({
    required this.surah,
    required this.verse,
    required this.arabic,
    required this.meaning,
  });

  String meaningFor(String lang) => meaning[lang] ?? meaning['en']!;
}

const kDailyAyahs = <DailyAyah>[
  DailyAyah(
    surah: 1,
    verse: 2,
    arabic: 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ',
    meaning: {
      'en': 'All praise is for Allah, Lord of all worlds.',
      'ar': 'الحمد لله رب العالمين',
      'fr': "Louange à Allah, Seigneur de l'univers.",
      'es': 'Alabado sea Alá, Señor de los mundos.',
      'de': 'Alles Lob gebührt Allah, dem Herrn der Welten.',
      'tr': 'Hamd, âlemlerin Rabbi Allah’adır.',
      'ur': 'تمام تعریف اللہ کے لیے ہے جو تمام جہانوں کا رب ہے۔',
      'id': 'Segala puji bagi Allah, Tuhan seluruh alam.',
      'ms': 'Segala puji bagi Allah, Tuhan sekalian alam.',
      'hi': 'सारी प्रशंसा अल्लाह के लिए है, जो सारे संसार का रब है।',
      'bn': 'সমস্ত প্রশংসা আল্লাহর, যিনি সকল জগতের রব।',
      'fa': 'ستایش از آنِ خداست، پروردگار جهانیان.',
      'ru': 'Хвала Аллаху, Господу миров.',
      'zh': '一切赞颂全归真主，众世界的主。',
      'sw': 'Sifa njema zote ni za Mwenyezi Mungu, Mola wa walimwengu.',
    },
  ),
  DailyAyah(
    surah: 112,
    verse: 1,
    arabic: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ',
    meaning: {
      'en': 'Say, He is Allah, the One.',
      'ar': 'قل هو الله أحد',
      'fr': "Dis : Il est Allah, l'Unique.",
      'es': 'Di: Él es Alá, el Único.',
      'de': 'Sprich: Er ist Allah, der Eine.',
      'tr': 'De ki: O, Allah’tır, bir tektir.',
      'ur': 'کہو، وہ اللہ ایک ہے۔',
      'id': 'Katakanlah, Dialah Allah Yang Maha Esa.',
      'ms': 'Katakanlah, Dialah Allah Yang Esa.',
      'hi': 'कहो, वह अल्लाह एक है।',
      'bn': 'বলো, তিনি আল্লাহ, এক।',
      'fa': 'بگو او خداوند یکتاست.',
      'ru': 'Скажи: Он — Аллах, Единый.',
      'zh': '你说：他是独一的真主。',
      'sw': 'Sema, Yeye ni Mwenyezi Mungu, Mmoja.',
    },
  ),
  DailyAyah(
    surah: 112,
    verse: 2,
    arabic: 'ٱللَّهُ ٱلصَّمَدُ',
    meaning: {
      'en': 'Allah, the Eternal Refuge.',
      'ar': 'الله الصمد',
      'fr': 'Allah, celui dont toute chose dépend.',
      'es': 'Alá, el Eterno refugio.',
      'de': 'Allah, der Beständige.',
      'tr': 'Allah, Samed’dir.',
      'ur': 'اللہ بے نیاز ہے۔',
      'id': 'Allah tempat bergantung segala sesuatu.',
      'ms': 'Allah tempat bergantung segala-galanya.',
      'hi': 'अल्लाह, सबका आश्रय।',
      'bn': 'আল্লাহ, চির আশ্রয়।',
      'fa': 'خداوند بی‌نیاز.',
      'ru': 'Аллах, Вечный.',
      'zh': '真主是万物所仰赖的。',
      'sw': 'Mwenyezi Mungu, Mtegemewa.',
    },
  ),
  DailyAyah(
    surah: 112,
    verse: 3,
    arabic: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
    meaning: {
      'en': 'He neither begets nor is born.',
      'ar': 'لم يلد ولم يولد',
      'fr': "Il n'a pas engendré et n'a pas été engendré.",
      'es': 'No ha engendrado ni ha sido engendrado.',
      'de': 'Er zeugt nicht und ist nicht gezeugt.',
      'tr': 'Doğurmamış ve doğurulmamıştır.',
      'ur': 'نہ اس نے جنا اور نہ وہ جنا گیا۔',
      'id': 'Dia tidak beranak dan tidak pula diperanakkan.',
      'ms': 'Dia tidak beranak dan Dia tidak diperanakkan.',
      'hi': 'उसने न जन्म दिया और न वह जन्मा।',
      'bn': 'তিনি জন্ম দেননি এবং জন্ম নেননি।',
      'fa': 'نه زاده است و نه زاده شده.',
      'ru': 'Он не родил и не был рождён.',
      'zh': '他没有生育，也没有被生育。',
      'sw': 'Hakuzaa wala hakuzaliwa.',
    },
  ),
  DailyAyah(
    surah: 112,
    verse: 4,
    arabic: 'وَلَمْ يَكُن لَّهُۥ كُفُوًا أَحَدٌ',
    meaning: {
      'en': 'And there is none equal to Him.',
      'ar': 'ولم يكن له كفوا أحد',
      'fr': "Et nul n'est égal à Lui.",
      'es': 'Y no hay nadie igual a Él.',
      'de': 'Und niemand ist Ihm gleich.',
      'tr': 'Hiçbir şey O’na denk değildir.',
      'ur': 'اور کوئی اس کا ہمسر نہیں۔',
      'id': 'Dan tidak ada sesuatu yang setara dengan-Nya.',
      'ms': 'Dan tiada apa-apa yang setara dengan-Nya.',
      'hi': 'और कोई उसके समान नहीं।',
      'bn': 'এবং কেউ তার সমকক্ষ নয়।',
      'fa': 'و هیچ‌کس همتای او نیست.',
      'ru': 'И нет никого, равного Ему.',
      'zh': '没有谁能与他相比。',
      'sw': 'Wala hakuna yeyote anayefanana Naye.',
    },
  ),
  DailyAyah(
    surah: 94,
    verse: 5,
    arabic: 'فَإِنَّ مَعَ ٱلْعُسْرِ يُسْرًا',
    meaning: {
      'en': 'For indeed, with hardship comes ease.',
      'ar': 'فإن مع العسر يسرا',
      'fr': 'Certes, avec la peine vient une aisance.',
      'es': 'En verdad, con la dificultad llega el alivio.',
      'de': 'Denn gewiss, mit der Schwierigkeit kommt Erleichterung.',
      'tr': 'Şüphesiz zorlukla beraber bir kolaylık vardır.',
      'ur': 'بے شک مشکل کے ساتھ آسانی ہے۔',
      'id': 'Sesungguhnya bersama kesulitan ada kemudahan.',
      'ms': 'Sesungguhnya beserta kesukaran ada kemudahan.',
      'hi': 'निश्चय ही कठिनाई के साथ आसानी है।',
      'bn': 'নিশ্চয়ই কষ্টের সাথে স্বস্তি আছে।',
      'fa': 'قطعاً با سختی، آسانی است.',
      'ru': 'Воистину, за тягостью следует облегчение.',
      'zh': '的确，困难伴随着容易。',
      'sw': 'Hakika pamoja na shida kuna wepesi.',
    },
  ),
  DailyAyah(
    surah: 103,
    verse: 1,
    arabic: 'وَٱلْعَصْرِ',
    meaning: {
      'en': 'By time.',
      'ar': 'والعصر',
      'fr': 'Par le temps.',
      'es': 'Por el tiempo.',
      'de': 'Bei der Zeit.',
      'tr': 'Asra yemin olsun.',
      'ur': 'زمانے کی قسم۔',
      'id': 'Demi masa.',
      'ms': 'Demi waktu.',
      'hi': 'समय की कसम।',
      'bn': 'সময়ের শপথ।',
      'fa': 'سوگند به زمان.',
      'ru': 'Клянусь временем.',
      'zh': '以时光盟誓。',
      'sw': 'Naapa kwa wakati.',
    },
  ),
];

/// Same ayah for the whole local day. The year starts at day 0.
DailyAyah ayahForDate(DateTime date) {
  final start = DateTime(date.year, 1, 1);
  final index = date.difference(start).inDays;
  final n = kDailyAyahs.length;
  return kDailyAyahs[((index % n) + n) % n];
}
