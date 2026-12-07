/// Single registry of every seeded [DuaEntry], across every content file.
/// Subcategory screens look entries up from here by [DuaSubcategory.id]
/// rather than each content file wiring its own screen — this is also
/// what makes one entry able to live under multiple subcategories (e.g. a
/// future "breaking the fast" entry under both Food & Drink and Ramadan)
/// without duplicating it.
///
/// Add new content files' entry lists here as they're seeded (Morning &
/// Evening, Daily Life subset, For Loved Ones' du'a text already lives in
/// salah/models/dua.dart and is intentionally not duplicated here).
library;

import '../models/dua_library_models.dart';
import 'content/after_salah_content.dart';
import 'content/daily_life_content.dart';
import 'content/dua_gap_translations.dart';
import 'content/myself_opening_content.dart';
import 'content/morning_evening_content.dart';
import 'content/occasions_content.dart';
import 'content/personal_needs_content.dart';
import 'content/salah_remembrance_content.dart';

final _kSeededEntries = <DuaEntry>[
  ...kAfterSalahEntries,
  ...kMorningEveningEntries,
  ...kDailyLifeEntries,
  ...kSalahRemembranceEntries,
  ...kPersonalNeedsEntries,
  ...kOccasionsEntries,
  // The Du'a for Myself opening. Only Arabic and English are verified, so
  // every other language shows the English meaning with the existing
  // "Showing English" line (see DuaEntry.textFor).
  ...kMyselfOpeningEntries,
];

/// Every entry. The older ones that had only Arabic, English and Indonesian
/// are filled in for the other languages from [kDuaGapTranslations].
final kDuaEntries = <DuaEntry>[
  for (final entry in _kSeededEntries) _withAllLanguages(entry),
];

const _kFillLanguages = [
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

DuaEntry _withAllLanguages(DuaEntry entry) {
  final own = kDuaGapTranslations[entry.id];
  final twinId = kDuaGapTwins[entry.id];
  final twin = twinId == null
      ? null
      : _kSeededEntries.where((e) => e.id == twinId).firstOrNull;
  if (own == null && twin == null) return entry;
  final texts = Map<String, DuaLanguageText>.from(entry.texts);
  final verified = {...entry.verifiedLanguages};
  for (final lang in _kFillLanguages) {
    if (verified.contains(lang)) continue;
    final text = own?[lang] ?? twin?.texts[lang]?.translation;
    if (text == null || text.trim().isEmpty) continue;
    texts[lang] = DuaLanguageText(
      translation: text,
      transliteration: texts[lang]?.transliteration,
    );
    verified.add(lang);
  }
  return DuaEntry(
    id: entry.id,
    title: entry.title,
    arabic: entry.arabic,
    source: entry.source,
    sourceType: entry.sourceType,
    repetitions: entry.repetitions,
    repetitionSource: entry.repetitionSource,
    repetitionLabel: entry.repetitionLabel,
    texts: texts,
    verifiedLanguages: verified,
    subcategoryIds: entry.subcategoryIds,
    idTransliteration: entry.idTransliteration,
  );
}

final Map<String, DuaEntry> _kDuaEntriesById = {
  for (final e in kDuaEntries) e.id: e,
};

List<DuaEntry> duaEntriesForSubcategory(String subcategoryId) => kDuaEntries
    .where((e) => e.subcategoryIds.contains(subcategoryId))
    .toList(growable: false);

DuaEntry? duaEntryById(String id) => _kDuaEntriesById[id];
