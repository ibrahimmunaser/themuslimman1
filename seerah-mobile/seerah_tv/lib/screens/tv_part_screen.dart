import 'package:flutter/material.dart';

import '../data/tv_course_data.dart';
import '../theme/tv_colors.dart';
import '../widgets/tv_flashcards_viewer.dart';
import '../widgets/tv_focus_card.dart';
import '../widgets/tv_infographics_viewer.dart';
import '../widgets/tv_nav_chip.dart';
import '../widgets/tv_notes_viewer.dart';
import '../widgets/tv_quiz_viewer.dart';
import '../widgets/tv_slides_viewer.dart';
import '../widgets/tv_video_player.dart';

/// Content tabs for a part — real data from production for all six tabs
/// (video_tab.dart, slides_tab.dart, infographics_tab.dart, read_tab.dart,
/// flashcards_tab.dart, quiz_tab.dart in seerah_app/lib/features/course/
/// widgets/ are the phone-app originals these were ported from, simplified
/// for D-pad input). Salah/Qibla/prayer-time features are intentionally
/// left off the TV app.
enum TvTabKind { video, slides, infographics, notes, flashcards, quiz }

class _TabInfo {
  final TvTabKind kind;
  final String label;
  final IconData icon;
  const _TabInfo(this.kind, this.label, this.icon);
}

const _tabs = [
  _TabInfo(TvTabKind.video, 'Video', Icons.play_circle_fill),
  _TabInfo(TvTabKind.slides, 'Slides', Icons.slideshow),
  _TabInfo(TvTabKind.infographics, 'Infographics', Icons.insights),
  _TabInfo(TvTabKind.notes, 'Notes', Icons.notes),
  _TabInfo(TvTabKind.flashcards, 'Flashcards', Icons.style),
  _TabInfo(TvTabKind.quiz, 'Quiz', Icons.quiz),
];

class TvPartScreen extends StatefulWidget {
  final TvPart part;
  const TvPartScreen({super.key, required this.part});

  @override
  State<TvPartScreen> createState() => _TvPartScreenState();
}

class _TvPartScreenState extends State<TvPartScreen> {
  TvTabKind _active = TvTabKind.video;
  bool _fullscreen = false;

  void _enterFullscreen() => setState(() => _fullscreen = true);
  void _exitFullscreen() => setState(() => _fullscreen = false);

