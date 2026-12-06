import 'package:shared_preferences/shared_preferences.dart';

import 'dua_myself_topics.dart';

/// Saved choices for Du'a for Myself: which opening to use, and where
/// the names reflection left off.
class DuaMyselfStore {
  static const styleKey = 'dua_myself_opening_style';
  static const offsetKey = 'dua_myself_names_offset';
  static const reflectBeforeKey = 'dua_myself_reflect_before';
  static const individualArabicKey = 'dua_myself_individual_arabic';
  static const hideAmeenKey = 'dua_myself_hide_ameen';
  static const arabicKey = 'dua_myself_include_arabic';
  static const readingKey = 'dua_myself_include_reading';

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

  /// When on, a single du'a has no Ameen button.
  /// The page stays until the time ends.
  static Future<bool> hideAmeen() async {
    final prefs = await _prefs;
    return prefs.getBool(hideAmeenKey) ?? false;
  }

  static Future<void> setHideAmeen(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(hideAmeenKey, value);
  }

  static Future<int> namesOffset() async {
    final prefs = await _prefs;
    return prefs.getInt(offsetKey) ?? 0;
  }

  static Future<bool> includeArabic() async {
    final prefs = await _prefs;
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

  /// Moves the next reflection on by one set of names.
  static Future<void> advanceNames() async {
    final prefs = await _prefs;
    final next = duaMyselfNextNamesOffset(prefs.getInt(offsetKey) ?? 0);
    await prefs.setInt(offsetKey, next);
  }
}
