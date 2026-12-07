import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../l10n/app_strings.dart';
import '../../../l10n/salah_phrases.dart';
import '../../../l10n/translit_dua.dart';
import '../../iman_heart/iman_heart_widgets.dart' show LivingHeart;
import '../../salah/models/dua.dart';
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
/// reading pace; a finger on the screen stops them, and Pause holds them. The
/// heart fills as each du'a is reached. Nothing here counts down the two
/// minutes.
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
  bool _ownWords = false;
  bool _running = true;
  bool _touching = false;
  bool _motionChecked = false;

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
    if (!_running || _ownWords || _touching || _now < _holdUntil) return;
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.maxScrollExtent <= 0) return;
    if (position.pixels >= position.maxScrollExtent - 0.5) {
      // The last du'a is in view: stop, and let the person finish.
      if (_running && mounted) setState(() => _running = false);
      return;
    }
    final step = _pixelsPerSecond * dt.inMicroseconds / 1e6;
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
  }

  Future<void> _goTo(int i) async {
    final context = _keys[i].currentContext;
    if (context == null) return;
    _hold();
    final reduced = MediaQuery.disableAnimationsOf(this.context);
    await Scrollable.ensureVisible(
      context,
      alignment: 0.03,
      duration: reduced ? Duration.zero : const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
    );
    _hold();
  }

  /// How far below the top of the screen each du'a begins. Negative once it
  /// has scrolled past the top.
  List<double> _tops() {
    final viewport = _viewportKey.currentContext?.findRenderObject();
    if (viewport is! RenderBox || !viewport.attached) return const [];
    final top = viewport.localToGlobal(Offset.zero).dy;
    return [
      for (final key in _keys)
        switch (key.currentContext?.findRenderObject()) {
          final RenderBox box when box.attached =>
            box.localToGlobal(Offset.zero).dy - top,
          _ => double.nan,
        },
    ];
  }

  /// A du'a this close to the top counts as being at the top.
  static const _atTop = 60.0;

  void _next() {
    if (_atEnd) {
      Navigator.of(context).pop();
      return;
    }
    final tops = _tops();
    for (var i = 0; i < tops.length; i++) {
      if (tops[i] > _atTop) {
        _goTo(i);
        return;
      }
    }
    _goTo(widget.pages.length - 1);
  }

  void _previous() {
    final tops = _tops();
    for (var i = tops.length - 1; i >= 0; i--) {
      if (tops[i] < -_atTop) {
        _goTo(i);
        return;
      }
    }
    if (_scroll.hasClients) {
      _hold();
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _togglePause() {
    setState(() => _running = !_running);
    if (_running) _hold(const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final palette = DuaPalette.current();
    final last = _atEnd;
    final readsArabic = lang == 'ar';

    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DuaSceneBackground(
              palette: palette,
              intensity: 0.28,
              // Hands and hearts only: no arch.
              domeStrength: 0,
              textZones: _zones,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: palette.accent),
                      ),
                      // The count sits where the heading used to be.
                      Expanded(
                        child: DuaTextZone(
                          zones: _zones,
                          child: Text(
                            '${_index + 1} / ${widget.pages.length}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: palette.muted,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: DuaTextZone(
                      zones: _zones,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Kept alive while "own words" is open, so the
                          // place in the walk is not lost.
                          Offstage(
                            offstage: _ownWords,
                            child: _list(palette, lang, readsArabic),
                          ),
                          if (_ownWords)
                            _OwnWords(
                              palette: palette,
                              lang: lang,
                              progress: (_index + 1) / widget.pages.length,
                            ),
                        ],
                      ),
                    ),
                  ),
                  // One fifteenth fuller with each du'a, full on the last.
                  // While "own words" is open this heart moves to the middle
                  // of the screen instead.
                  if (!_ownWords) ...[
                    const SizedBox(height: 6),
                    DuaTextZone(
                      zones: _zones,
                      child: Semantics(
                        label: '${_index + 1} / ${widget.pages.length}',
                        excludeSemantics: true,
                        child: _ProgressHeart(
                          palette: palette,
                          progress: (_index + 1) / widget.pages.length,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() => _ownWords = !_ownWords);
                          _hold();
                        },
                        child: Text(
                          _ownWords
                              ? t(lang, 'duaMyselfBackToDua')
                              : t(lang, 'duaMyselfOwnWords'),
                          style: TextStyle(
                            color: palette.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (!_ownWords && !last)
                        TextButton.icon(
                          onPressed: _togglePause,
                          icon: Icon(
                            _running
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: palette.accent,
                          ),
                          label: Text(
                            _running
                                ? t(lang, 'duaMyselfPause')
                                : t(lang, 'duaMyselfResume'),
                            style: TextStyle(
                              color: palette.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (_index > 0) ...[
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: palette.accent,
                                side: BorderSide(color: palette.accent),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                              ),
                              onPressed: _previous,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  t(lang, 'duaMyselfPrevious'),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 52,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.accent,
                              foregroundColor: palette.onButton,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26),
                              ),
                            ),
                            onPressed: _next,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                last
                                    ? t(lang, 'duaMyselfDone')
                                    : t(lang, 'duaMyselfNext'),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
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
                if (i > 0) const SizedBox(height: 72),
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

/// "In your own words": the same filling heart as the walk, larger and in the
/// middle. The small one at the bottom is hidden while this is open.
class _OwnWords extends StatelessWidget {
  const _OwnWords({
    required this.palette,
    required this.lang,
    required this.progress,
  });

  final DuaPalette palette;
  final String lang;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ProgressHeart(palette: palette, progress: progress, size: 190),
        const SizedBox(height: 16),
        Text(
          translateSalah(lang, 'Make du\'a in your own words.'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, height: 1.4, color: palette.text),
        ),
      ],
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
    this.size = 76,
  });

  final DuaPalette palette;
  final double size;

  /// 0 is empty, 1 is full.
  final double progress;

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
    final palette = widget.palette;
    return LivingHeart(
      size: widget.size,
      progress: _level,
      accent: palette.accent,
      accentLight: Color.lerp(palette.accent, palette.bright, 0.55)!,
      accentDark: Color.lerp(palette.accent, palette.background, 0.35)!,
      empty: Color.lerp(palette.background, palette.text, 0.10)!,
    );
  }
}
