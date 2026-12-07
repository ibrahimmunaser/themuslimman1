import '../../../l10n/translit_dua.dart';
import 'allah_names.dart';

/// How each of the 99 names is said, with the long vowels marked (ā ī ū) and
/// the heavy letters dotted, in the same order as [kAllahNames]. This is the
/// spelling every other script is built from.
const kAllahNameReadings = <String>[
  'Ar-Raḥmān',
  'Ar-Raḥīm',
  'Al-Malik',
  'Al-Quddūs',
  'As-Salām',
  "Al-Mu'min",
  'Al-Muhaymin',
  "Al-'Azīz",
  'Al-Jabbār',
  'Al-Mutakabbir',
  'Al-Khāliq',
  "Al-Bāri'",
  'Al-Muṣawwir',
  'Al-Ghaffār',
  'Al-Qahhār',
  'Al-Wahhāb',
  'Ar-Razzāq',
  'Al-Fattāḥ',
  "Al-'Alīm",
  'Al-Qābiḍ',
  'Al-Bāsiṭ',
  'Al-Khāfiḍ',
  "Ar-Rāfi'",
  "Al-Mu'izz",
  'Al-Mudzill',
  "As-Samī'",
  'Al-Baṣīr',
  'Al-Ḥakam',
  "Al-'Adl",
  'Al-Laṭīf',
  'Al-Khabīr',
  'Al-Ḥalīm',
  "Al-'Aẓīm",
  'Al-Ghafūr',
  'Asy-Syakūr',
  "Al-'Alī",
  'Al-Kabīr',
  'Al-Ḥafīẓ',
  'Al-Muqīt',
  'Al-Ḥasīb',
  'Al-Jalīl',
  'Al-Karīm',
  'Ar-Raqīb',
  'Al-Mujīb',
  "Al-Wāsi'",
  'Al-Ḥakīm',
  'Al-Wadūd',
  'Al-Majīd',
  "Al-Bā'its",
  'Asy-Syahīd',
  'Al-Ḥaqq',
  'Al-Wakīl',
  'Al-Qawī',
  'Al-Matīn',
  'Al-Waliyy',
  'Al-Ḥamīd',
  'Al-Muḥṣī',
  "Al-Mubdi'",
  "Al-Mu'īd",
  'Al-Muḥyī',
  'Al-Mumīt',
  'Al-Ḥayy',
  'Al-Qayyūm',
  'Al-Wājid',
  'Al-Mājid',
  'Al-Wāḥid',
  'Al-Aḥad',
  'Aṣ-Ṣamad',
  'Al-Qādir',
  'Al-Muqtadir',
  'Al-Muqaddim',
  "Al-Mu'akhkhir",
  'Al-Awwal',
  'Al-Ākhir',
  'Aẓ-Ẓāhir',
  'Al-Bāṭin',
  'Al-Wālī',
  "Al-Muta'ālī",
  'Al-Barr',
  'At-Tawwāb',
  'Al-Muntaqim',
  "Al-'Afuww",
  "Ar-Ra'ūf",
  'Mālik al-Mulk',
  'Dzul-Jalāli wal-Ikrām',
  'Al-Muqsiṭ',
  "Al-Jāmi'",
  'Al-Ghanī',
  'Al-Mughnī',
  "Al-Māni'",
  'Ad-Dārr',
  "An-Nāfi'",
  'An-Nūr',
  'Al-Hādī',
  "Al-Badī'",
  'Al-Bāqī',
  'Al-Wārits',
  'Ar-Rasyīd',
  'Aṣ-Ṣabūr',
];

/// The name as it is said, written in [lang]'s own script. English and
/// Swahili read the plain English spelling; Indonesian and Malay read the
/// Indonesian one. Arabic, Urdu and Persian read the Arabic itself, so they
/// get an empty string.
String allahNameReading(String lang, AllahName name) {
  if (translitIsHidden(lang)) return '';
  if (lang == 'en' || lang == 'sw') return name.transliteration;
  final latin = kAllahNameReadings[name.number - 1];
  return transliterateFor(lang, latin);
}

/// Text for a small label (a chip): the reading, or the Arabic when the
/// language reads Arabic itself.
String allahNameLabel(String lang, AllahName name) {
  final reading = allahNameReading(lang, name);
  return reading.isEmpty ? name.arabic : reading;
}
