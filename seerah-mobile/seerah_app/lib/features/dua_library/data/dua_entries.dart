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
import 'content/morning_evening_content.dart';
import 'content/occasions_content.dart';
import 'content/personal_needs_content.dart';
import 'content/salah_remembrance_content.dart';

final kDuaEntries = <DuaEntry>[
  ...kAfterSalahEntries,
  ...kMorningEveningEntries,
  ...kDailyLifeEntries,
  ...kSalahRemembranceEntries,
  ...kPersonalNeedsEntries,
  ...kOccasionsEntries,
];

final Map<String, DuaEntry> _kDuaEntriesById = {
  for (final e in kDuaEntries) e.id: e,
};

List<DuaEntry> duaEntriesForSubcategory(String subcategoryId) =>
    kDuaEntries
        .where((e) => e.subcategoryIds.contains(subcategoryId))
        .toList(growable: false);

DuaEntry? duaEntryById(String id) => _kDuaEntriesById[id];
