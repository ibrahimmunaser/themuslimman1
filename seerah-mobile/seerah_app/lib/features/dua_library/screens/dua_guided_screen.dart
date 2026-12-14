import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../l10n/app_strings.dart';
import '../../../l10n/salah_phrases.dart';
import '../../../l10n/translit_dua.dart';
import '../../iman_heart/iman_heart_celebration.dart' show HeartFullCelebration;
import '../../salah/models/dua.dart';
import '../../salah/widgets/dua_ameen_heart.dart';
import '../../salah/widgets/dua_animations.dart';
import '../../salah/widgets/dua_reading_notes.dart';

/// One suggestion in the guided walk, with the reason it was chosen.
class DuaGuidedPage {
  const DuaGuidedPage({
    required this.title,
    required this.dua,
    this.note,
    this.more,
    this.moreLabel,
    this.steps = const [],
  });

  final String title;
  final DuaText dua;
  final String? note;
  final String? more;
  final String? moreLabel;
  final List<DuaSpokenStep> steps;
}

/// Every du'a in one vertical scroll. The words glide up on their own, at a
/// reading pace, and a finger on the screen stops them. The heart fills as
/// each du'a is reached, and the walk closes once that heart is full at the
/// end. Nothing here counts down the two minutes.
class DuaGuidedScreen extends ConsumerStatefulWidget {
  const DuaGuidedScreen({super.key, required this.pages});

  final List<DuaGuidedPage> pages;

  @override
  ConsumerState<DuaGuidedScreen> createState() => _DuaGuidedScreenState();
}

