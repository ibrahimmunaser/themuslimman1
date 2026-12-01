/// Builds a [DuaEntry] whose Arabic and citation are fixed, with a
/// meaning in every app language.
///
/// [translations] is the meaning in this order:
/// en, fr, id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa.
/// Arabic uses the vocalized [arabic] itself. English carries the Latin
/// transliteration, and [idTransliteration] is the same wording in
/// Indonesian spelling.
library;

import '../../models/dua_library_models.dart';

const _meaningLangs = [
  'en',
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

DuaEntry citedDua({
  required String id,
  required String title,
  required String arabic,
  required String source,
  required DuaSourceType sourceType,
  int? repetitions,
  String? repetitionSource,
  String? repetitionLabel,
  required String transliteration,
  required String idTransliteration,
  required List<String> translations,
  required List<String> subcategoryIds,
}) {
  if (translations.length != _meaningLangs.length) {
    throw ArgumentError(
      '$id expected ${_meaningLangs.length} translations, '
      'got ${translations.length}',
    );
  }
  return DuaEntry(
    id: id,
    title: title,
    arabic: arabic,
    source: source,
    sourceType: sourceType,
    repetitions: repetitions,
    repetitionSource: repetitionSource,
    repetitionLabel: repetitionLabel,
    idTransliteration: idTransliteration,
    texts: {
      'ar': DuaLanguageText(translation: arabic),
      for (var i = 0; i < _meaningLangs.length; i++)
        _meaningLangs[i]: DuaLanguageText(
          translation: translations[i],
          transliteration: i == 0
              ? transliteration
              : i == 2
              ? idTransliteration
              : null,
        ),
    },
    verifiedLanguages: {'ar', ..._meaningLangs},
    subcategoryIds: subcategoryIds,
  );
}
