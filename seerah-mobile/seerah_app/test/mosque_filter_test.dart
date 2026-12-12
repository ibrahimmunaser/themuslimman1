import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/mosques/mosque_filter.dart';

void main() {
  bool keep(Map<String, dynamic> tags) => isSunniMosque(tags);

  test('mosques marked Shia are left out', () {
    // Real OpenStreetMap tags from Dearborn.
    expect(
      keep({'name': 'Imam Ali Islamic Center', 'denomination': 'shia'}),
      isFalse,
    );
    expect(
      keep({'name': 'Islamic Center of America', 'denomination': 'shia'}),
      isFalse,
    );
    for (final value in [
      'Shia',
      'shiite',
      'Twelver',
      'ismaili',
      'Dawoodi Bohra',
      'jafari',
      'zaidi',
      'shia;sufi',
    ]) {
      expect(
        keep({'name': 'Masjid', 'denomination': value}),
        isFalse,
        reason: value,
      );
    }
    expect(keep({'name': 'Masjid', 'religion:denomination': 'shia'}), isFalse);
  });

  test('Ahmadiyya centres are left out too', () {
    expect(keep({'name': 'Masjid', 'denomination': 'ahmadiyya'}), isFalse);
  });

  test('Sunni and unmarked mosques stay', () {
    expect(keep({'name': 'Masjid Al-Salam', 'denomination': 'sunni'}), isTrue);
    expect(keep({'name': 'Masjid Al-Furqan'}), isTrue);
    expect(keep({'name': 'American Moslem Society'}), isTrue);
    expect(keep(const {}), isTrue);
    expect(keep({'name': 'Masjid', 'denomination': 'hanafi'}), isTrue);
    expect(keep({'name': 'Masjid', 'denomination': 'sunni;shia'}), isTrue);
    expect(keep({'name': 'Masjid', 'denomination': 'Sunni'}), isTrue);
  });

  test('plainly Shia names are left out when no denomination is tagged', () {
    for (final name in [
      'Imam Ali Islamic Center',
      'Imam Hussain Center',
      'Imam Al-Mahdi Association',
      "Ja'fari Islamic Center",
      'Ahlul Bayt Islamic Society',
      'Ahl al-Bayt Center',
      'Ahl-ul-Bayt Mosque',
      'Husseiniyah of Dearborn',
      'Hussainiya Center',
      'Dar Al Zainabiyah',
      'Imambargah Qasr-e-Abbas',
      'Ismaili Jamatkhana',
    ]) {
      expect(keep({'name': name}), isFalse, reason: name);
    }
    expect(keep({'name': 'Mosque', 'alt_name': 'Ahlul Bayt Center'}), isFalse);
  });

  test('ordinary Sunni names are never caught by the name check', () {
    for (final name in [
      'Masjid Ali',
      'Masjid Al-Hussain',
      'Hussaini Masjid',
      'Baitul Mukarram Mosque',
      'Baitul Aman Masjid',
      'Masjid Fatima',
      'Masjid Abu Bakr',
      'Masjid Umar',
      'Masjid Uthman',
      'Islamic Center of America Sunni Division',
      'Imam Abu Hanifa Mosque',
      'Masjid Al-Imam Ahmad',
      'Islamic Council of America',
      'Islamic Institute of Knowledge',
      'Masjid Tawheed',
      'Masjid Wali Muhammad',
    ]) {
      expect(keep({'name': name}), isTrue, reason: name);
    }
  });
}