class _DuaGuidedScreenState extends ConsumerState<DuaGuidedScreen>
    with SingleTickerProviderStateMixin {
  /// A calm reading pace. Longer du'as take longer because they are longer.
  static const _pixelsPerSecond = 26.0;

  /// A still moment before the first du'a starts to move.
  static const _startDelay = Duration(milliseconds: 2500);

  /// How long the words wait after a finger lets go or Next/Previous is used.
  static const _touchHold = Duration(seconds: 3);

  final _scroll = ScrollController();
  final _viewportKey = GlobalKey();
  late final List<GlobalKey> _keys = List.generate(
    widget.pages.length,
    (_) => GlobalKey(),
  );
  final _zones = DuaTextZones();
  late final Ticker _ticker;

  Duration _last = Duration.zero;
  Duration _now = Duration.zero;
  Duration _holdUntil = _startDelay;

  int _index = 0;
  bool _running = true;
  bool _touching = false;
  bool _motionChecked = false;
  bool _finishing = false;
  bool _celebrating = false;

  /// True while a finger is held on the heart: the glide runs faster.
  bool _boost = false;

  bool get _atEnd => _index >= widget.pages.length - 1;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateIndex);
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motionChecked) return;
    _motionChecked = true;
    // With reduced motion the words stay put until the person scrolls.
    if (MediaQuery.disableAnimationsOf(context)) _running = false;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _hold([Duration by = _touchHold]) => _holdUntil = _now + by;

  void _onTick(Duration elapsed) {
    final dt = elapsed - _last;
    _last = elapsed;
    _now = elapsed;
    if (!_running) return;
    // Holding the heart moves on now, past the still moments.
    if (!_boost && (_touching || _now < _holdUntil)) return;
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.maxScrollExtent <= 0) return;
    if (position.pixels >= position.maxScrollExtent - 0.5) {
      // The last du'a is in view. The heart fills as that du'a is reached,
      // and the walk closes once the heart is full.
      if (_running && mounted) setState(() => _running = false);
      _finishIfHeartFull();
      return;
    }
    final step = _pixelsPerSecond * (_boost ? 8 : 1) * dt.inMicroseconds / 1e6;
    _scroll.jumpTo(
      (position.pixels + step).clamp(0.0, position.maxScrollExtent),
    );
  }

  /// The du'a being read: the last one whose top has passed 40% of the way
  /// down the screen. At the very end it is always the last.
  void _updateIndex() {
    if (!_scroll.hasClients) return;
    final viewport = _viewportKey.currentContext?.findRenderObject();
    if (viewport is! RenderBox || !viewport.attached) return;
    final mark =
        viewport.localToGlobal(Offset.zero).dy + viewport.size.height * 0.4;
    var index = 0;
    for (var i = 0; i < _keys.length; i++) {
      final box = _keys[i].currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy <= mark) index = i;
    }
    final position = _scroll.position;
    if (position.maxScrollExtent > 0 &&
        position.pixels >= position.maxScrollExtent - 4) {
      index = widget.pages.length - 1;
    }
    if (index != _index) setState(() => _index = index);
    _finishIfHeartFull();
  }

  /// A tap fills the heart one du'a further and skips that du'a. On the last
  /// one, or when the words already fit on the screen, it finishes the walk.
  /// A short du'a used to ignore the tap, which left no way to move on.
  void _tapHeart() {
    if (_celebrating || _finishing) return;
    // Everything fits on the screen, so there is nothing to scroll to.
    final fits = _scroll.hasClients && _scroll.position.maxScrollExtent <= 0;
    if (widget.pages.length <= 1 || _atEnd || fits) {
      _completeNow();
      return;
    }
    final next = _index + 1;
    final target = _keys[next].currentContext;
    if (target == null) {
      _completeNow();
      return;
    }
    Scrollable.ensureVisible(
      target,
      alignment: 0.02,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
    );
  }

  void _completeNow() {
    if (_celebrating || _finishing) return;
    _finishing = true;
    _running = false;
    _ticker.stop();
    if (_scroll.hasClients && _scroll.position.maxScrollExtent > 0) {
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    }
    setState(() {
      if (widget.pages.isNotEmpty) _index = widget.pages.length - 1;
      _celebrating = true;
    });
  }

  /// Closes the walk once the last du'a is reached, so the heart is full,
  /// and the scroll has shown it. The pause lets the heart finish filling.
  void _finishIfHeartFull() {
    if (_finishing || !mounted || !_atEnd) return;
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.maxScrollExtent <= 0) return;
    if (position.pixels < position.maxScrollExtent - 4) return;
    _finishing = true;
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      if (!_scroll.hasClients ||
          !_atEnd ||
          _scroll.position.pixels < _scroll.position.maxScrollExtent - 4) {
        _finishing = false;
        return;
      }
      // The full-heart moment plays, then the walk closes.
      _ticker.stop();
      setState(() => _celebrating = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final palette = DuaPalette.current();
    final readsArabic = lang == 'ar';

    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DuaSceneBackground(
              palette: palette,
              // Just the heart and a few soft particles, so nothing
              // competes with the words.
              calm: true,
              intensity: 1,
              domeStrength: 0,
              textZones: _zones,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Column(
                children: [
                  DuaTextZone(
                    zones: _zones,
                    child: Text(
                      '${_index + 1} / ${widget.pages.length}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.muted, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: DuaTextZone(
                      zones: _zones,
                      child: _list(palette, lang, readsArabic),
                    ),
                  ),
                  // One step fuller with each du'a, full on the last.
                  const SizedBox(height: 6),
                  DuaTextZone(
                    zones: _zones,
                    child: Semantics(
                      label: '${_index + 1} / ${widget.pages.length}',
                      child: _ProgressHeart(
                        palette: palette,
                        progress: (_index + 1) / widget.pages.length,
                        onTap: _tapHeart,
                        onHold: (on) => _boost = on,
                      ),
                    ),
                  ),
                  DuaHeartHint(palette: palette, lang: lang),
                ],
              ),
            ),
          ),
          if (_celebrating)
            Positioned.fill(
              child: HeartFullCelebration(
                key: const ValueKey('dua-heart-full'),
                message: t(lang, 'duaHeartFullMessage'),
                onDone: () {
                  if (mounted) Navigator.of(context).pop();
                },
              ),
            ),
        ],
      ),
    );
  }

  /// All the du'as, top to bottom. A finger on it stops the glide.
  Widget _list(DuaPalette palette, String lang, bool readsArabic) {
    const fade = 14.0;
    return Listener(
      onPointerDown: (_) => _touching = true,
      onPointerUp: (_) {
        _touching = false;
        _hold();
      },
      onPointerCancel: (_) {
        _touching = false;
        _hold();
      },
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) {
          final edge = rect.height <= 0 ? 0.0 : fade / rect.height;
          return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [
              Color(0x00000000),
              Color(0xFF000000),
              Color(0xFF000000),
              Color(0x00000000),
            ],
            stops: [0, edge, 1 - edge, 1],
          ).createShader(rect);
        },
        child: SingleChildScrollView(
          key: _viewportKey,
          controller: _scroll,
          padding: const EdgeInsets.symmetric(vertical: fade),
          child: Column(
            children: [
              for (var i = 0; i < widget.pages.length; i++) ...[
                if (i > 0) _DuaBreak(color: palette.accent),
                KeyedSubtree(
                  key: _keys[i],
                  child: _Section(
                    palette: palette,
                    lang: lang,
                    page: widget.pages[i],
                    readsArabic: readsArabic,
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// A quiet line between two du'as: it fades out at both ends and meets at
/// a small diamond, in the theme's accent.
class _DuaBreak extends StatelessWidget {
  const _DuaBreak({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 36),
      child: Row(
        children: [
          Expanded(child: _rule(leading: true)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(width: 6, height: 6, color: color),
            ),
          ),
          Expanded(child: _rule(leading: false)),
        ],
      ),
    );
  }

  Widget _rule({required bool leading}) {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: leading ? 0 : 0.65),
            color.withValues(alpha: leading ? 0.65 : 0),
          ],
        ),
      ),
    );
  }
}

