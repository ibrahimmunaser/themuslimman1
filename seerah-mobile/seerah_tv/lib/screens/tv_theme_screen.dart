import 'package:flutter/material.dart';

import '../theme/tv_colors.dart';
import '../theme/tv_theme_controller.dart';
import '../theme/tv_theme_options.dart';
import '../widgets/tv_focus_card.dart';
import '../widgets/tv_nav_chip.dart';

/// Lets the user pick one of the 14 color themes (see tv_theme_options.dart)
/// with a remote: a grid of swatch cards, each showing that theme's own
/// background/card/accent/text colors so it previews itself without
/// needing to actually apply it first. Selecting one calls
/// [TvThemeController.setTheme], which repaints the whole app immediately
/// (see main.dart's KeyedSubtree) and pops back to the home screen.
class TvThemeScreen extends StatelessWidget {
  const TvThemeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final activeId = TvThemeController.instance.themeId;
    return Scaffold(
      backgroundColor: TvColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(48, 28, 48, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TvFocusCard(
                onSelect: () => Navigator.of(context).maybePop(),
                child: TvNavChip(icon: Icons.arrow_back, label: 'Back'),
              ),
              const SizedBox(height: 20),
              Text(
                'Color Theme',
                style: TextStyle(
                  color: TvColors.textPrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pick a look for the whole app.',
                style: TextStyle(color: TvColors.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 300,
                    mainAxisSpacing: 24,
                    crossAxisSpacing: 24,
                    childAspectRatio: 16 / 11,
                  ),
                  itemCount: kTvThemeOptions.length,
                  itemBuilder: (context, i) {
                    final option = kTvThemeOptions[i];
                    final selected = option.id == activeId;
                    return TvFocusCard(
                      autofocus: selected,
                      onSelect: () async {
                        await TvThemeController.instance.setTheme(option.id);
                        if (context.mounted) Navigator.of(context).maybePop();
                      },
                      child: _ThemeSwatch(option: option, selected: selected),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  final TvThemeOption option;
  final bool selected;
  const _ThemeSwatch({required this.option, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: option.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? option.accent : Colors.white24,
          width: selected ? 3 : 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: option.accent,
                  shape: BoxShape.circle,
                ),
              ),
              if (selected) ...[
                const Spacer(),
                Icon(Icons.check_circle, color: option.accent, size: 20),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: option.cardNav,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Part 1',
              style: TextStyle(
                color: option.mainText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Spacer(),
          Text(
            option.label,
            style: TextStyle(
              color: option.mainText,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
