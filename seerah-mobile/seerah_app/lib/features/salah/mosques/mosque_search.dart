import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../l10n/course_langs.dart';
import 'mosque_filter.dart';
import 'nearby_mosque.dart';

/// Mosques from OpenStreetMap, nearest first, within a short walk.
class MosqueSearch {
  static const _endpoints = [
    'https://overpass.openstreetmap.fr/api/interpreter',
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
  ];

  Future<List<NearbyMosque>> nearby(double latitude, double longitude) async {
    var found = await _around(latitude, longitude, 2000);
    if (found.length < 5) {
      found = await _around(latitude, longitude, 5000);
    }
    found.sort((a, b) => a.meters.compareTo(b.meters));
    return found.take(30).toList();
  }

  Future<List<NearbyMosque>> _around(
    double latitude,
    double longitude,
    int radius,
  ) async {
    final query =
        '[out:json][timeout:25];'
        '('
        'nwr["amenity"="place_of_worship"]["religion"="muslim"]'
        '(around:$radius,$latitude,$longitude);'
        // Some mosques are only drawn as a mosque building.
        'nwr["building"="mosque"]'
        '(around:$radius,$latitude,$longitude);'
        ');'
        // No cap here: a cap keeps an arbitrary few, not the nearest ones.
        'out center tags;';
    Object? decoded;
    Object? lastError;
    for (final endpoint in _endpoints) {
      try {
        final response = await http
            .post(
              Uri.parse(endpoint),
              headers: const {
                'User-Agent': 'TheMuslimMan/1.0 (com.themuslimman.seerah)',
              },
              body: {'data': query},
            )
            .timeout(const Duration(seconds: 25));
        if (response.statusCode != 200 || !response.body.startsWith('{')) {
          lastError = StateError('Overpass ${response.statusCode}');
          continue;
        }
        decoded = jsonDecode(response.body);
        break;
      } catch (error) {
        lastError = error;
      }
    }
    if (decoded == null) {
      throw lastError ?? StateError('Overpass unavailable');
    }
    if (decoded is! Map) return const [];
    final elements = decoded['elements'];
    if (elements is! List) return const [];

    final mosques = <NearbyMosque>[];
    final seen = <String>{};
    for (final raw in elements) {
      if (raw is! Map) continue;
      final lat = _coord(raw, 'lat');
      final lon = _coord(raw, 'lon');
      if (lat == null || lon == null) continue;
      final key = '${lat.toStringAsFixed(4)},${lon.toStringAsFixed(4)}';
      if (!seen.add(key)) continue;
      final tags = raw['tags'];
      final map = tags is Map ? tags : const {};
      if (!isSunniMosque(Map<String, dynamic>.from(map))) continue;
      final local = <String, String>{};
      for (final code in kSupportedCourseLangs) {
        final text = _text(map['name:$code']);
        if (text != null) local[code] = text;
      }
      mosques.add(
        NearbyMosque(
          name: _text(map['name']) ?? '',
          localNames: local,
          latitude: lat,
          longitude: lon,
          meters: metersBetween(latitude, longitude, lat, lon),
        ),
      );
    }
    return mosques;
  }

  double? _coord(Map raw, String key) {
    final direct = raw[key];
    if (direct is num) return direct.toDouble();
    final center = raw['center'];
    if (center is Map && center[key] is num) {
      return (center[key] as num).toDouble();
    }
    return null;
  }

  String? _text(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
