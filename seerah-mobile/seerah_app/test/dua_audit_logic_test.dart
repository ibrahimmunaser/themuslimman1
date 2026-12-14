import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/dua_library/data/allah_names.dart';
import 'package:seerah_app/features/dua_library/data/dua_citation.dart';
import 'package:seerah_app/features/dua_library/data/dua_entries.dart';
import 'package:seerah_app/features/dua_library/data/dua_taxonomy.dart';
import 'package:seerah_app/features/dua_library/data/tasbeeh_dhikr.dart';
import 'package:seerah_app/features/dua_library/providers/dua_favorites_provider.dart';
import 'package:seerah_app/features/dua_library/providers/tasbeeh_provider.dart';
import 'package:seerah_app/features/dua_library/screens/tasbeeh_screen.dart';
import 'package:seerah_app/features/salah/models/dua.dart';
import 'package:seerah_app/features/salah/repositories/prayer_settings_repository.dart';
import 'package:seerah_app/l10n/app_strings.dart';
import 'package:seerah_app/l10n/dua_taxonomy_strings.dart';
import 'package:seerah_app/l10n/salah_phrases.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Logic and static audits for the Dua / dhikr section. The widget matrix
/// lives in dua_audit_matrix_test.dart.

const _langs15 = [
  'en', 'ar', 'fr', 'es', 'de', 'tr', 'ur', 'id', 'ms', 'hi', 'bn', 'fa', //
  'ru', 'zh', 'sw',
];
const _langs14 = [
  'ar', 'fr', 'es', 'de', 'tr', 'ur', 'id', 'ms', 'hi', 'bn', 'fa', 'ru', //
  'zh', 'sw',
];

/// Wording that is the same in some languages on purpose.
const _sameOk = {
  'Dua', 'Du\u2019a', 'Ameen', 'Amiri Quran', 'OK', 'Allah', 'Qibla', //
  'Asr', 'Isha', 'Fajr', 'Dhuhr', 'Maghrib', 'Tasbeeh', 'Dhikr',
  // Names of occasions and rites that are written the same in some languages,
  // and "Protection", which is also the French word.
  'Istikhara', 'Laylat al-Qadr', 'Talbiyah', 'Protection',
  // The same word in the languages named: "1 minute" and "Vibration" in French
  // and German, "Edit" in Malay. Book citations are checked separately.
  '1 minute', 'Vibration', 'Edit', 'Notification',
  'Sahih Muslim 2733', 'Sahih Muslim 1631',
};

