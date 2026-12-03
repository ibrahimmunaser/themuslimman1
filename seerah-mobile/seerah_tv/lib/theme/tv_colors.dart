import 'package:flutter/material.dart';

import 'tv_theme_options.dart';

/// App-wide chrome palette. Plain mutable statics (not `const`) so
/// [applyTheme] can repaint every screen at runtime when the user picks a
/// theme on [TvThemeScreen] — every `TvColors.xxx` call site across the app
/// automatically follows once [TvThemeController] triggers a rebuild.
/// Mirrors seerah_app/lib/core/theme/app_colors.dart.
class TvColors {
  // Base — reassigned by [applyTheme]; defaults are Black & Gold.
  static Color background = const Color(0xFF0A0A0A);
  static Color surface = const Color(0xFF141414);
  static Color card = const Color(0xFF1C1C1C);
  static Color border = const Color(0xFF2A2A2A);

  // Accent ("gold" kept as the field name every screen already reads — it's
  // simply "this theme's accent color" now, not literally gold).
  static Color gold = const Color(0xFFD4A017);
  static Color goldLight = const Color(0xFFE8C040);

  static Color textPrimary = const Color(0xFFFFFFFF);
  static Color textSecondary = const Color(0xFF9A9A9A);
  static Color textMuted = const Color(0xFF808080);

  /// True for a dark-background theme; false for a light one. Not
  /// currently read anywhere on TV (no status bar to repaint), kept for
  /// parity with the phone app in case a screen needs it later.
  static bool isDark = true;

  // Era accent colors — fixed per era regardless of the active chrome
  // theme, same rationale as the phone app: these are a Seerah-timeline
  // signal, not a brand color.
  static const eraPreIslamic = Color(0xFFA07840);
  static const eraBirthEarlyLife = Color(0xFF8A7AB0);
  static const eraEarlyRevelation = Color(0xFF4AA87E);
  static const eraMakkahPersecution = Color(0xFFC06060);
  static const eraHijrah = Color(0xFF5A90B0);
  static const eraMadinah = Color(0xFF6AAE50);
  static const eraCampaigns = Color(0xFFB08040);
  static const eraFinalYears = Color(0xFFD4AA60);

  static Color forEra(String era) {
    switch (era) {
      case 'pre-islamic':
        return eraPreIslamic;
      case 'birth-early-life':
        return eraBirthEarlyLife;
      case 'early-revelation':
        return eraEarlyRevelation;
      case 'makkah-persecution':
        return eraMakkahPersecution;
      case 'hijrah':
        return eraHijrah;
      case 'madinah':
        return eraMadinah;
      case 'campaigns':
        return eraCampaigns;
      case 'final-years':
        return eraFinalYears;
      default:
        return gold;
    }
  }

  /// Repaints every chrome field above from a 4-color [TvThemeOption] (page
  /// background, cards/navigation, accent, main text). Everything else
  /// (secondary/muted text, borders, the lighter accent shade) is derived
  /// with one consistent formula — same approach as the phone app's
  /// `AppColors.applyTheme`:
  ///  - secondary text = main text blended 30% toward the page background
  ///  - muted text = main text blended 50% toward the page background
  ///  - border = cards/nav blended 12% toward main text
  ///  - accent light = accent blended 25% toward main text
  static void applyTheme(TvThemeOption theme) {
    background = theme.background;
    surface = theme.cardNav;
    card = theme.cardNav;
    border = Color.lerp(theme.cardNav, theme.mainText, 0.12)!;

    gold = theme.accent;
    goldLight = Color.lerp(theme.accent, theme.mainText, 0.25)!;

    textPrimary = theme.mainText;
    textSecondary = Color.lerp(theme.mainText, theme.background, 0.3)!;
    textMuted = Color.lerp(theme.mainText, theme.background, 0.5)!;

    isDark = ThemeData.estimateBrightnessForColor(theme.background) == Brightness.dark;
  }
}
