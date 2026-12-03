import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/models/prayer_settings.dart';

void main() {
  CalculationMethodOption? method(String? country, {String? code}) =>
      PrayerSettings.suggestMethodForCountry(country, countryCode: code);

  test('a country with its own method is selected from the country name', () {
    expect(method('Indonesia'), CalculationMethodOption.kemenag);
    expect(method('Malaysia'), CalculationMethodOption.jakim);
    expect(method('Singapore'), CalculationMethodOption.muis);
    expect(method('Turkey'), CalculationMethodOption.diyanet);
    expect(method('Egypt'), CalculationMethodOption.egyptian);
    expect(method('Pakistan'), CalculationMethodOption.karachi);
    expect(method('Saudi Arabia'), CalculationMethodOption.ummAlQura);
    expect(method('Tunisia'), CalculationMethodOption.tunisia);
    expect(method('Algeria'), CalculationMethodOption.algeria);
    expect(method('Russia'), CalculationMethodOption.russia);
    expect(method('United States'), CalculationMethodOption.isna);
    expect(method('Canada'), CalculationMethodOption.isna);
  });

  test('a similar country name does not take another country\'s method', () {
    expect(method('Turkmenistan'), CalculationMethodOption.muslimWorldLeague);
    expect(
      method('United Arab Emirates'),
      CalculationMethodOption.muslimWorldLeague,
    );
    expect(method('United Kingdom'), CalculationMethodOption.muslimWorldLeague);
  });

  test('the ISO code wins over a translated country name', () {
    expect(
      method('Indonésie', code: 'ID'),
      CalculationMethodOption.kemenag,
    );
    expect(method('États-Unis', code: 'US'), CalculationMethodOption.isna);
  });

  test('a known country without its own method uses Muslim World League', () {
    expect(method('France'), CalculationMethodOption.muslimWorldLeague);
    expect(method('Anywhere', code: 'FR'), CalculationMethodOption.muslimWorldLeague);
  });

  test('no country leaves the choice unset', () {
    expect(method(null), isNull);
    expect(method('  '), isNull);
  });

  test('an older save that already picked a method is kept', () {
    final kept = PrayerSettings.fromJson(const {
      'calculationMethod': 'muslimWorldLeague',
    });
    expect(kept.calculationMethodChosenManually, isTrue);

    final untouched = PrayerSettings.fromJson(const {
      'calculationMethod': 'isna',
    });
    expect(untouched.calculationMethodChosenManually, isFalse);

    final roundTrip = PrayerSettings.fromJson(
      const PrayerSettings(
        calculationMethod: CalculationMethodOption.kemenag,
        calculationMethodChosenManually: true,
      ).toJson(),
    );
    expect(roundTrip.calculationMethod, CalculationMethodOption.kemenag);
    expect(roundTrip.calculationMethodChosenManually, isTrue);
  });
}
