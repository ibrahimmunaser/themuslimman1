/// The dhikr the Tasbeeh counter offers.
///
/// Every line is an established wording with its citation. The longer
/// ones are the same entries the Duas & Dhikr library shows. The four
/// short ones below are the plain phrases counted on the fingers or on
/// beads, cited to the hadith that teaches them.
library;

import '../models/dua_library_models.dart';
import 'content/cited_dua.dart';
import 'dua_entries.dart';

/// Used when a dhikr has no narrated number of its own.
const kTasbeehDefaultGoal = 33;

final _shortPhrases = <DuaEntry>[
  citedDua(
    id: 'tasbeeh_subhanallah',
    title: 'Glory be to Allah',
    arabic: 'سُبْحَانَ اللَّهِ',
    source: 'Sahih Muslim 597',
    sourceType: DuaSourceType.authenticHadith,
    repetitions: 33,
    transliteration: 'Subhanallah.',
    idTransliteration: 'Subḥānallāh.',
    subcategoryIds: const [],
    translations: const [
      'Glory be to Allah.',
      'Gloire à Allah.',
      'Mahasuci Allah.',
      'Maha Suci Allah.',
      '赞颂真主超绝万物。',
      'Пречист Аллах.',
      'Ametakasika Mwenyezi Mungu.',
      'Glorificado sea Allah.',
      'Gepriesen sei Allah.',
      'Allah\'ı tesbih ederim.',
      'अल्लाह पवित्र है।',
      'اللہ پاک ہے۔',
      'আল্লাহ পবিত্র।',
      'خداوند پاک است.',
    ],
  ),
  citedDua(
    id: 'tasbeeh_alhamdulillah',
    title: 'All praise is for Allah',
    arabic: 'الْحَمْدُ لِلَّهِ',
    source: 'Sahih Muslim 597',
    sourceType: DuaSourceType.authenticHadith,
    repetitions: 33,
    transliteration: 'Alhamdulillah.',
    idTransliteration: 'Alḥamdulillāh.',
    subcategoryIds: const [],
    translations: const [
      'All praise is for Allah.',
      'Louange à Allah.',
      'Segala puji bagi Allah.',
      'Segala puji bagi Allah.',
      '一切赞颂全归真主。',
      'Хвала Аллаху.',
      'Sifa njema zote ni za Mwenyezi Mungu.',
      'Alabado sea Allah.',
      'Alles Lob gebührt Allah.',
      'Hamd Allah\'adır.',
      'सारी प्रशंसा अल्लाह के लिए है।',
      'تمام تعریف اللہ کے لیے ہے۔',
      'সমস্ত প্রশংসা আল্লাহর।',
      'ستایش از آنِ خداوند است.',
    ],
  ),
  citedDua(
    id: 'tasbeeh_allahu_akbar',
    title: 'Allah is the Greatest',
    arabic: 'اللَّهُ أَكْبَرُ',
    source: 'Sahih Muslim 597',
    sourceType: DuaSourceType.authenticHadith,
    repetitions: 33,
    transliteration: 'Allahu Akbar.',
    idTransliteration: 'Allāhu Akbar.',
    subcategoryIds: const [],
    translations: const [
      'Allah is the Greatest.',
      'Allah est le Plus Grand.',
      'Allah Mahabesar.',
      'Allah Maha Besar.',
      '真主至大。',
      'Аллах Велик.',
      'Mwenyezi Mungu ni Mkubwa.',
      'Allah es el Más Grande.',
      'Allah ist der Größte.',
      'Allah en büyüktür.',
      'अल्लाह सबसे बड़ा है।',
      'اللہ سب سے بڑا ہے۔',
      'আল্লাহ সর্বশ্রেষ্ঠ।',
      'خداوند بزرگ‌تر است.',
    ],
  ),
];

final _laHawla = citedDua(
  id: 'tasbeeh_la_hawla',
  title: 'There is no power except with Allah',
  arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
  source: 'Sahih al-Bukhari 6384; Sahih Muslim 2704',
  sourceType: DuaSourceType.authenticHadith,
  transliteration: 'La hawla wa la quwwata illa billah.',
  idTransliteration: 'Lā ḥawla wa lā quwwata illā billāh.',
  subcategoryIds: const [],
  translations: const [
    'There is no power and no strength except with Allah.',
    'Il n\'y a de force ni de puissance qu\'en Allah.',
    'Tidak ada daya dan kekuatan kecuali dengan Allah.',
    'Tiada daya dan kekuatan melainkan dengan Allah.',
    '除真主外绝无能力与力量。',
    'Нет мощи и силы, кроме как от Аллаха.',
    'Hapana nguvu wala uwezo ila kwa Mwenyezi Mungu.',
    'No hay poder ni fuerza sino en Allah.',
    'Es gibt keine Macht und keine Kraft außer bei Allah.',
    'Güç ve kuvvet ancak Allah iledir.',
    'शक्ति और बल केवल अल्लाह की ओर से है।',
    'طاقت اور قوت صرف اللہ کی طرف سے ہے۔',
    'শক্তি ও ক্ষমতা কেবল আল্লাহর।',
    'هیچ نیرو و توانی نیست جز به خداوند.',
  ],
);

/// Library entries that are also counted, in the order they are offered.
const _libraryIds = [
  'dhikr_praising_subhanallah_bihamdih',
  'dhikr_glorifying_two_phrases',
  'dhikr_oneness_hundred',
  'needs_istighfar',
];

/// Every dhikr the counter offers, shortest first.
final List<DuaEntry> kTasbeehDhikr = [
  ..._shortPhrases,
  for (final id in _libraryIds)
    if (duaEntryById(id) case final entry?) entry,
  _laHawla,
  if (duaEntryById('dhikr_salawat_ibrahim') case final entry?) entry,
];

DuaEntry tasbeehDhikrById(String? id) {
  for (final entry in kTasbeehDhikr) {
    if (entry.id == id) return entry;
  }
  return kTasbeehDhikr.first;
}

/// The Latin reading line under the Arabic, or null when the app is in
/// Arabic and none is needed.
String? tasbeehReadingLine(DuaEntry entry, String lang) {
  if (lang == 'id') {
    final indonesian = entry.idTransliteration?.trim();
    if (indonesian != null && indonesian.isNotEmpty) return indonesian;
  }
  final own = entry.texts[lang]?.transliteration?.trim();
  if (own != null && own.isNotEmpty) return own;
  if (lang == 'ar') return null;
  final english = entry.texts['en']?.transliteration?.trim();
  if (english == null || english.isEmpty) return null;
  return english;
}
