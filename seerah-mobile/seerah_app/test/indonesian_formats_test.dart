import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:seerah_app/features/dua_library/data/dua_citation.dart';
import 'package:seerah_app/l10n/salah_phrases.dart';
import 'package:seerah_app/l10n/salah_phrases_more.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  test('Indonesian home date puts the day before the month', () {
    final out = translateSalah(
      'id',
      '26 Jumada Al-Thani 1448 AH  •  Sun, Dec 6',
    );
    expect(out, contains('Min, 6 Des'));
    expect(out, isNot(contains('Des 6')));
  });

  test('Indonesian qibla distance groups thousands with a dot', () {
    expect(
      translateSalah('id', '10832 km to the Kaaba, Makkah'),
      contains('10.832 km'),
    );
    expect(translateSalah('id', '832 km to the Kaaba, Makkah'), contains('832 km'));
  });

  test('Indonesian short durations and counts use Indonesian units', () {
    expect(translateSalahDynamic('id', '2m'), '2 mnt');
    expect(translateSalahDynamic('id', '1.5h'), '1,5 j');
    expect(translateSalahDynamic('id', '12.5K'), '12,5 rb');
    expect(translateSalahDynamic('id', '2.5M'), '2,5 jt');
    // Other languages keep their old form.
    expect(translateSalahDynamic('fr', '2m'), '2min');
  });

  test('Indonesian citations carry no English words', () {
    final out = localizeDuaSource(
      'id',
      'Agreed upon (narrated by \u2018Umar ibn Abi Salamah)',
    );
    expect(out, contains("Muttafaq 'alaih"));
    expect(out, contains('diriwayatkan oleh'));
    expect(out, isNot(contains('Agreed')));
    expect(
      localizeDuaSource('id', 'Sahih Muslim 2733'),
      'Shahih Muslim 2733',
    );
  });

  test('the adhan preview line is translated', () {
    expect(
      translateSalah('id', "Hear the adhan on each prayer's call screen."),
      'Dengarkan azan di layar panggilan setiap salat.',
    );
  });
}
