import 'package:adhan_dart/adhan_dart.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

String hm(DateTime utc, tz.Location loc) {
  final local = tz.TZDateTime.from(utc.toUtc(), loc);
  return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}:${local.second.toString().padLeft(2, '0')}';
}

void row(String name, double lat, double lng, String zone, DateTime date) {
  final loc = tz.getLocation(zone);
  final coords = Coordinates(lat, lng);
  final methods = <String, CalculationParameters>{
    'ISNA': CalculationMethodParameters.northAmerica(),
    'MWL': CalculationMethodParameters.muslimWorldLeague(),
    'Egypt': CalculationMethodParameters.egyptian(),
    'Karachi': CalculationMethodParameters.karachi(),
    'Kemenag': CalculationMethodParameters.indonesian(),
  };
  print('$name ${date.month}/${date.day}');
  for (final e in methods.entries) {
    final t = PrayerTimes(
      date: date,
      coordinates: coords,
      calculationParameters: e.value,
    );
    print(
      '  ${e.key.padRight(8)} F ${hm(t.fajr, loc)}  Sr ${hm(t.sunrise, loc)}  '
      'D ${hm(t.dhuhr, loc)}  A ${hm(t.asr, loc)}  '
      'M ${hm(t.maghrib, loc)}  I ${hm(t.isha, loc)}',
    );
  }
}

void main() {
  tzdata.initializeTimeZones();
  final spots = <(String, double, double, String)>[
    ('Palembang', -2.976, 104.775, 'Asia/Jakarta'),
    ('Prabumulih', -3.433, 104.233, 'Asia/Jakarta'),
    ('Lubuklinggau', -3.296, 102.862, 'Asia/Jakarta'),
    ('Lahat', -3.800, 103.533, 'Asia/Jakarta'),
    ('Baturaja', -4.129, 104.167, 'Asia/Jakarta'),
    ('Kayu Agung', -3.367, 104.833, 'Asia/Jakarta'),
    ('Jambi', -1.610, 103.613, 'Asia/Jakarta'),
    ('Bengkulu', -3.792, 102.261, 'Asia/Jakarta'),
    ('Pangkalpinang', -2.131, 106.117, 'Asia/Jakarta'),
    ('Bandar Lampung', -5.429, 105.262, 'Asia/Jakarta'),
    ('Metro', -5.113, 105.307, 'Asia/Jakarta'),
  ];
  for (final day in [2, 3]) {
    final date = DateTime.utc(2026, 12, day);
    for (final s in spots) {
      row(s.$1, s.$2, s.$3, s.$4, date);
    }
    print('---');
  }
}
