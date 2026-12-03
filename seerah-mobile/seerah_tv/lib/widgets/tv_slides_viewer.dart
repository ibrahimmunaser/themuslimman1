import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../services/part_content_service.dart';
import '../theme/tv_colors.dart';
import 'tv_async_content.dart';
import 'tv_focus_card.dart';

/// Real slide deck viewer for a part — ported from seerah_app's
/// slides_tab.dart, simplified for D-pad navigation: deck choice (Presented
/// / Detailed / Key Facts, whichever decks the part actually has) and
/// Prev/Next become focusable [TvFocusCard]s instead of a swipeable
/// PageView, since there's no touch/swipe input on a TV remote.
class TvSlidesViewer extends StatelessWidget {
  final int partNumber;
  const TvSlidesViewer({super.key, required this.partNumber});

  @override
  Widget build(BuildContext context) {
    return TvAsyncContent<SlideSet>(
      partNumber: partNumber,
      fetch: () => PartContentService.fetchSlides(partNumber),
      isEmpty: (s) => s.nonEmptyDecks.isEmpty,
      emptyIcon: Icons.slideshow_outlined,
      emptyTitle: 'No slides for this part',
      emptySubtitle: 'Slides haven\'t been published for this part yet.',
      builder: (context, slides) => _SlidesBody(decks: slides.nonEmptyDecks),
    );
  }
}

class _SlidesBody extends StatefulWidget {
  final List<({String label, List<SlideFile> slides})> decks;
  const _SlidesBody({required this.decks});

  @override
  State<_SlidesBody> createState() => _SlidesBodyState();
}

class _SlidesBodyState extends State<_SlidesBody> {
  int _deckIndex = 0;
  int _slideIndex = 0;

  List<SlideFile> get _activeDeck => widget.decks[_deckIndex].slides;

  void _prev() {
    if (_slideIndex > 0) setState(() => _slideIndex--);
  }

  void _next() {
    if (_slideIndex < _activeDeck.length - 1) setState(() => _slideIndex++);
  }

  @override
  Widget build(BuildContext context) {
    final deck = _activeDeck;
    final slide = deck[_slideIndex.clamp(0, deck.length - 1)];
    final canPrev = _slideIndex > 0;
    final canNext = _slideIndex < deck.length - 1;

    return Column(
      children: [
        if (widget.decks.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                for (int i = 0; i < widget.decks.length; i++) ...[
                  TvFocusCard(
                    autofocus: i == 0,
                    onSelect: () => setState(() {
                      _deckIndex = i;
                      _slideIndex = 0;
                    }),
                    child: _Chip(
                      label: widget.decks[i].label,
                      selected: i == _deckIndex,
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
                  key: ValueKey(slide.medium),
                  imageUrl: slide.medium,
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
        const SizedBox(height: 16),
        Row(
          children: [
            TvFocusCard(
              autofocus: widget.decks.length <= 1,
              onSelect: _prev,
              child: _NavChip(
                label: 'Prev',
                enabled: canPrev,
                icon: Icons.chevron_left,
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  '${_slideIndex + 1} / ${deck.length}',
                  style: TextStyle(
                    color: TvColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            TvFocusCard(
              onSelect: _next,
              child: _NavChip(
                label: 'Next',
                enabled: canNext,
                icon: Icons.chevron_right,
                trailing: true,
              ),
            ),
          ],
        ),
      ],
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

class _NavChip extends StatelessWidget {
  final String label;
  final bool enabled;
  final IconData icon;
  final bool trailing;
  const _NavChip({
    required this.label,
    required this.enabled,
    required this.icon,
    this.trailing = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = enabled ? TvColors.textPrimary : TvColors.textMuted;
    final children = trailing
        ? [
            Text(label, style: TextStyle(color: color)),
            const SizedBox(width: 6),
            Icon(icon, size: 18, color: color),
          ]
        : [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color)),
          ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: TvColors.card,
        border: Border.all(color: TvColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
