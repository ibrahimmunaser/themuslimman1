/// How one prayer alerts the user. Tapping the symbol on its row cycles
/// these in order.
enum PrayerAlertMode {
  silent,
  beep,
  athan,
  fullScreenSilent,
  fullScreenVibrate,
  fullScreenAthan;

  static const List<PrayerAlertMode> cycle = [
    silent,
    beep,
    athan,
    fullScreenSilent,
    fullScreenVibrate,
    fullScreenAthan,
  ];

  PrayerAlertMode get next => cycle[(cycle.indexOf(this) + 1) % cycle.length];

  bool get usesFullScreen =>
      this == fullScreenSilent ||
      this == fullScreenVibrate ||
      this == fullScreenAthan;

  bool get playsAthan => this == athan || this == fullScreenAthan;

  /// Full screen with vibration, and full screen with the adhan. A silent
  /// full screen stays still.
  bool get vibrates => this == fullScreenVibrate || this == fullScreenAthan;

  /// The notification's own sound. Only beep uses it. Adhan plays the
  /// recording itself, and a silent choice stays quiet.
  bool get audibleNotification => this == beep;

  /// Adhan without the full screen. The app is brought forward to play the
  /// recording, because a notification sound cannot be the adhan.
  bool get playsAthanOnly => this == athan;

  /// What the symbol does, in the order the message shows it.
  /// "Call Screen + Vibration + Adhan" for the full call with both.
  String get summary {
    final parts = <String>[
      if (usesFullScreen) 'Call Screen',
      if (vibrates) 'Vibration',
      if (playsAthan) 'Adhan',
      if (this == beep) 'Beep',
      if (this == silent) 'Silent',
    ];
    return parts.join(' + ');
  }

  /// English label, translated by the Salah phrase table.
  String get label => switch (this) {
    silent => 'Silent',
    beep => 'Beep only',
    athan => 'Adhan only',
    fullScreenSilent => 'Full screen, silent',
    fullScreenVibrate => 'Full screen, vibrate',
    fullScreenAthan => 'Full screen, adhan',
  };

  static PrayerAlertMode? fromName(String? name) {
    for (final mode in cycle) {
      if (mode.name == name) return mode;
    }
    return null;
  }
}
