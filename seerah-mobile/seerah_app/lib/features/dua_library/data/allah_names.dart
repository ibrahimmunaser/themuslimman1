import 'allah_name_meanings.dart';
import 'allah_name_meanings_id.dart';
import 'allah_name_meanings_sw_hi.dart';

/// True when the name's meaning is written in [lang].
bool allahNamesUseLocalMeaning(String lang) =>
    lang == 'en' ||
    lang == 'id' ||
    kAllahNameMeanings.containsKey(lang) ||
    kAllahNameMeaningsSwHi.containsKey(lang);

/// The meaning shown for [name] in [lang].
String allahNameMeaning(String lang, AllahName name) {
  if (lang == 'id') return kAllahNameMeaningsId[name.number - 1];
  final list = kAllahNameMeanings[lang] ?? kAllahNameMeaningsSwHi[lang];
  if (list != null) return list[name.number - 1];
  return name.meaning;
}

/// The ninety-nine names in the hadith recorded in
/// Jami' at-Tirmidhi 3507, in that order.
///
/// [AllahName.meaning] is the established English gloss of the
/// name. [AllahName.quran] is a verse where that name itself
/// appears. Names without one are still in the hadith; no
/// verse is guessed for them.
class AllahName {
  final int number;
  final String arabic;
  final String transliteration;
  final String meaning;
  final String? quran;
  const AllahName(
    this.number,
    this.arabic,
    this.transliteration,
    this.meaning, [
    this.quran,
  ]);
}

