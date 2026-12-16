import 'package:flutter/material.dart';

import 'quran_gems.dart' show kGemLangs;

/// What the reader has actually done, used to mark challenges complete.
class ChallengeFacts {
  final Set<String> readVerses;
  final Set<int> finishedSurahs;
  final int versesRead;
  final int pagesRead;
  final int daysRead;
  final int longestStreak;
  final int bestWeekVerses;
  final int bestDayVerses;
  final int bestDaySeconds;
  final int bestDayPages;
  final int bestDaySurahs;

  const ChallengeFacts({
    this.readVerses = const {},
    this.finishedSurahs = const {},
    this.versesRead = 0,
    this.pagesRead = 0,
    this.daysRead = 0,
    this.longestStreak = 0,
    this.bestWeekVerses = 0,
    this.bestDayVerses = 0,
    this.bestDaySeconds = 0,
    this.bestDayPages = 0,
    this.bestDaySurahs = 0,
  });

  factory ChallengeFacts.fromDays({
    required Set<String> readVerses,
    required Set<int> finishedSurahs,
    required int versesRead,
    required int pagesRead,
    required List<
      ({String date, int verses, int seconds, int pages, int surahs})
    >
    days,
  }) {
    final dated = <DateTime, int>{};
    var bestVerses = 0;
    var bestSeconds = 0;
    var bestPages = 0;
    var bestSurahs = 0;
    var daysRead = 0;
    for (final day in days) {
      if (day.verses > bestVerses) bestVerses = day.verses;
      if (day.seconds > bestSeconds) bestSeconds = day.seconds;
      if (day.pages > bestPages) bestPages = day.pages;
      if (day.surahs > bestSurahs) bestSurahs = day.surahs;
      if (day.verses > 0) {
        daysRead++;
        final parsed = _parseDate(day.date);
        if (parsed != null) dated[parsed] = day.verses;
      }
    }
    return ChallengeFacts(
      readVerses: readVerses,
      finishedSurahs: finishedSurahs,
      versesRead: versesRead,
      pagesRead: pagesRead,
      daysRead: daysRead,
      longestStreak: _longestStreak(dated.keys.toSet()),
      bestWeekVerses: _bestWeek(dated),
      bestDayVerses: bestVerses,
      bestDaySeconds: bestSeconds,
      bestDayPages: bestPages,
      bestDaySurahs: bestSurahs,
    );
  }
}

DateTime? _parseDate(String raw) {
  final parts = raw.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}

