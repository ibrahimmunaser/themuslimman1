import 'package:flutter/material.dart';

import '../theme/tv_colors.dart';

/// Small icon+label pill used for on-screen navigation affordances (Back on
/// the part screen, Exit on the home screen) — shared so both screens get
/// the identical "10-foot UI" look for this pattern. Wrap in a [TvFocusCard]
/// for D-pad focus/selection; this widget is purely visual.
class TvNavChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const TvNavChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: TvColors.card,
        border: Border.all(color: TvColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: TvColors.textPrimary),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: TvColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
