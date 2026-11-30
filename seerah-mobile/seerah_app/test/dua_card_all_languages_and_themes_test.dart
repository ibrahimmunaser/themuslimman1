import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/models/dua.dart';
import 'package:seerah_app/features/salah/screens/dua_card_screen.dart';
import 'package:seerah_app/features/salah/widgets/dua_animations.dart';
import 'package:seerah_app/l10n/salah_phrases.dart';

/// Every app language other than English (which is the source wording).
const _langs = [
  'ar',
  'fr',
  'es',
  'de',
  'tr',
  'ur',
  'id',
  'ms',
  'hi',
  'bn',
  'fa',
  'ru',
  'zh',
  'sw',
];

/// Every line of fixed wording the du'a card can show.
const _cardPhrases = [
  'Du\'a for your loved ones',
  'Make du\'a for',
  'May Allah have mercy on her',
  'May Allah have mercy on him',
  'Make du\'a in your own words.',
  'seconds remaining',
  'Ameen',
  'Ameen — next',
  'Ameen. May Allah accept it.',
];

/// Every person the card can be shown for: each relation, as a woman and
/// as a man where the relation allows either, living and passed away.
List<DuaPerson> _everyone() => [
  for (final relation in DuaRelation.values)
    for (final isFemale in [
      if (relation.isFemale != false) true,
      if (relation.isFemale != true) false,
    ])
      for (final deceased in [false, true])
        DuaPerson(
          id: '${relation.name}-$isFemale-$deceased',
          name: relation.label,
          relation: relation,
          isFemale: isFemale,
          deceased: deceased,
        ),
];

