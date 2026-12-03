import 'package:flutter/material.dart';

import '../theme/tv_colors.dart';

/// A card that scales up and shows a gold border when it has D-pad/remote
/// focus — the standard "10-foot UI" affordance so the user always knows
/// where they are without a visible cursor.
///
/// Arrow-key focus movement and Enter/Select activation both come for free
/// from Flutter's default [WidgetsApp] shortcuts (`DirectionalFocusAction`
/// + `ActivateAction`) — this widget only needs to request focus, expose an
/// [Actions] handler for [ActivateIntent], and repaint on
/// [Focus.onFocusChange]. No platform channel or special remote-handling
/// code is needed; an Android TV remote's D-pad simply arrives to Flutter
/// as ordinary arrow-key [KeyEvent]s.
class TvFocusCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onSelect;
  final bool autofocus;

  const TvFocusCard({
    super.key,
    required this.child,
    required this.onSelect,
    this.autofocus = false,
  });

  @override
  State<TvFocusCard> createState() => _TvFocusCardState();
}

class _TvFocusCardState extends State<TvFocusCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    // IMPORTANT: Actions must be the ANCESTOR of Focus, not its child.
    // When a key event resolves to an Intent (e.g. Enter/Select ->
    // ActivateIntent, via WidgetsApp's default shortcuts), Flutter looks
    // *upward* from the focused node's context to find a matching Actions
    // handler. An Actions widget placed below/inside Focus is a descendant
    // of the focused context, not an ancestor, so it's invisible to that
    // search — the D-pad Select button would silently do nothing while
    // touch (which calls onSelect directly via GestureDetector) still
    // worked, which is exactly the symptom this ordering fixes.
    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onSelect();
            return null;
          },
        ),
      },
      child: Focus(
        autofocus: widget.autofocus,
        onFocusChange: (focused) {
          setState(() => _focused = focused);
          if (focused) {
            // A plain Focus widget does NOT auto-scroll its ancestor
            // Scrollable into view on focus (unlike some Material widgets
            // that build this in) — without this, D-pad DOWN/RIGHT past the
            // last visible row moves focus to a card that exists in the
            // SliverGrid's cached layout but is still off-screen, leaving
            // the user with no visual indication where focus went.
            Scrollable.ensureVisible(
              context,
              alignment: 0.5,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
            );
          }
        },
        child: GestureDetector(
          onTap: widget.onSelect,
          child: AnimatedScale(
            scale: _focused ? 1.06 : 1.0,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _focused ? TvColors.gold : Colors.transparent,
                  width: 3,
                ),
                boxShadow: _focused
                    ? [
                        BoxShadow(
                          color: TvColors.gold.withValues(alpha: 0.35),
                          blurRadius: 16,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
