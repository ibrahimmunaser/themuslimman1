import '../../../l10n/app_strings.dart';
import '../../../l10n/course_langs.dart';
import 'allah_names.dart';

/// One topic on the Du'a for Myself list.
///
/// [entryId] is a sourced library entry. Feelings have no entry of their
/// own; the person picks an emotion and that emotion picks the entry.
class DuaMyselfTopic {
  final String id;
  final String titleKey;

  /// Null for "How I'm Feeling".
  final String? entryId;

  const DuaMyselfTopic({
    required this.id,
    required this.titleKey,
    this.entryId,
  });

  bool get isFeeling => entryId == null;
}

/// Every topic on the Du'a for Myself list.
const kDuaMyselfTopics = <DuaMyselfTopic>[
  DuaMyselfTopic(id: 'feeling', titleKey: 'duaMyselfHowFeeling'),
  DuaMyselfTopic(
    id: 'sayyid',
    titleKey: 'duaMyselfSayyid',
    entryId: 'needs_sayyid_istighfar',
  ),
  DuaMyselfTopic(
    id: 'forgiveness',
    titleKey: 'duaMyselfForgiveness',
    entryId: 'needs_istighfar',
  ),
  DuaMyselfTopic(
    id: 'debt',
    titleKey: 'duaMyselfDebt',
    entryId: 'needs_relief_debt',
  ),
  DuaMyselfTopic(
    id: 'health',
    titleKey: 'duaMyselfHealth',
    entryId: 'needs_healing',
  ),
  DuaMyselfTopic(
    id: 'guidance',
    titleKey: 'duaMyselfGuidance',
    entryId: 'needs_guidance',
  ),
  DuaMyselfTopic(
    id: 'provision',
    titleKey: 'duaMyselfProvision',
    entryId: 'needs_halal_provision',
  ),
  DuaMyselfTopic(
    id: 'protection',
    titleKey: 'duaMyselfProtection',
    entryId: 'needs_protection_words',
  ),
  DuaMyselfTopic(
    id: 'gratitude',
    titleKey: 'duaMyselfGratitude',
    entryId: 'needs_thanking_every_state',
  ),
  DuaMyselfTopic(
    id: 'dunya',
    titleKey: 'duaMyselfDunya',
    entryId: 'occasion_between_corners',
  ),
];

/// Feeling key, then the sourced entry it shows.
const kDuaMyselfFeelings = <(String key, String entryId)>[
  ('feelingGrateful', 'needs_help_worship'),
  ('feelingWorried', 'needs_anxiety_yunus'),
  ('feelingSad', 'needs_sadness'),
  ('feelingAngry', 'needs_anger'),
  ('feelingAfraid', 'needs_hardship'),
  ('feelingSick', 'needs_healing'),
  ('feelingInPain', 'needs_pain'),
];

/// The topics after How I'm Feeling. Make Dua for Everything says each
/// feeling first, then these.
final kDuaMyselfSessionTopics = kDuaMyselfTopics
    .where((topic) => !topic.isFeeling)
    .toList(growable: false);

/// Heading key, then the sourced entry. Feelings come first, then every
/// other topic. An entry shows once: when a feeling and a topic share it
/// (feeling sick and Health both use the healing du'a), the feeling's
/// heading wins and the topic is skipped.
List<(String headingKey, String entryId)> duaMyselfEverythingItems() {
  final seen = <String>{};
  return [
    for (final feeling in kDuaMyselfFeelings)
      if (seen.add(feeling.$2)) (feeling.$1, feeling.$2),
    for (final topic in kDuaMyselfSessionTopics)
      if (topic.entryId != null && seen.add(topic.entryId!))
        (topic.titleKey, topic.entryId!),
  ];
}

/// "O Allah, You are …, You are …," through the whole Tirmidhi list.
///
/// Arabic uses the names themselves. The long Arabic explanations are
/// not this sentence. Other languages use the short meaning already in
/// the app.
/// "You are The Most Merciful" reads better as "You are the Most Merciful".
String _lowerFirst(String text) {
  if (text.isEmpty) return text;
  final first = text.substring(0, 1);
  if (!RegExp('[A-Z]').hasMatch(first)) return text;
  return first.toLowerCase() + text.substring(1);
}

/// Each name as the words before it, the name, and the words after it.
/// The comma sits in the words before the next name.
///
/// [includeArabicNames] puts the Arabic name itself ahead of the meaning,
/// e.g. "Ar-Rahman, the Most Merciful". It has no effect in Arabic, where
/// the name already is the Arabic name.
List<(String before, String name, String after)> duaMyselfNamePieces(
  String lang, {
  bool includeArabicNames = false,
}) {
  final comma = isRtlCourseLang(lang) ? '، ' : ', ';
  final pieces = <(String, String, String)>[];
  for (var i = 0; i < kAllahNames.length; i++) {
    final meaning = lang == 'ar'
        ? kAllahNames[i].arabic
        : allahNameMeaning(lang, kAllahNames[i]);
    final name = (lang != 'ar' && includeArabicNames)
        ? '${kAllahNames[i].arabic}$comma${_lowerFirst(meaning)}'
        : _lowerFirst(meaning);
    final template = t(
      lang,
      i == 0 ? 'duaMyselfOAllahYouAre' : 'duaMyselfYouAre',
    );
    final split = template.split('{name}');
    final before = (i == 0 ? '' : comma) + split.first;
    final after = split.length > 1 ? split.sublist(1).join('{name}') : '';
    pieces.add((before, name, after));
  }
  return pieces;
}

String duaMyselfNamesSupplication(String lang) {
  final buffer = StringBuffer();
  for (final piece in duaMyselfNamePieces(lang)) {
    buffer
      ..write(piece.$1)
      ..write(piece.$2)
      ..write(piece.$3);
  }
  buffer.write('.');
  return buffer.toString();
}

DuaMyselfTopic? duaMyselfTopicById(String id) {
  for (final topic in kDuaMyselfTopics) {
    if (topic.id == id) return topic;
  }
  return null;
}

/// How many names one reflection shows. Three sessions cover the
/// Tirmidhi collection once, then it starts again.
const kDuaMyselfNamesPerSession = 33;

/// [offset] is a starting index into [kAllahNames]. It wraps, so a
/// session never runs past the end of the list.
List<AllahName> duaMyselfNameWindow(int offset) {
  final count = kAllahNames.length;
  if (count == 0) return const [];
  final start = offset % count;
  return [
    for (var i = 0; i < kDuaMyselfNamesPerSession; i++)
      kAllahNames[(start + i) % count],
  ];
}

/// The start index for the session after this one.
int duaMyselfNextNamesOffset(int offset) {
  final count = kAllahNames.length;
  if (count == 0) return 0;
  return (offset + kDuaMyselfNamesPerSession) % count;
}
