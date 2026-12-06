import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:vibration/vibration.dart';

import '../../../core/providers/part_provider.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/dua_composed_phrases.dart';
import '../../../l10n/salah_phrases.dart';
import '../../../l10n/translit_dua.dart';
import '../../iman_heart/iman_heart_service.dart';
import '../../iman_heart/iman_heart_widgets.dart';
import '../models/dua.dart';
import '../widgets/dua_animations.dart';

/// How [person] is related to the user, in the app language [lang] — in
/// the form for a woman or a man where the language has both ("Amie" /
/// "Ami"), since here we know who it is.
String duaRelationLabel(String lang, DuaPerson person) {
  final label = person.relation.label;
  return genderedRelationLabel(lang, label, isFemale: person.isFemale) ??
      translateSalah(lang, label);
}

/// A calm, timed moment to make du'a for everyone on the user's list, one
/// person at a time.
///
/// Deliberately NOT the "Allah is calling" call screen: no ringing, no
/// Answer/Decline. It holds the screen quietly for [seconds] per person (30
/// or 60, the user's choice) with that person's name and a du'a, then
/// automatically rotates to the next person — doing this for every person in
/// [people] before closing itself. When the Ameen button is on, the user
/// can move on early. When it is off, the card stays until the time ends.
///
/// The du'a text auto-scrolls at a steady, teleprompter-like pace — no
/// finger needed — timed to reach the last line right as [seconds] runs
/// out, whether that's 30 or 60.
///
/// Drawn as a scene in the colours of the app theme ([DuaPalette]): praying
/// hands rise along trails behind the content, and in "own words" mode a
/// pulsing heart stands in for the du'a text. Every line is shown in the
/// app language, set in a way that suits that language's script.
class DuaCardScreen extends ConsumerStatefulWidget {
  const DuaCardScreen({
    super.key,
    required this.people,
    required this.seconds,
    this.startIndex = 0,
    this.vibrationEnabled = true,
    this.ameenEnabled = true,
    this.countsForHeart = true,
    this.autoScroll = true,
    this.forYourself,
  });

  /// When off, the du'a stays where it is and the person can scroll it.
  /// On, the words glide with the heart.
  final bool autoScroll;

  /// When set, this card is a du'a for the person holding the phone.
  /// It uses the same heart, countdown, and vibration as a loved one,
  /// and [people] is ignored.
  final DuaText? forYourself;

  /// Whether finishing a person's du'a adds to today's iman heart. Off
  /// for the tour's preview of this card.
  final bool countsForHeart;

  /// Whether the phone should gently vibrate, in time with the pulsing
  /// heart, for the first few seconds this screen is open. The user's
  /// Du'a settings toggle (default on).
  final bool vibrationEnabled;

  /// When on, the Ameen button ends this person's turn early. When off,
  /// the card stays until the time is finished and the back gesture waits.
  final bool ameenEnabled;

  /// Everyone to make du'a for, in list order. Empty shows a single general
  /// du'a for "your loved ones" instead.
  final List<DuaPerson> people;

  /// How long to spend on each person before auto-advancing.
  final int seconds;

  /// Which person to start on (e.g. the one named in the notification that
  /// opened this screen). Rotation still wraps around to cover everyone
  /// else on the list afterward.
  final int startIndex;

  @override
  ConsumerState<DuaCardScreen> createState() => _DuaCardScreenState();
}

