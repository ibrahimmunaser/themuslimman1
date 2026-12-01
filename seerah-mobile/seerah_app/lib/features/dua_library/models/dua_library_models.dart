/// Data model for the "Duas & Dhikr" library — section → category →
/// subcategory → entry, per the taxonomy the user approved.
///
/// Content-integrity rules (do not relax these when adding entries):
///  - [DuaEntry.arabic] and [DuaEntry.source] must always be present and
///    must come from a cited, checkable hadith/Qur'an reference — never
///    invented.
///  - Per-language text lives in [DuaEntry.texts], keyed by the 15 app
///    language codes (see course_langs.dart). An entry does NOT need every
///    language populated — [DuaEntry.verifiedLanguages] is the source of
///    truth for which ones have been through the research pipeline
///    (fetched from HadeethEnc's API or another cited, vetted translation)
///    rather than merely present. The UI falls back to English and marks
///    a language "translation pending" instead of fabricating text — see
///    [DuaEntry.textFor].
///  - [DuaSourceType] flags whether wording is Qur'anic, an authenticated
///    hadith, or general/suggested — matching the existing convention in
///    salah/models/dua.dart ("These wordings should be reviewed by a
///    scholar before release").
library;

/// Where a du'a's wording comes from — shown in the UI so users (and
/// reviewing scholars) can tell scripture from suggested phrasing at a
/// glance.
enum DuaSourceType {
  quran('Qur\u2019an'),
  authenticHadith('Authentic hadith'),
  generalSuggested('General / suggested wording');

  final String label;
  const DuaSourceType(this.label);
}

/// One language's rendering of a [DuaEntry]. [transliteration] is optional
/// (some languages, e.g. Arabic itself, don't need one).
class DuaLanguageText {
  final String translation;
  final String? transliteration;

  const DuaLanguageText({required this.translation, this.transliteration});
}

/// A single du'a/dhikr. May be referenced from multiple subcategories
/// (e.g. "Breaking the fast" under both Food & Drink and Ramadan) while
/// staying one underlying entry — subcategory screens look entries up by
/// id out of [kDuaEntries] rather than duplicating them.
class DuaEntry {
  final String id;

  /// English title, used as the fallback/display key.
  final String title;

  final String arabic;

  /// e.g. "Sahih Muslim 597" or "Qur'an 2:201". Always required — see the
  /// library-level content-integrity rules above.
  final String source;

  final DuaSourceType sourceType;

  /// Established repetition count (e.g. 33), or null if the du'a is said
  /// once.
  final int? repetitions;

  /// Where the count comes from, when it is a different report from
  /// [source]. The wording of seeking forgiveness is Bukhari 6307; the
  /// hundred times a day is Muslim 2702a.
  final String? repetitionSource;

  /// How to name the count, such as "100 times daily". Falls back to
  /// "Repeat n×" when null.
  final String? repetitionLabel;

  /// Per-language text, keyed by course-language code. Always contains at
  /// least 'en'.
  final Map<String, DuaLanguageText> texts;

  /// Which of [texts]' languages have actually been checked against a
  /// cited, vetted source (HadeethEnc API fetch, an official Hisn
  /// al-Muslim translation, etc.) rather than machine-translated or
  /// guessed. Drives the "translation pending" badge in the UI.
  final Set<String> verifiedLanguages;

  /// ids of every [DuaSubcategory] this entry appears under.
  final List<String> subcategoryIds;

  /// Latin reading line in Indonesian spelling. Shown when Indonesian is
  /// selected. English keeps its own spelling on the English text.
  final String? idTransliteration;

  const DuaEntry({
    required this.id,
    required this.title,
    required this.arabic,
    required this.source,
    required this.sourceType,
    this.repetitions,
    this.repetitionSource,
    this.repetitionLabel,
    required this.texts,
    required this.verifiedLanguages,
    required this.subcategoryIds,
    this.idTransliteration,
  });

  /// Text for [langCode], falling back to English when that language
  /// hasn't been seeded yet. [isPending] on the result tells the UI
  /// whether to show the "translation pending review" badge.
  ({DuaLanguageText text, bool isPending}) textFor(String langCode) {
    final exact = texts[langCode];
    if (exact != null && verifiedLanguages.contains(langCode)) {
      return (text: exact, isPending: false);
    }
    final fallback = exact ?? texts['en']!;
    return (text: fallback, isPending: true);
  }

  /// Short label for lists. A verified translation is shown in that
  /// language; anything still pending stays on the English title.
  String displayTitle(String langCode) {
    final shown = textFor(langCode);
    if (shown.isPending) return title;
    final text = shown.text.translation.trim();
    return text.isEmpty ? title : text;
  }
}

class DuaSubcategory {
  final String id;
  final String title;
  const DuaSubcategory({required this.id, required this.title});
}

class DuaCategory {
  final String id;
  final String title;
  final List<DuaSubcategory> subcategories;
  const DuaCategory({
    required this.id,
    required this.title,
    required this.subcategories,
  });
}

class DuaSection {
  final String id;
  final String title;
  final List<DuaCategory> categories;
  const DuaSection({
    required this.id,
    required this.title,
    required this.categories,
  });
}
