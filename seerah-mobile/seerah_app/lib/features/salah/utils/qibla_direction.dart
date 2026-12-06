import 'dart:math' as math;

import 'package:adhan_dart/adhan_dart.dart' as adhan;

/// Direction of the Kaaba from any city.
///
/// The bearing is the great-circle course to the Kaaba in Makkah, measured
/// clockwise from true north. It is the same calculation the prayer times
/// use, so a new city always faces Makkah and never a fixed compass point.
double qiblaBearingDegrees(double latitude, double longitude) {
  final bearing = adhan.Qibla.qibla(
    adhan.Coordinates(latitude, longitude),
  );
  return (bearing + 360.0) % 360.0;
}

/// Distance from [latitude], [longitude] to the Kaaba, in kilometers.
double kaabaDistanceKm(double latitude, double longitude) {
  const earthRadiusKm = 6371.0;
  final kaabaLat = adhan.Qibla.makkah.latitude;
  final kaabaLng = adhan.Qibla.makkah.longitude;
  final dPhi = _rad(kaabaLat - latitude);
  final dLambda = _rad(kaabaLng - longitude);
  final a = math.pow(math.sin(dPhi / 2), 2) +
      math.cos(_rad(latitude)) *
          math.cos(_rad(kaabaLat)) *
          math.pow(math.sin(dLambda / 2), 2);
  return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

/// Magnetic north is not true north, and the gap (declination) is different
/// in every city. Android's compass is magnetic, so the qibla screen adds
/// this before it turns the arrow. That keeps the arrow on Makkah for
/// whatever city is selected.
///
/// East is positive. The model is the public-domain World Magnetic Model
/// 2025, checked against NOAA's published test points.
double magneticDeclinationDegrees(
  double latitude,
  double longitude, {
  DateTime? at,
}) {
  final when = (at ?? DateTime.now()).toUtc();
  final key = Object.hash(
    latitude.toStringAsFixed(3),
    longitude.toStringAsFixed(3),
    when.year,
    when.month,
    when.day,
  );
  if (key == _declinationKey && _declinationCache != null) {
    return _declinationCache!;
  }
  final value = _declination(latitude, longitude, _decimalYear(when));
  _declinationKey = key;
  _declinationCache = value;
  return value;
}

/// Turns a magnetic compass heading into a true-north heading for [latitude]
/// and [longitude].
double trueHeadingDegrees(
  double magneticHeading,
  double latitude,
  double longitude, {
  DateTime? at,
}) {
  return (magneticHeading +
          magneticDeclinationDegrees(latitude, longitude, at: at) +
          360.0) %
      360.0;
}

int? _declinationKey;
double? _declinationCache;

double _rad(double deg) => deg * math.pi / 180.0;

double _decimalYear(DateTime utc) {
  final start = DateTime.utc(utc.year, 1, 1);
  final end = DateTime.utc(utc.year + 1, 1, 1);
  final fraction = utc.difference(start).inMicroseconds /
      end.difference(start).inMicroseconds;
  // WMM2025 is the model for 2025 through 2030.
  return (utc.year + fraction).clamp(2025.0, 2030.0);
}

const _nmax = 12;
const _aRef = 6371.2;
const _wgsA = 6378.137;
const _wgsE2 = 0.0066943799901413165;

/// n, m, g, h, g-dot, h-dot. Epoch 2025.0. From NOAA WMM.COF.
const _wmm = <List<double>>[
  [1, 0, -29351.8, 0.0, 12.0, 0.0],
  [1, 1, -1410.8, 4545.4, 9.7, -21.5],
  [2, 0, -2556.6, 0.0, -11.6, 0.0],
  [2, 1, 2951.1, -3133.6, -5.2, -27.7],
  [2, 2, 1649.3, -815.1, -8.0, -12.1],
  [3, 0, 1361.0, 0.0, -1.3, 0.0],
  [3, 1, -2404.1, -56.6, -4.2, 4.0],
  [3, 2, 1243.8, 237.5, 0.4, -0.3],
  [3, 3, 453.6, -549.5, -15.6, -4.1],
  [4, 0, 895.0, 0.0, -1.6, 0.0],
  [4, 1, 799.5, 278.6, -2.4, -1.1],
  [4, 2, 55.7, -133.9, -6.0, 4.1],
  [4, 3, -281.1, 212.0, 5.6, 1.6],
  [4, 4, 12.1, -375.6, -7.0, -4.4],
  [5, 0, -233.2, 0.0, 0.6, 0.0],
  [5, 1, 368.9, 45.4, 1.4, -0.5],
  [5, 2, 187.2, 220.2, 0.0, 2.2],
  [5, 3, -138.7, -122.9, 0.6, 0.4],
  [5, 4, -142.0, 43.0, 2.2, 1.7],
  [5, 5, 20.9, 106.1, 0.9, 1.9],
  [6, 0, 64.4, 0.0, -0.2, 0.0],
  [6, 1, 63.8, -18.4, -0.4, 0.3],
  [6, 2, 76.9, 16.8, 0.9, -1.6],
  [6, 3, -115.7, 48.8, 1.2, -0.4],
  [6, 4, -40.9, -59.8, -0.9, 0.9],
  [6, 5, 14.9, 10.9, 0.3, 0.7],
  [6, 6, -60.7, 72.7, 0.9, 0.9],
  [7, 0, 79.5, 0.0, -0.0, 0.0],
  [7, 1, -77.0, -48.9, -0.1, 0.6],
  [7, 2, -8.8, -14.4, -0.1, 0.5],
  [7, 3, 59.3, -1.0, 0.5, -0.8],
  [7, 4, 15.8, 23.4, -0.1, 0.0],
  [7, 5, 2.5, -7.4, -0.8, -1.0],
  [7, 6, -11.1, -25.1, -0.8, 0.6],
  [7, 7, 14.2, -2.3, 0.8, -0.2],
  [8, 0, 23.2, 0.0, -0.1, 0.0],
  [8, 1, 10.8, 7.1, 0.2, -0.2],
  [8, 2, -17.5, -12.6, 0.0, 0.5],
  [8, 3, 2.0, 11.4, 0.5, -0.4],
  [8, 4, -21.7, -9.7, -0.1, 0.4],
  [8, 5, 16.9, 12.7, 0.3, -0.5],
  [8, 6, 15.0, 0.7, 0.2, -0.6],
  [8, 7, -16.8, -5.2, -0.0, 0.3],
  [8, 8, 0.9, 3.9, 0.2, 0.2],
  [9, 0, 4.6, 0.0, -0.0, 0.0],
  [9, 1, 7.8, -24.8, -0.1, -0.3],
  [9, 2, 3.0, 12.2, 0.1, 0.3],
  [9, 3, -0.2, 8.3, 0.3, -0.3],
  [9, 4, -2.5, -3.3, -0.3, 0.3],
  [9, 5, -13.1, -5.2, 0.0, 0.2],
  [9, 6, 2.4, 7.2, 0.3, -0.1],
  [9, 7, 8.6, -0.6, -0.1, -0.2],
  [9, 8, -8.7, 0.8, 0.1, 0.4],
  [9, 9, -12.9, 10.0, -0.1, 0.1],
  [10, 0, -1.3, 0.0, 0.1, 0.0],
  [10, 1, -6.4, 3.3, 0.0, 0.0],
  [10, 2, 0.2, 0.0, 0.1, -0.0],
  [10, 3, 2.0, 2.4, 0.1, -0.2],
  [10, 4, -1.0, 5.3, -0.0, 0.1],
  [10, 5, -0.6, -9.1, -0.3, -0.1],
  [10, 6, -0.9, 0.4, 0.0, 0.1],
  [10, 7, 1.5, -4.2, -0.1, 0.0],
  [10, 8, 0.9, -3.8, -0.1, -0.1],
  [10, 9, -2.7, 0.9, -0.0, 0.2],
  [10, 10, -3.9, -9.1, -0.0, -0.0],
  [11, 0, 2.9, 0.0, 0.0, 0.0],
  [11, 1, -1.5, 0.0, -0.0, -0.0],
  [11, 2, -2.5, 2.9, 0.0, 0.1],
  [11, 3, 2.4, -0.6, 0.0, -0.0],
  [11, 4, -0.6, 0.2, 0.0, 0.1],
  [11, 5, -0.1, 0.5, -0.1, -0.0],
  [11, 6, -0.6, -0.3, 0.0, -0.0],
  [11, 7, -0.1, -1.2, -0.0, 0.1],
  [11, 8, 1.1, -1.7, -0.1, -0.0],
  [11, 9, -1.0, -2.9, -0.1, 0.0],
  [11, 10, -0.2, -1.8, -0.1, 0.0],
  [11, 11, 2.6, -2.3, -0.1, 0.0],
  [12, 0, -2.0, 0.0, 0.0, 0.0],
  [12, 1, -0.2, -1.3, 0.0, -0.0],
  [12, 2, 0.3, 0.7, -0.0, 0.0],
  [12, 3, 1.2, 1.0, -0.0, -0.1],
  [12, 4, -1.3, -1.4, -0.0, 0.1],
  [12, 5, 0.6, -0.0, -0.0, -0.0],
  [12, 6, 0.6, 0.6, 0.1, -0.0],
  [12, 7, 0.5, -0.1, -0.0, -0.0],
  [12, 8, -0.1, 0.8, 0.0, 0.0],
  [12, 9, -0.4, 0.1, 0.0, -0.0],
  [12, 10, -0.2, -1.0, -0.1, -0.0],
  [12, 11, -1.3, 0.1, -0.0, 0.0],
  [12, 12, -0.7, 0.2, -0.1, -0.1],
];

double _declination(double latitude, double longitude, double year) {
  final g = List.generate(_nmax + 1, (_) => List<double>.filled(_nmax + 1, 0));
  final h = List.generate(_nmax + 1, (_) => List<double>.filled(_nmax + 1, 0));
  final dt = year - 2025.0;
  for (final row in _wmm) {
    final n = row[0].toInt();
    final m = row[1].toInt();
    g[n][m] = row[2] + dt * row[4];
    h[n][m] = row[3] + dt * row[5];
  }

  final phi = _rad(latitude);
  final sinPhi = math.sin(phi);
  final cosPhi = math.cos(phi);
  final nRadius = _wgsA / math.sqrt(1.0 - _wgsE2 * sinPhi * sinPhi);
  final xGeod = nRadius * cosPhi;
  final zGeod = nRadius * (1.0 - _wgsE2) * sinPhi;
  final radius = math.sqrt(xGeod * xGeod + zGeod * zGeod);
  final phiC = math.atan2(zGeod, xGeod);
  final delta = phi - phiC;
  final theta = math.pi / 2.0 - phiC;
  final ct = math.cos(theta);
  final st = math.sin(theta);

  final p = List.generate(_nmax + 1, (_) => List<double>.filled(_nmax + 1, 0));
  final d = List.generate(_nmax + 1, (_) => List<double>.filled(_nmax + 1, 0));
  p[0][0] = 1.0;
  p[1][0] = ct;
  d[1][0] = -st;
  p[1][1] = st;
  d[1][1] = ct;
  for (var n = 2; n <= _nmax; n++) {
    final k = math.sqrt((2.0 * n - 1.0) / (2.0 * n));
    p[n][n] = k * st * p[n - 1][n - 1];
    d[n][n] = k * (ct * p[n - 1][n - 1] + st * d[n - 1][n - 1]);
    for (var m = 0; m < n; m++) {
      final a2 = n - 1 >= m ? math.sqrt((n - 1.0) * (n - 1.0) - m * m) : 0.0;
      final den = math.sqrt(n * n - m * m);
      final p2 = n - 2 >= m ? p[n - 2][m] : 0.0;
      final d2 = n - 2 >= m ? d[n - 2][m] : 0.0;
      p[n][m] = ((2.0 * n - 1.0) * ct * p[n - 1][m] - a2 * p2) / den;
      d[n][m] =
          ((2.0 * n - 1.0) * (ct * d[n - 1][m] - st * p[n - 1][m]) - a2 * d2) /
              den;
    }
  }

  final rr = List<double>.generate(
    _nmax + 1,
    (n) => math.pow(_aRef / radius, n + 2).toDouble(),
  );
  final lam = _rad(longitude);
  var br = 0.0;
  var bt = 0.0;
  var bp = 0.0;
  for (var m = 0; m <= _nmax; m++) {
    final c = math.cos(m * lam);
    final s = math.sin(m * lam);
    var gr = 0.0;
    var hr = 0.0;
    var gt = 0.0;
    var ht = 0.0;
    var gp = 0.0;
    var hp = 0.0;
    for (var n = math.max(1, m); n <= _nmax; n++) {
      final f = rr[n];
      gr += (n + 1) * f * g[n][m] * p[n][m];
      hr += (n + 1) * f * h[n][m] * p[n][m];
      gt += f * g[n][m] * d[n][m];
      ht += f * h[n][m] * d[n][m];
      gp += f * g[n][m] * p[n][m];
      hp += f * h[n][m] * p[n][m];
    }
    br += gr * c + hr * s;
    bt -= gt * c + ht * s;
    bp += m * (gp * s - hp * c);
  }
  if (st.abs() > 1e-8) {
    bp /= st;
  } else {
    bp = 0.0;
  }
  final xNorth = -bt;
  final zDown = -br;
  final cd = math.cos(delta);
  final sd = math.sin(delta);
  final north = xNorth * cd + zDown * sd;
  final east = bp;
  return math.atan2(east, north) * 180.0 / math.pi;
}
