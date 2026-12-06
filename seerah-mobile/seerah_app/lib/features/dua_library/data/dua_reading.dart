import '../../../l10n/translit_dua.dart';
import '../models/dua_library_models.dart';

/// The line that shows how to say the Arabic out loud, in the reader's own
/// script. Null when the language reads Arabic script itself (Arabic, Urdu,
/// Persian) or the du'a has no spelling to convert.
///
/// Hindi gets Devanagari, Bengali gets Bengali script, Russian gets
/// Cyrillic, Chinese gets Chinese characters, and Turkish, French, German
/// and Spanish get their own Latin spelling. English and Swahili read the
/// English spelling; Indonesian and Malay read the Indonesian one.
String? duaReadingLine(DuaEntry entry, String lang) {
  if (translitIsHidden(lang)) return null;
  final english = entry.texts['en']?.transliteration?.trim();
  final indonesian = entry.idTransliteration?.trim();
  String? pick(String? a, String? b) {
    if (a != null && a.isNotEmpty) return a;
    if (b != null && b.isNotEmpty) return b;
    return null;
  }

  switch (lang) {
    case 'en':
    case 'sw':
      return pick(english, indonesian);
    case 'id':
    case 'ms':
      return pick(indonesian, english);
    default:
      final source = pick(indonesian, english);
      if (source == null) return null;
      final out = transliterateFor(lang, source);
      return out.isEmpty ? null : out;
  }
}
