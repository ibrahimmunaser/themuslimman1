import 'package:shared_preferences/shared_preferences.dart';

import 'dua_myself_topics.dart';

/// Saved choices for Du'a for Myself. The opening-related keys (opening style,
/// names offset, reflect-before-dua) belong to an optional opening that is not
/// in the current flow; they are kept so it can return later.
class DuaMyselfStore {
  static const styleKey = 'dua_myself_opening_style';
  static const offsetKey = 'dua_myself_names_offset';
  static const reflectBeforeKey = 'dua_myself_reflect_before';
  static const individualArabicKey = 'dua_myself_individual_arabic';
  static const individualSecondsKey = 'dua_myself_individual_seconds';
  static const arabicKey = 'dua_myself_include_arabic';
  static const readingKey = 'dua_myself_include_reading';
  static const individualTransliterationKey =
      'dua_myself_individual_transliteration';
  static const guidedTransliterationKey = 'dua_myself_guided_transliteration';

  static Future<SharedPreferences> get _prefs =>
      SharedPreferences.getInstance();

  /// True when the saved opening is the names reflection.
  /// A missing value is the short opening.
  static Future<bool> reflectOnNames() async {
    final prefs = await _prefs;
    return prefs.getString(styleKey) == 'names';
  }

  static Future<void> setReflectOnNames(bool names) async {
    final prefs = await _prefs;
    await prefs.setString(styleKey, names ? 'names' : 'short');
  }

  /// When on, each single du'a starts with the names reflection.
  /// Off opens the du'a right away.
  static Future<bool> reflectBeforeDua() async {
    final prefs = await _prefs;
    return prefs.getBool(reflectBeforeKey) ?? false;
  }

  static Future<void> setReflectBeforeDua(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(reflectBeforeKey, value);
  }

  /// When on, each single du'a also shows the Arabic.
  /// The page still scrolls either way.
  static Future<bool> showIndividualArabic() async {
    final prefs = await _prefs;
    return prefs.getBool(individualArabicKey) ?? false;
  }

  static Future<void> setShowIndividualArabic(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(individualArabicKey, value);
  }

  /// How long a single du'a stays up: 30 or 60 seconds. Null until the
  /// person picks one, so the app-wide du'a duration still applies.
  static Future<int?> individualSeconds() async {
    final prefs = await _prefs;
    final value = prefs.getInt(individualSecondsKey);
    return value == 30 || value == 60 ? value : null;
  }

  static Future<void> setIndividualSeconds(int seconds) async {
    final prefs = await _prefs;
    await prefs.setInt(individualSecondsKey, seconds == 60 ? 60 : 30);
  }

  static Future<int> namesOffset() async {
    final prefs = await _prefs;
    return prefs.getInt(offsetKey) ?? 0;
  }

  /// When on, the guided du'a also shows the Arabic.
  /// Until this is chosen on its own, it follows the individual switch.
  static Future<bool> includeArabic() async {
    final prefs = await _prefs;
    if (!prefs.containsKey(arabicKey)) {
      return prefs.getBool(individualArabicKey) ?? false;
    }
    return prefs.getBool(arabicKey) ?? false;
  }

  static Future<void> setIncludeArabic(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(arabicKey, value);
  }

  static Future<bool> includeReading() async {
    final prefs = await _prefs;
    return prefs.getBool(readingKey) ?? false;
  }

  static Future<void> setIncludeReading(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(readingKey, value);
  }

  /// When on (the default), each single du'a shows the transliteration.
  static Future<bool> showIndividualTransliteration() async {
    final prefs = await _prefs;
    return prefs.getBool(individualTransliterationKey) ?? true;
  }

  static Future<void> setShowIndividualTransliteration(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(individualTransliterationKey, value);
  }

  /// When on (the default), the guided du'a shows the transliteration.
  static Future<bool> showGuidedTransliteration() async {
    final prefs = await _prefs;
    return prefs.getBool(guidedTransliterationKey) ?? true;
  }

  static Future<void> setShowGuidedTransliteration(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(guidedTransliterationKey, value);
  }

  /// Moves the next reflection on by one set of names.
  static Future<void> advanceNames() async {
    final prefs = await _prefs;
    final next = duaMyselfNextNamesOffset(prefs.getInt(offsetKey) ?? 0);
    await prefs.setInt(offsetKey, next);
  }
}
