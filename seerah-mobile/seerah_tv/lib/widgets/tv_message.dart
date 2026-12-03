import 'package:flutter/material.dart';

import '../theme/tv_colors.dart';
import '../widgets/tv_focus_card.dart';

/// Shared "nothing to show" / error / access-denied panel, used by every
/// content tab (video, slides, infographics, notes, flashcards, quiz) so
/// they all look and behave the same way when something isn't available.
class TvMessage extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onRetry;

  /// Optional second focusable action next to Retry — used for the
  /// access-denied state's "Sign In" button (see tv_async_content.dart and
  /// tv_video_player.dart). `null` hides it entirely, leaving just Retry.
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  const TvMessage({
    super.key,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onRetry,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder + a min-height ConstrainedBox rather than a plain
    // Center: Center happily hands its child unbounded space and lets it
    // overflow in a tight viewport (e.g. when a parent screen's chrome —
    // like the part screen's Back button row — eats into the height this
    // panel has to work with), whereas this keeps the content centered
    // when there's room but scrollable instead of clipped/overflowing
    // when there isn't.
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 56, color: accent),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: TextStyle(
                      color: TvColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 80),
                    child: Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: TvColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // When there's a primary action (e.g. "Sign In"), it
                      // gets the autofocus — it's the thing most people in
                      // this state actually want, with Retry as a secondary
                      // option rather than competing for first focus.
                      if (onAction != null && actionLabel != null) ...[
                        TvFocusCard(
                          autofocus: true,
                          onSelect: onAction!,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: accent),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  actionIcon ?? Icons.login,
                                  size: 18,
                                  color: accent,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  actionLabel!,
                                  style: TextStyle(
                                    color: TvColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                      ],
                      TvFocusCard(
                        autofocus: onAction == null,
                        onSelect: onRetry,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: TvColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh,
                                size: 18,
                                color: TvColors.textPrimary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Retry',
                                style: TextStyle(color: TvColors.textPrimary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
