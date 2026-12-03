import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../services/part_content_service.dart';
import '../theme/tv_colors.dart';
import 'tv_async_content.dart';
import 'tv_focus_card.dart';

/// Real infographic viewer — ported from seerah_app's infographics_tab.dart.
/// Pinch-to-zoom doesn't make sense with a D-pad, so this just shows the
/// image full-bleed with a style switcher (Standard / Concise / Bento Grid,
/// whichever styles the part actually has).
class TvInfographicsViewer extends StatefulWidget {
  final int partNumber;
  const TvInfographicsViewer({super.key, required this.partNumber});

  @override
  State<TvInfographicsViewer> createState() => _TvInfographicsViewerState();
}

class _TvInfographicsViewerState extends State<TvInfographicsViewer> {
  int _styleIndex = 0;

  @override
  Widget build(BuildContext context) {
    return TvAsyncContent<InfographicSet>(
      partNumber: widget.partNumber,
      fetch: () => PartContentService.fetchInfographics(widget.partNumber),
      isEmpty: (s) => s.nonEmptyStyles.isEmpty,
      emptyIcon: Icons.auto_awesome_mosaic_outlined,
      emptyTitle: 'No infographics for this part',
      emptySubtitle: 'Infographics haven\'t been published for this part yet.',
      builder: (context, set) {
        final styles = set.nonEmptyStyles;
        final index = _styleIndex.clamp(0, styles.length - 1);
        final active = styles[index];

        return Column(
          children: [
            if (styles.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    for (int i = 0; i < styles.length; i++) ...[
                      TvFocusCard(
                        autofocus: i == 0,
                        onSelect: () => setState(() => _styleIndex = i),
                        child: _Chip(
                          label: styles[i].label,
                          selected: i == index,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ],
                ),
              ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  color: Colors.black,
                  width: double.infinity,
                  child: Center(
                    child: CachedNetworkImage(
                      key: ValueKey(active.url),
                      imageUrl: active.url,
                      fit: BoxFit.contain,
                      placeholder: (_, __) =>
                          CircularProgressIndicator(color: TvColors.gold),
                      errorWidget: (_, __, ___) => Icon(
                        Icons.broken_image_outlined,
                        color: TvColors.textMuted,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  const _Chip({required this.label, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? TvColors.gold.withValues(alpha: 0.15) : TvColors.card,
        border: Border.all(color: selected ? TvColors.gold : TvColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? TvColors.textPrimary : TvColors.textMuted,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}
