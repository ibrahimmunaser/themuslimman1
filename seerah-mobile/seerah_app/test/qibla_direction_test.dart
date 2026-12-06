import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/utils/qibla_direction.dart';

void main() {
  test('the bearing is the published course to the Kaaba', () {
    // Values published with the adhan qibla tests.
    expect(
      qiblaBearingDegrees(35.78056, -78.6389),
      closeTo(55.82, 0.1),
    );
    expect(
      qiblaBearingDegrees(51.5074, -0.1278),
      closeTo(118.99, 0.1),
    );
    expect(
      qiblaBearingDegrees(-39.231, 12.412),
      closeTo(28.02, 0.1),
    );
  });

  test('standing on any side of the Kaaba, the arrow faces Makkah', () {
    const kaabaLat = 21.4225241;
    const kaabaLng = 39.8261818;
    expect(qiblaBearingDegrees(kaabaLat + 0.2, kaabaLng), closeTo(180, 1));
    expect(qiblaBearingDegrees(kaabaLat - 0.2, kaabaLng), closeTo(0, 1));
    expect(qiblaBearingDegrees(kaabaLat, kaabaLng + 0.2), closeTo(270, 1));
    expect(qiblaBearingDegrees(kaabaLat, kaabaLng - 0.2), closeTo(90, 1));
  });

  test('walking the bearing gets closer to the Kaaba from every region', () {
    const cities = <List<double>>[
      [42.3223, -83.1763], // Dearborn
      [40.7128, -74.0060], // New York
      [51.5074, -0.1278], // London
      [21.3891, 39.8579], // Makkah, off the Kaaba itself
      [-6.2088, 106.8456], // Jakarta
      [1.3521, 103.8198], // Singapore
      [35.6762, 139.6503], // Tokyo
      [-33.8688, 151.2093], // Sydney
      [-1.2921, 36.8219], // Nairobi
      [55.7558, 37.6173], // Moscow
      [-22.9068, -43.1729], // Rio
      [64.1466, -21.9426], // Reykjavik
      [19.0760, 72.8777], // Mumbai
    ];
    for (final city in cities) {
      final before = kaabaDistanceKm(city[0], city[1]);
      final bearing = qiblaBearingDegrees(city[0], city[1]);
      final step = _move(city[0], city[1], bearing, 1);
      final after = kaabaDistanceKm(step.$1, step.$2);
      expect(after, lessThan(before - 0.8), reason: '${city[0]}, ${city[1]}');
    }
  });

  test('Dearborn is northeast of true north, about 10,800 km away', () {
    expect(qiblaBearingDegrees(42.3223, -83.1763), closeTo(52, 2));
    expect(kaabaDistanceKm(42.3223, -83.1763), closeTo(10832, 20));
  });

  test('magnetic declination matches NOAA WMM2025 at sea level', () {
    final y2025 = DateTime.utc(2025, 1, 1);
    final y2027 = DateTime.utc(2027, 7, 2, 12);
    expect(magneticDeclinationDegrees(80, 0, at: y2025), closeTo(1.28, 0.05));
    expect(
      magneticDeclinationDegrees(0, 120, at: y2025),
      closeTo(-0.16, 0.05),
    );
    expect(
      magneticDeclinationDegrees(-80, 240, at: y2025),
      closeTo(68.78, 0.05),
    );
    expect(magneticDeclinationDegrees(80, 0, at: y2027), closeTo(2.59, 0.05));
    expect(
      magneticDeclinationDegrees(0, 120, at: y2027),
      closeTo(-0.24, 0.05),
    );
    expect(
      magneticDeclinationDegrees(-80, 240, at: y2027),
      closeTo(68.49, 0.05),
    );
  });

  test('Dearborn compass readings shift west of true north', () {
    final when = DateTime.utc(2026, 12, 5);
    final declination = magneticDeclinationDegrees(
      42.3223,
      -83.1763,
      at: when,
    );
    expect(declination, closeTo(-7.44, 0.1));
    // A phone aimed at magnetic north is still west of true north.
    expect(
      trueHeadingDegrees(0, 42.3223, -83.1763, at: when),
      closeTo(352.56, 0.1),
    );
  });
}

(double, double) _move(double lat, double lng, double bearingDeg, double km) {
  const radius = 6371.0;
  final d = km / radius;
  final br = bearingDeg * math.pi / 180.0;
  final lat1 = lat * math.pi / 180.0;
  final lng1 = lng * math.pi / 180.0;
  final lat2 = math.asin(
    math.sin(lat1) * math.cos(d) + math.cos(lat1) * math.sin(d) * math.cos(br),
  );
  final lng2 = lng1 +
      math.atan2(
        math.sin(br) * math.sin(d) * math.cos(lat1),
        math.cos(d) - math.sin(lat1) * math.sin(lat2),
      );
  return (lat2 * 180.0 / math.pi, lng2 * 180.0 / math.pi);
}
