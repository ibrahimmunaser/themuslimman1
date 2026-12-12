import 'package:flutter/material.dart';

import 'theme_options.dart';

/// App-wide chrome palette. These used to be `static const` (Black & Gold
/// only, baked in at compile time). They're now plain mutable statics so
/// [applyTheme] can repaint the whole app's chrome at runtime when the user
/// picks a theme on the Account screen — every one of the ~1000 existing
/// `AppColors.xxx` call sites across the app automatically follows, with no
/// need to touch each call site individually. See [AppThemeController] for
/// the Riverpod side (persistence + triggering a rebuild).
class AppColors {
  // Base — reassigned by [applyTheme]; defaults are Black & Gold.
  static Color background = const Color(0xFF0A0A0A);
  static Color surface = const Color(0xFF141414);
  static Color card = const Color(0xFF1C1C1C);
  static Color border = const Color(0xFF2A2A2A);
  static Color surfaceRaised = const Color(0xFF1A1A1A);

  // Accent ("gold" kept as the field name every screen already reads —
  // it's simply "this theme's accent color" now, not literally gold).
  static Color gold = const Color(0xFFD4A017);
  static Color goldDark = const Color(0xFFB8860B);
  static Color goldLight = const Color(0xFFE8C040);
  static Color goldFaded = const Color(0x33D4A017);

  /// Text/icon color to put on top of a solid [gold]-filled surface (e.g.
  /// the "Next" button) — black on a light accent, white on a dark one.
  static Color onGold = Colors.black;

  // Text
  static Color textPrimary = const Color(0xFFFFFFFF);
  static Color textSecondary = const Color(0xFF9A9A9A);
  static Color textMuted = const Color(0xFF808080);

  /// Secondary text that meets 4.5 : 1 on the theme's background and cards.
  /// [textMuted] is a fixed mid grey in most themes and measures 3.5 to 4.4 : 1
  /// on them, below what small text needs; this pulls it halfway to
  /// [textPrimary].
  static Color get textReadable => Color.lerp(textMuted, textPrimary, 0.5)!;

  /// [preferred] (default [textPrimary]) moved toward black or white, whichever
  /// suits [background], just far enough to reach 4.5 : 1 on it. For small
  /// text on a tinted chip or circle whose fill is not a theme color.
  static Color readableOn(Color background, [Color? preferred]) {
    final start = preferred ?? textPrimary;
    double ratio(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      final hi = la > lb ? la : lb;
      final lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    if (ratio(start, background) >= 4.5) return start;
    // Whichever of black and white stands out more. A mid-tone background
    // (luminance 0.18 to 0.4) reads better with black, which a flat 0.4
    // cut-off sent to white.
    final target =
        ratio(Colors.black, background) >= ratio(Colors.white, background)
        ? Colors.black
        : Colors.white;
    for (var t = 0.1; t <= 1.0; t += 0.1) {
      final c = Color.lerp(start, target, t)!;
      if (ratio(c, background) >= 4.5) return c;
    }
    return target;
  }

  /// [accent] (an era color, success green, error red…) as small text: moved
  /// toward black or white until it reaches 4.5 : 1 on the theme's page,
  /// its cards, and a card tinted with the accent itself (the chip or badge
  /// the text usually sits in). The accent is returned unchanged on themes
  /// where it already passes.
  static Color textOn(Color accent) {
    double ratio(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      final hi = la > lb ? la : lb;
      final lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    final surfaces = [
      background,
      card,
      Color.alphaBlend(accent.withValues(alpha: 0.2), card),
      Color.alphaBlend(accent.withValues(alpha: 0.2), background),
    ];
    bool ok(Color c) => surfaces.every((s) => ratio(c, s) >= 4.5);
    if (ok(accent)) return accent;
    final target = card.computeLuminance() > 0.4 ? Colors.black : Colors.white;
    for (var t = 0.1; t <= 1.0; t += 0.1) {
      final c = Color.lerp(accent, target, t)!;
      if (ok(c)) return c;
    }
    return target;
  }

  /// [gold] as small text.
  static Color get goldText => textOn(gold);

  /// Far end of [bannerGradient]: [gold], pulled back toward [surface] only as
  /// far as needed so the banner's text (80% [textPrimary], the dimmest line)
  /// reaches 4.5 : 1 along the middle of the gradient, where the text sits.
  /// Themes whose accent already allows that keep the full gold.
  static Color get bannerEnd {
    double lum(Color c) => c.computeLuminance();
    double ratio(Color a, Color b) {
      final hi = lum(a) > lum(b) ? lum(a) : lum(b);
      final lo = lum(a) > lum(b) ? lum(b) : lum(a);
      return (hi + 0.05) / (lo + 0.05);
    }

    final text = textPrimary.withValues(alpha: 0.8);
    for (var step = 20; step >= 0; step--) {
      final end = Color.lerp(surface, gold, step / 20)!;
      var ok = true;
      for (final s in const [0.2, 0.35, 0.5, 0.65, 0.8]) {
        final bg = Color.lerp(surface, end, s)!;
        if (ratio(Color.alphaBlend(text, bg), bg) < 4.5) {
          ok = false;
          break;
        }
      }
      if (ok) return end;
    }
    return surface;
  }

  /// Surah banner / header gradient used across the Quran screens.
  static LinearGradient get bannerGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surface, bannerEnd],
  );