/// One du'a in the scroll: why it was chosen, then the words.
class _Section extends StatelessWidget {
  const _Section({
    required this.palette,
    required this.lang,
    required this.page,
    required this.readsArabic,
  });

  final DuaPalette palette;
  final String lang;
  final DuaGuidedPage page;
  final bool readsArabic;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DuaReadingContext(
          note: page.note,
          more: page.more,
          moreLabel: page.moreLabel,
          noteColor: palette.muted,
          linkColor: palette.accent,
        ),
        const SizedBox(height: 8),
        _Suggestion(
          palette: palette,
          lang: lang,
          dua: page.dua,
          steps: page.steps,
          readsArabic: readsArabic,
        ),
      ],
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({
    required this.palette,
    required this.lang,
    required this.dua,
    required this.steps,
    required this.readsArabic,
  });

  final DuaPalette palette;
  final String lang;
  final DuaText dua;
  final List<DuaSpokenStep> steps;
  final bool readsArabic;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (steps.isNotEmpty)
          DuaSpokenStepsView(
            steps: steps,
            labelColor: palette.accent,
            arabicColor: palette.bright,
            readingColor: palette.muted,
            meaningColor: palette.text.withValues(alpha: 0.9),
            showReading: !translitIsHidden(lang),
            meaningStyle: readsArabic ? FontStyle.normal : FontStyle.italic,
          ),
        if (steps.isEmpty && dua.arabic.isNotEmpty)
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              dua.arabic,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                height: 1.9,
                color: palette.bright,
              ),
            ),
          ),
        if (steps.isEmpty &&
            dua.transliteration.isNotEmpty &&
            !translitIsHidden(lang)) ...[
          const SizedBox(height: 10),
          Text(
            transliterateFor(lang, dua.transliteration),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.4, color: palette.muted),
          ),
        ],
        if (steps.isEmpty && dua.translation.isNotEmpty && !readsArabic) ...[
          const SizedBox(height: 12),
          Text(
            dua.translation,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.45,
              fontStyle: FontStyle.italic,
              color: palette.text.withValues(alpha: 0.9),
            ),
          ),
        ],
        if (dua.source.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            translateSalah(lang, dua.source),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: palette.muted),
          ),
        ],
      ],
    );
  }
}

/// A quiet heart, with no suggested words. Opened on its own from Du'a for
/// Myself, so there is nothing to go back to except closing it.
///
/// The heart fills over [seconds] while the person speaks. When it is full
/// the full-heart moment plays, then the screen closes.
class DuaOwnWordsScreen extends ConsumerStatefulWidget {
  const DuaOwnWordsScreen({super.key, this.seconds = 30});

