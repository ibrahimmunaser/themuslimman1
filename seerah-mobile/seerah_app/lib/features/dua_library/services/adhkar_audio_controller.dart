import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../data/morning_adhkar.dart';

/// Plays one bundled clip. Split from the controller so the repeat logic can
/// be tested without a platform audio engine.
abstract class AdhkarClipPlayer {
  /// Plays [source] once: a path under assets/, or an `http(s)://` URL for
  /// a streamed Quran verse. Completes when the clip ends or when [stop] is
  /// called; throws if the clip cannot be played.
  Future<void> playOnce(String source);

  Future<void> stop();

  Future<void> dispose();
}

class AudioplayersClipPlayer implements AdhkarClipPlayer {
  final AudioPlayer _player = AudioPlayer();
  Completer<void>? _done;
  late final StreamSubscription<void> _sub;

  AudioplayersClipPlayer() {
    _sub = _player.onPlayerComplete.listen((_) => _finish());
  }

  void _finish() {
    final done = _done;
    _done = null;
    if (done != null && !done.isCompleted) done.complete();
  }

  @override
  Future<void> playOnce(String source) async {
    final done = Completer<void>();
    _done = done;
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      final isUrl =
          source.startsWith('http://') || source.startsWith('https://');
      await _player.play(isUrl ? UrlSource(source) : AssetSource(source));
    } catch (_) {
      _finish();
      rethrow;
    }
    await done.future;
  }

  @override
  Future<void> stop() async {
    _finish();
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('AdhkarAudio: stop failed: $e');
    }
  }

  @override
  Future<void> dispose() async {
    _finish();
    await _sub.cancel();
    try {
      await _player.dispose();
    } catch (e) {
      debugPrint('AdhkarAudio: dispose failed: $e');
    }
  }
}

/// Plays one [AdhkarPart] at a time, repeating its clip [AdhkarPart.count]
/// times with a short pause between repeats.
///
/// Starting another part stops the current one. Leaving the screen
/// ([dispose]) stops everything. [played] is the 1-based number of the repeat
/// that is sounding now.
class AdhkarAudioController extends ChangeNotifier {
  final AdhkarClipPlayer _player;
  final Duration gap;

  String? _playingId;
  int _played = 0;
  int _total = 0;
  bool _failed = false;
  bool _disposed = false;

  /// Bumped by every start and stop; a loop that sees a different value has
  /// been replaced or cancelled and must exit without touching the state.
  int _run = 0;
  Timer? _gapTimer;
  Completer<void>? _gapDone;

  AdhkarAudioController({
    AdhkarClipPlayer? player,
    this.gap = const Duration(milliseconds: 700),
  }) : _player = player ?? AudioplayersClipPlayer();

  String? get playingId => _playingId;
  int get played => _played;
  int get total => _total;

  bool isPlaying(String partId) => _playingId == partId;

  /// True once after a clip failed to play; reading it clears it.
  bool takeFailure() {
    final failed = _failed;
    _failed = false;
    return failed;
  }

  Future<void> toggle(AdhkarPart part) async {
    if (isPlaying(part.id)) {
      await stop();
    } else {
      await play(part);
    }
  }

  /// What one repeat plays, in order: a Quran part streams its verses one
  /// after another; any other part plays its single bundled clip.
  ///
  /// With [arabic] on, the Arabic comes first; a [translationLang] adds the
  /// spoken translation in that language after it -- except for a Quran
  /// part, which is only ever heard recited in Arabic, never translated.
  List<String> _sources(
    AdhkarPart part, {
    required bool arabic,
    String? translationLang,
  }) => [
    if (arabic)
      if (part.quran)
        for (final v in part.quranVerses) v.audioUrl
      else
        part.audioAsset,
    if (!part.quran &&
        translationLang != null &&
        part.translations.containsKey(translationLang))
      part.translationAudioAsset(translationLang),
  ];

  /// Plays [part]'s clip(s) [AdhkarPart.count] times. Returns `true` if
  /// every repeat finished on its own, or `false` if it was cut short by
  /// [stop], another [play] call, [dispose], or a playback failure --
  /// callers that chain to the next part should stop chaining on `false`.
  ///
  /// [arabic] and [translationLang] choose what each repeat says; with
  /// neither there is nothing to play and this returns `false`.
  Future<bool> play(
    AdhkarPart part, {
    bool arabic = true,
    String? translationLang,
  }) async {
    final sources = _sources(
      part,
      arabic: arabic,
      translationLang: translationLang,
    );
    if (sources.isEmpty) return false;
    final run = ++_run;
    _cancelGap();
    await _player.stop();
    if (run != _run || _disposed) return false;
    _playingId = part.id;
    _played = 0;
    _total = part.count;
    _failed = false;
    _notify();
    var completed = false;
    try {
      for (var i = 0; i < part.count; i++) {
        if (run != _run) return false;
        _played = i + 1;
        _notify();
        for (final source in sources) {
          await _player.playOnce(source);
          if (run != _run) return false;
        }
        if (i < part.count - 1) await _pause();
        if (run != _run) return false;
      }
      completed = true;
    } catch (e) {
      debugPrint('AdhkarAudio: ${part.id} could not be played: $e');
      if (run == _run) _failed = true;
    } finally {
      if (run == _run) {
        _playingId = null;
        _played = 0;
        _total = 0;
        _notify();
      }
    }
    return completed;
  }

  Future<void> stop() async {
    _run++;
    _cancelGap();
    await _player.stop();
    _playingId = null;
    _played = 0;
    _total = 0;
    _notify();
  }

  Future<void> _pause() {
    final done = Completer<void>();
    _gapDone = done;
    _gapTimer = Timer(gap, () {
      if (!done.isCompleted) done.complete();
    });
    return done.future;
  }

  void _cancelGap() {
    _gapTimer?.cancel();
    _gapTimer = null;
    final done = _gapDone;
    _gapDone = null;
    if (done != null && !done.isCompleted) done.complete();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _run++;
    _cancelGap();
    unawaited(_player.stop().then((_) => _player.dispose()));
    super.dispose();
  }
}
