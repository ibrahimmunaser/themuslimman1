import 'dart:async';

import 'package:seerah_app/features/dua_library/services/adhkar_audio_controller.dart';

/// A clip player with no audio engine.
///
/// With [autoComplete] every clip "ends" at once; without it a clip plays
/// until [stop], or until the test calls [finishClip].
class FakeAdhkarPlayer implements AdhkarClipPlayer {
  FakeAdhkarPlayer({this.autoComplete = true, this.failWith});

  final bool autoComplete;
  final Object? failWith;

  final List<String> played = [];
  int stops = 0;
  bool disposed = false;
  Completer<void>? _current;

  @override
  Future<void> playOnce(String asset) async {
    if (failWith != null) throw failWith!;
    played.add(asset);
    if (autoComplete) return;
    final c = Completer<void>();
    _current = c;
    await c.future;
  }

  /// Ends the clip that is sounding.
  void finishClip() {
    final c = _current;
    _current = null;
    if (c != null && !c.isCompleted) c.complete();
  }

  @override
  Future<void> stop() async {
    stops++;
    finishClip();
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    finishClip();
  }
}
