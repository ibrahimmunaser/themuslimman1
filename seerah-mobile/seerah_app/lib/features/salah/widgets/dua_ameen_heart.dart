import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../l10n/app_strings.dart';
import '../../iman_heart/iman_heart_widgets.dart' show LivingHeart;
import 'dua_animations.dart';

/// How much faster a held heart runs, for the fill and for the glide.
const double kDuaHoldSpeed = 3;

/// How long a tap takes to run the heart from where it is to full.
const Duration kDuaTapFill = Duration(milliseconds: 250);

/// The filling heart with the Ameen in it, in the app language. It is the Ameen control:
///
/// * a tap pulses the heart and calls [onTap], which fills it and moves on;
/// * holding it calls [onHold] with true until the finger lifts, and the
///   screen runs [kDuaHoldSpeed] times faster in the meantime.
class DuaAmeenHeart extends ConsumerStatefulWidget {
  const DuaAmeenHeart({
    super.key,
    required this.palette,
    required this.progress,
    required this.size,
    this.full = false,
    this.enabled = true,
    this.onTap,
    this.onHold,
  });

  final DuaPalette palette;

  /// 0 is empty, 1 is full.
  final Animation<double> progress;
  final double size;
  final bool full;

  /// Off, the heart is only a picture, with no word and no touch.
  final bool enabled;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onHold;

  /// A press held this long is a hold, not a tap.
  static const holdAfter = Duration(milliseconds: 220);

  @override
  ConsumerState<DuaAmeenHeart> createState() => _DuaAmeenHeartState();
}

class _DuaAmeenHeartState extends ConsumerState<DuaAmeenHeart>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  /// Swells and settles while the heart is held, so holding visibly drives
  /// the fill forward.
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  Timer? _holdTimer;
  bool _holding = false;

  @override
  void dispose() {
    _holdTimer?.cancel();
    _pulse.dispose();
    _glow.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent event) {
    if (!widget.enabled || widget.full) return;
    _holdTimer?.cancel();
    _holdTimer = Timer(DuaAmeenHeart.holdAfter, () {
      if (!mounted) return;
      HapticFeedback.selectionClick();
      setState(() => _holding = true);
      _glow.repeat(reverse: true);
      widget.onHold?.call(true);
    });
  }

  void _up(PointerUpEvent event) {
    if (!widget.enabled) return;
    final wasHolding = _holding;
    final pressed = _holdTimer != null;
    _endHold();
    if (wasHolding || !pressed || widget.full) return;
    HapticFeedback.lightImpact();
    _pulse.forward(from: 0);
    widget.onTap?.call();
  }

  void _cancel(PointerCancelEvent event) => _endHold();

  void _endHold() {
    _holdTimer?.cancel();
    _holdTimer = null;
    if (!_holding) return;
    setState(() => _holding = false);
    _glow.stop();
    widget.onHold?.call(false);
  }

  @override
  void didUpdateWidget(DuaAmeenHeart old) {
    super.didUpdateWidget(old);
    if (old.enabled && !widget.enabled) _endHold();
    // A hold belongs to one du'a. When it ends, a finger still down does not
    // carry over: speeding the next one up takes a fresh press.
    if (!old.full && widget.full) _endHold();
  }

  /// The word reads against the empty part of the heart, then against the
  /// filled part once the heart is fuller.
  Color _wordColor(double fill) {
    final palette = widget.palette;
    final level = widget.full ? 1.0 : fill.clamp(0.0, 1.0);
    // The fill rises from the bottom and meets the word a little under
    // half way, so the word darkens before that.
    final t = ((level - 0.22) / 0.2).clamp(0.0, 1.0);
    return Color.lerp(
      palette.text.withValues(alpha: 0.78),
      palette.onButton,
      t,
    )!;
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final size = widget.size;
    final heart = LivingHeart(
      size: size,
      progress: widget.progress,
      full: widget.full,
      accent: palette.accent,
      accentLight: palette.heartFill,
      accentDark: Color.lerp(palette.accent, palette.background, 0.35)!,
      empty: Color.lerp(palette.background, palette.text, 0.10)!,
    );
    if (!widget.enabled) return heart;
    final lang = ref.watch(courseLangProvider);
    final word = t(lang, 'duaAmeenWord');
    final rtl = lang == 'ar' || lang == 'ur' || lang == 'fa';
    return Semantics(
      button: true,
      label: word,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerUp: _up,
        onPointerCancel: _cancel,
        child: Padding(
          // A touch area wider than the heart. The bottom stays flush so
          // the instruction can sit directly under the heart.
          padding: EdgeInsets.fromLTRB(
            math.max(10, size * 0.14),
            math.max(6, size * 0.06),
            math.max(10, size * 0.14),
            0,
          ),
          child: AnimatedScale(
            scale: _holding ? 1.07 : 1,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            child: AnimatedBuilder(
              animation: Listenable.merge([_pulse, _glow, widget.progress]),
              builder: (context, _) {
                final pulse = math.sin(_pulse.value * math.pi);
                return Transform.scale(
                  scale: 1 + pulse * 0.1,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // A gold glow that breathes while the heart is held.
                      Positioned(
                        left: -size * 0.4,
                        right: -size * 0.4,
                        top: -size * 0.4,
                        bottom: -size * 0.4,
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            opacity: _holding ? 1 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    palette.heartFill.withValues(
                                      alpha: 0.3 + 0.25 * _glow.value,
                                    ),
                                    palette.heartFill.withValues(alpha: 0),
                                  ],
                                  stops: const [0.35, 1],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      heart,
                      Align(
                        alignment: const Alignment(0, -0.06),
                        // Latin and Cyrillic words are wider than the Arabic
                        // one, so they are set smaller, and any word scales
                        // down to fit inside the heart.
                        child: SizedBox(
                          width: size * 0.56,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              word,
                              maxLines: 1,
                              textDirection: rtl
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              style: TextStyle(
                                fontSize: size * (rtl ? 0.27 : 0.22),
                                height: 1.1,
                                fontWeight: FontWeight.w700,
                                color: _wordColor(widget.progress.value),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A quiet line under the heart, in the same gold the heart fills with.
class DuaHeartHint extends StatelessWidget {
  const DuaHeartHint({
    super.key,
    required this.palette,
    required this.lang,
    this.textKey = 'duaHeartHoldHint',
  });

  final DuaPalette palette;
  final String lang;

  /// The line to show: by default only the hold, and a screen where a tap
  /// also moves on uses the line that says both.
  final String textKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          t(lang, textKey),
          maxLines: 1,
          style: TextStyle(
            fontSize: 12,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: palette.heartFill,
          ),
        ),
      ),
    );
  }
}
