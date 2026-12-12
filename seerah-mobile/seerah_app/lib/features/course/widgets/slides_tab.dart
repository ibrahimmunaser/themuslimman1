import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/part_provider.dart';
import '../../../core/providers/progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_icons.dart';
import '../../../l10n/app_strings.dart';

class SlidesTab extends ConsumerStatefulWidget {
  final int partNumber;

  /// 0 = presented (infographic), 1 = detailed, 2 = facts
  final int initialDeck;
  const SlidesTab({super.key, required this.partNumber, this.initialDeck = 1});

  @override
  ConsumerState<SlidesTab> createState() => _SlidesTabState();
}

class _SlidesTabState extends ConsumerState<SlidesTab> {
  // 0 = presented, 1 = detailed, 2 = facts
  late int _deckIndex = widget.initialDeck;
  int _slideIndex = 0;
  late final PageController _pageCtrl;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
    ref
        .read(progressProvider.notifier)
        .trackAssetOpened(widget.partNumber, 'slides');
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final slidesAsync = ref.watch(slidesProvider(widget.partNumber));

    return slidesAsync.when(
      loading: () => Center(
        child: CircularProgressIndicator.adaptive(
          valueColor: AlwaysStoppedAnimation(AppColors.gold),
        ),
      ),
      error: (e, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.slideshow_outlined,
              size: 48,
              color: AppColors.textReadable,
            ),
            const SizedBox(height: 12),
            Text(
              t(lang, 'slidesUnavailable'),
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () =>
                  ref.invalidate(slidesProvider(widget.partNumber)),
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(t(lang, 'retry')),
            ),
          ],
        ),
      ),
      data: (slides) {
        final decks = [
          (t(lang, 'presented'), slides.presented),
          (t(lang, 'detailed'), slides.detailed),
          (t(lang, 'keyFacts'), slides.facts),
        ];

        final filled = <int>[
          for (var i = 0; i < decks.length; i++)
            if (decks[i].$2.isNotEmpty) i,
        ];
        if (filled.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.slideshow_outlined,
                  size: 48,
                  color: AppColors.textReadable,
                ),
                const SizedBox(height: 12),
                Text(
                  t(lang, 'noSlidesForDeck'),
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        // French and Arabic only have the presented deck. Open that one
        // immediately instead of flashing the empty Detailed deck.
        final deckIndex = filled.contains(_deckIndex)
            ? _deckIndex
            : filled.first;
        if (deckIndex != _deckIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _deckIndex = deckIndex;
                _slideIndex = 0;
              });
            }
          });
        }
        final activeDeck = decks[deckIndex].$2;

        // Defensive: if a Retry (ref.invalidate below) ever returns a
        // smaller deck than the one the user had scrolled deep into,
        // _slideIndex (separate mutable state from activeDeck.length) would
        // otherwise show a nonsensical "5 / 2" readout and stale
        // canPrev/canNext until the next swipe self-corrects via
        // onPageChanged. Clamp it here so that gap never renders.
        if (_slideIndex > activeDeck.length - 1) {
          _slideIndex = activeDeck.length - 1;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _pageCtrl.hasClients) {
              _pageCtrl.jumpToPage(_slideIndex);
            }
          });
        }

        final canPrev = _slideIndex > 0;
        final canNext = _slideIndex < activeDeck.length - 1;

        return Column(
          children: [
            // ── Segmented deck selector ──────────────────────────────────────
            // Hidden when the language only has one deck (French, Arabic).
            if (filled.length > 1)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: decks.asMap().entries.map((e) {
                    final selected = e.key == deckIndex;
                    final hasSlides = e.value.$2.isNotEmpty;
                    return Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          color: selected ? AppColors.gold : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: AppColors.gold.withValues(
                                      alpha: 0.25,
                                    ),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: hasSlides
                                ? () {
                                    setState(() {
                                      _deckIndex = e.key;
                                      _slideIndex = 0;
                                    });
                                    _pageCtrl.jumpToPage(0);
                                  }
                                : null,
                            borderRadius: BorderRadius.circular(9),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                e.value.$1,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: !hasSlides
                                      ? AppColors.textReadable
                                      : selected
                                      ? AppColors.onGold
                                      : AppColors.textSecondary,
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  letterSpacing: selected ? -0.2 : 0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

            // ── Progress bar ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
              child: Row(
                children: [
                  Text(
                    '${_slideIndex + 1} / ${activeDeck.length}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: (_slideIndex + 1) / activeDeck.length,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.gold,
                        ),
                        minHeight: 3,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Slide viewer ─────────────────────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: activeDeck.length,
                onPageChanged: (i) => setState(() => _slideIndex = i),
                itemBuilder: (ctx, i) {
                  final slide = activeDeck[i];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: CachedNetworkImage(
                        imageUrl: slide.medium,
                        fit: BoxFit.contain,
                        memCacheWidth:
                            (MediaQuery.sizeOf(ctx).width *
                                    MediaQuery.devicePixelRatioOf(ctx))
                                .round(),
                        placeholder: (ctx, url) => Container(
                          color: AppColors.card,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.gold,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (ctx, url, err) => Container(
                          color: AppColors.card,
                          child: Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.textReadable,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // ── Prev / Next buttons ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: Row(
                children: [
                  _NavBtn(
                    label: t(lang, 'prev'),
                    enabled: canPrev,
                    onTap: canPrev
                        ? () => _pageCtrl.previousPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          )
                        : null,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        t(lang, 'swipeToNavigate'),
                        style: TextStyle(
                          color: AppColors.textReadable,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                  _NavBtn(
                    label: t(lang, 'next'),
                    enabled: canNext,
                    trailingIcon: true,
                    onTap: canNext
                        ? () => _pageCtrl.nextPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          )
                        : null,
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

class _NavBtn extends StatelessWidget {
  final String label;
  final bool enabled;
  final bool trailingIcon;
  final VoidCallback? onTap;

  const _NavBtn({
    required this.label,
    required this.enabled,
    this.trailingIcon = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = enabled ? AppColors.textPrimary : AppColors.textReadable;
    final bgColor = enabled ? AppColors.card : AppColors.surface;
    final borderColor = enabled
        ? AppColors.border
        : AppColors.border.withValues(alpha: 0.4);
    // trailingIcon distinguishes "Next" (forward chevron, icon after label)
    // from "Prev" (back chevron, icon before label) — reuse the shared
    // platform-adaptive icons so this stays in sync with the rest of the
    // app's back/forward affordances instead of hardcoding the iOS glyph.
    final icon = trailingIcon
        ? ForwardChevronIcon(size: 14, color: color)
        : BackIcon(size: 14, color: color);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: trailingIcon
                ? [
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    icon,
                  ]
                : [
                    icon,
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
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
