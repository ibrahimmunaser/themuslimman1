import 'dart:math' as math;

import '../../../l10n/app_strings.dart';

/// A mosque from OpenStreetMap, with the walk from the user's location.
class NearbyMosque {
  /// The name as the map has it (usually the local name). Empty when the map
  /// has none.
  final String name;

  /// Names the map holds in the app's languages, by language code.
  final Map<String, String> localNames;
  final double latitude;
  final double longitude;
  final int meters;

  const NearbyMosque({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.meters,
    this.localNames = const {},
  });

  /// About 80 metres a minute, a comfortable walking pace.
  int get walkMinutes => math.max(1, (meters / 80).round());

  /// The name in the reader's language when the map has it, otherwise the
  /// local name, otherwise a plain "Mosque".
  String titleFor(String lang) {
    final local = localNames[lang]?.trim();
    if (local != null && local.isNotEmpty) return local;
    final own = name.trim();
    if (own.isNotEmpty) return own;
    final english = localNames['en']?.trim();
    if (english != null && english.isNotEmpty) return english;
    return t(lang, 'mosquesUnnamed');
  }

  /// The map's own name, when the title is a translation of it.
  String? subtitleFor(String lang) {
    final own = name.trim();
    if (own.isEmpty || own == titleFor(lang)) return null;
    return own;
  }
}

int metersBetween(double lat1, double lon1, double lat2, double lon2) {
  const earth = 6371000.0;
  final p1 = lat1 * math.pi / 180;
  final p2 = lat2 * math.pi / 180;
  final dLat = (lat2 - lat1) * math.pi / 180;
  final dLon = (lon2 - lon1) * math.pi / 180;
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(p1) * math.cos(p2) * math.sin(dLon / 2) * math.sin(dLon / 2);
  return (earth * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))).round();
}
