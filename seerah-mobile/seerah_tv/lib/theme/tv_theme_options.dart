import 'package:flutter/material.dart';

/// One selectable app theme. Only 4 colors are hand-picked per theme — page
/// background, cards/navigation, accent, main text — everything else is
/// derived from these by [TvColors.applyTheme]. Mirrors
/// seerah_app/lib/core/theme/theme_options.dart exactly (same ids, same
/// colors) so a user's theme choice "feels" the same across phone and TV,
/// even though each app persists its own pick separately.
class TvThemeOption {
  /// Stable id, persisted to SharedPreferences.
  final String id;

  final String label;
  final Color background;
  final Color cardNav;
  final Color accent;
  final Color mainText;

  const TvThemeOption({
    required this.id,
    required this.label,
    required this.background,
    required this.cardNav,
    required this.accent,
    required this.mainText,
  });
}

/// All 14 themes, in the order offered on the theme picker screen.
/// Black & Gold is the original/default look.
const kTvThemeOptions = <TvThemeOption>[
  TvThemeOption(
    id: 'blackGold',
    label: 'Black & Gold',
    background: Color(0xFF0A0A0A),
    cardNav: Color(0xFF1C1C1C),
    accent: Color(0xFFD4A017),
    mainText: Color(0xFFFFFFFF),
  ),
  TvThemeOption(
    id: 'emeraldNight',
    label: 'Emerald Night',
    background: Color(0xFF071A14),
    cardNav: Color(0xFF102A21),
    accent: Color(0xFF6ED6A5),
    mainText: Color(0xFFF0F7F2),
  ),
  TvThemeOption(
    id: 'midnightBlue',
    label: 'Midnight Blue',
    background: Color(0xFF080F20),
    cardNav: Color(0xFF14213A),
    accent: Color(0xFF80B8FF),
    mainText: Color(0xFFF2F6FF),
  ),
  TvThemeOption(
    id: 'royalPlum',
    label: 'Royal Plum',
    background: Color(0xFF180F20),
    cardNav: Color(0xFF2B1C35),
    accent: Color(0xFFC5A3E8),
    mainText: Color(0xFFF8F1FC),
  ),
  TvThemeOption(
    id: 'warmMocha',
    label: 'Warm Mocha',
    background: Color(0xFF191411),
    cardNav: Color(0xFF2B231D),
    accent: Color(0xFFD9B38C),
    mainText: Color(0xFFFAF3EA),
  ),
  TvThemeOption(
    id: 'ivoryForest',
    label: 'Ivory & Forest',
    background: Color(0xFFF7F4EB),
    cardNav: Color(0xFFEAE7DC),
    accent: Color(0xFF245741),
    mainText: Color(0xFF202D25),
  ),
  TvThemeOption(
    id: 'softSage',
    label: 'Soft Sage',
    background: Color(0xFFF0F4EE),
    cardNav: Color(0xFFE1E9DE),
    accent: Color(0xFF42634B),
    mainText: Color(0xFF243429),
  ),
  TvThemeOption(
    id: 'sandTerracotta',
    label: 'Sand & Terracotta',
    background: Color(0xFFFAF2E8),
    cardNav: Color(0xFFEFE1D0),
    accent: Color(0xFF9C4934),
    mainText: Color(0xFF392A23),
  ),
  TvThemeOption(
    id: 'obsidianSilver',
    label: 'Obsidian Silver',
    background: Color(0xFF101113),
    cardNav: Color(0xFF202226),
    accent: Color(0xFFC5CAD3),
    mainText: Color(0xFFF5F5F7),
  ),
  TvThemeOption(
    id: 'oceanTeal',
    label: 'Ocean Teal',
    background: Color(0xFF071C22),
    cardNav: Color(0xFF102F36),
    accent: Color(0xFF66D4D0),
    mainText: Color(0xFFEFFBFA),
  ),
  TvThemeOption(
    id: 'burgundyRose',
    label: 'Burgundy Rose',
    background: Color(0xFF210F16),
    cardNav: Color(0xFF361C26),
    accent: Color(0xFFE5A0B4),
    mainText: Color(0xFFFFF2F5),
  ),
  TvThemeOption(
    id: 'pearlSapphire',
    label: 'Pearl Sapphire',
    background: Color(0xFFF3F6FC),
    cardNav: Color(0xFFE5EBF5),
    accent: Color(0xFF315BA8),
    mainText: Color(0xFF1C2940),
  ),
  TvThemeOption(
    id: 'blushRosewood',
    label: 'Blush Rosewood',
    background: Color(0xFFFCF3F5),
    cardNav: Color(0xFFF2E2E7),
    accent: Color(0xFF984C65),
    mainText: Color(0xFF412B34),
  ),
  TvThemeOption(
    id: 'oliveLinen',
    label: 'Olive Linen',
    background: Color(0xFFF5F3E8),
    cardNav: Color(0xFFE8E5D3),
    accent: Color(0xFF626B35),
    mainText: Color(0xFF303422),
  ),
];

TvThemeOption tvThemeById(String id) =>
    kTvThemeOptions.firstWhere((t) => t.id == id, orElse: () => kTvThemeOptions.first);
