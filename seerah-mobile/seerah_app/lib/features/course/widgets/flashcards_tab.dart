import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/part_model.dart';
import '../../../core/providers/part_provider.dart';
import '../../../core/providers/progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import 'package:shimmer/shimmer.dart';

class FlashcardsTab extends ConsumerStatefulWidget {
  final int partNumber;
  const FlashcardsTab({super.key, required this.partNumber});

  @override
  ConsumerState<FlashcardsTab> createState() => _FlashcardsTabState();
}

class _FlashcardsTabState extends ConsumerState<FlashcardsTab> {
  int _currentIndex = 0;
  bool _showingAnswer = false;
  FlashcardLevel _level = FlashcardLevel.medium;
  bool _trackedReview = false;

  void _trackReviewOnce() {
    if (_trackedReview) return;
    _trackedReview = true;
    ref
        .read(progressProvider.notifier)
        .trackAssetOpened(widget.partNumber, 'flashcard');
  }

  void _flip() {
    // Credit review on first flip (engagement), not on tab mount — matches
    // web flashcards-viewer first-interaction tracking.
    _trackReviewOnce();
    setState(() => _showingAnswer = !_showingAnswer);
  }

  void _next(List<FlashcardModel> cards) {
    if (_currentIndex < cards.length - 1) {
      setState(() {
        _currentIndex++;
        _showingAnswer = false;
      });
    }
  }

