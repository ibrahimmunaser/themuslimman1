import 'dart:async';
import 'dart:math' as math;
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
import '../widgets/dua_reading_notes.dart';
import '../widgets/fit_content.dart';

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
    this.forYourself,
    this.forYourselfPages,
    this.forYourselfTitles,
    this.forYourselfTitle,
    this.forYourselfNote,
    this.forYourselfMore,
    this.forYourselfMoreLabel,
    this.forYourselfSteps = const [],
  });

  /// When set, this card is a du'a for the person holding the phone.
  /// It uses the same heart, countdown, and vibration as a loved one,
  /// and [people] is ignored.
  final DuaText? forYourself;

  /// Several du'as for the person holding the phone, stacked in one scroll.
  /// The words and the heart finish together when [seconds] runs out.
  /// When this is set, [forYourself] is ignored.
  final List<DuaText>? forYourselfPages;

  /// A short label above each du'a in [forYourselfPages], in the same order.
  final List<String>? forYourselfTitles;

  /// The feeling or topic the person just chose, in place of a generic label.
  final String? forYourselfTitle;

  /// Why this du'a belongs here. Kept apart from the words being recited.
  final String? forYourselfNote;
  final String? forYourselfMore;
  final String? forYourselfMoreLabel;

  /// Counted parts, shown instead of one combined passage.
  final List<DuaSpokenStep> forYourselfSteps;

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
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) _finishCurrent();
        });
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

  List<DuaText>? get _selfPages {
    final pages = widget.forYourselfPages;
    if (pages == null || pages.isEmpty) return null;
    return pages;
  }

  bool get _isLastPerson {
    if (_selfPages != null) return true;
    return _index >= _order.length - 1;
  }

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
      widget.forYourself != null || _selfPages != null
          ? 'yourself'
          : (_order[_index]?.id ?? 'everyone'),
    );
  }

  void _advance() {
    if (!mounted) return;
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final palette = DuaPalette.current();
    final type = _Typography(lang);
    final pages = _selfPages;
    final person = pages != null || _index >= _order.length
        ? null
        : _order[_index];
    final now = DateTime.now();
    final dayIndex =
        DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    final self = pages != null ? null : widget.forYourself;
    final ownWords =
        self == null &&
        pages == null &&
        (person?.displayMode ?? DuaDisplayMode.suggested) ==
            DuaDisplayMode.ownWords;
    final duas = pages != null
        ? pages
        : self != null
        ? [self]
        : ownWords
        ? const <DuaText>[]
        : duaTextsFor(person, dayIndex: dayIndex, seconds: widget.seconds);
    final subtitle = person == null ? null : _subtitleFor(person, lang);
    final showsMultiple = pages == null && _order.length > 1;

    final selfCard = widget.forYourself != null;
    // A du'a for yourself: no title, no divider, a calmer scene, and one
    // connected reading group instead of three separated bands.
    final selfMode = selfCard || pages != null;
    return PopScope(
      canPop: selfCard || widget.ameenEnabled,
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
                  // A du'a for yourself gets no arch and a quieter scene.
                  // Loved-ones cards keep the arch, and the hands and hearts
                  // at full strength in both suggested and own-words mode.
                  intensity: 1,
                  domeStrength: selfMode ? 0 : 1,
                  glow: selfMode ? 0.35 : 1,
                  textZones: _textZones,
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Column(
                    children: [
                      // Clears the tip of the arch.
                      SizedBox(height: selfMode ? 28 : 62),
                      // A du'a for yourself shows no feeling or topic title.
                      // The title stays on the card as data.
                      if (!selfMode)
                        DuaTextZone(
                          zones: _textZones,
                          child: Text(
                            self != null && widget.forYourselfTitle != null
                                ? widget.forYourselfTitle!
                                : self != null || pages != null
                                ? t(lang, 'forYourself')
                                : person == null
                                ? 'Du\'a for your loved ones'
                                : 'Make du\'a for',
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(
                              fontSize:
                                  self != null &&
                                      widget.forYourselfTitle != null
                                  ? 20
                                  : 16,
                              height: 1.25,
                              // Normal spacing, in a softer gold.
                              letterSpacing: 0,
                              fontWeight: FontWeight.w600,
                              color: palette.accent.withValues(alpha: 0.85),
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
                      if (showsMultiple) ...[
                        const SizedBox(height: 12),
                        _DotProgress(
                          palette: palette,
                          current: _index,
                          total: pages?.length ?? _order.length,
                        ),
                      ],
                      if (selfMode)
                        // The reading and the heart are one group, centred
                        // together. A long du'a is set smaller so it all fits;
                        // nothing scrolls and nothing is spread to the edges.
                        Expanded(
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: _SuggestedDuas(
                                    palette: palette,
                                    type: type,
                                    textZones: _textZones,
                                    duas: duas,
                                    steps: selfCard
                                        ? widget.forYourselfSteps
                                        : const [],
                                    readingIsLocalized: true,
                                    compact: true,
                                    leading: selfCard
                                        ? DuaReadingContext(
                                            note: widget.forYourselfNote,
                                            more: widget.forYourselfMore,
                                            moreLabel:
                                                widget.forYourselfMoreLabel,
                                            noteColor: palette.muted,
                                            linkColor: palette.accent,
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _FillingHeart(
                                  palette: palette,
                                  controller: _progress,
                                  done: _done,
                                ),
                              ],
                            ),
                          ),
                        )
                      else ...[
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
                                  headings: pages == null
                                      ? null
                                      : widget.forYourselfTitles,
                                  steps: selfCard
                                      ? widget.forYourselfSteps
                                      : const [],
                                  readingIsLocalized:
                                      widget.forYourself != null ||
                                      pages != null,
                                  // Under a bare title the reading starts
                                  // lower, where the arch is wide enough
                                  // for it; under a name it already is.
                                  topGap: person == null ? 36 : 18,
                                ),
                        ),
                        const SizedBox(height: 4),
                        _FillingHeart(
                          palette: palette,
                          controller: _progress,
                          done: _done,
                        ),
                      ],
                      SizedBox(height: selfMode ? 16 : 20),
                      if (widget.ameenEnabled || _done)
                        SizedBox(
                          height: widget.ameenEnabled
                              ? _AmeenButton.height
                              : 28,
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
    this.headings,
    this.steps = const [],
    this.readingIsLocalized = false,
    this.compact = false,
    this.leading,
    this.topGap = 18,
  });

  /// Space above the reading when it is not [compact].
  final double topGap;

  /// A short label above each entry in [duas], in the same order.
  final List<String>? headings;

  /// True when the reading line was already written in the app language's
  /// script (the for-yourself text), so it is shown as is.
  final bool readingIsLocalized;

  /// A du'a for yourself: the group is only as tall as its words, with even
  /// spacing, and scrolls when it is taller than the screen.
  final bool compact;

  /// The reason for the du'a, read just above it in the same scroll.
  final Widget? leading;

  final DuaPalette palette;
  final _Typography type;
  final DuaTextZones textZones;
  final List<DuaText> duas;
  final List<DuaSpokenStep> steps;

  @override
  Widget build(BuildContext context) {
    // The gaps between the parts of one du'a. A du'a for yourself keeps them
    // even, so the Arabic, reading, meaning and source read as one group.
    final afterArabic = compact ? 6.0 : 6.0;
    final afterReading = compact ? 14.0 : 8.0;
    final beforeSource = compact ? 12.0 : 4.0;
    return _wrap(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(height: 22)],
          for (var i = 0; i < duas.length; i++) ...[
            if (headings != null &&
                i < headings!.length &&
                headings![i].isNotEmpty) ...[
              Text(
                headings![i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: palette.text,
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (steps.isNotEmpty && i == 0)
              DuaSpokenStepsView(
                steps: steps,
                labelColor: palette.accent,
                arabicColor: palette.bright,
                readingColor: palette.muted,
                meaningColor: palette.text.withValues(alpha: 0.85),
                showReading: !translitIsHidden(type.lang),
                meaningStyle: type.emphasis,
              ),
            if (steps.isEmpty && duas[i].arabic.isNotEmpty) ...[
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  duas[i].arabic,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    height: 1.9,
                    color: palette.bright,
                  ),
                ),
              ),
              SizedBox(height: afterArabic),
            ],
            if (steps.isEmpty &&
                duas[i].transliteration.isNotEmpty &&
                !translitIsHidden(type.lang)) ...[
              // Written in the app language's own script. The
              // for-yourself text arrives already converted.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  readingIsLocalized
                      ? duas[i].transliteration
                      : transliterateFor(type.lang, duas[i].transliteration),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: palette.muted,
                  ),
                ),
              ),
              SizedBox(height: afterReading),
            ],
            // The meaning — or, for the app's own composed du'a, which
            // has no Arabic, the du'a itself.
            if (steps.isEmpty && (duas[i].arabic.isEmpty || !type.readsArabic))
              Text(
                duas[i].translation,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  fontStyle: type.emphasis,
                  color: palette.text.withValues(alpha: 0.85),
                ),
              ),
            if (duas[i].source.isNotEmpty) ...[
              SizedBox(height: beforeSource),
              // The collection's name in the app language, but the
              // hadith number as printed ("920a"), so it can be looked up.
              Text.rich(
                TextSpan(text: translateSalah(type.lang, duas[i].source)),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: palette.muted),
              ),
            ],
            SizedBox(height: compact && i == duas.length - 1 ? 4 : 26),
          ],
        ],
      ),
    );
  }

  Widget _wrap(BuildContext context, Widget column) {
    // The whole du'a counts as text. It is always set to fit the room it
    // has: smaller if it is long, never scrolling.
    final fitted = DuaTextZone(
      zones: textZones,
      child: FitContent(child: column),
    );
    if (compact) return fitted;
    // The arch is narrow near its tip and widens as it comes down, so the
    // reading is kept inside it: a little narrower than the screen, and
    // starting low enough that no line runs into the arch.
    final inset = math.max(
      0.0,
      MediaQuery.sizeOf(context).width * 0.14 - 24,
    );
    // Starts just under the title (or the name) instead of floating in the
    // middle of the room, which left a big empty gap.
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(inset, topGap, inset, 0),
        child: fitted,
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
