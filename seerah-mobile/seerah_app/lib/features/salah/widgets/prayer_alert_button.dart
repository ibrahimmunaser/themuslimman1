import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/salah_phrases.dart';
import '../models/prayer_alert_mode.dart';

/// The symbol at the end of a prayer row. The icon is the current mode.
/// The home screen names that mode on the first tap and moves to the next
/// mode on another tap while the note is still showing.
class PrayerAlertButton extends StatelessWidget {
  final PrayerAlertMode mode;
  final VoidCallback onTap;

  /// Tap target. Shorter prayer rows on small phones pass a smaller box
  /// so the icon still fits inside the row.
  final double minExtent;

  const PrayerAlertButton({
    super.key,
    required this.mode,
    required this.onTap,
    this.minExtent = 36,
  });

  @override
  Widget build(BuildContext context) {
    final color = mode == PrayerAlertMode.silent
        ? AppColors.textMuted
        : AppColors.gold;
    return Semantics(
      button: true,
      label: translateSalah(salahLang, mode.label),
      child: IconButton(
        onPressed: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        tooltip: translateSalah(salahLang, mode.label),
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: BoxConstraints(minWidth: minExtent, minHeight: minExtent),
        icon: _AlertGlyph(
          mode: mode,
          color: color,
          size: minExtent >= 34 ? 22 : 18,
        ),
      ),
    );
  }
}

class _AlertGlyph extends StatelessWidget {
  final PrayerAlertMode mode;
  final Color color;
  final double size;

  const _AlertGlyph({
    required this.mode,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    switch (mode) {
      case PrayerAlertMode.silent:
        return Icon(Icons.notifications_off_outlined, color: color, size: size);
      case PrayerAlertMode.beep:
        return Icon(
          Icons.notifications_active_outlined,
          color: color,
          size: size,
        );
      case PrayerAlertMode.athan:
        return Icon(Icons.volume_up_rounded, color: color, size: size);
      case PrayerAlertMode.fullScreenSilent:
        return _Marked(
          color: color,
          mark: Icons.volume_off_rounded,
          size: size,
        );
      case PrayerAlertMode.fullScreenVibrate:
        return Icon(Icons.vibration_rounded, color: color, size: size);
      case PrayerAlertMode.fullScreenAthan:
        return Icon(Icons.phone_in_talk_rounded, color: color, size: size);
    }
  }
}

/// A phone, with a small sound mark, for full screen + silent.
class _Marked extends StatelessWidget {
  final Color color;
  final IconData mark;
  final double size;

  const _Marked({required this.color, required this.mark, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 4,
      height: size + 4,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.smartphone_rounded, color: color, size: size),
          Align(
            alignment: Alignment.bottomRight,
            child: Icon(mark, color: color, size: 12),
          ),
        ],
      ),
    );
  }
}