int _longestStreak(Set<DateTime> days) {
  var best = 0;
  for (final start in days) {
    final previous = DateTime(start.year, start.month, start.day - 1);
    if (days.contains(previous)) continue;
    var length = 1;
    var cursor = DateTime(start.year, start.month, start.day + 1);
    while (days.contains(cursor)) {
      length++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    if (length > best) best = length;
  }
  return best;
}

int _bestWeek(Map<DateTime, int> versesByDay) {
  var best = 0;
  for (final start in versesByDay.keys) {
    final end = DateTime(start.year, start.month, start.day + 6);
    var sum = 0;
    for (final entry in versesByDay.entries) {
      final day = entry.key;
      if (!day.isBefore(start) && !day.isAfter(end)) sum += entry.value;
    }
    if (sum > best) best = sum;
  }
  return best;
}

enum ChallengeKind {
  surahs,
  verseSpan,
  verseCount,
  percent,
  pages,
  days,
  streak,
  weekVerses,
  daySeconds,
  daySurahs,
  dayVerses,
}

class QuranChallenge {
  final String id;
  final ChallengeKind kind;
  final int goal;
  final List<int> surahs;
  final int spanSurah;
  final int spanFrom;
  final int spanTo;
  final int openSurah;
  final int openVerse;
  final List<String> names;

  const QuranChallenge({
    required this.id,
    required this.kind,
    required this.names,
    this.goal = 0,
    this.surahs = const [],
    this.spanSurah = 0,
    this.spanFrom = 0,
    this.spanTo = 0,
    required this.openSurah,
    this.openVerse = 1,
  });

  String name(String lang) {
    final index = kGemLangs.indexOf(lang);
    if (index < 0 || index >= names.length) return names.first;
    return names[index];
  }

  bool isMet(ChallengeFacts facts) {
    switch (kind) {
      case ChallengeKind.surahs:
        return surahs.every(facts.finishedSurahs.contains);
      case ChallengeKind.verseSpan:
        for (var ayah = spanFrom; ayah <= spanTo; ayah++) {
          if (!facts.readVerses.contains('$spanSurah:$ayah')) return false;
        }
        return spanTo >= spanFrom;
      case ChallengeKind.verseCount:
        return facts.versesRead >= goal;
      case ChallengeKind.percent:
        return facts.versesRead >= (6236 * goal + 99) ~/ 100;
      case ChallengeKind.pages:
        return facts.pagesRead >= goal;
      case ChallengeKind.days:
        return facts.daysRead >= goal;
      case ChallengeKind.streak:
        return facts.longestStreak >= goal;
      case ChallengeKind.weekVerses:
        return facts.bestWeekVerses >= goal;
      case ChallengeKind.daySeconds:
        return facts.bestDaySeconds >= goal;
      case ChallengeKind.daySurahs:
        return facts.bestDaySurahs >= goal;
      case ChallengeKind.dayVerses:
        return facts.bestDayVerses >= goal;
    }
  }
}

class ChallengeLevel {
  final String id;
  final String letter;
  final List<Color> gradient;
  final List<String> names;
  final List<QuranChallenge> challenges;

  const ChallengeLevel({
    required this.id,
    required this.letter,
    required this.gradient,
    required this.names,
    required this.challenges,
  });

  String name(String lang) {
    final index = kGemLangs.indexOf(lang);
    if (index < 0 || index >= names.length) return names.first;
    return names[index];
  }

  int doneCount(ChallengeFacts facts) =>
      challenges.where((challenge) => challenge.isMet(facts)).length;

  bool get isEmpty => challenges.isEmpty;
}

List<String> _n(
  String en,
  String ar,
  String fr,
  String es,
  String de,
  String tr,
  String ur,
  String id,
  String ms,
  String hi,
  String bn,
  String fa,
  String ru,
  String zh,
  String sw,
) => [en, ar, fr, es, de, tr, ur, id, ms, hi, bn, fa, ru, zh, sw];

const kChallengeLevels = <ChallengeLevel>[
  ChallengeLevel(
    id: 'alif',
    letter: 'ا',
    gradient: [Color(0xFFFFCC80), Color(0xFFFF8A65)],
    names: [
      'Alif Level',
      'مستوى الألف',
      'Niveau Alif',
      'Nivel Alif',
      'Alif-Stufe',
      'Elif seviyesi',
      'الف لیول',
      'Level Alif',
      'Peringkat Alif',
      'अलिफ़ स्तर',
      'আলিফ স্তর',
      'سطح الف',
      'Уровень Алиф',
      '艾利夫级',
      'Kiwango cha Alif',
    ],
    challenges: [
      QuranChallenge(
        id: 'quls',
        kind: ChallengeKind.surahs,
        surahs: [112, 113, 114],
        openSurah: 112,
        names: [
          '3 Quls',
          'المعوذات الثلاث',
          '3 Qul',
          '3 Qul',
          '3 Qul',
          '3 Kul',
          'تین قُل',
          '3 Qul',
          '3 Qul',
          '३ क़ुल',
          '৩ কুল',
          'سه قل',
          '3 Куль',
          '三章求护',
          'Qul 3',
        ],
      ),
      QuranChallenge(
        id: 'one-percent',
        kind: ChallengeKind.percent,
        goal: 1,
        openSurah: 1,
        names: [
          '1% Quran',
          '١٪ من القرآن',
          '1 % du Coran',
          '1 % del Corán',
          '1 % des Koran',
          'Kuran’ın %1’i',
          'قرآن کا ١٪',
          '1% Al-Qur’an',
          '1% Al-Quran',
          'क़ुरआन का 1%',
          'কুরআনের ১%',
          '۱٪ قرآن',
          '1% Корана',
          '古兰经的1%',
          '1% ya Qur’ani',
        ],
      ),
      QuranChallenge(
        id: 'thirty-verses',
        kind: ChallengeKind.verseCount,
        goal: 30,
        openSurah: 1,
        names: [
          '30 Verses',
          '٣٠ آية',
          '30 versets',
          '30 versículos',
          '30 Verse',
          '30 ayet',
          '٣٠ آیات',
          '30 ayat',
          '30 ayat',
          '30 आयतें',
          '৩০ আয়াত',
          '۳۰ آیه',
          '30 аятов',
          '30节',
          'Aya 30',
        ],
      ),
      QuranChallenge(
        id: 'takathur',
        kind: ChallengeKind.surahs,
        surahs: [102],
        openSurah: 102,
        names: [
          'At-Takathur',
          'التكاثر',
          'Sourate At-Takathur',
          'At-Takazur',
          'Sure At-Takathur',
          'Tekasür',
          'التکاثر',
          'At-Takasur',
          'At-Takasur',
          'अत-तकासुर',
          'আত-তাকাসুর',
          'تکاثر',
          'Ат-Такасур',
          '竞赛富庶',
          'At-Takathur',
        ],
      ),
      QuranChallenge(
        id: 'kursi',
        kind: ChallengeKind.verseSpan,
        spanSurah: 2,
        spanFrom: 255,
        spanTo: 255,
        openSurah: 2,
        openVerse: 255,
        names: [
          'Ayatul Kursi',
          'آية الكرسي',
          'Ayat al-Kursi',
          'Ayatul Kursi',
          'Ayat al-Kursi',
          'Ayetel Kürsi',
          'آیت الکرسی',
          'Ayat Kursi',
          'Ayat Kursi',
          'आयतुल कुर्सी',
          'আয়াতুল কুরসি',
          'آیة الکرسی',
          'Аят аль-Курси',
          '宝座经文',
          'Ayatul Kursi',
        ],
      ),
      QuranChallenge(
        id: 'last-ten',
        kind: ChallengeKind.surahs,
        surahs: [105, 106, 107, 108, 109, 110, 111, 112, 113, 114],
        openSurah: 105,
        names: [
          'Last 10',
          'آخر عشر',
          'Les 10 dernières',
          'Las 10 últimas',
          'Die letzten 10',
          'Son 10',
          'آخری دس',
          '10 terakhir',
          '10 terakhir',
          'आखिरी 10',
          'শেষ ১০',
          'ده سوره آخر',
          'Последние 10',
          '最后10章',
          '10 za mwisho',
        ],
      ),
      QuranChallenge(
        id: 'qariah',
        kind: ChallengeKind.surahs,
        surahs: [101],
        openSurah: 101,
        names: [
          'Al-Qariah',
          'القارعة',
          'Al-Qari‘ah',
          'Al-Qariah',
          'Al-Qari‘a',
          'Karia',
          'القارعہ',
          'Al-Qari‘ah',
          'Al-Qari‘ah',
          'अल-क़ारिआ',
          'আল-ক্বারিয়াহ',
          'قارعه',
          'Аль-Кариа',
          '大难',
          'Al-Qariah',
        ],
      ),
      QuranChallenge(
        id: 'longest',
        kind: ChallengeKind.verseSpan,
        spanSurah: 2,
        spanFrom: 282,
        spanTo: 282,
        openSurah: 2,
        openVerse: 282,
        names: [
          'Longest verse',
          'أطول آية',
          'Le plus long verset',
          'El versículo más largo',
          'Der längste Vers',
          'En uzun ayet',
          'سب سے لمبی آیت',
          'Ayat terpanjang',
          'Ayat terpanjang',
          'सबसे लंबी आयत',
          'দীর্ঘতম আয়াত',
          'طولانی‌ترین آیه',
          'Самый длинный аят',
          '最长的一节',
          'Aya ndefu zaidi',
        ],
      ),
      QuranChallenge(
        id: 'one-juz',
        kind: ChallengeKind.pages,
        goal: 20,
        openSurah: 1,
        names: [
          '1 Juz',
          'جزء واحد',
          '1 juz',
          '1 juz',
          '1 Dschuz',
          '1 cüz',
          'ایک پارہ',
          '1 juz',
          '1 juz',
          '1 जुज़',
          '১ জুয',
          'یک جزء',
          '1 джуз',
          '1卷',
          'Juz 1',
        ],
      ),
    ],
  ),
  ChallengeLevel(
    id: 'laam',
    letter: 'ل',
    gradient: [Color(0xFFF8BBD0), Color(0xFFF48FB1)],
    names: [
      'Laam Level',
      'مستوى اللام',
      'Niveau Lam',
      'Nivel Lam',
      'Lam-Stufe',
      'Lam seviyesi',
      'لام لیول',
      'Level Lam',
      'Peringkat Lam',
      'लाम स्तर',
      'লাম স্তর',
      'سطح لام',
      'Уровень Лям',
      '俩目级',
      'Kiwango cha Lam',
    ],
    challenges: [
      QuranChallenge(
        id: 'fifty',
        kind: ChallengeKind.verseCount,
        goal: 50,
        openSurah: 1,
        names: [
          '50 verses',
          '٥٠ آية',
          '50 versets',
          '50 versículos',
          '50 Verse',
          '50 ayet',
          '٥٠ آیات',
          '50 ayat',
          '50 ayat',
          '50 आयतें',
          '৫০ আয়াত',
          '۵۰ آیه',
          '50 аятов',
          '50节',
          'Aya 50',
        ],
      ),
      QuranChallenge(
        id: 'mulk',
        kind: ChallengeKind.surahs,
        surahs: [67],
        openSurah: 67,
        names: [
          'Al-Mulk',
          'الملك',
          'Al-Mulk',
          'Al-Mulk',
          'Al-Mulk',
          'Mülk',
          'الملک',
          'Al-Mulk',
          'Al-Mulk',
          'अल-मुल्क',
          'আল-মুলক',
          'ملک',
          'Аль-Мульк',
          '国权',
          'Al-Mulk',
        ],
      ),
      QuranChallenge(
        id: 'three-percent',
        kind: ChallengeKind.percent,
        goal: 3,
        openSurah: 1,
        names: [
          '3% Quran',
          '٣٪ من القرآن',
          '3 % du Coran',
          '3 % del Corán',
          '3 % des Koran',
          'Kuran’ın %3’ü',
          'قرآن کا ٣٪',
          '3% Al-Qur’an',
          '3% Al-Quran',
          'क़ुरआन का 3%',
          'কুরআনের ৩%',
          '۳٪ قرآن',
          '3% Корана',
          '古兰经的3%',
          '3% ya Qur’ani',
        ],
      ),
      QuranChallenge(
        id: 'thirty-days',
        kind: ChallengeKind.days,
        goal: 30,
        openSurah: 1,
        names: [
          '30 Days',
          '٣٠ يومًا',
          '30 jours',
          '30 días',
          '30 Tage',
          '30 gün',
          '٣٠ دن',
          '30 hari',
          '30 hari',
          '30 दिन',
          '৩০ দিন',
          '۳۰ روز',
          '30 дней',
          '30天',
          'Siku 30',
        ],
      ),
      QuranChallenge(
        id: 'isra',
        kind: ChallengeKind.surahs,
        surahs: [17],
        openSurah: 17,
        names: [
          'Al-Isra',
          'الإسراء',
          'Al-Isra',
          'Al-Isra',
          'Al-Isra',
          'İsra',
          'الاسراء',
          'Al-Isra',
          'Al-Isra',
          'अल-इसरा',
          'আল-ইসরা',
          'اسراء',
          'Аль-Исра',
          '夜行',
          'Al-Isra',
        ],
      ),
      QuranChallenge(
        id: 'yasin',
        kind: ChallengeKind.surahs,
        surahs: [36],
        openSurah: 36,
        names: [
          'Ya-Sin',
          'يس',
          'Ya-Sin',
          'Ya Sin',
          'Ya-Sin',
          'Yasin',
          'یٰس',
          'Yasin',
          'Yasin',
          'या-सीन',
          'ইয়াসীন',
          'یس',
          'Йа Син',
          '雅辛',
          'Ya-Sin',
        ],
      ),
      QuranChallenge(
        id: 'five-pages',
        kind: ChallengeKind.pages,
        goal: 5,
        openSurah: 1,
        names: [
          '5 pages',
          '٥ صفحات',
          '5 pages lues',
          '5 páginas',
          '5 Seiten',
          '5 sayfa',
          '٥ صفحات',
          '5 halaman',
          '5 halaman',
          '5 पृष्ठ',
          '৫ পৃষ্ঠা',
          '۵ صفحه',
          '5 страниц',
          '5页',
          'Kurasa 5',
        ],
      ),
      QuranChallenge(
        id: 'weekly-juz',
        kind: ChallengeKind.weekVerses,
        goal: 200,
        openSurah: 1,
        names: [
          'Weekly Juz',
          'جزء في أسبوع',
          'Un juz par semaine',
          'Un juz por semana',
          'Ein Dschuz pro Woche',
          'Haftalık cüz',
          'ہفتہ وار پارہ',
          'Juz seminggu',
          'Juz seminggu',
          'साप्ताहिक जुज़',
          'সাপ্তাহিক জুয',
          'جزء هفتگی',
          'Джуз за неделю',
          '每周一卷',
          'Juz ya wiki',
        ],
      ),
      QuranChallenge(
        id: 'rahman',
        kind: ChallengeKind.surahs,
        surahs: [55],
        openSurah: 55,
        names: [
          'Ar-Rahman',
          'الرحمن',
          'Ar-Rahman',
          'Ar-Rahman',
          'Ar-Rahman',
          'Rahman',
          'الرحمن',
          'Ar-Rahman',
          'Ar-Rahman',
          'अर-रहमान',
          'আর-রাহমান',
          'رحمن',
          'Ар-Рахман',
          '至仁主',
          'Ar-Rahman',
        ],
      ),
    ],
  ),
  ChallengeLevel(
    id: 'meem',
    letter: 'م',
    gradient: [Color(0xFFC8E6C9), Color(0xFF81C784)],
    names: [
      'Meem Level',
      'مستوى الميم',
      'Niveau Mim',
      'Nivel Mim',
      'Mim-Stufe',
      'Mim seviyesi',
      'میم لیول',
      'Level Mim',
      'Peringkat Mim',
      'मीम स्तर',
      'মীম স্তর',
      'سطح میم',
      'Уровень Мим',
      '米姆级',
      'Kiwango cha Mim',
    ],
    challenges: [
      QuranChallenge(
        id: 'amma',
        kind: ChallengeKind.surahs,
        surahs: [
          78,
          79,
          80,
          81,
          82,
          83,
          84,
          85,
          86,
          87,
          88,
          89,
          90,
          91,
          92,
          93,
          94,
          95,
          96,
          97,
          98,
          99,
          100,
          101,
          102,
          103,
          104,
          105,
          106,
          107,
          108,
          109,
          110,
          111,
          112,
          113,
          114,
        ],
        openSurah: 78,
        names: [
          'Juz Amma',
          'جزء عم',
          'Juz Amma',
          'Juz Amma',
          'Dschuz Amma',
          'Amme cüzü',
          'پارہ عم',
          'Juz Amma',
          'Juz Amma',
          'जुज़ अम्मा',
          'জুয আম্মা',
          'جزء عم',
          'Джуз Амма',
          '阿玛卷',
          'Juz Amma',
        ],
      ),
      QuranChallenge(
        id: 'hundred',
        kind: ChallengeKind.verseCount,
        goal: 100,
        openSurah: 1,
        names: [
          '100 Verses',
          '١٠٠ آية',
          '100 versets',
          '100 versículos',
          '100 Verse',
          '100 ayet',
          '١٠٠ آیات',
          '100 ayat',
          '100 ayat',
          '100 आयतें',
          '১০০ আয়াত',
          '۱۰۰ آیه',
          '100 аятов',
          '100节',
          'Aya 100',
        ],
      ),
      QuranChallenge(
        id: 'baqarah-24',
        kind: ChallengeKind.verseSpan,
        spanSurah: 2,
        spanFrom: 1,
        spanTo: 24,
        openSurah: 2,
        names: [
          'Baqarah 24',
          'البقرة ٢٤',
          'Baqara 24',
          'Baqara 24',
          'Baqara 24',
          'Bakara 24',
          'بقرہ ٢٤',
          'Baqarah 24',
          'Baqarah 24',
          'बक़रा 24',
          'বাকারাহ ২৪',
          'بقره ۲۴',
          'Бакара 24',
          '黄牛章24',
          'Baqarah 24',
        ],
      ),
      QuranChallenge(
        id: 'seven-days',
        kind: ChallengeKind.days,
        goal: 7,
        openSurah: 1,
        names: [
          '7 Days',
          '٧ أيام',
          '7 jours',
          '7 días',
          '7 Tage',
          '7 gün',
          '٧ دن',
          '7 hari',
          '7 hari',
          '7 दिन',
          '৭ দিন',
          '۷ روز',
          '7 дней',
          '7天',
          'Siku 7',
        ],
      ),
      QuranChallenge(
        id: 'juz-hour',
        kind: ChallengeKind.daySeconds,
        goal: 3600,
        openSurah: 1,
        names: [
          'Juz Hour',
          'ساعة للجزء',
          'Une heure de juz',
          'Una hora de juz',
          'Eine Dschuz-Stunde',
          'Bir cüz saati',
          'پارے کی گھڑی',
          'Jam juz',
          'Jam juz',
          'जुज़ का घंटा',
          'জুযের ঘণ্টা',
          'ساعت جزء',
          'Час джуза',
          '一卷一小时',
          'Saa ya juz',
        ],
      ),
      QuranChallenge(
        id: 'ten-percent',
        kind: ChallengeKind.percent,
        goal: 10,
        openSurah: 1,
        names: [
          '10% Quran',
          '١٠٪ من القرآن',
          '10 % du Coran',
          '10 % del Corán',
          '10 % des Koran',
          'Kuran’ın %10’u',
          'قرآن کا ١٠٪',
          '10% Al-Qur’an',
          '10% Al-Quran',
          'क़ुरआन का 10%',
          'কুরআনের ১০%',
          '۱۰٪ قرآن',
          '10% Корана',
          '古兰经的10%',
          '10% ya Qur’ani',
        ],
      ),
      QuranChallenge(
        id: 'cave',
        kind: ChallengeKind.surahs,
        surahs: [18],
        openSurah: 18,
        names: [
          'The Cave',
          'الكهف',
          'La Caverne',
          'La Cueva',
          'Die Höhle',
          'Kehf',
          'کہف',
          'Al-Kahf',
          'Al-Kahf',
          'गुफा',
          'গুহা',
          'کهف',
          'Пещера',
          '山洞',
          'Pango',
        ],
      ),
      QuranChallenge(
        id: 'ten-pages',
        kind: ChallengeKind.pages,
        goal: 10,
        openSurah: 1,
        names: [
          '10 pages',
          '١٠ صفحات',
          '10 pages lues',
          '10 páginas',
          '10 Seiten',
          '10 sayfa',
          '١٠ صفحات',
          '10 halaman',
          '10 halaman',
          '10 पृष्ठ',
          '১০ পৃষ্ঠা',
          '۱۰ صفحه',
          '10 страниц',
          '10页',
          'Kurasa 10',
        ],
      ),
      QuranChallenge(
        id: 'luqman',
        kind: ChallengeKind.surahs,
        surahs: [31],
        openSurah: 31,
        names: [
          'Luqman',
          'لقمان',
          'Luqman',
          'Luqman',
          'Luqman',
          'Lokman',
          'لقمان',
          'Luqman',
          'Luqman',
          'लुक़मान',
          'লুকমান',
          'لقمان',
          'Лукман',
          '鲁格曼',
          'Luqman',
        ],
      ),
      QuranChallenge(
        id: 'quran-2',
        kind: ChallengeKind.surahs,
        surahs: [2],
        openSurah: 2,
        names: [
          'Quran 2',
          'سورة البقرة',
          'Sourate 2',
          'Sura 2',
          'Sure 2',
          'Sure 2',
          'سورہ ٢',
          'Surah 2',
          'Surah 2',
          'सूरह 2',
          'সূরা ২',
          'سوره ۲',
          'Сура 2',
          '第2章',
          'Sura 2',
        ],
      ),
    ],
  ),
  ChallengeLevel(
    id: 'wow',
    letter: 'و',
    gradient: [Color(0xFFD1C4E9), Color(0xFFB39DDB)],
    names: [
      'Wow Level',
      'مستوى الواو',
      'Niveau Waw',
      'Nivel Waw',
      'Waw-Stufe',
      'Vav seviyesi',
      'واو لیول',
      'Level Waw',
      'Peringkat Waw',
      'वाव स्तर',
      'ওয়াও স্তর',
      'سطح واو',
      'Уровень Вав',
      '瓦乌级',
      'Kiwango cha Waw',
    ],
    challenges: [
      QuranChallenge(
        id: 'three-day',
        kind: ChallengeKind.streak,
        goal: 3,
        openSurah: 1,
        names: [
          '3 Day',
          '٣ أيام متتالية',
          '3 jours de suite',
          '3 días seguidos',
          '3 Tage in Folge',
          '3 gün üst üste',
          'لگاتار ٣ دن',
          '3 hari beruntun',
          '3 hari berturut',
          'लगातार 3 दिन',
          'টানা ৩ দিন',
          '۳ روز پیاپی',
          '3 дня подряд',
          '连续3天',
          'Siku 3 mfululizo',
        ],
      ),
      QuranChallenge(
        id: 'ten-in-one',
        kind: ChallengeKind.daySurahs,
        goal: 10,
        openSurah: 78,
        names: [
          '10 in 1',
          '١٠ في يوم',
          '10 en un jour',
          '10 en un día',
          '10 an einem Tag',
          '1 günde 10',
          'ایک دن میں ١٠',
          '10 dalam 1 hari',
          '10 dalam 1 hari',
          '1 दिन में 10',
          '১ দিনে ১০',
          '۱۰ در یک روز',
          '10 за день',
          '一天10章',
          '10 kwa siku 1',
        ],
      ),
      QuranChallenge(
        id: 'one-sitting',
        kind: ChallengeKind.daySeconds,
        goal: 1200,
        openSurah: 1,
        names: [
          '1 sitting',
          'جلسة واحدة',
          'Une séance',
          'Una sesión',
          'Eine Sitzung',
          'Tek oturuş',
          'ایک نشست',
          '1 duduk',
          '1 duduk',
          'एक बैठक',
          'এক বসা',
          'یک نشست',
          'Одно сидение',
          '一次坐读',
          'Kikao 1',
        ],
      ),
      QuranChallenge(
        id: 'hundred-a-day',
        kind: ChallengeKind.dayVerses,
        goal: 100,
        openSurah: 1,
        names: [
          '100 a day',
          '١٠٠ في اليوم',
          '100 par jour',
          '100 al día',
          '100 am Tag',
          'Günde 100',
          'روزانہ ١٠٠',
          '100 sehari',
          '100 sehari',
          'रोज 100',
          'দিনে ১০০',
          '۱۰۰ در روز',
          '100 в день',
          '每天100节',
          '100 kwa siku',
        ],
      ),
    ],
  ),
];