  final int seconds;

  @override
  ConsumerState<DuaOwnWordsScreen> createState() => _DuaOwnWordsScreenState();
}

class _DuaOwnWordsScreenState extends ConsumerState<DuaOwnWordsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: Duration(seconds: math.max(1, widget.seconds)),
  );
  bool _celebrating = false;

  /// A tap has sent the heart to full; holding changes nothing after that.
  bool _tapped = false;

  @override
  void initState() {
    super.initState();
    _fill.addStatusListener((status) {
      if (status != AnimationStatus.completed || !mounted) return;
      // A short beat on the full heart before the moment plays.
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _celebrating = true);
      });
    });
    _fill.forward();
  }

  /// Runs the heart to full from where it is, at the normal pace or
  /// [kDuaHoldSpeed] times faster while it is held.
  void _run({double speed = 1}) {
    if (_fill.isCompleted) return;
    final ms = (1 - _fill.value) * widget.seconds * 1000 / speed;
    _fill.animateTo(
      1,
      duration: Duration(milliseconds: math.max(1, ms.round())),
      curve: Curves.linear,
    );
  }

  void _holdHeart(bool on) {
    if (_celebrating || _tapped) return;
    _run(speed: on ? kDuaHoldSpeed : 1);
  }

  /// A tap is the Ameen: the heart runs to full from where it is.
  void _tapHeart() {
    if (_celebrating || _tapped || _fill.isCompleted) return;
    _tapped = true;
    _fill.animateTo(1, duration: kDuaTapFill, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final palette = DuaPalette.current();
    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DuaSceneBackground(
              palette: palette,
              calm: true,
              intensity: 1,
              domeStrength: 0,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close_rounded, color: palette.accent),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        DuaAmeenHeart(
                          palette: palette,
                          progress: _fill,
                          size: 190,
                          onTap: _tapHeart,
                          onHold: _holdHeart,
                        ),
                        const SizedBox(height: 8),
                        DuaHeartHint(
                          palette: palette,
                          lang: lang,
                          textKey: 'duaHeartTapHoldHint',
                        ),
                        const SizedBox(height: 8),
                        // It steps aside for the words of the full-heart moment.
                        AnimatedOpacity(
                          opacity: _celebrating ? 0 : 1,
                          duration: const Duration(milliseconds: 250),
                          child: Text(
                            translateSalah(
                              lang,
                              'Make du\'a in your own words.',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              height: 1.4,
                              color: palette.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_celebrating)
            Positioned.fill(
              child: HeartFullCelebration(
                riseFrom: 0.06,
                key: const ValueKey('dua-heart-full'),
                message: t(lang, 'duaHeartFullMessage'),
                onDone: () {
                  if (mounted) Navigator.of(context).pop();
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// The iman heart, filling as the walk goes on: one step fuller with each
/// du'a, full on the last. It glides to each new level, beats, sends up mini
/// hearts, and bursts when it becomes full.
class _ProgressHeart extends StatefulWidget {
  const _ProgressHeart({
    required this.palette,
    required this.progress,
    required this.onTap,
    required this.onHold,
  });

  final DuaPalette palette;

  /// 0 is empty, 1 is full.
  final double progress;
  final VoidCallback onTap;
  final ValueChanged<bool> onHold;

  @override
  State<_ProgressHeart> createState() => _ProgressHeartState();
}

class _ProgressHeartState extends State<_ProgressHeart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _level = AnimationController(
    vsync: this,
    value: widget.progress,
  );

  @override
  void didUpdateWidget(_ProgressHeart old) {
    super.didUpdateWidget(old);
    if (old.progress == widget.progress) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _level.value = widget.progress;
    } else {
      _level.animateTo(
        widget.progress,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _level.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DuaAmeenHeart(
      palette: widget.palette,
      progress: _level,
      size: 95,
      onTap: widget.onTap,
      onHold: widget.onHold,
    );
  }
}
