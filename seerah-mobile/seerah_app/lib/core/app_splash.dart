import 'dart:async';

import 'package:flutter/foundation.dart';

/// Coordinates the rest of the app with the opening animation
/// (`AnimatedSplash`).
///
/// The animation and the app's startup work share one thread. Work that
/// can wait a few seconds waits for the animation here, so the animation
/// plays smoothly; anything urgent ends the animation instead.
class AppSplash {
  AppSplash._();

  /// Set to true when a prayer call or du'a card needs the screen now.
  static final ValueNotifier<bool> skip = ValueNotifier<bool>(false);

  static bool _begun = false;
  static final Completer<void> _quiet = Completer<void>();
  static final Completer<void> _settled = Completer<void>();
  static Timer? _guard;

  /// Called once, just before the app is shown with the animation on top.
  static void begin() {
    if (_begun) return;
    _begun = true;
    // Never hold the app back if the animation fails to finish.
    _guard = Timer(const Duration(seconds: 8), markSettled);
  }

  /// True from [begin] until the animation has left the screen.
  static bool get playing => _begun && !_settled.isCompleted;

  /// Completes when the animation comes to rest just before it leaves (or
  /// straight away when there is no animation). The first heavy screen
  /// builds wait for this, so they land while the picture is still.
  static Future<void> get quiet =>
      _begun ? _quiet.future : Future<void>.value();

  /// Completes when the animation has left the screen (or straight away
  /// when there is no animation). Background startup work waits for this.
  static Future<void> get settled =>
      _begun ? _settled.future : Future<void>.value();

  /// Releases everything waiting on [quiet].
  static void markQuiet() {
    if (!_quiet.isCompleted) _quiet.complete();
  }

  /// Releases everything waiting on [quiet] and [settled].
  static void markSettled() {
    _guard?.cancel();
    markQuiet();
    if (!_settled.isCompleted) _settled.complete();
  }
}
