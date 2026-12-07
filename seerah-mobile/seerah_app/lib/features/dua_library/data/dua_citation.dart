import '../../../l10n/course_numbers.dart';

/// The book names that appear in du'a citations, written in each app
/// language. Order: ar, fr, id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa.
///
/// Only the book name changes. The hadith or verse number stays exactly as
/// cited, so the reference can still be checked.
const _langOrder = [
  'ar',
  'fr',
  'id',
  'ms',
  'zh',
  'ru',
  'sw',
  'es',
  'de',
  'tr',
  'hi',
  'ur',
  'bn',
  'fa',
];

/// English citation text, then the same name in [_langOrder].
const _books = <String, List<String>>{
  'Sahih al-Bukhari': [
    'صحيح البخاري',
    'Sahih al-Bukhari',
    'Shahih al-Bukhari',
    'Sahih al-Bukhari',
    '布哈里圣训实录',
    'Сахих аль-Бухари',
    'Sahih al-Bukhari',
    'Sahih al-Bujari',
    'Sahih al-Buchari',
    'Sahîh-i Buhârî',
    'सहीह अल-बुख़ारी',
    'صحیح بخاری',
    'সহীহ বুখারী',
    'صحیح بخاری',
  ],
  'Sahih Muslim': [
    'صحيح مسلم',
    'Sahih Muslim',
    'Shahih Muslim',
    'Sahih Muslim',
    '穆斯林圣训实录',
    'Сахих Муслим',
    'Sahih Muslim',
    'Sahih Muslim',
    'Sahih Muslim',
    'Sahîh-i Müslim',
    'सहीह मुस्लिम',
    'صحیح مسلم',
    'সহীহ মুসলিম',
    'صحیح مسلم',
  ],
  "Jami' at-Tirmidhi": [
    'جامع الترمذي',
    "Jami' at-Tirmidhi",
    "Jami' at-Tirmidzi",
    "Jami' at-Tirmizi",
    '提尔密兹圣训集',
    'Джами\u2019 ат-Тирмизи',
    "Jami' at-Tirmidhi",
    "Yami' at-Tirmidhi",
    "Dschami' at-Tirmidhi",
    'Câmiu\u2019t-Tirmizî',
    'जामिअ अत-तिर्मिज़ी',
    'جامع ترمذی',
    'জামে আত-তিরমিযী',
    'جامع ترمذی',
  ],
  'Sunan Abi Dawud': [
    'سنن أبي داود',
    'Sunan Abi Dawud',
    'Sunan Abu Daud',
    'Sunan Abu Daud',
    '艾布·达乌德圣训集',
    'Сунан Абу Дауд',
    'Sunan Abu Dawud',
    'Sunan Abi Dawud',
    'Sunan Abi Dawud',
    'Sünen-i Ebû Dâvûd',
    'सुनन अबू दाऊद',
    'سنن ابی داؤد',
    'সুনান আবু দাউদ',
    'سنن ابی‌داود',
  ],
  "Sunan an-Nasa'i": [
    'سنن النسائي',
    "Sunan an-Nasa'i",
    "Sunan an-Nasa'i",
    "Sunan an-Nasa'i",
    '奈萨仪圣训集',
    'Сунан ан-Насаи',
    "Sunan an-Nasa'i",
    "Sunan an-Nasa'i",
    "Sunan an-Nasa'i",
    'Sünen-i Nesâî',
    'सुनन अन-नसाई',
    'سنن نسائی',
    'সুনান আন-নাসায়ী',
    'سنن نسایی',
  ],
  'Sunan Ibn Majah': [
    'سنن ابن ماجه',
    'Sunan Ibn Majah',
    'Sunan Ibnu Majah',
    'Sunan Ibn Majah',
    '伊本·马哲圣训集',
    'Сунан Ибн Маджа',
    'Sunan Ibn Majah',
    'Sunan Ibn Maya',
    'Sunan Ibn Madscha',
    'Sünen-i İbn Mâce',
    'सुनन इब्न माजा',
    'سنن ابن ماجہ',
    'সুনান ইবনে মাজাহ',
    'سنن ابن ماجه',
  ],
  'Al-Adab al-Mufrad': [
    'الأدب المفرد',
    'Al-Adab al-Mufrad',
    'Al-Adabul Mufrad',
    'Al-Adab al-Mufrad',
    '礼仪专论',
    'Аль-Адаб аль-Муфрад',
    'Al-Adab al-Mufrad',
    'Al-Adab al-Mufrad',
    'Al-Adab al-Mufrad',
    'el-Edebü\u2019l-Müfred',
    'अल-अदब अल-मुफ़रद',
    'الادب المفرد',
    'আল-আদাবুল মুফরাদ',
    'الأدب المفرد',
  ],
  'Hisn al-Muslim': [
    'حصن المسلم',
    'Hisn al-Muslim',
    'Hisnul Muslim',
    'Hisn al-Muslim',
    '穆斯林堡垒',
    'Хисн аль-Муслим',
    'Hisn al-Muslim',
    'Hisn al-Muslim',
    'Hisn al-Muslim',
    'Hısnü\u2019l-Müslim',
    'हिस्न अल-मुस्लिम',
    'حصن المسلم',
    'হিসনুল মুসলিম',
    'حصن المسلم',
  ],
  "Qur'an": [
    'القرآن الكريم',
    'Coran',
    'Al-Qur\u2019an',
    'Al-Quran',
    '古兰经',
    'Коран',
    'Qur\u2019ani',
    'Corán',
    'Koran',
    'Kur\u2019an-\u0131 Kerim',
    'क़ुरआन',
    'قرآن',
    'কুরআন',
    'قرآن',
  ],
};

const _narratedBy = <String, String>{
  'ar': 'رواه',
  'fr': 'rapporté par',
  'es': 'narrado por',
  'de': 'überliefert von',
  'tr': 'rivayet eden',
  'ur': 'راوی',
  'id': 'diriwayatkan oleh',
  'ms': 'diriwayatkan oleh',
  'hi': 'वर्णन',
  'bn': 'বর্ণনা',
  'fa': 'روایت',
  'ru': 'передал',
  'zh': '传述',
  'sw': 'alipokea',
};

/// A citation such as "Sahih al-Bukhari 6306" written for [lang].
///
/// The book name, "narrated by", and the digits follow the app language.
/// The hadith or verse number is never changed. Chinese keeps Western
/// digits so a reference stays easy to look up.
String localizeDuaSource(String lang, String source) {
  final index = _langOrder.indexOf(lang);
  if (index < 0) return source;
  var out = source.replaceAll('\u2019', "'");
  out = out.replaceAll(RegExp('Qur\u0101n'), "Qur'an");
  _books.forEach((english, names) {
    out = out.replaceAll(english, names[index]);
  });
  final narrated = _narratedBy[lang];
  if (narrated != null) out = out.replaceAll('narrated by', narrated);
  // "Agreed upon" is the hadith term for a report in both Bukhari and Muslim.
  if (lang == 'id') {
    out = out
        .replaceAll('Agreed upon', "Muttafaq 'alaih")
        .replaceAll('recitation after salah per', 'bacaan setelah salat menurut')
        .replaceAll('graded by', 'dinilai oleh')
        .replaceAll('and others', 'dan lainnya')
        .replaceAll(RegExp(r'\bper (?=al-)'), 'menurut ');
  }
  return lang == 'zh' ? out : localizeNumerals(lang, out);
}
