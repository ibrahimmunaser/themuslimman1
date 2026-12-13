// "Stress test" for the Dua & Dhikr library's content, per the user's
// request to verify translations/transliterations are complete and
// correctly structured. This checks structural integrity and citation
// completeness — NOT theological or linguistic accuracy, which still
// needs native-speaker/scholar review per the project's own convention
// (see salah/models/dua.dart's "should be reviewed by a scholar" note).
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/dua_library/data/dua_entries.dart';
import 'package:seerah_app/features/dua_library/data/dua_taxonomy.dart';
import 'package:seerah_app/l10n/course_langs.dart';

void main() {
  group('Dua taxonomy structure', () {
    test('every section/category/subcategory id is unique', () {
      final subIds = <String>{};
      final catIds = <String>{};
      final sectionIds = <String>{};
      for (final section in kDuaTaxonomy) {
        expect(
          sectionIds.add(section.id),
          isTrue,
          reason: 'Duplicate section id: ${section.id}',
        );
        for (final category in section.categories) {
          expect(
            catIds.add(category.id),
            isTrue,
            reason: 'Duplicate category id: ${category.id}',
          );
          for (final sub in category.subcategories) {
            expect(
              subIds.add(sub.id),
              isTrue,
              reason: 'Duplicate subcategory id: ${sub.id}',
            );
          }
        }
      }
      expect(
        sectionIds.length,
        4,
        reason:
            'Expected 4 browsable sections '
            '(5th, For Loved Ones, is the separate existing feature)',
      );
    });
  });

  group('Dua entries content integrity', () {
    test('every entry has a non-empty, cited source', () {
      for (final e in kDuaEntries) {
        expect(e.arabic.trim(), isNotEmpty, reason: '${e.id} missing Arabic');
        expect(e.source.trim(), isNotEmpty, reason: '${e.id} missing source');
      }
    });

    test('every entry has at least English text', () {
      for (final e in kDuaEntries) {
        expect(
          e.texts.containsKey('en'),
          isTrue,
          reason: '${e.id} missing English fallback',
        );
      }
    });

    test('every subcategoryId an entry claims actually exists', () {
      final allSubIds = {
        for (final section in kDuaTaxonomy)
          for (final category in section.categories)
            for (final sub in category.subcategories) sub.id,
      };
      for (final e in kDuaEntries) {
        for (final subId in e.subcategoryIds) {
          expect(
            allSubIds.contains(subId),
            isTrue,
            reason: '${e.id} references unknown subcategory "$subId"',
          );
        }
      }
    });

    test('verifiedLanguages only contains real app language codes', () {
      final validCodes = kCourseLangOptions.map((o) => o.code).toSet();
      for (final e in kDuaEntries) {
        for (final code in e.verifiedLanguages) {
          expect(
            validCodes.contains(code),
            isTrue,
            reason: '${e.id} has an unknown verified language "$code"',
          );
        }
      }
    });

    test('a verifiedLanguage must actually have text, not just be claimed', () {
      for (final e in kDuaEntries) {
        for (final code in e.verifiedLanguages) {
          expect(
            e.texts.containsKey(code),
            isTrue,
            reason:
                '${e.id} claims "$code" is verified but has no text '
                'for it',
          );
          expect(
            e.texts[code]!.translation.trim(),
            isNotEmpty,
            reason: '${e.id} has empty translation for verified "$code"',
          );
        }
      }
    });

    test('flagship After Salah entry is verified in all 15 languages', () {
      final entry = duaEntryById('after_salah_tasbih_tahmid_takbir')!;
      final allCodes = kCourseLangOptions.map((o) => o.code).toSet();
      expect(
        entry.verifiedLanguages,
        allCodes,
        reason:
            'This entry is the quality bar for the feature — it should '
            'stay fully verified across every app language.',
      );
    });

    test(
      'flagship Morning & Evening entry is verified in all 15 languages',
      () {
        final entry = duaEntryById('morning_evening_allahumma_bika_asbahna')!;
        final allCodes = kCourseLangOptions.map((o) => o.code).toSet();
        expect(
          entry.verifiedLanguages,
          allCodes,
          reason:
              'This entry is the Morning & Evening quality bar — it '
              'should stay fully verified across every app language.',
        );
      },
    );

    test('"In the name of Allah, nothing can cause harm" is verified in '
        'all 15 languages, for both morning and evening adhkar', () {
      final entry = duaEntryById('morning_evening_bismillah_protection')!;
      final allCodes = kCourseLangOptions.map((o) => o.code).toSet();
      expect(entry.verifiedLanguages, allCodes);
      expect(
        entry.subcategoryIds,
        containsAll(['morning_adhkar', 'evening_adhkar']),
      );
    });

    test('morning_adhkar and evening_adhkar subcategories both have '
        'seeded content', () {
      expect(duaEntriesForSubcategory('morning_adhkar'), isNotEmpty);
      expect(duaEntriesForSubcategory('evening_adhkar'), isNotEmpty);
    });

    test('flagship Daily Life entry (Ghufranak) is verified in all 15 '
        'languages', () {
      final entry = duaEntryById('daily_life_ghufranak')!;
      final allCodes = kCourseLangOptions.map((o) => o.code).toSet();
      expect(
        entry.verifiedLanguages,
        allCodes,
        reason:
            'This entry is the Daily Life quality bar — it should stay '
            'fully verified across every app language.',
      );
    });

    test('seeded Daily Life subcategories (sleep, bathroom, wudu, clothing, '
        'home, food & drink, travel) each have content', () {
      const seededSubcategories = [
        'before_sleeping',
        'upon_waking',
        'waking_during_night',
        'after_frightening_dream',
        'before_entering_bathroom',
        'after_leaving_bathroom',
        'before_wudu',
        'after_wudu',
        'getting_dressed',
        'wearing_new_clothes',
        'entering_home',
        'leaving_home',
        'before_eating',
        'forgot_bismillah',
        'after_eating',
        'someone_feeds_you',
        'breaking_the_fast',
        'breaking_the_fast_ramadan',
        'riding_in_vehicle',
        'starting_a_journey',
        'stopping_somewhere',
        'returning_home_travel',
      ];
      for (final subId in seededSubcategories) {
        expect(
          duaEntriesForSubcategory(subId),
          isNotEmpty,
          reason: 'Expected seeded Daily Life content for "$subId"',
        );
      }
    });

    test('every subcategory has at least one cited entry', () {
      for (final section in kDuaTaxonomy) {
        for (final category in section.categories) {
          for (final sub in category.subcategories) {
            expect(
              duaEntriesForSubcategory(sub.id),
              isNotEmpty,
              reason: '${sub.id} still has no du\'a',
            );
          }
        }
      }
    });

    test('newly seeded entries have a meaning in every app language', () {
      final newEntries = kDuaEntries.where(
        (e) =>
            e.id.startsWith('salah_') ||
            e.id.startsWith('dhikr_') ||
            e.id.startsWith('adhan_') ||
            e.id.startsWith('mosque_') ||
            e.id.startsWith('needs_') ||
            e.id.startsWith('occasion_'),
      );
      expect(newEntries, isNotEmpty);
      final allCodes = kCourseLangOptions.map((o) => o.code).toSet();
      for (final entry in newEntries) {
        expect(
          entry.texts.keys.toSet(),
          allCodes,
          reason: '${entry.id} is missing a language',
        );
        expect(entry.verifiedLanguages, allCodes, reason: entry.id);
      }
    });

    test('textFor() never returns an empty translation', () {
      for (final e in kDuaEntries) {
        for (final option in kCourseLangOptions) {
          final result = e.textFor(option.code);
          expect(
            result.text.translation.trim(),
            isNotEmpty,
            reason: '${e.id} / ${option.code} resolved to empty text',
          );
        }
      }
    });

    test('textFor() flags non-verified languages as pending', () {
      // after_salah_istighfar used to be the example here, but French is
      // verified for it now. This entry is verified in Arabic and English only.
      final entry = duaEntryById('myself_short_opening')!;
      final frResult = entry.textFor('fr');
      expect(frResult.isPending, isTrue);
      expect(frResult.text.translation, entry.texts['en']!.translation);

      final enResult = entry.textFor('en');
      expect(enResult.isPending, isFalse);
    });
  });
}