  void _prev(List<FlashcardModel> cards) {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _showingAnswer = false;
      });
    }
  }

  void _reset() => setState(() {
    _currentIndex = 0;
    _showingAnswer = false;
  });

  void _setLevel(FlashcardLevel level) {
    setState(() {
      _level = level;
      _currentIndex = 0;
      _showingAnswer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final setAsync = ref.watch(flashcardSetProvider(widget.partNumber));
    final cardsAsync = setAsync.whenData((s) => s.forLevel(_level));

    return cardsAsync.when(
      loading: () => _LoadingCards(),
      error: (e, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.style_outlined, size: 48, color: AppColors.textReadable),
            const SizedBox(height: 12),
            Text(
              t(lang, 'flashcardsUnavailable'),
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () =>
                  ref.invalidate(flashcardSetProvider(widget.partNumber)),
              child: Text(t(lang, 'retry')),
            ),
          ],
        ),
      ),
      data: (cards) {
        if (cards.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.style_outlined,
                  size: 48,
                  color: AppColors.textReadable,
                ),
                const SizedBox(height: 12),
                Text(
                  t(lang, 'noFlashcardsForPart'),
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        final isLast = _currentIndex == cards.length - 1;

        return Column(
          children: [
            // Difficulty selector
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Flexible(
                    flex: 4,
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: 10,
                            bottom: 10,
                          ),
                          child: Text(
                            t(lang, 'levelLabel'),
                            style: TextStyle(
                              color: AppColors.textReadable,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        ...[
                          (FlashcardLevel.easy, t(lang, 'easy')),
                          (FlashcardLevel.medium, t(lang, 'medium')),
                          (FlashcardLevel.hard, t(lang, 'hard')),
                        ].map((pair) {
                          final selected = _level == pair.$1;
                          return Padding(
                            padding: const EdgeInsets.only(
                              right: 6,
                              bottom: 10,
                            ),
                            child: Material(
                              color: selected ? AppColors.gold : AppColors.card,
                              borderRadius: BorderRadius.circular(20),
                              child: InkWell(
                                onTap: () => _setLevel(pair.$1),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.gold
                                          : AppColors.border,
                                    ),
                                  ),
                                  child: Text(
                                    pair.$2,
                                    style: TextStyle(
                                      color: selected
                                          ? AppColors.onGold
                                          : AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 1,
                    child:
                        setAsync.whenOrNull(
                          data: (s) {
                            final count = s.forLevel(_level).length;
                            return Text(
                              tv(lang, 'countCards', {'n': count}),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textReadable,
                                fontSize: 11,
                              ),
                            );
                          },
                        ) ??
                        const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

            // Progress bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Row(
                children: [
                  Text(
                    '${_currentIndex + 1} / ${cards.length}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: (_currentIndex + 1) / cards.length,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.gold,
                        ),
                        minHeight: 4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: _reset,
                    icon: Icon(
                      Icons.refresh,
                      size: 18,
                      color: AppColors.textReadable,
                    ),
                    tooltip: t(lang, 'restart'),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                  ),
                ],
              ),
            ),

            // Card
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _flip,
                    borderRadius: BorderRadius.circular(20),
                    // The 3D Transform/rotateY flip renders the question and
                    // answer as two disconnected Text subtrees with no
                    // indication of the card's interactive/flippable nature
                    // or which face is currently showing — a screen reader
                    // user landed here only heard the raw question/answer
                    // text with no "double tap to flip" affordance and no
                    // announcement when the tap actually flipped the card.
                    child: Semantics(
                      button: true,
                      label: _showingAnswer
                          ? t(lang, 'flashcardAnswer')
                          : t(lang, 'flashcardQuestion'),
                      value: _showingAnswer
                          ? cards[_currentIndex].answer
                          : cards[_currentIndex].question,
                      hint: _showingAnswer
                          ? t(lang, 'doubleTapShowQuestion')
                          : t(lang, 'doubleTapRevealAnswer'),
                      liveRegion: true,
                      // The label/value above already fully describe this
                      // card, so the raw question/answer Text nodes inside
                      // _FlipCard would otherwise be announced a second time.
                      child: ExcludeSemantics(
                        child: _FlipCard(
                          // Without a key tied to the card index, Flutter
                          // reuses the same _FlipCardState across Next/Prev
                          // (same widget type/position in the tree) — its
                          // flip animation controller was mid-transition from
                          // the PREVIOUS card, so for one frame the new
                          // card's content briefly renders with the old flip
                          // progress.
                          key: ValueKey(_currentIndex),
                          question: cards[_currentIndex].question,
                          answer: cards[_currentIndex].answer,
                          showAnswer: _showingAnswer,
                          lang: lang,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Controls
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Wrap(
                alignment: WrapAlignment.spaceEvenly,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _NavButton(
                    icon: Icons.arrow_back,
                    label: t(lang, 'prev'),
                    onPressed: _currentIndex > 0 ? () => _prev(cards) : null,
                  ),
                  _FlipButton(
                    onTap: _flip,
                    showing: _showingAnswer,
                    lang: lang,
                  ),
                  _NavButton(
                    icon: Icons.arrow_forward,
                    label: isLast ? t(lang, 'done') : t(lang, 'next'),
                    onPressed: () => isLast ? _reset() : _next(cards),
                    primary: isLast,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FlipCard extends StatefulWidget {
  final String question;
  final String answer;
  final bool showAnswer;
  final String lang;

  const _FlipCard({
    super.key,
    required this.question,
    required this.answer,
    required this.showAnswer,
    required this.lang,
  });

  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _anim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(_FlipCard old) {
    super.didUpdateWidget(old);
    if (widget.showAnswer != old.showAnswer) {
      widget.showAnswer ? _ctrl.forward() : _ctrl.reverse();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (ctx, _) {
        final showFront = _anim.value <= 0.5;
        // Single 0→π sweep: front rotates away, back counter-rotates by π to face forward
        final angle = _anim.value * math.pi;

        return RepaintBoundary(
          child: Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            alignment: Alignment.center,
            child: showFront
                ? _CardFace(
                    text: widget.question,
                    isQuestion: true,
                    lang: widget.lang,
                  )
                : Transform(
                    transform: Matrix4.identity()..rotateY(math.pi),
                    alignment: Alignment.center,
                    child: _CardFace(
                      text: widget.answer,
                      isQuestion: false,
                      lang: widget.lang,
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _CardFace extends StatelessWidget {
  final String text;
  final bool isQuestion;
  final String lang;
  const _CardFace({
    required this.text,
    required this.isQuestion,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: isQuestion ? AppColors.card : AppColors.goldFaded,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isQuestion
              ? AppColors.border
              : AppColors.gold.withValues(alpha: 0.5),
          width: isQuestion ? 1 : 1.5,
        ),
      ),
      child: LayoutBuilder(
        builder: (ctx, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(0),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isQuestion ? t(lang, 'question') : t(lang, 'answer'),
                  style: TextStyle(
                    color: isQuestion
                        ? AppColors.textReadable
                        : AppColors.readableOn(
                            Color.alphaBlend(
                              AppColors.goldFaded,
                              AppColors.background,
                            ),
                            AppColors.gold,
                          ),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  text,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Text(
                  isQuestion ? t(lang, 'tapToRevealAnswer') : '',
                  style: TextStyle(color: AppColors.textReadable, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  const _NavButton({
    required this.icon,
    required this.label,
    this.onPressed,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: primary ? AppColors.gold : AppColors.card,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: primary ? AppColors.gold : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: primary
                    ? AppColors.onGold
                    : (onPressed != null
                          ? AppColors.textPrimary
                          : AppColors.textReadable),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: primary
                      ? AppColors.onGold
                      : (onPressed != null
                            ? AppColors.textPrimary
                            : AppColors.textReadable),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlipButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool showing;
  final String lang;
  const _FlipButton({
    required this.onTap,
    required this.showing,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: showing ? t(lang, 'showQuestion') : t(lang, 'flipCard'),
      child: Material(
        color: AppColors.goldFaded,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
            ),
            child: Icon(
              showing ? Icons.visibility_off_outlined : Icons.flip,
              color: AppColors.gold,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingCards extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.card,
      highlightColor: AppColors.surface,
      // Fixed 40 + 300 = 340px previously assumed every host always has at
      // least that much vertical space — not guaranteed on short screens
      // (small/older phones, or landscape orientation) once whatever fixed
      // chrome surrounds this tab (header, tab bar, nav bar) is subtracted,
      // which throws a RenderFlex overflow ("yellow/black stripes") instead
      // of a broken but harmless mis-sized placeholder. LayoutBuilder scales
      // the placeholder card down to fit whatever space is actually
      // available instead of assuming a fixed minimum.
      child: LayoutBuilder(
        builder: (context, constraints) {
          const topGap = 40.0;
          const verticalPadding = 40.0; // 20 top + 20 bottom
          final available = constraints.hasBoundedHeight
              ? constraints.maxHeight - topGap - verticalPadding
              : 300.0;
          final cardHeight = available.clamp(120.0, 300.0);
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: topGap),
                Container(
                  height: cardHeight,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