  /// True for a dark-background theme (5 of the 8 themes); false for a
  /// light one (Ivory & Forest, Soft Sage, Sand & Terracotta). Drives
  /// status bar / system nav bar icon brightness.
  static bool isDark = true;

  // Gradient — a getter, not a stored const, since it embeds [background].
  static RadialGradient get backgroundGradient => RadialGradient(
    center: const Alignment(0, -0.5),
    radius: 1.3,
    colors: [Color.lerp(background, gold, 0.06) ?? background, background],
  );

  // Status — intentionally theme-invariant: these are universal semantic
  // signals (success/error/warning), not brand colors, so they stay
  // recognizable no matter which of the 8 themes is active.
  static const success = Color(0xFF4CAF50);
  static const error = Color(0xFFEF5350);
  static const warning = Color(0xFFFFA726);

  // Era colors (colorA) — Seerah timeline. Deliberately fixed per era,
  // regardless of the active chrome theme (see AppThemeController doc).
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

  /// Repaints every chrome field above from a 4-color [AppThemeOption]
  /// (page background, cards/navigation, accent, main text — the only 4
  /// values each theme actually specifies). Everything else (secondary/
  /// muted text, borders, the lighter/darker accent shades, the
  /// on-accent text color, dark-vs-light status bar) is derived from
  /// those 4 with one consistent formula, so it looks right for all 8
  /// themes without per-theme tuning:
  ///  - secondary text = main text blended 30% toward the page background
  ///    (20% on a light theme)
  ///  - muted text = main text blended 50% toward the page background
  ///    (36% on a light theme)
  ///  - border = cards/nav blended 12% toward main text (a touch lighter
  ///    than the card on a dark theme; a touch darker on a light one)
  ///  - accent dark/light = accent blended 25% toward background/text
  ///  - on-accent text = the theme background when the accent is light and
  ///    the background is darker (burgundy on the pink button), otherwise
  ///    black on a light accent or white on a dark accent
  ///  - isDark = estimated from the page background's own brightness
  static void applyTheme(AppThemeOption theme) {
    background = theme.background;
    surface = theme.cardNav;
    card = theme.cardNav;
    surfaceRaised = Color.lerp(theme.cardNav, theme.mainText, 0.05)!;
    border = Color.lerp(theme.cardNav, theme.mainText, 0.12)!;

    gold = theme.accent;
    goldDark = Color.lerp(theme.accent, theme.background, 0.25)!;
    goldLight = Color.lerp(theme.accent, theme.mainText, 0.25)!;
    goldFaded = theme.accent.withValues(alpha: 0.2);
    onGold = _onAccent(theme.accent, theme.background);

    textPrimary = theme.mainText;
    isDark =
        ThemeData.estimateBrightnessForColor(theme.background) ==
        Brightness.dark;

    // Dark text on a light page loses contrast faster than light text on a
    // dark one, so the light themes fade the softer text less.
    textSecondary = Color.lerp(
      theme.mainText,
      theme.background,
      isDark ? 0.3 : 0.2,
    )!;
    textMuted = Color.lerp(
      theme.mainText,
      theme.background,
      isDark ? 0.5 : 0.36,
    )!;
  }
}

/// Label color for a solid accent button. A light accent such as the
/// Burgundy & Rose pink uses the darker theme background so the words stay
/// readable. A dark accent keeps white.
Color _onAccent(Color accent, Color background) {
  final accentLum = accent.computeLuminance();
  if (accentLum > 0.35) {
    if (background.computeLuminance() + 0.12 < accentLum) return background;
    return Colors.black;
  }
  return Colors.white;
}
