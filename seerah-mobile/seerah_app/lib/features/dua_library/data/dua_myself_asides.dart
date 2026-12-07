import '../../../l10n/app_strings.dart';
import '../../salah/models/dua.dart';

/// A short reason to say a du'a, and an optional longer report behind it.
class DuaMyselfAside {
  const DuaMyselfAside({this.noteKey, this.moreKey, this.moreLabelKey});

  final String? noteKey;
  final String? moreKey;
  final String? moreLabelKey;
}

const _asides = <String, DuaMyselfAside>{
  'needs_help_worship': DuaMyselfAside(noteKey: 'duaMyselfNoteGrateful'),
  'needs_anxiety_yunus': DuaMyselfAside(noteKey: 'duaMyselfNoteWorried'),
  'needs_sadness': DuaMyselfAside(
    noteKey: 'duaMyselfNoteSad',
    moreKey: 'duaMyselfNoteSadMore',
    moreLabelKey: 'duaMyselfReadRest',
  ),
  'needs_anger': DuaMyselfAside(noteKey: 'duaMyselfNoteAngry'),
  'needs_hardship': DuaMyselfAside(noteKey: 'duaMyselfNoteAfraid'),
  'needs_healing': DuaMyselfAside(noteKey: 'duaMyselfNoteSick'),
  'needs_pain': DuaMyselfAside(noteKey: 'duaMyselfNotePain'),
  'needs_sayyid_istighfar': DuaMyselfAside(
    noteKey: 'duaMyselfNoteSayyid',
    moreKey: 'duaMyselfNoteSayyidMore',
    moreLabelKey: 'duaMyselfReadHadith',
  ),
  'needs_istighfar': DuaMyselfAside(noteKey: 'duaMyselfNoteForgiveness'),
  'needs_relief_debt': DuaMyselfAside(noteKey: 'duaMyselfNoteDebt'),
  'needs_guidance': DuaMyselfAside(noteKey: 'duaMyselfNoteGuidance'),
  'needs_halal_provision': DuaMyselfAside(noteKey: 'duaMyselfNoteProvision'),
  'needs_protection_words': DuaMyselfAside(noteKey: 'duaMyselfNoteProtection'),
  'occasion_between_corners': DuaMyselfAside(noteKey: 'duaMyselfNoteHereafter'),
};

DuaMyselfAside? duaMyselfAsideFor(String entryId) => _asides[entryId];

/// The name on the recitation page. The list can keep a broader category.
String duaMyselfDisplayTitleKey(String headingKey) {
  switch (headingKey) {
    case 'feelingWorried':
      return 'duaMyselfYunusTitle';
    case 'duaMyselfHealth':
      return 'duaMyselfHealingTitle';
    case 'duaMyselfProvision':
      return 'duaMyselfHalalTitle';
    case 'duaMyselfProtection':
      return 'duaMyselfStoppingTitle';
    case 'duaMyselfGratitude':
      return 'duaMyselfHardPraiseTitle';
    default:
      return headingKey;
  }
}

List<DuaSpokenStep> duaMyselfPainSteps(String lang) {
  return [
    DuaSpokenStep(
      label: t(lang, 'duaMyselfPainThree'),
      arabic: 'بِسْمِ اللَّهِ',
      reading: 'Bismillah.',
      meaning: t(lang, 'duaMyselfBismillah'),
    ),
    DuaSpokenStep(
      label: t(lang, 'duaMyselfPainSeven'),
      arabic:
          'أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ',
      reading: 'A\'udhu billahi wa qudratihi min sharri ma ajidu wa uhadhir.',
      meaning: t(lang, 'duaMyselfPainWords'),
    ),
  ];
}