  @override
  Widget build(BuildContext context) {
    final part = widget.part;
    final accent = TvColors.forEra(part.era);

    return PopScope(
      // While fullscreen, the remote's BACK key (and our on-screen Back
      // chip, which also goes through Navigator.maybePop) should back out
      // of fullscreen first instead of leaving the part screen entirely —
      // the same two-step behavior video apps use on TV.
      canPop: !_fullscreen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _fullscreen) _exitFullscreen();
      },
      child: Scaffold(
        backgroundColor: TvColors.background,
        body: SafeArea(
          // IMPORTANT: this is a single Stack/Column tree used for BOTH
          // fullscreen and normal states — never two separate subtrees
          // swapped by a ternary. The `_TabBody` (and the real player/
          // viewer state nested inside it — e.g. TvVideoPlayer's loaded
          // VideoPlayerController) stays as the LAST child of the Column
          // in both states, which Flutter's list-diffing matches reliably
          // from the tail even as items are added/removed ahead of it. An
          // earlier version built a wholly separate `_FullscreenBody`
          // widget for the fullscreen case, which looked identical but
          // silently tore down and rebuilt `_TabBody` on every toggle —
          // for video, that meant losing playback position and re-
          // buffering from zero every time Full Screen was pressed.
          child: Stack(
            children: [
              Padding(
                padding: _fullscreen
                    ? const EdgeInsets.all(12)
                    : const EdgeInsets.fromLTRB(48, 28, 48, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_fullscreen) ...[
                      // The hardware/remote BACK button already pops this
                      // route for free (Flutter's Navigator handles that
                      // without any extra code here), but a TV remote's
                      // back key isn't always obvious or present, so we
                      // also expose a focusable on-screen Back affordance
                      // — the standard "10-foot UI" pattern.
                      Row(
                        children: [
                          TvFocusCard(
                            onSelect: () => Navigator.of(context).maybePop(),
                            child: const TvNavChip(
                              icon: Icons.arrow_back,
                              label: 'Back',
                            ),
                          ),
                          const SizedBox(width: 16),
                          TvFocusCard(
                            onSelect: _enterFullscreen,
                            child: const TvNavChip(
                              icon: Icons.fullscreen,
                              label: 'Full Screen',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'PART ${part.partNumber}',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        part.title,
                        style: TextStyle(
                          color: TvColors.textPrimary,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        part.subtitle,
                        style: TextStyle(
                          color: TvColors.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 28),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (int i = 0; i < _tabs.length; i++) ...[
                              TvFocusCard(
                                autofocus: i == 0,
                                onSelect: () =>
                                    setState(() => _active = _tabs[i].kind),
                                child: _TabChip(
                                  info: _tabs[i],
                                  selected: _active == _tabs[i].kind,
                                  accent: accent,
                                ),
                              ),
                              const SizedBox(width: 16),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                    Expanded(
                      child: _TabBody(
                        key: ValueKey(part.partNumber),
                        kind: _active,
                        accent: accent,
                        partNumber: part.partNumber,
                      ),
                    ),
                  ],
                ),
              ),
              if (_fullscreen)
                Positioned(
                  // Deliberately NOT autofocused: every tab body already
                  // autofocuses its own primary control (the video player,
                  // a deck/prev-next chip, etc. — see tv_video_player.dart,
                  // tv_slides_viewer.dart, etc.), and two competing
                  // autofocus requests in the same focus scope would fight
                  // over which one actually wins. The hardware BACK key
                  // (handled by the PopScope above) is the fast path out;
                  // this chip is reachable by D-pad for remotes without one.
                  top: 16,
                  left: 16,
                  child: TvFocusCard(
                    onSelect: _exitFullscreen,
                    child: const TvNavChip(
                      icon: Icons.fullscreen_exit,
                      label: 'Exit Full Screen',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final _TabInfo info;
  final bool selected;
  final Color accent;
  const _TabChip({
    required this.info,
    required this.selected,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: selected ? accent.withValues(alpha: 0.15) : TvColors.card,
        border: Border.all(color: selected ? accent : TvColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            info.icon,
            size: 20,
            color: selected ? accent : TvColors.textMuted,
          ),
          const SizedBox(width: 10),
          Text(
            info.label,
            style: TextStyle(
              color: selected ? TvColors.textPrimary : TvColors.textMuted,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBody extends StatelessWidget {
  final TvTabKind kind;
  final Color accent;
  final int partNumber;
  const _TabBody({
    super.key,
    required this.kind,
    required this.accent,
    required this.partNumber,
  });

  @override
  Widget build(BuildContext context) {
    switch (kind) {
      case TvTabKind.video:
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: TvColors.surface,
              border: Border.all(color: TvColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TvVideoPlayer(partNumber: partNumber),
          ),
        );
      case TvTabKind.slides:
        return _TabContainer(child: TvSlidesViewer(partNumber: partNumber));
      case TvTabKind.infographics:
        return _TabContainer(
          child: TvInfographicsViewer(partNumber: partNumber),
        );
      case TvTabKind.notes:
        return _TabContainer(child: TvNotesViewer(partNumber: partNumber));
      case TvTabKind.flashcards:
        return _TabContainer(child: TvFlashcardsViewer(partNumber: partNumber));
      case TvTabKind.quiz:
        return _TabContainer(child: TvQuizViewer(partNumber: partNumber));
    }
  }
}

/// Shared surface/border frame for the non-video tabs (video draws its own
/// black background so the player's letterboxing doesn't look like a gap).
class _TabContainer extends StatelessWidget {
  final Widget child;
  const _TabContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TvColors.surface,
        border: Border.all(color: TvColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