class _DuaCardScreenState extends ConsumerState<DuaCardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;
  late final List<DuaPerson?> _order;
  final _scrollController = ScrollController();

  /// Where this card's text is, so the hands and hearts rising behind it
  /// fade out of the way instead of showing through the words.
  final _textZones = DuaTextZones();
  Timer? _closeTimer;
  Timer? _vibrationTimer;
  bool _usingVibrator = false;
  int _index = 0;
  bool _done = false;

  /// How long the opening vibration pulses for, regardless of [widget.seconds].
  static const _vibrationDuration = Duration(seconds: 5);

  /// One pulse's length within a beat — the same buzz length as the
  /// incoming-prayer call screen (see [IncomingSalahScreen]), so it reads
  /// as a clear, familiar buzz rather than a quick tap.
  static const _pulseMs = 650;

  @override
  void initState() {
    super.initState();
    _order = _buildOrder();
    _progress =
        AnimationController(
            vsync: this,
            duration: Duration(seconds: widget.seconds),
          )
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) _finishCurrent();
          })
          ..addListener(_syncScroll);
    _progress.forward();
    if (widget.vibrationEnabled) _startVibration();
  }

  /// Pulses the phone in time with [PulsingHeart]'s beat for the first
  /// ~[_vibrationDuration] the card is open — a physical echo of the heart
  /// the user is looking at, not a generic buzz. Stops itself; never
  /// repeats when the card later rotates to the next person.
  ///
  /// [HapticFeedback] alone is NOT reliable here: on Android it calls
  /// `View.performHapticFeedback`, which many OEMs silently no-op whenever
  /// the user has "Touch feedback" / "Touch vibration" turned off in system
  /// settings — a setting most people never touch and have no reason to
  /// connect to this screen. The actual Vibrator motor (the `vibration`
  /// package, already used for the incoming-call ring — see
  /// [IncomingSalahScreen]) isn't gated by that toggle, only by the device
  /// having a vibrator at all, so it's tried first on Android.
  Future<void> _startVibration() async {
    var useVibrator = false;
    if (!kIsWeb && Platform.isAndroid) {
      try {
        useVibrator = await Vibration.hasVibrator();
      } catch (_) {
        useVibrator = false;
      }
    }
    if (!mounted) return;

    final beatMs = (pulsingHeartBeatSeconds * 1000).round();
    if (useVibrator) {
      _usingVibrator = true;
      Vibration.vibrate(pattern: _heartbeatPattern(beatMs));
      return;
    }

    // iOS (and any Android device with no vibrator): UIImpactFeedbackGenerator
    // haptics, which aren't gated by an Android-style touch-feedback toggle.
    final beat = Duration(milliseconds: beatMs);
    final deadline = DateTime.now().add(_vibrationDuration);
    HapticFeedback.mediumImpact();
    _vibrationTimer = Timer.periodic(beat, (timer) {
      if (!mounted || DateTime.now().isAfter(deadline)) {
        timer.cancel();
        return;
      }
      HapticFeedback.mediumImpact();
    });
  }

  /// A `[gap, pulse, gap, pulse, ...]` vibration pattern (ms), one short
  /// pulse per heartbeat, covering [_vibrationDuration] in total.
  List<int> _heartbeatPattern(int beatMs) {
    final pattern = <int>[0];
    var elapsed = 0;
    while (elapsed < _vibrationDuration.inMilliseconds) {
      pattern.add(_pulseMs);
      pattern.add(beatMs - _pulseMs);
      elapsed += beatMs;
    }
    return pattern;
  }

  /// A still moment to read the first line before the text starts gliding,
  /// rather than scrolling the instant the card appears.
  static const _scrollStartDelay = Duration(milliseconds: 1500);

  /// Auto-scrolls the du'a text in step with [_progress] so it reaches the
  /// last line right as the timer ends — a teleprompter, not a finger. Holds
  /// at the top for [_scrollStartDelay] first, then covers the remaining
  /// time to land on the last line exactly when the timer does. A no-op
  /// until the scroll view has laid out (and whenever there's nothing to
  /// scroll, e.g. a short du'a that already fits on screen).
  void _syncScroll() {
    if (!widget.autoScroll) return;
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    if (max <= 0) return;
    final totalMs = widget.seconds * 1000;
    final delayFraction = totalMs <= 0
        ? 0.0
        : (_scrollStartDelay.inMilliseconds / totalMs).clamp(0.0, 0.9);
    final t = ((_progress.value - delayFraction) / (1 - delayFraction)).clamp(
      0.0,
      1.0,
    );
    _scrollController.jumpTo(max * t);
  }

  /// The people to show, starting at [DuaCardScreen.startIndex] and wrapping
  /// around the full list so everyone gets their turn. An empty list is
  /// represented as a single `null` entry (the general du'a).
  List<DuaPerson?> _buildOrder() {
    final people = widget.people;
    if (people.isEmpty) return const [null];
    final n = people.length;
    final start = widget.startIndex % n;
    return List.generate(n, (i) => people[(start + i) % n]);
  }

  bool get _isLastPerson => _index >= _order.length - 1;

  /// The current person's time is up: show a short closing line, then
  /// either rotate to the next person or, if this was the last one, leave.
  void _finishCurrent() {
    if (_done || !mounted) return;
    _countForHeart();
    setState(() => _done = true);
    _progress.stop();
    _closeTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      if (_isLastPerson) {
        Navigator.of(context).pop();
      } else {
        _advance();
      }
    });
  }

  /// How long a du'a has to last before it adds to the iman heart, so an
  /// Ameen pressed straight away does not count.
  static const _heartSeconds = 10;

  /// Adds this person's du'a to today's iman heart.
  void _countForHeart() {
    if (!widget.countsForHeart) return;
    final needed = widget.seconds < _heartSeconds
        ? widget.seconds
        : _heartSeconds;
    if (_progress.value * widget.seconds < needed - 0.05) return;
    ImanHeartService.instance.addDuaPerson(
      widget.forYourself != null
          ? 'yourself'
          : (_order[_index]?.id ?? 'everyone'),
    );
  }

  void _advance() {
    if (!mounted) return;
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    setState(() {
      _index++;
      _done = false;
    });
    _progress
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _closeTimer?.cancel();
    _vibrationTimer?.cancel();
    if (_usingVibrator) Vibration.cancel();
    _progress.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final palette = DuaPalette.current();
    final type = _Typography(lang);
    final person = _order[_index];
    final now = DateTime.now();
    final dayIndex =
        DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    final self = widget.forYourself;
    final ownWords = self == null &&
        (person?.displayMode ?? DuaDisplayMode.suggested) ==
        DuaDisplayMode.ownWords;
    final duas = self != null
        ? [self]
        : ownWords
        ? const <DuaText>[]
        : duaTextsFor(person, dayIndex: dayIndex, seconds: widget.seconds);
    final subtitle = person == null ? null : _subtitleFor(person, lang);
    final showsMultiple = _order.length > 1;

    return PopScope(
      canPop: widget.ameenEnabled,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
      // Status bar icons that show up against the theme's page colour.
      value: palette.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: palette.background,
        body: Stack(
          children: [
            Positioned.fill(
              child: DuaSceneBackground(
                palette: palette,
                // Dimmed behind du'a text so the text stays easy to read.
                intensity: ownWords ? 1 : 0.45,
                textZones: _textZones,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: Column(
                  children: [
                    // Clears the tip of the dome.
                    const SizedBox(height: 62),
                    DuaTextZone(
                      zones: _textZones,
                      child: Text(
                        self != null
                            ? t(lang, 'forYourself')
                            : person == null
                            ? 'Du\'a for your loved ones'
                            : 'Make du\'a for',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          letterSpacing: type.labelSpacing,
                          fontWeight: FontWeight.w500,
                          color: palette.accent,
                        ),
                      ),
                    ),
                    if (person != null) ...[
                      const SizedBox(height: 2),
                      // A short name stays large on one line. A long one
                      // wraps onto a second line at (near) full size first,
                      // rather than squeezing everything onto one line —
                      // which, for a long enough name, would shrink the
                      // font to the point of being unreadable. The
                      // FittedBox is just a safety net for the rare name
                      // that's still too wide even wrapped.
                      LayoutBuilder(
                        builder: (context, constraints) => FittedBox(
                          fit: BoxFit.scaleDown,
                          child: DuaTextZone(
                            zones: _textZones,
                            // As is: a name the user typed is never
                            // translated.
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: constraints.maxWidth,
                              ),
                              child: Text.rich(
                                TextSpan(text: _nameFor(person, lang)),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                // Names in scripts this serif doesn't cover
                                // fall back to the phone's own font for
                                // that script.
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 60,
                                  height: 1.15,
                                  fontWeight: FontWeight.w500,
                                  color: palette.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (subtitle != null)
                        DuaTextZone(
                          zones: _textZones,
                          child: Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: palette.muted,
                            ),
                          ),
                        ),
                    ],
                    const SizedBox(height: 14),
                    DuaStarDivider(palette: palette),
                    if (showsMultiple) ...[
                      const SizedBox(height: 12),
                      _DotProgress(
                        palette: palette,
                        current: _index,
                        total: _order.length,
                      ),
                    ],
                    Expanded(
                      child: ownWords
                          ? _OwnWordsBody(
                              palette: palette,
                              type: type,
                              textZones: _textZones,
                            )
                          : _SuggestedDuas(
                              palette: palette,
                              type: type,
                              textZones: _textZones,
                              duas: duas,
                              controller: _scrollController,
                              autoScroll: widget.autoScroll,
                              readingIsLocalized: widget.forYourself != null,
                            ),
                    ),
                    const SizedBox(height: 12),
                    _FillingHeart(
                      palette: palette,
                      controller: _progress,
                      done: _done,
                    ),
                    const SizedBox(height: 20),
                    if (widget.ameenEnabled || _done)
                      SizedBox(
                        height: widget.ameenEnabled ? _AmeenButton.height : 28,
                        child: _done
                            ? Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: DuaTextZone(
                                    zones: _textZones,
                                    child: Text(
                                      'Ameen. May Allah accept it.',
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        color: palette.accent,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : _AmeenButton(
                                palette: palette,
                                label: showsMultiple && !_isLastPerson
                                    ? 'Ameen — next'
                                    : 'Ameen',
                                onPressed: _finishCurrent,
                              ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  /// The line under the name: how they're related (when the name isn't
  /// just the relation itself) and, for someone who has passed away, a
  /// prayer for mercy — already in the app language [lang].
  static String? _subtitleFor(DuaPerson person, String lang) {
    final parts = <String>[];
    if (_hasOwnName(person)) parts.add(duaRelationLabel(lang, person));
    if (person.deceased) {
      parts.add(
        translateSalah(
          lang,
          person.isFemale
              ? 'May Allah have mercy on her'
              : 'May Allah have mercy on him',
        ),
      );
    }
    return parts.isEmpty ? null : parts.join(' • ');
  }

  /// Whether the user gave [person] a name. Someone saved without one is
  /// stored under their relation ("Mother").
  static bool _hasOwnName(DuaPerson person) {
    if (person.relation.isParent) return false;
    final name = person.name.trim().toLowerCase();
    return name.isNotEmpty && name != person.relation.label.toLowerCase();
  }

  /// The big name on the card: the name the user typed, exactly as typed,
  /// or else the relation in the app language [lang].
  static String _nameFor(DuaPerson person, String lang) =>
      _hasOwnName(person) ? person.name.trim() : duaRelationLabel(lang, person);
}

/// The wide pill at the bottom of the card, filled with the theme's accent.
class _AmeenButton extends StatelessWidget {
  const _AmeenButton({
    required this.palette,
    required this.label,
    required this.onPressed,
  });

  static const height = 58.0;

  final DuaPalette palette;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        gradient: LinearGradient(
          colors: [
            palette.buttonEdge,
            palette.buttonCenter,
            palette.buttonEdge,
          ],
        ),
        shadows: [
          BoxShadow(
            color: palette.accent.withValues(alpha: 0.28),
            blurRadius: 26,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: palette.onButton,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How the card sets type for the app language's script.
class _Typography {
  const _Typography(this.lang);

  final String lang;

  /// Arabic, Urdu, Persian, Hindi and Bengali letters join or stack into
  /// words; spacing them out tears the words apart.
  bool get _joinedScript => const {'ar', 'ur', 'fa', 'hi', 'bn'}.contains(lang);

  /// Tracking of the small label above the name.
  double get labelSpacing => _joinedScript ? 0 : 3;

  /// Slanted type is only natural in Latin and Cyrillic; the other scripts
  /// have no italic, and a faked slant just distorts the letters.
  FontStyle get emphasis =>
      _joinedScript || lang == 'zh' ? FontStyle.normal : FontStyle.italic;

  /// Whether the reader reads the du'a's Arabic itself, so repeating it in
  /// Latin letters and "translating" it back into Arabic adds nothing.
  bool get readsArabic => lang == 'ar';
}

/// "Own words" mode: the pulsing heart and a one-line prompt. Scales down
/// as a whole on short screens rather than clipping.
class _OwnWordsBody extends StatelessWidget {
  const _OwnWordsBody({
    required this.palette,
    required this.type,
    required this.textZones,
  });

  final DuaPalette palette;
  final _Typography type;
  final DuaTextZones textZones;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PulsingHeart(palette: palette),
              DuaTextZone(
                zones: textZones,
                child: Text(
                  'Make du\'a in your own words.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.4,
                    fontStyle: type.emphasis,
                    color: palette.text,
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

/// "Suggested" mode: the du'as for this person, auto-scrolled by the screen
/// through [controller].
class _SuggestedDuas extends StatelessWidget {
  const _SuggestedDuas({
    required this.palette,
    required this.type,
    required this.textZones,
    required this.duas,
    required this.controller,
    required this.autoScroll,
    this.readingIsLocalized = false,
  });

  /// True when the reading line was already written in the app language's
  /// script (the for-yourself text), so it is shown as is.
  final bool readingIsLocalized;

  final DuaPalette palette;
  final _Typography type;
  final DuaTextZones textZones;
  final List<DuaText> duas;
  final ScrollController controller;
  final bool autoScroll;

  @override
  Widget build(BuildContext context) {
    return Center(
      // The whole window the du'a scrolls through counts as text.
      child: DuaTextZone(
        zones: textZones,
        child: SingleChildScrollView(
          controller: controller,
          physics: autoScroll
              ? const NeverScrollableScrollPhysics()
              : const ClampingScrollPhysics(),
          padding: const EdgeInsets.only(top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final d in duas) ...[
                // Composed (non-Arabic-sourced) du'as — e.g. the
                // living-mother wording — leave arabic/transliteration/
                // source blank; skip those blocks instead of showing
                // empty space.
                if (d.arabic.isNotEmpty) ...[
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      d.arabic,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        height: 1.9,
                        color: palette.bright,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                if (d.transliteration.isNotEmpty &&
                    !translitIsHidden(type.lang)) ...[
                  // Written in the app language's own script. The
                  // for-yourself text arrives already converted.
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      readingIsLocalized
                          ? d.transliteration
                          : transliterateFor(type.lang, d.transliteration),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: palette.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                // The meaning — or, for the app's own composed du'a, which
                // has no Arabic, the du'a itself.
                if (d.arabic.isEmpty || !type.readsArabic)
                  Text(
                    d.translation,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      fontStyle: type.emphasis,
                      color: palette.text.withValues(alpha: 0.85),
                    ),
                  ),
                if (d.source.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  // The collection's name in the app language, but the
                  // hadith number as printed ("920a"), so it can be looked up.
                  Text.rich(
                    TextSpan(text: translateSalah(type.lang, d.source)),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: palette.muted),
                  ),
                ],
                const SizedBox(height: 26),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Small row of dots showing progress through the list of people (e.g.
/// "person 2 of 5"), without spelling out the count in words.
class _DotProgress extends StatelessWidget {
  const _DotProgress({
    required this.palette,
    required this.current,
    required this.total,
  });

  final DuaPalette palette;
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Container(
              width: i == current ? 8 : 6,
              height: i == current ? 8 : 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == current
                    ? palette.accent
                    : palette.accent.withValues(alpha: 0.25),
              ),
            ),
          ),
      ],
    );
  }
}

/// A heart that starts empty and is full when the card's time is over.
/// Thirty seconds and one minute both finish on a full heart, because the
/// fill follows the whole timer, not a fixed number of seconds.
class _FillingHeart extends StatelessWidget {
  const _FillingHeart({
    required this.palette,
    required this.controller,
    required this.done,
  });

  final DuaPalette palette;
  final AnimationController controller;
  final bool done;

  @override
  Widget build(BuildContext context) {
    // Same living heart as the iman heart: it beats, its surface moves,
    // mini hearts rise around it, and it pops when it is full.
    return LivingHeart(
      size: 88,
      progress: controller,
      full: done,
      accent: palette.accent,
      accentLight: Color.lerp(palette.accent, palette.bright, 0.55)!,
      accentDark: Color.lerp(palette.accent, palette.background, 0.35)!,
      empty: Color.lerp(palette.background, palette.text, 0.10)!,
    );
  }
}
