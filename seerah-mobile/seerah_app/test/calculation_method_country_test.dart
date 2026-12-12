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
      method('United States of America'),
      CalculationMethodOption.muslimWorldLeague,
    );
  });

  test('each country with its own authority uses that method', () {
    expect(method('United Arab Emirates'), CalculationMethodOption.dubai);
    expect(method('Kuwait'), CalculationMethodOption.kuwait);
    expect(method('Qatar'), CalculationMethodOption.qatar);
    expect(method('Bahrain'), CalculationMethodOption.ummAlQura);
    expect(method('Jordan'), CalculationMethodOption.jordan);
    expect(method('Morocco'), CalculationMethodOption.morocco);
    expect(method('France'), CalculationMethodOption.france);
    expect(method('Portugal'), CalculationMethodOption.portugal);
    expect(
      method('United Kingdom'),
      CalculationMethodOption.moonsightingCommittee,
    );
    expect(method('India'), CalculationMethodOption.karachi);
    expect(method('Bangladesh'), CalculationMethodOption.karachi);
    expect(method('Syria'), CalculationMethodOption.egyptian);
    expect(method('Cyprus'), CalculationMethodOption.diyanet);
    expect(method('Brunei'), CalculationMethodOption.jakim);
    expect(method('Germany'), CalculationMethodOption.muslimWorldLeague);
    expect(method('Iran'), CalculationMethodOption.muslimWorldLeague);
  });

  test('the ISO code wins over a translated country name', () {
    expect(method('Indonésie', code: 'ID'), CalculationMethodOption.kemenag);
    expect(method('États-Unis', code: 'US'), CalculationMethodOption.isna);
  });

  test('a known country without its own method uses Muslim World League', () {
    expect(method('Germany'), CalculationMethodOption.muslimWorldLeague);
    expect(
      method('Anywhere', code: 'DE'),
      CalculationMethodOption.muslimWorldLeague,
    );
  });

  test('the ISO code picks the method over a translated country name', () {
    expect(method('France', code: 'AE'), CalculationMethodOption.dubai);
    expect(
      method('Anywhere', code: 'GB'),
      CalculationMethodOption.moonsightingCommittee,
    );
  });

  AsrMethod? asr(String? country, {String? code}) =>
      PrayerSettings.suggestAsrMethodForCountry(country, countryCode: code);

  test('Asr follows the timetable used in that country', () {
    expect(asr('Pakistan'), AsrMethod.hanafi);
    expect(asr('Turkey'), AsrMethod.hanafi);
    expect(asr('India'), AsrMethod.hanafi);
    expect(asr('Russia'), AsrMethod.hanafi);
    expect(asr('Bosnia and Herzegovina'), AsrMethod.hanafi);
    expect(asr('Turkmenistan'), AsrMethod.hanafi);
    expect(asr('Saudi Arabia'), AsrMethod.standard);
    expect(asr('Indonesia'), AsrMethod.standard);
    expect(asr('Egypt'), AsrMethod.standard);
    expect(asr('United States'), AsrMethod.standard);
    expect(asr('Sri Lanka'), AsrMethod.standard);
    expect(asr('باكستان', code: 'PK'), AsrMethod.hanafi);
    expect(asr('États-Unis', code: 'US'), AsrMethod.standard);
    expect(asr(null), isNull);
  });

  test('high latitudes use one seventh of the night', () {
    expect(
      PrayerSettings.suggestHighLatitudeRule(42.3),
      HighLatitudeRuleOption.middleOfTheNight,
    );
    expect(
      PrayerSettings.suggestHighLatitudeRule(51.5),
      HighLatitudeRuleOption.seventhOfTheNight,
    );
    expect(
      PrayerSettings.suggestHighLatitudeRule(-54.8),
      HighLatitudeRuleOption.seventhOfTheNight,
    );
    expect(
      PrayerSettings.suggestHighLatitudeRule(48),
      HighLatitudeRuleOption.middleOfTheNight,
    );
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