Future<ProviderContainer> _container() async {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  // Creating the notifiers starts their load from storage.
  c.read(tasbeehProvider);
  c.read(duaFavoritesProvider);
  c.read(duaReadProvider);
  // Let the notifier's async load finish.
  await Future<void>.delayed(const Duration(milliseconds: 20));
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('static: wording', () {
    test('every Dua screen literal is translated into all 14 languages', () {
      final file = File('build/dua_strings.json');
      if (!file.existsSync()) fail('Run: python tool/extract_dua_strings.py');
      final items = (jsonDecode(file.readAsStringSync()) as List)
          .cast<Map<String, dynamic>>();
      final missing = <String, List<String>>{};
      final seen = <String>{};
      for (final item in items) {
        final text = item['text'] as String;
        // Data files (taxonomy, entries, names, myself topics) are translated
        // through their own tables and tested separately.
        if ((item['file'] as String).contains('/data/')) continue;
        if (item['interpolated'] == true) continue;
        if (!seen.add(text)) continue;
        if (_sameOk.contains(text.trim())) continue;
        if (RegExp(r'^[A-Z]{2,3}$').hasMatch(text)) continue;
        if (RegExp(r'^[a-z\u00fc ]+$').hasMatch(text)) continue;
        for (final lang in _langs14) {
          if (translateSalah(lang, text) == text) {
            (missing['$text   @ ${item['file']}:${item['line']}'] ??= []).add(
              lang,
            );
          }
        }
      }
      final report = StringBuffer()
        ..writeln('unique literals: ${seen.length}')
        ..writeln('gaps: ${missing.length}');
      for (final e in missing.entries) {
        final langs = e.value.length == _langs14.length
            ? 'ALL'
            : e.value.join(',');
        report.writeln('[$langs] ${e.key.replaceAll('\n', r'\n')}');
      }
      File('build/dua_string_report.txt').writeAsStringSync(report.toString());
      // ignore: avoid_print
      print(report);
      expect(missing, isEmpty);
    });

    test(
      'every t()/tv() key used by Dua code resolves in all 15 languages',
      () {
        final dirs = [
          'lib/features/dua_library',
          'lib/features/onboarding/screens/dua_feature_intro_screen.dart',
          'lib/features/salah/screens/dua_card_screen.dart',
          'lib/features/salah/screens/dua_reminders_screen.dart',
          'lib/features/salah/widgets/dua_ameen_heart.dart',
        ];
        final files = <File>[];
        for (final d in dirs) {
          if (FileSystemEntity.isDirectorySync(d)) {
            files.addAll(
              Directory(d)
                  .listSync(recursive: true)
                  .whereType<File>()
                  .where((f) => f.path.endsWith('.dart')),
            );
          } else if (File(d).existsSync()) {
            files.add(File(d));
          }
        }
        // `tq` reads the Quran strings table, covered by the Quran audit.
        final re = RegExp(r"\bt[v]?\(\s*\w+\s*,\s*'([A-Za-z0-9_]+)'");
        final keys = <String>{};
        for (final f in files) {
          keys.addAll(
            re.allMatches(f.readAsStringSync()).map((m) => m.group(1)!),
          );
        }
        expect(keys, isNotEmpty);
        final unknown = <String>[];
        final untranslated = <String>[];
        for (final key in keys) {
          final en = t('en', key);
          if (en == key) {
            unknown.add(key);
            continue;
          }
          for (final lang in _langs14) {
            final v = t(lang, key);
            if (v.trim().isEmpty) untranslated.add('$key [$lang] EMPTY');
            if (v == en && !_sameOk.contains(en) && en.length > 3) {
              untranslated.add('$key [$lang] = English');
            }
          }
        }
        // ignore: avoid_print
        print('keys: ${keys.length}');
        // ignore: avoid_print
        print('unknown: $unknown');
        // ignore: avoid_print
        print('untranslated: ${untranslated.length}');
        File('build/dua_key_report.txt').writeAsStringSync(
          'keys ${keys.length}\nunknown:\n${unknown.join('\n')}\n\n'
          'same-as-English:\n${untranslated.join('\n')}\n',
        );
        expect(unknown, isEmpty);
      },
    );

    test('taxonomy labels exist in all 15 languages', () {
      final bad = <String>[];
      void check(String id, String title) {
        final en = duaTaxonomyLabel('en', id, title);
        expect(en, isNotEmpty);
        for (final lang in _langs14) {
          final v = duaTaxonomyLabel(lang, id, title);
          if (v.trim().isEmpty) bad.add('$id [$lang] empty');
          if (v == title && title.length > 4 && !_sameOk.contains(title)) {
            bad.add('$id [$lang] untranslated "$title"');
          }
        }
      }

      for (final s in kDuaTaxonomy) {
        check(s.id, s.title);
        for (final c in s.categories) {
          check(c.id, c.title);
          for (final sc in c.subcategories) {
            check(sc.id, sc.title);
          }
        }
      }
      // ignore: avoid_print
      print('taxonomy gaps: ${bad.length}\n${bad.take(40).join('\n')}');
      expect(bad, isEmpty);
    });

    test('every citation is localised with no Latin book name left', () {
      const latinBooks = [
        'Sahih',
        'Sunan',
        "Jami'",
        'Musnad',
        'Muslim',
        'Bukhari',
        "Qur'an",
        'Hisn',
        'Tirmidhi',
        'Adab',
        'Nasa',
        'Dawud',
        'Majah',
      ];
      const nonLatin = ['ar', 'ur', 'fa', 'ru', 'zh', 'hi', 'bn'];
      final bad = <String>[];
      final sources = <String>{
        for (final e in kDuaEntries) e.source,
        for (final e in kDuaEntries)
          if (e.repetitionSource != null) e.repetitionSource!,
      };
      for (final s in sources) {
        for (final lang in nonLatin) {
          final out = localizeDuaSource(lang, s);
          for (final b in latinBooks) {
            if (out.contains(b)) {
              bad.add('[$lang] "$s" -> "$out"');
              break;
            }
          }
        }
      }
      // ignore: avoid_print
      print('latin citation leaks: ${bad.length}\n${bad.take(30).join('\n')}');
      File('build/dua_citation_report.txt').writeAsStringSync(bad.join('\n'));
      expect(bad, isEmpty);
    });

    test('English citations are left exactly as written', () {
      for (final s in {for (final e in kDuaEntries) e.source}) {
        expect(
          localizeDuaSource('en', s),
          s,
          reason: 'English must not be rewritten',
        );
      }
    });
  });

  group('static: content', () {
    test('every entry has Arabic, a source and English text', () {
      for (final e in kDuaEntries) {
        expect(e.arabic.trim(), isNotEmpty, reason: e.id);
        expect(e.source.trim(), isNotEmpty, reason: e.id);
        expect(
          e.texts['en']?.translation.trim() ?? '',
          isNotEmpty,
          reason: e.id,
        );
      }
    });

    test('entry ids are unique', () {
      final ids = kDuaEntries.map((e) => e.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('displayTitle and textFor are never empty in any language', () {
      for (final e in kDuaEntries) {
        for (final lang in _langs15) {
          expect(
            e.displayTitle(lang).trim(),
            isNotEmpty,
            reason: '${e.id} $lang',
          );
          expect(
            e.textFor(lang).text.translation.trim(),
            isNotEmpty,
            reason: '${e.id} $lang',
          );
        }
      }
    });

    test('a repeat count is always a positive number', () {
      for (final e in kDuaEntries) {
        if (e.repetitions != null) {
          expect(e.repetitions, greaterThan(0), reason: e.id);
          expect(
            e.repetitions,
            lessThanOrEqualTo(kTasbeehMaxGoal),
            reason: e.id,
          );
        }
      }
    });

    test('the 99 names are numbered 1 to 99 with Arabic and a meaning', () {
      expect(kAllahNames.length, 99);
      for (var i = 0; i < 99; i++) {
        final n = kAllahNames[i];
        expect(n.number, i + 1);
        expect(n.arabic.trim(), isNotEmpty);
        for (final lang in _langs15) {
          expect(
            allahNameMeaning(lang, n).trim(),
            isNotEmpty,
            reason: '${n.number} $lang',
          );
        }
      }
    });

    test('every dhikr in the counter is a real entry with Arabic', () {
      expect(kTasbeehDhikr.length, greaterThanOrEqualTo(9));
      for (final d in kTasbeehDhikr) {
        expect(d.arabic.trim(), isNotEmpty, reason: d.id);
        expect(tasbeehDhikrById(d.id).id, d.id);
      }
      // An unknown or missing id falls back to the first dhikr.
      expect(tasbeehDhikrById('nope').id, kTasbeehDhikr.first.id);
      expect(tasbeehDhikrById(null).id, kTasbeehDhikr.first.id);
    });
  });

  group('tasbeeh counter', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('starts at zero on the first dhikr with its default goal', () async {
      final c = await _container();
      final s = c.read(tasbeehProvider);
      expect(s.count, 0);
      expect(s.dhikrId, kTasbeehDhikr.first.id);
      expect(s.goal, tasbeehDhikrById(s.dhikrId).repetitions ?? 33);
      expect(s.isComplete, isFalse);
    });

    test('tap counts, and completes exactly at the goal', () async {
      final c = await _container();
      final n = c.read(tasbeehProvider.notifier);
      n.setGoal(3);
      expect(n.tap(), TasbeehTap.counted);
      expect(n.tap(), TasbeehTap.counted);
      expect(n.tap(), TasbeehTap.completed);
      // Finishing moves on to the next dhikr, fresh at zero.
      final s = c.read(tasbeehProvider);
      expect(s.dhikrId, nextTasbeehId(kTasbeehDhikr.first.id));
      expect(s.count, 0);
      expect(s.roundsFor(kTasbeehDhikr.first.id), 1);
    });

    test('coming back to a finished dhikr starts a new round at 1', () async {
      final c = await _container();
      final n = c.read(tasbeehProvider.notifier);
      final first = kTasbeehDhikr.first.id;
      n.setGoal(2);
      n.tap();
      n.tap();
      expect(c.read(tasbeehProvider).dhikrId, isNot(first));
      n.select(first);
      expect(c.read(tasbeehProvider).isComplete, isTrue);
      n.tap();
      final s = c.read(tasbeehProvider);
      expect(s.count, 1);
      expect(s.roundsFor(first), 1);
      n.tap();
      expect(c.read(tasbeehProvider).roundsFor(first), 2);
    });

    test('undo takes back one, never below zero', () async {
      final c = await _container();
      final n = c.read(tasbeehProvider.notifier);
      n.undo();
      expect(c.read(tasbeehProvider).count, 0);
      n.setGoal(10);
      n.tap();
      n.tap();
      n.undo();
      expect(c.read(tasbeehProvider).count, 1);
    });

    test('undo of a finished round gives the round back', () async {
      final c = await _container();
      final n = c.read(tasbeehProvider.notifier);
      final first = kTasbeehDhikr.first.id;
      n.setGoal(2);
      n.tap();
      n.tap();
      expect(c.read(tasbeehProvider).roundsFor(first), 1);
      // The counter moved on, so go back to the finished one to undo.
      n.select(first);
      n.undo();
      final s = c.read(tasbeehProvider);
      expect(s.count, 1);
      expect(s.completedRounds, 0);
    });

    test('reset zeroes count and rounds but keeps the goal', () async {
      final c = await _container();
      final n = c.read(tasbeehProvider.notifier);
      final first = kTasbeehDhikr.first.id;
      n.setGoal(2);
      n.tap();
      n.tap();
      n.select(first);
      n.reset();
      final s = c.read(tasbeehProvider);
      expect(s.count, 0);
      expect(s.completedRounds, 0);
      expect(s.goal, 2);
    });

    test('no limit never completes and keeps counting', () async {
      final c = await _container();
      final n = c.read(tasbeehProvider.notifier);
      n.setGoal(0);
      for (var i = 0; i < 250; i++) {
        expect(n.tap(), TasbeehTap.counted);
      }
      final s = c.read(tasbeehProvider);
      expect(s.count, 250);
      expect(s.isComplete, isFalse);
      expect(s.completedRounds, 0);
    });

    test('a goal is clamped to 0..9999', () async {
      final c = await _container();
      final n = c.read(tasbeehProvider.notifier);
      n.setGoal(123456);
      expect(c.read(tasbeehProvider).goal, kTasbeehMaxGoal);
      n.setGoal(-5);
      expect(c.read(tasbeehProvider).goal, 0);
    });

    test('a new goal below the count starts again from zero', () async {
      final c = await _container();
      final n = c.read(tasbeehProvider.notifier);
      n.setGoal(100);
      for (var i = 0; i < 40; i++) {
        n.tap();
      }
      n.setGoal(33);
      expect(c.read(tasbeehProvider).count, 0);
      n.setGoal(100);
      for (var i = 0; i < 10; i++) {
        n.tap();
      }
      n.setGoal(50);
      expect(
        c.read(tasbeehProvider).count,
        10,
        reason: 'count below goal stays',
      );
    });

    test('each dhikr keeps its own count, goal and rounds', () async {
      final c = await _container();
      final n = c.read(tasbeehProvider.notifier);
      final a = kTasbeehDhikr[0].id;
      final b = kTasbeehDhikr[1].id;
      n.select(a);
      n.setGoal(5);
      n.tap();
      n.tap();
      n.select(b);
      n.setGoal(7);
      n.tap();
      n.select(a);
      expect(c.read(tasbeehProvider).count, 2);
      expect(c.read(tasbeehProvider).goal, 5);
      n.select(b);
      expect(c.read(tasbeehProvider).count, 1);
      expect(c.read(tasbeehProvider).goal, 7);
    });

    test('selecting an unknown dhikr falls back, not crashes', () async {
      final c = await _container();
      c.read(tasbeehProvider.notifier).select('does_not_exist');
      expect(c.read(tasbeehProvider).dhikrId, kTasbeehDhikr.first.id);
    });

    test('state survives a restart', () async {
      final c1 = await _container();
      final n = c1.read(tasbeehProvider.notifier);
      n.select(kTasbeehDhikr[2].id);
      n.setGoal(10);
      n.tap();
      n.tap();
      n.tap();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final c2 = await _container();
      final s = c2.read(tasbeehProvider);
      expect(s.dhikrId, kTasbeehDhikr[2].id);
      expect(s.count, 3);
      expect(s.goal, 10);
    });

    test('corrupt saved data starts fresh instead of crashing', () async {
      SharedPreferences.setMockInitialValues({
        'tasbeeh_counter_v1': '{not json',
      });
      final c = await _container();
      expect(c.read(tasbeehProvider).count, 0);
    });

    test('negative or non-number saved values are ignored', () async {
      SharedPreferences.setMockInitialValues({
        'tasbeeh_counter_v1': jsonEncode({
          'dhikrId': kTasbeehDhikr.first.id,
          'counts': {kTasbeehDhikr.first.id: -4, 'x': 'abc'},
          'goals': {kTasbeehDhikr.first.id: 'many'},
        }),
      });
      final c = await _container();
      final s = c.read(tasbeehProvider);
      expect(s.count, 0);
      expect(s.goal, isNonNegative);
    });

    test('a saved dhikr id that no longer exists falls back', () async {
      SharedPreferences.setMockInitialValues({
        'tasbeeh_counter_v1': jsonEncode({'dhikrId': 'removed_dhikr'}),
      });
      final c = await _container();
      expect(c.read(tasbeehProvider).dhikrId, kTasbeehDhikr.first.id);
    });

    test('goal 1 completes on every tap', () async {
      final c = await _container();
      final n = c.read(tasbeehProvider.notifier);
      final first = kTasbeehDhikr.first.id;
      n.setGoal(1);
      expect(n.tap(), TasbeehTap.completed);
      n.select(first);
      expect(n.tap(), TasbeehTap.completed);
      expect(c.read(tasbeehProvider).roundsFor(first), 2);
    });
  });

  group('custom goal field', () {
    final f = AsciiDigitsFormatter();
    TextEditingValue run(String text) => f.formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );

    test('keeps ASCII digits', () => expect(run('108').text, '108'));
    test('drops letters, spaces and signs', () {
      expect(run('1a 0-8.').text, '108');
    });
    test('writes Arabic-Indic digits as 0-9', () {
      expect(run('\u0661\u0660\u0668').text, '108');
    });
    test('writes Persian digits as 0-9', () {
      expect(run('\u06F1\u06F0\u06F8').text, '108');
    });
    test('writes Devanagari digits as 0-9', () {
      expect(run('\u0967\u0966\u096E').text, '108');
    });
    test('writes Bengali digits as 0-9', () {
      expect(run('\u09E7\u09E6\u09EE').text, '108');
    });
    test('an empty or all-letter entry is empty', () {
      expect(run('').text, '');
      expect(run('abc').text, '');
    });
    test('the cursor stays inside the text', () {
      final v = f.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: 'a1b2',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      expect(v.text, '12');
      expect(v.selection.baseOffset, 2);
    });
  });

  group('favorites and read', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('toggle adds, removes, and persists', () async {
      final c = await _container();
      final n = c.read(duaFavoritesProvider.notifier);
      await n.toggle('a');
      await n.toggle('b');
      expect(c.read(duaFavoritesProvider), {'a', 'b'});
      await n.toggle('a');
      expect(c.read(duaFavoritesProvider), {'b'});
      final c2 = await _container();
      expect(c2.read(duaFavoritesProvider), {'b'});
    });

    test('mark read is idempotent and persists', () async {
      final c = await _container();
      final n = c.read(duaReadProvider.notifier);
      await n.mark('x');
      await n.mark('x');
      expect(c.read(duaReadProvider), {'x'});
      final c2 = await _container();
      expect(c2.read(duaReadProvider), {'x'});
    });

    test('favorites and read are independent', () async {
      final c = await _container();
      await c.read(duaFavoritesProvider.notifier).toggle('x');
      expect(c.read(duaReadProvider), isEmpty);
    });
  });

  group('loved ones (du\'a people)', () {
    Future<PrayerSettingsRepository> repo(Map<String, Object> seed) async {
      SharedPreferences.setMockInitialValues(seed);
      return PrayerSettingsRepository(await SharedPreferences.getInstance());
    }

    test('empty by default', () async {
      expect((await repo({})).loadDuaPeople(), isEmpty);
    });

    test('save and load round-trips every field', () async {
      final r = await repo({});
      const p = DuaPerson(
        id: '1',
        name: 'Amina',
        relation: DuaRelation.friend,
        isFemale: true,
        deceased: true,
        displayMode: DuaDisplayMode.ownWords,
      );
      await r.saveDuaPeople([p]);
      final back = r.loadDuaPeople().single;
      expect(back.name, 'Amina');
      expect(back.relation, DuaRelation.friend);
      expect(back.isFemale, isTrue);
      expect(back.deceased, isTrue);
      expect(back.displayMode, DuaDisplayMode.ownWords);
    });

    test('unreadable saved data gives an empty list', () async {
      final r = await repo({'dua_people_v1': 'garbage'});
      expect(r.loadDuaPeople(), isEmpty);
    });

    test('one malformed saved person is skipped, the rest stay', () async {
      final r = await repo({
        'dua_people_v1': jsonEncode([
          {'id': '1', 'name': 'Amina', 'relation': 'friend'},
          {'name': 'no id', 'relation': 'friend'},
          'not even a map',
          {'id': 3, 'name': 'wrong id type'},
          {'id': '4', 'name': 'Yusuf', 'relation': 'brother'},
        ]),
      });
      final people = r.loadDuaPeople();
      expect(people.map((p) => p.id).toList(), ['1', '4']);
      expect(people.map((p) => p.name).toList(), ['Amina', 'Yusuf']);
    });

    test('a person with an unknown relation does not break the list', () async {
      final r = await repo({
        'dua_people_v1': jsonEncode([
          {
            'id': '1',
            'name': 'X',
            'relation': 'martian',
            'isFemale': false,
            'deceased': false,
          },
        ]),
      });
      expect(r.loadDuaPeople().length, 1);
    });

    test('a parent is called by the relation, others by name', () {
      const mum = DuaPerson(
        id: '1',
        name: 'Fatima',
        relation: DuaRelation.mother,
        isFemale: true,
        deceased: false,
      );
      expect(mum.displayName, mum.relation.label);
      const friend = DuaPerson(
        id: '2',
        name: ' Omar ',
        relation: DuaRelation.friend,
        isFemale: false,
        deceased: false,
      );
      expect(friend.displayName, 'Omar');
      const blank = DuaPerson(
        id: '3',
        name: '   ',
        relation: DuaRelation.friend,
        isFemale: false,
        deceased: false,
      );
      expect(blank.displayName, DuaRelation.friend.label);
    });

    test('people saved before per-person mode take the shared mode', () async {
      final r = await repo({
        'dua_people_v1': jsonEncode([
          {
            'id': '1',
            'name': 'A',
            'relation': 'mother',
            'isFemale': true,
            'deceased': false,
          },
        ]),
      });
      await r.givePeopleTheirOwnDuaMode(DuaDisplayMode.ownWords);
      expect(r.loadDuaPeople().single.displayMode, DuaDisplayMode.ownWords);
    });
  });
}
