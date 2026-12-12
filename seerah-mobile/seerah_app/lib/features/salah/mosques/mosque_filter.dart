/// This app is for Sunni Muslims, so mosques that OpenStreetMap marks as
/// Shia (or another non-Sunni group), or that are plainly named as one, are
/// left out of the nearby list.
///
/// [tags] are the OpenStreetMap tags of one place of worship.
bool isSunniMosque(Map<String, dynamic> tags) {
  final denominations = _denominations(tags).toList();
  // An explicit "sunni" always wins, including "sunni;shia" style values.
  if (denominations.any(_isSunni)) return true;
  if (denominations.any(_excludedDenomination.hasMatch)) return false;

  for (final key in const ['name', 'alt_name', 'official_name', 'operator']) {
    final value = tags[key];
    if (value is String && _excludedName.hasMatch(_normalise(value))) {
      return false;
    }
  }
  return true;
}

Iterable<String> _denominations(Map<String, dynamic> tags) sync* {
  for (final key in const ['denomination', 'religion:denomination']) {
    final value = tags[key];
    if (value is! String) continue;
    for (final part in value.split(RegExp(r'[;,/]'))) {
      final cleaned = _normalise(part);
      if (cleaned.isNotEmpty) yield cleaned;
    }
  }
}

bool _isSunni(String value) =>
    value == 'sunni' || value.startsWith('sunni ') || value == 'sunnite';

String _normalise(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r"['’`´‘]"), '')
    .replaceAll(RegExp(r'[_\-]+'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

// Shia branches, plus Ahmadiyya, whom Sunni scholars do not count as Sunni.
final RegExp _excludedDenomination = RegExp(
  r'^(shia|shiah|shiite|shiaa|twelver|imami|imamiyya|jafari|jaafari|'
  r'ismaili|ismailia|nizari|bohra|dawoodi|alavi bohra|khoja|'
  r'zaidi|zaydi|fiver|alawite|alevi|ahmadiyya|ahmadi|ahmadiyah|'
  r'qadiani|lahore ahmadiyya)\b',
);

// Names only Shia centres use. Kept narrow on purpose: "Masjid Ali",
// "Hussaini Masjid" or "Baitul ..." are common among Sunnis too.
final RegExp _excludedName = RegExp(
  r'\b(husayniyy?ah?|hussainiyy?ah?|husseiniyy?ah?|hosseiniyeh|hussainia|'
  r'imam ?bar(gah|ah|a)|azakhana|ashurkhana|'
  r'ahl ?(ul|al|e)? ?bayt|ahlulbayt|ahlebait|ahlebayt|'
  r'jafari|jaafari|jafaria|jaffari|imamia|ismaili|jamatkhana|bohra|'
  r'ahmadiyya|ahmadiyyah|masumeen|masoumeen)\b|'
  r'\bimam (ali|hussain|hussein|husain|husayn|reza|redha|ridha|mahdi|'
  r'sadiq|kazim|kadhim|baqir|sajjad|askari|hadi|jawad|zaman|'
  r'al ?mahdi|al ?hussain|al ?hussein|al ?reza|al ?sadiq|al ?kazim)\b|'
  r'\b(zainabiyy?ah?|zaynabiyy?ah?|karbala|kadhimiya)\b',
);