const kAllahNames = <AllahName>[
  // These two glosses match the Quran preview's Bismillah:
  // "the Most Gracious, the Most Merciful."
  AllahName(1, 'الرحمن', 'Ar-Rahman', 'The Most Gracious', '59:22'),
  AllahName(2, 'الرحيم', 'Ar-Rahim', 'The Most Merciful', '59:22'),
  AllahName(3, 'الملك', 'Al-Malik', 'The King', '59:23'),
  AllahName(4, 'القدوس', 'Al-Quddus', 'The Holy', '59:23'),
  AllahName(5, 'السلام', 'As-Salam', 'The Source of Peace', '59:23'),
  AllahName(6, 'المؤمن', "Al-Mu'min", 'The Granter of Security', '59:23'),
  AllahName(7, 'المهيمن', 'Al-Muhaymin', 'The Guardian', '59:23'),
  AllahName(8, 'العزيز', 'Al-Aziz', 'The Almighty', '59:23'),
  AllahName(9, 'الجبار', 'Al-Jabbar', 'The Compeller', '59:23'),
  AllahName(10, 'المتكبر', 'Al-Mutakabbir', 'The Supreme', '59:23'),
  AllahName(11, 'الخالق', 'Al-Khaliq', 'The Creator', '59:24'),
  AllahName(12, 'البارئ', "Al-Bari'", 'The Maker', '59:24'),
  AllahName(13, 'المصور', 'Al-Musawwir', 'The Fashioner', '59:24'),
  AllahName(14, 'الغفار', 'Al-Ghaffar', 'The Ever-Forgiving', '20:82'),
  AllahName(15, 'القهار', 'Al-Qahhar', 'The Subduer', '13:16'),
  AllahName(16, 'الوهاب', 'Al-Wahhab', 'The Bestower', '3:8'),
  AllahName(17, 'الرزاق', 'Ar-Razzaq', 'The Provider', '51:58'),
  AllahName(18, 'الفتاح', 'Al-Fattah', 'The Opener', '34:26'),
  AllahName(19, 'العليم', "Al-'Alim", 'The All-Knowing', '34:26'),
  AllahName(20, 'القابض', 'Al-Qabid', 'The Withholder', null),
  AllahName(21, 'الباسط', 'Al-Basit', 'The Expander', null),
  AllahName(22, 'الخافض', 'Al-Khafid', 'The Abaser', null),
  AllahName(23, 'الرافع', "Ar-Rafi'", 'The Exalter', null),
  AllahName(24, 'المعز', "Al-Mu'izz", 'The Giver of Honor', null),
  AllahName(25, 'المذل', 'Al-Mudhill', 'The Humiliator', null),
  AllahName(26, 'السميع', "As-Sami'", 'The All-Hearing', '17:1'),
  AllahName(27, 'البصير', 'Al-Basir', 'The All-Seeing', '17:1'),
  AllahName(28, 'الحكم', 'Al-Hakam', 'The Judge', null),
  AllahName(29, 'العدل', "Al-'Adl", 'The Just', null),
  AllahName(30, 'اللطيف', 'Al-Latif', 'The Subtle', '6:103'),
  AllahName(31, 'الخبير', 'Al-Khabir', 'The All-Aware', '6:103'),
  AllahName(32, 'الحليم', 'Al-Halim', 'The Forbearing', '2:225'),
  AllahName(33, 'العظيم', "Al-'Azim", 'The Magnificent', '2:255'),
  AllahName(34, 'الغفور', 'Al-Ghafur', 'The Forgiving', '2:173'),
  AllahName(35, 'الشكور', 'Ash-Shakur', 'The Appreciative', '35:30'),
  AllahName(36, 'العلي', "Al-'Ali", 'The Most High', '2:255'),
  AllahName(37, 'الكبير', 'Al-Kabir', 'The Greatest', '22:62'),
  AllahName(38, 'الحفيظ', 'Al-Hafiz', 'The Preserver', '34:21'),
  AllahName(39, 'المقيت', 'Al-Muqit', 'The Sustainer', '4:85'),
  AllahName(40, 'الحسيب', 'Al-Hasib', 'The Reckoner', '4:86'),
  AllahName(41, 'الجليل', 'Al-Jalil', 'The Majestic', null),
  AllahName(42, 'الكريم', 'Al-Karim', 'The Generous', '27:40'),
  AllahName(43, 'الرقيب', 'Ar-Raqib', 'The Watchful', '4:1'),
  AllahName(44, 'المجيب', 'Al-Mujib', 'The Responsive', '11:61'),
  AllahName(45, 'الواسع', "Al-Wasi'", 'The All-Encompassing', '2:247'),
  AllahName(46, 'الحكيم', 'Al-Hakim', 'The Wise', '2:32'),
  AllahName(47, 'الودود', 'Al-Wadud', 'The Loving', '85:14'),
  AllahName(48, 'المجيد', 'Al-Majid', 'The Glorious', '11:73'),
  AllahName(49, 'الباعث', "Al-Ba'ith", 'The Resurrector', null),
  AllahName(50, 'الشهيد', 'Ash-Shahid', 'The Witness', '4:79'),
  AllahName(51, 'الحق', 'Al-Haqq', 'The Truth', '22:62'),
  AllahName(52, 'الوكيل', 'Al-Wakil', 'The Trustee', '3:173'),
  AllahName(53, 'القوي', 'Al-Qawi', 'The Strong', '22:40'),
  AllahName(54, 'المتين', 'Al-Matin', 'The Firm', '51:58'),
  AllahName(55, 'الولي', 'Al-Waliyy', 'The Protecting Friend', '42:9'),
  AllahName(56, 'الحميد', 'Al-Hamid', 'The Praiseworthy', '22:64'),
  AllahName(57, 'المحصي', 'Al-Muhsi', 'The Accounter', null),
  AllahName(58, 'المبدئ', "Al-Mubdi'", 'The Originator', null),
  AllahName(59, 'المعيد', "Al-Mu'id", 'The Restorer', null),
  AllahName(60, 'المحيي', 'Al-Muhyi', 'The Giver of Life', null),
  AllahName(61, 'المميت', 'Al-Mumit', 'The Bringer of Death', null),
  AllahName(62, 'الحي', 'Al-Hayy', 'The Ever-Living', '2:255'),
  AllahName(63, 'القيوم', 'Al-Qayyum', 'The Self-Sustaining', '2:255'),
  AllahName(64, 'الواجد', 'Al-Wajid', 'The Finder', null),
  AllahName(65, 'الماجد', 'Al-Maajid', 'The All-Glorious', null),
  AllahName(66, 'الواحد', 'Al-Wahid', 'The One', '13:16'),
  AllahName(67, 'الأحد', 'Al-Ahad', 'The Unique', '112:1'),
  AllahName(68, 'الصمد', 'As-Samad', 'The Eternal', '112:2'),
  AllahName(69, 'القادر', 'Al-Qadir', 'The Able', '6:65'),
  AllahName(70, 'المقتدر', 'Al-Muqtadir', 'The Determiner', '18:45'),
  AllahName(71, 'المقدم', 'Al-Muqaddim', 'The Expediter', null),
  AllahName(72, 'المؤخر', "Al-Mu'akhkhir", 'The Delayer', null),
  AllahName(73, 'الأول', 'Al-Awwal', 'The First', '57:3'),
  AllahName(74, 'الآخر', 'Al-Akhir', 'The Last', '57:3'),
  AllahName(75, 'الظاهر', 'Az-Zahir', 'The Manifest', '57:3'),
  AllahName(76, 'الباطن', 'Al-Batin', 'The Hidden', '57:3'),
  AllahName(77, 'الوالي', 'Al-Wali', 'The Governor', null),
  AllahName(78, 'المتعال', "Al-Muta'ali", 'The Most Exalted', '13:9'),
  AllahName(79, 'البر', 'Al-Barr', 'The Source of Goodness', '52:28'),
  AllahName(80, 'التواب', 'At-Tawwab', 'The Accepter of Repentance', '2:37'),
  AllahName(81, 'المنتقم', 'Al-Muntaqim', 'The Avenger', null),
  AllahName(82, 'العفو', "Al-'Afuww", 'The Pardoner', '4:149'),
  AllahName(83, 'الرؤوف', "Ar-Ra'uf", 'The Kind', '2:143'),
  AllahName(
    84,
    'مالك الملك',
    'Malik al-Mulk',
    'Owner of all Sovereignty',
    '3:26',
  ),
  AllahName(
    85,
    'ذو الجلال والإكرام',
    'Dhul-Jalali wal-Ikram',
    'Lord of Majesty and Honor',
    '55:27',
  ),
  AllahName(86, 'المقسط', 'Al-Muqsit', 'The Equitable', null),
  AllahName(87, 'الجامع', "Al-Jami'", 'The Gatherer', null),
  AllahName(88, 'الغني', 'Al-Ghani', 'The Self-Sufficient', '22:64'),
  AllahName(89, 'المغني', 'Al-Mughni', 'The Enricher', null),
  AllahName(90, 'المانع', "Al-Mani'", 'The Preventer', null),
  AllahName(91, 'الضار', 'Ad-Darr', 'The Harmer', null),
  AllahName(92, 'النافع', "An-Nafi'", 'The Benefiter', null),
  AllahName(93, 'النور', 'An-Nur', 'The Light', '24:35'),
  AllahName(94, 'الهادي', 'Al-Hadi', 'The Guide', null),
  AllahName(95, 'البديع', "Al-Badi'", 'The Originator', '2:117'),
  AllahName(96, 'الباقي', 'Al-Baqi', 'The Everlasting', null),
  AllahName(97, 'الوارث', 'Al-Warith', 'The Inheritor', null),
  AllahName(98, 'الرشيد', 'Ar-Rashid', 'The Guide to what is right', null),
  AllahName(99, 'الصبور', 'As-Sabur', 'The Patient', null),
];

final _arabicLetter = RegExp('[\u0621-\u064A]');

/// Drops vowel marks and unifies the alef forms, so a name
/// still matches a du'a that is written with marks.
String normalizeArabic(String input) {
  final stripped = input.replaceAll(RegExp('[\u064B-\u0652\u0670\u0640]'), '');
  return stripped
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا');
}

/// True when [name] stands on its own inside [text], not as
/// part of a longer word.
bool arabicContainsName(String text, String name) {
  final hay = normalizeArabic(text);
  final needle = normalizeArabic(name);
  if (needle.isEmpty) return false;
  var start = 0;
  while (true) {
    final i = hay.indexOf(needle, start);
    if (i < 0) return false;
    final beforeOk = i == 0 || !_arabicLetter.hasMatch(hay[i - 1]);
    final after = i + needle.length;
    final afterOk = after >= hay.length || !_arabicLetter.hasMatch(hay[after]);
    if (beforeOk && afterOk) return true;
    start = i + 1;
  }
}

/// The names of Allah that appear in [arabic].
List<AllahName> namesInArabic(String arabic) => [
  for (final name in kAllahNames)
    if (arabicContainsName(arabic, name.arabic)) name,
];
