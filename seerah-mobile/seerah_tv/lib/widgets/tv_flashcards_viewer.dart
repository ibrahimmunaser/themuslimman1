import 'package:flutter/material.dart';

import '../services/part_content_service.dart';
import '../theme/tv_colors.dart';
import 'tv_async_content.dart';
import 'tv_focus_card.dart';

/// Real flashcard deck — ported from seerah_app's flashcards_tab.dart.
/// The card itself is a single big [TvFocusCard]: Select flips it between
/// question and answer, Prev/Next move through the deck.
class TvFlashcardsViewer extends StatelessWidget {
  final int partNumber;
  const TvFlashcardsViewer({super.key, required this.partNumber});

  @override
  Widget build(BuildContext context) {
    return TvAsyncContent<List<FlashcardModel>>(
      partNumber: partNumber,
      fetch: () => PartContentService.fetchFlashcards(partNumber),
      isEmpty: (cards) => cards.isEmpty,
      emptyIcon: Icons.style_outlined,
      emptyTitle: 'No flashcards for this part',
      emptySubtitle: 'Flashcards haven\'t been published for this part yet.',
      builder: (context, cards) => _FlashcardsBody(cards: cards),
    );
  }
}

class _FlashcardsBody extends StatefulWidget {
  final List<FlashcardModel> cards;
  const _FlashcardsBody({required this.cards});

  @override
  State<_FlashcardsBody> createState() => _FlashcardsBodyState();
}

class _FlashcardsBodyState extends State<_FlashcardsBody> {
  int _index = 0;
  bool _showAnswer = false;

  void _flip() => setState(() => _showAnswer = !_showAnswer);

  void _prev() {
    if (_index > 0) {
      setState(() {
        _index--;
        _showAnswer = false;
      });
    }
  }

  void _next() {
    if (_index < widget.cards.length - 1) {
      setState(() {
        _index++;
        _showAnswer = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.cards[_index];
    final canPrev = _index > 0;
    final canNext = _index < widget.cards.length - 1;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'Card ${_index + 1} / ${widget.cards.length}',
            style: TextStyle(color: TvColors.textMuted, fontSize: 13),
          ),
        ),
        Expanded(
          child: TvFocusCard(
            autofocus: true,
            onSelect: _flip,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: TvColors.surface,
                border: Border.all(color: TvColors.border),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _showAnswer ? Icons.lightbulb : Icons.help_outline,
                        size: 36,
                        color: TvColors.gold,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _showAnswer ? card.answer : card.question,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: TvColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _showAnswer
                            ? 'Press Select to see the question'
                            : 'Press Select to reveal the answer',
                        style: TextStyle(
                          color: TvColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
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
              onSelect: _prev,
              child: _NavChip(
                label: 'Prev',
                enabled: canPrev,
                icon: Icons.chevron_left,
              ),
            ),
            const Spacer(),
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