/// WCAG contrast ratio between two opaque colours (1 = none, 21 = max).
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('du\'a card in every language', () {
    test('every line of fixed wording is translated', () {
      for (final lang in _langs) {
        for (final phrase in _cardPhrases) {
          expect(
            translateSalah(lang, phrase),
            isNot(phrase),
            reason: '"$phrase" is not translated into $lang',
          );
        }
      }
    });

    test('every relationship is translated', () {
      for (final lang in _langs) {
        for (final relation in DuaRelation.values) {
          expect(
            translateSalah(lang, relation.label),
            isNot(relation.label),
            reason: '"${relation.label}" is not translated into $lang',
          );
        }
      }
    });

    test('a friend or cousin is named as a woman or a man', () {
      DuaPerson person(DuaRelation relation, {required bool isFemale}) =>
          DuaPerson(
            id: relation.name,
            name: 'Maryam',
            relation: relation,
            isFemale: isFemale,
            deceased: false,
          );

      // Languages with separate words use the right one for the person.
      for (final lang in ['ar', 'fr', 'es', 'de', 'ru']) {
        for (final relation in [DuaRelation.friend, DuaRelation.cousin]) {
          final her = duaRelationLabel(lang, person(relation, isFemale: true));
          final him = duaRelationLabel(lang, person(relation, isFemale: false));
          expect(her, isNot(him), reason: '${relation.label} in $lang');
          for (final label in [her, him]) {
            // One word, not the picker's "Ami(e)". (French and German
            // "Cousin" is spelt as in English, so that isn't checked.)
            expect(label, isNot(contains('(')), reason: '$label in $lang');
          }
        }
      }
      expect(
        duaRelationLabel('ru', person(DuaRelation.friend, isFemale: true)),
        'Подруга',
      );
      expect(
        duaRelationLabel('fr', person(DuaRelation.friend, isFemale: false)),
        'Ami',
      );

      // Every other relation, and every other language, is the ordinary
      // translation; English is untouched.
      for (final lang in ['en', ..._langs]) {
        for (final someone in _everyone()) {
          final label = duaRelationLabel(lang, someone);
          expect(label, isNotEmpty);
          if (lang == 'en') expect(label, someone.relation.label);
          if (someone.relation != DuaRelation.friend &&
              someone.relation != DuaRelation.cousin) {
            expect(label, translateSalah(lang, someone.relation.label));
          }
        }
      }
    });

    test('every du\'a the card can show is translated, for everyone', () {
      for (final lang in _langs) {
        for (final person in [null, ..._everyone()]) {
          for (final seconds in [30, 60]) {
            // Four days covers the whole daily rotation.
            for (var day = 0; day < 4; day++) {
              final duas = duaTextsFor(person, dayIndex: day, seconds: seconds);
              for (final dua in duas) {
                final shown = translateSalah(lang, dua.translation);
                final who = person?.id ?? 'no one in particular';
                expect(
                  shown,
                  isNot(dua.translation),
                  reason:
                      'du\'a for $who is not translated into $lang: '
                      '"${dua.translation}"',
                );
                // No template placeholder may leak onto the card.
                expect(
                  shown,
                  isNot(matches(RegExp(r'[{}\[\]|]'))),
                  reason: 'unfilled placeholder for $who in $lang: "$shown"',
                );
              }
            }
          }
        }
      }
    });

    test('the composed du\'a keeps its shape in every language', () {
      const mother = DuaPerson(
        id: 'm',
        name: 'Mum',
        relation: DuaRelation.mother,
        isFemale: true,
        deceased: false,
      );
      const son = DuaPerson(
        id: 's',
        name: 'Adam',
        relation: DuaRelation.son,
        isFemale: false,
        deceased: false,
      );
      final english30 = duaTextsFor(mother, seconds: 30).first.translation;
      final english60 = duaTextsFor(mother, seconds: 60).first.translation;

      for (final lang in _langs) {
        final short = translateSalah(lang, english30);
        final long = translateSalah(lang, english60);

        // Same paragraphs as the English, and the 60-second wording is
        // still the fuller one.
        expect(short.split('\n\n').length, english30.split('\n\n').length);
        expect(long.split('\n\n').length, english60.split('\n\n').length);
        expect(long.length, greaterThan(short.length * 1.5), reason: lang);

        // A different person gets different wording (their relation, at
        // the least).
        final forSon = translateSalah(
          lang,
          duaTextsFor(son, seconds: 30).first.translation,
        );
        expect(forSon, isNot(short), reason: lang);
      }

      // Languages with gendered pronouns speak of a woman and a man
      // differently.
      const friendHer = DuaPerson(
        id: 'fh',
        name: 'Maryam',
        relation: DuaRelation.friend,
        isFemale: true,
        deceased: false,
      );
      final friendHim = friendHer.copyWith(isFemale: false);
      for (final lang in ['ar', 'fr', 'es', 'de', 'ru', 'zh']) {
        expect(
          translateSalah(lang, duaTextsFor(friendHer).first.translation),
          isNot(translateSalah(lang, duaTextsFor(friendHim).first.translation)),
          reason: lang,
        );
      }
    });

    test('English is left exactly as written', () {
      for (final person in _everyone()) {
        for (final dua in duaTextsFor(person)) {
          expect(translateSalah('en', dua.translation), dua.translation);
        }
      }
    });
  });

  group('du\'a card in every colour theme', () {
    test('text and controls stay readable on every theme', () {
      for (final theme in kAppThemeOptions) {
        final p = DuaPalette.fromTheme(
          background: theme.background,
          accent: theme.accent,
          text: theme.mainText,
        );
        final id = theme.id;

        // Follows the theme rather than forcing its own background.
        expect(p.background, theme.background, reason: id);
        expect(
          p.isDark,
          ThemeData.estimateBrightnessForColor(theme.background) ==
              Brightness.dark,
          reason: id,
        );

        // Name and du'a text.
        expect(_contrast(p.text, p.background), greaterThan(7), reason: id);
        // Secondary text (relation, source, "seconds remaining").
        expect(_contrast(p.muted, p.background), greaterThan(4.5), reason: id);
        // The small label, the countdown arc, the Arabic du'a text.
        expect(_contrast(p.accent, p.background), greaterThan(4.5), reason: id);
        expect(_contrast(p.bright, p.background), greaterThan(4.5), reason: id);
        // The Ameen button's label, across its whole gradient.
        expect(
          _contrast(p.onButton, p.buttonEdge),
          greaterThan(4.5),
          reason: id,
        );
        expect(
          _contrast(p.onButton, p.buttonCenter),
          greaterThan(4.5),
          reason: id,
        );
      }
    });

    test('Black & Gold keeps the warm gold-on-night look', () {
      final theme = themeById('blackGold');
      final p = DuaPalette.fromTheme(
        background: theme.background,
        accent: theme.accent,
        text: theme.mainText,
      );
      // Within a few steps per channel of the colours the scene was
      // designed in: gold E2AE4A, bright gold FFDC8F, cream FBF4E6.
      void near(Color actual, Color designed) {
        for (final delta in [
          actual.r - designed.r,
          actual.g - designed.g,
          actual.b - designed.b,
        ]) {
          expect(
            delta.abs() * 255,
            lessThan(12),
            reason: '$actual vs $designed',
          );
        }
      }

      near(p.accent, const Color(0xFFE2AE4A));
      near(p.bright, const Color(0xFFFFDC8F));
      near(p.text, const Color(0xFFFBF4E6));
    });
  });
}
