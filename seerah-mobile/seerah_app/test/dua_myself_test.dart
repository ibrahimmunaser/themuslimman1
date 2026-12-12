import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/dua_library/data/allah_names.dart';
import 'package:seerah_app/features/dua_library/data/dua_entries.dart';
import 'package:seerah_app/features/dua_library/data/dua_myself_topics.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:seerah_app/features/dua_library/data/dua_myself_store.dart';

void main() {
  test('the 99 names are one sentence, in order, with a comma between each', () {
    final line = duaMyselfNamesSupplication('en');
    expect(
      line.startsWith(
        'O Allah, You are the Most Merciful, You are the Most Compassionate, ',
      ),
      isTrue,
    );
    expect(line.endsWith('You are the Patient.'), isTrue);
    expect('You are'.allMatches(line).length, 99);
    final arabic = duaMyselfNamesSupplication('ar');
    expect(arabic.startsWith('اللهم أنت الرحمن'), isTrue);
    expect(arabic.contains('كثير الرحمة'), isFalse);
    expect('أنت'.allMatches(arabic).length, 99);
  });

  test('the full session starts at Sayyid and skips feelings', () {
    expect(kDuaMyselfSessionTopics.first.id, 'sayyid');
    expect(kDuaMyselfSessionTopics.any((topic) => topic.isFeeling), isFalse);
    expect(kDuaMyselfTopics.first.isFeeling, isTrue);
  });

  test(
    'everything is each feeling, then the other topics, with no names or salawat',
    () {
      final items = duaMyselfEverythingItems();
      expect(
        items.take(kDuaMyselfFeelings.length).map((item) => item.$2).toList(),
        kDuaMyselfFeelings.map((feeling) => feeling.$2).toList(),
      );
      final feelingEntries = kDuaMyselfFeelings.map((f) => f.$2).toSet();
      expect(
        items.skip(kDuaMyselfFeelings.length).map((item) => item.$2).toList(),
        kDuaMyselfSessionTopics
            .map((topic) => topic.entryId)
            .where((id) => !feelingEntries.contains(id))
            .toList(),
      );
      expect(items.any((item) => item.$2 == 'dhikr_salawat_ibrahim'), isFalse);
    },
  );

  test('everything shows each du\'a once (healing is not read twice)', () {
    final ids = duaMyselfEverythingItems().map((item) => item.$2).toList();
    expect(ids.toSet().length, ids.length);
    expect(ids.where((id) => id == 'needs_healing').length, 1);
    // The feeling's heading is the one kept.
    final healing = duaMyselfEverythingItems().firstWhere(
      (item) => item.$2 == 'needs_healing',
    );
    expect(healing.$1, 'feelingSick');
  });

  test('every topic and feeling points at a real library entry', () {
    for (final topic in kDuaMyselfTopics) {
      if (topic.entryId == null) {
        expect(topic.isFeeling, isTrue, reason: topic.id);
        continue;
      }
      expect(duaEntryById(topic.entryId!), isNotNull, reason: topic.id);
    }
    for (final feeling in kDuaMyselfFeelings) {
      expect(duaEntryById(feeling.$2), isNotNull, reason: feeling.$1);
    }
  });

  test(
    'the short opening is sourced and only Arabic and English are verified',
    () {
      final entry = duaEntryById('myself_short_opening');
      expect(entry, isNotNull);
      expect(entry!.arabic.contains('الْمَنَّانُ'), isTrue);
      expect(entry.source, 'Sunan Abi Dawud 1495');
      expect(entry.verifiedLanguages, {'ar', 'en'});
      expect(entry.textFor('fr').isPending, isTrue);
      expect(entry.textFor('en').isPending, isFalse);
    },
  );

  test('salawat for the opening is the sourced Ibrahim salawat', () {
    final entry = duaEntryById('dhikr_salawat_ibrahim');
    expect(entry, isNotNull);
    expect(entry!.source, contains('Bukhari'));
  });

  test(
    '33 names rotate through the collection without repeating in one pass',
    () {
      expect(kAllahNames.length, 99);
      final seen = <int>{};
      var offset = 0;
      for (var round = 0; round < 3; round++) {
        final window = duaMyselfNameWindow(offset);
        expect(window, hasLength(33));
        seen.addAll(window.map((name) => name.number));
        offset = duaMyselfNextNamesOffset(offset);
      }
      expect(seen, hasLength(99));
      expect(offset, 0);
    },
  );

  test('the saved opening style and name place survive a reload', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    expect(await DuaMyselfStore.reflectOnNames(), isFalse);
    await DuaMyselfStore.setReflectOnNames(true);
    expect(await DuaMyselfStore.reflectOnNames(), isTrue);
    expect(await DuaMyselfStore.namesOffset(), 0);
    await DuaMyselfStore.advanceNames();
    expect(await DuaMyselfStore.namesOffset(), 33);
  });
}
