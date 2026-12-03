import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tv_colors.dart';
import 'tv_theme_options.dart';

const _tvThemeKey = 'seerah_tv_theme';

/// Holds the current theme id, repaints [TvColors], persists the choice,
/// and notifies listeners so the app can rebuild. The TV app has no
/// Riverpod/Provider setup (see tv_session_service.dart for the existing
/// "plain static singleton" pattern this follows), so this is a bare
/// [ChangeNotifier] singleton instead — the theme screen calls [setTheme],
/// and `main.dart`'s `AnimatedBuilder` rebuilds the whole app's content on
/// every notification.
class TvThemeController extends ChangeNotifier {
  TvThemeController._();
  static final instance = TvThemeController._();

  String _themeId = kTvThemeOptions.first.id;
  String get themeId => _themeId;

  /// Applies the persisted theme (if any) to [TvColors] before `runApp`,
  /// so the very first frame already shows the saved theme instead of
  /// flashing Black & Gold first — same rationale as
  /// `TvSessionService.init()` being awaited before `runApp` in main.dart.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_tvThemeKey);
    if (saved != null) {
      _themeId = saved;
      TvColors.applyTheme(tvThemeById(saved));
    }
  }

  Future<void> setTheme(String id) async {
    if (id == _themeId) return;
    TvColors.applyTheme(tvThemeById(id));
    _themeId = id;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tvThemeKey, id);
  }
}
