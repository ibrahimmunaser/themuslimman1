import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/dua_library/data/allah_names.dart';
import 'package:seerah_app/features/dua_library/data/dua_citation.dart';
import 'package:seerah_app/features/dua_library/data/dua_entries.dart';
import 'package:seerah_app/features/dua_library/data/dua_myself_topics.dart';
import 'package:seerah_app/l10n/app_strings.dart';

/// Every language except English and Arabic.
const _langs = [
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

void main() {
  test('every Du\'a for Myself du\'a is verified in every language', () {
    final ids = <String>{
      'dhikr_salawat_ibrahim',
      for (final topic in kDuaMyselfTopics)
        if (topic.entryId != null) topic.entryId!,
      for (final feeling in kDuaMyselfFeelings) feeling.$2,
    };
    for (final id in ids) {
      final entry = duaEntryById(id);
      expect(entry, isNotNull, reason: id);
      final english = entry!.texts['en']!.translation;
      for (final lang in _langs) {
        final text = entry.texts[lang];
        expect(text, isNotNull, reason: '$id $lang');
        expect(entry.verifiedLanguages, contains(lang), reason: '$id $lang');
        expect(text!.translation.trim(), isNotEmpty, reason: '$id $lang');
        expect(text.translation, isNot(english), reason: '$id $lang');
      }
    }
  });

  test('every Du\'a for Myself screen string is translated', () {
    // Words that are the same in some languages on purpose.
    const sameOk = {
      'duaMyselfPause': {'fr', 'de'},
      'duaMyselfSayyid': {'fr', 'sw', 'es', 'de'},
      'duaMyselfProtection': {'fr'},
      'duaMyselfGratitude': {'fr'},
    };
    final keys = <String>{
      'forYourself',
      'howAreYouFeeling',
      'duaTranslationPending',
      'duaMyselfResume',
      'duaMyselfPause',
      'duaMyselfOAllahYouAre',
      'duaMyselfYouAre',
      'duaMyselfBegin',
      'duaMyselfChooseFeeling',
      'duaMyselfContinue',
      'duaMyselfEverything',
      'duaMyselfEverythingBadge',
      'duaMyselfEverythingBody',
      'duaMyselfEverythingHint',
      'duaMyselfLength',
      'duaMyselfLengthHint',
      'duaMyselfSeconds30',
      'duaMyselfShowAmeen',
      'duaMyselfShowAmeenHint',
      'duaMyselfHideAmeen',
      'duaMyselfHideAmeenHint',
      'duaMyselfIndividualArabic',
      'duaMyselfIndividualArabicHint',
      'duaMyselfNamesNote',
      'duaMyselfNamesOpening',
      'duaMyselfNamesOpeningHint',
      'duaMyselfNeedsReview',
      'duaMyselfNext',
      'duaMyselfOpeningBody',
      'duaMyselfOpeningTitle',
      'duaMyselfReflectBefore',
      'duaMyselfReflectBeforeHint',
      'duaMyselfPrevious',
      'duaMyselfBackToDua',
      'duaMyselfReadHadith',
      'duaMyselfReadRest',
      'duaMyselfPauseScroll',
      'duaMyselfResumeScroll',
      'duaMyselfYunusTitle',
      'duaMyselfHealingTitle',
      'duaMyselfHalalTitle',
      'duaMyselfStoppingTitle',
      'duaMyselfHardPraiseTitle',
      'duaMyselfNoteGrateful',
      'duaMyselfNoteWorried',
      'duaMyselfNoteSad',
      'duaMyselfNoteSadMore',
      'duaMyselfNoteAngry',
      'duaMyselfNoteAfraid',
      'duaMyselfNoteSick',
      'duaMyselfNotePain',
      'duaMyselfPainThree',
      'duaMyselfPainSeven',
      'duaMyselfBismillah',
      'duaMyselfPainWords',
      'duaMyselfNoteSayyid',
      'duaMyselfNoteSayyidMore',
      'duaMyselfNoteForgiveness',
      'duaMyselfNoteDebt',
      'duaMyselfNoteGuidance',
      'duaMyselfNoteProvision',
      'duaMyselfNoteProtection',
      'duaMyselfNoteHereafter',
      'duaMyselfSalawatTitle',
      'duaMyselfSettings',
      'duaMyselfShowArabic',
      'duaMyselfShowReading',
      'duaMyselfSkip',
      'duaMyselfSkipToDua',
      for (final topic in kDuaMyselfTopics) topic.titleKey,
      for (final feeling in kDuaMyselfFeelings) feeling.$1,
    };
    for (final key in keys) {
      final english = t('en', key);
      for (final lang in _langs) {
        if (sameOk[key]?.contains(lang) ?? false) continue;
        expect(t(lang, key), isNot(english), reason: '$key $lang');
      }
    }
  });

  test('the 99 names have a meaning in every language', () {
    for (final lang in _langs) {
      expect(allahNamesUseLocalMeaning(lang), isTrue, reason: lang);
      for (final name in kAllahNames) {
        final meaning = allahNameMeaning(lang, name);
        expect(meaning.trim(), isNotEmpty, reason: '$lang ${name.number}');
        expect(meaning, isNot(name.meaning), reason: '$lang ${name.number}');
      }
    }
    // Turkish used to repeat one sentence for several different names.
    final turkish = [
      for (final name in kAllahNames) allahNameMeaning('tr', name),
    ];
    expect(turkish.toSet().length, turkish.length);
    expect(turkish.first, isNot(turkish[1]));
  });

  test('a citation keeps its number and changes its book name', () {
    expect(
      localizeDuaSource('id', 'Sahih al-Bukhari 6307; Sahih Muslim 2702'),
      'Shahih al-Bukhari 6307; Shahih Muslim 2702',
    );
    expect(localizeDuaSource('zh', "Qur'an 2:201"), '古兰经 2:201');
    expect(localizeDuaSource('en', 'Sahih Muslim 2725'), 'Sahih Muslim 2725');
    // French, Malay and Swahili keep the transliterated book name.
    for (final lang in ['id', 'zh', 'ru', 'tr', 'hi', 'ur', 'bn', 'fa']) {
      expect(
        localizeDuaSource(lang, 'Sahih al-Bukhari 6306'),
        isNot(contains('Sahih al-Bukhari')),
        reason: lang,
      );
    }
  });
}
