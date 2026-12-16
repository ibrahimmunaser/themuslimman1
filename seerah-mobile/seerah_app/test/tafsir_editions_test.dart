import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/services/tafsir_service.dart';
import 'package:seerah_app/l10n/course_langs.dart';
import 'package:seerah_app/l10n/quran_strings.dart';

void main() {
  test('every language can name the Salafi tafsirs', () {
    const keys = [
      'tafsirIbnKathir',
      'tafsirMukhtasar',
      'tafsirSaadi',
      'tafsirMuyassar',
      'tafsirUthaymeen',
      'tafsirPassageNote',
    ];
    for (final option in kCourseLangOptions) {
      for (final key in keys) {
        final text = tq(option.code, key);
        expect(text.trim(), isNotEmpty, reason: '$key ${option.code}');
        expect(text, isNot(key), reason: '$key ${option.code}');
        if (option.code != 'en') {
          expect(text, isNot(tq('en', key)), reason: '$key ${option.code}');
        }
      }
    }
  });

  test('Ibn Kathir is first, and each language gets the editions it has', () {
    expect(tafsirEditionsFor('en').map((e) => e.id), [
      'ibnKathir',
      'mukhtasar',
    ]);
    expect(tafsirEditionsFor('en').every((e) => e.slug != null), isTrue);

    expect(tafsirEditionsFor('ar').map((e) => e.id), [
      'ibnKathir',
      'mukhtasar',
      'saadi',
      'muyassar',
      'uthaymeen',
    ]);

    final french = tafsirEditionsFor('fr');
    expect(french.map((e) => e.id), ['ibnKathir', 'mukhtasar']);
    expect(french.firstWhere((e) => e.id == 'ibnKathir').slug, isNull);
    expect(
      french.firstWhere((e) => e.id == 'mukhtasar').slug,
      'french-mokhtasar',
    );

    expect(
      tafsirEditionsFor('de').every((e) => e.slug == null),
      isTrue,
      reason: 'German reads the English editions translated on the device',
    );
    expect(tafsirEditionsFor('id').map((e) => e.id), [
      'ibnKathir',
      'mukhtasar',
      'saadi',
    ]);
    expect(
      tafsirEditionsFor('id').firstWhere((e) => e.id == 'ibnKathir').slug,
      isNull,
    );
  });
}
