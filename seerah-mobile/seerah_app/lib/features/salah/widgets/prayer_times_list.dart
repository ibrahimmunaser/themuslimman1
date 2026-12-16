import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../models/prayer_alert_mode.dart';
import '../models/prayer_day_times.dart';
import '../models/prayer_settings.dart';
import '../models/salah_prayer.dart';
import '../models/voluntary_prayer_times.dart';
import '../utils/formatting.dart';
import '../../../core/theme/app_colors.dart';
import 'prayer_alert_button.dart';

/// Row tint plus a brighter icon color. Kept off [PrayerPalette] so the
/// incoming-call screens keep their own atmospheres.
class _RowTone {
  const _RowTone(this.tint, this.icon);
  final Color tint;
  final Color icon;
}

_RowTone _toneFor(SalahPrayer prayer) {
  switch (prayer) {
    case SalahPrayer.fajr:
      return const _RowTone(Color(0xFF7EB6D6), Color(0xFFA9D4EE));
    case SalahPrayer.dhuhr:
      return const _RowTone(Color(0xFF3C9A94), Color(0xFF6EC9C2));
    case SalahPrayer.asr:
      return const _RowTone(Color(0xFFD4A04A), Color(0xFFE4BC72));
    case SalahPrayer.maghrib:
      return const _RowTone(Color(0xFF8C3A48), Color(0xFFE09AA2));
    case SalahPrayer.isha:
      return const _RowTone(Color(0xFF3A4E86), Color(0xFFA8BBE4));
  }
}

const _voluntaryTone = _RowTone(Color(0xFFD4A017), Color(0xFFE6C56A));

/// Today's five prayer times, highlighting the upcoming one.
///
/// Each row uses that prayer's own palette so Fajr–Isha read as distinct
/// atmospheres; the next prayer gets a stronger tint and border. When
/// [voluntaryTimes] is provided, Duha sits right after Fajr and today's
/// Qiyam sits immediately before Fajr. Neither appears on the Next
/// Prayer card.
class PrayerTimesList extends StatelessWidget {
  final PrayerDayTimes day;
  final SalahPrayer? highlighted;
  final VoluntaryPrayerTimes? voluntaryTimes;
  final DateTime? now;
  final PrayerSettings? settings;
  final void Function(String key)? onCycleAlert;
  final double rowPaddingV;
  final double voluntaryPaddingV;

  /// When set, every row is exactly this tall so the list fills the
  /// space under the next-prayer card without scrolling or scaling width.
  final double? slotHeight;

  const PrayerTimesList({
    super.key,
    required this.day,
    this.highlighted,
    this.voluntaryTimes,
    this.now,
    this.settings,
    this.onCycleAlert,
    this.rowPaddingV = 12,
    this.voluntaryPaddingV = 7,
    this.slotHeight,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    final v = voluntaryTimes;
    final nowValue = now;

    for (final entry in day.orderedEntries) {
      final prayer = entry.key;
      if (prayer == SalahPrayer.fajr && v != null && nowValue != null) {
        final start = v.qiyamBeforeFajrStart;
        final end = v.qiyamBeforeFajrEnd;
        rows.add(
          _VoluntaryRow(
            icon: Icons.bedtime_rounded,
            name: 'Qiyam',
            start: start,
            end: end,
            isNow:
                start != null &&
                end != null &&
                !nowValue.isBefore(start) &&
                nowValue.isBefore(end),
            paddingV: voluntaryPaddingV,
            slotHeight: slotHeight,
            alert: settings?.alertFor('qiyam'),
            onCycle: onCycleAlert == null ? null : () => onCycleAlert!('qiyam'),
          ),
        );
      }
      rows.add(
        _PrayerRow(
          prayer: prayer,
          time: entry.value,
          isNext: prayer == highlighted,
          paddingV: rowPaddingV,
          slotHeight: slotHeight,
          alert: settings?.alertFor(prayer.name),
          onCycle: onCycleAlert == null
              ? null
              : () => onCycleAlert!(prayer.name),
        ),
      );

      if (prayer == SalahPrayer.fajr && v != null && nowValue != null) {
        rows.add(
          _VoluntaryRow(
            icon: Icons.wb_sunny_rounded,
            name: 'Duha',
            start: v.duhaStart,
            end: v.duhaEnd,
            isNow: v.isDuhaNow(nowValue),
            paddingV: voluntaryPaddingV,
            slotHeight: slotHeight,
            alert: settings?.alertFor('duha'),
            onCycle: onCycleAlert == null ? null : () => onCycleAlert!('duha'),
          ),
        );
      }

    }

    return Column(children: rows);
  }
}

class _PrayerRow extends StatelessWidget {
  final SalahPrayer prayer;
  final DateTime time;
  final bool isNext;
  final double paddingV;
  final double? slotHeight;
  final PrayerAlertMode? alert;
  final VoidCallback? onCycle;

  const _PrayerRow({
    required this.prayer,
    required this.time,
    required this.isNext,
    required this.paddingV,
    this.slotHeight,
    this.alert,
    this.onCycle,
  });

  @override
  Widget build(BuildContext context) {
    final tone = _toneFor(prayer);
    final slotted = slotHeight != null;
    final cozy = !slotted || slotHeight! >= 44;
    final row = Container(
      margin: EdgeInsets.symmetric(vertical: slotted ? 2 : 3),
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: slotted ? 0 : paddingV,
      ),
      alignment: slotted ? Alignment.center : null,
      decoration: BoxDecoration(
        color: tone.tint.withValues(alpha: isNext ? 0.20 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: tone.tint.withValues(alpha: isNext ? 0.95 : 0.22),
          width: isNext ? 1.6 : 1,
        ),
      ),
      child: Row(
        children: [
          _RowIcon(_iconFor(prayer), tone.icon, cozy: cozy),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: _NameBlock(
              name: prayer.displayName,
              cozy: cozy,
              strong: isNext,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: _TimeSlot(
              child: Text(
                formatTime(time),
                maxLines: 1,
                style: TextStyle(
                  fontSize: cozy ? 16 : 14,
                  fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          _AlertSlot(
            alert: alert,
            onCycle: onCycle,
            slotted: slotted,
            slotHeight: slotHeight,
          ),
        ],
      ),
    );
    if (!slotted) return row;
    return SizedBox(height: slotHeight, child: row);
  }

  IconData _iconFor(SalahPrayer prayer) {
    switch (prayer) {
      case SalahPrayer.fajr:
        return Icons.wb_twilight;
      case SalahPrayer.dhuhr:
        return Icons.wb_sunny_outlined;
      case SalahPrayer.asr:
        return Icons.sunny_snowing;
      case SalahPrayer.maghrib:
        return Icons.nights_stay_outlined;
      case SalahPrayer.isha:
        return Icons.dark_mode_outlined;
    }
  }
}

/// Duha/Qiyam row, inline within the five-prayer list.
///
/// Lighter than the obligatory rows: a start-and-end window rather than
/// one time. The open window gets a slightly warmer tint, never the
/// strong border reserved for the upcoming prayer.
class _VoluntaryRow extends StatelessWidget {
  final IconData icon;
  final String name;

  final DateTime? start;
  final DateTime? end;
  final bool isNow;
  final double paddingV;
  final double? slotHeight;
  final PrayerAlertMode? alert;
  final VoidCallback? onCycle;

  const _VoluntaryRow({
    required this.icon,
    required this.name,
    required this.start,
    required this.end,
    required this.isNow,
    required this.paddingV,
    this.slotHeight,
    this.alert,
    this.onCycle,
  });

  @override
  Widget build(BuildContext context) {
    final available = start != null && end != null;
    final tone = _voluntaryTone;
    final slotted = slotHeight != null;
    final cozy = !slotted || slotHeight! >= 44;
    final timeStyle = TextStyle(
      fontSize: cozy ? 16 : 14,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // Open windows get a slightly warmer tint, never the strong border
    // reserved for the upcoming obligatory prayer.
    final row = Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: slotted ? 0 : paddingV,
      ),
      alignment: slotted ? Alignment.center : null,
      decoration: BoxDecoration(
        color: tone.tint.withValues(alpha: isNow ? 0.10 : 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: tone.tint.withValues(alpha: isNow ? 0.40 : 0.20),
        ),
      ),
      child: Row(
        children: [
          _RowIcon(icon, tone.icon, cozy: cozy),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: _NameBlock(name: name, cozy: cozy),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: _TimeSlot(
              child: available
                  ? Row(
                      // Follow the page direction. In Arabic the earlier
                      // time is on the right and the later time on the left.
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(formatTime(start!), style: timeStyle),
                        Text(' – ', style: timeStyle),
                        Text(formatTime(end!), style: timeStyle),
                      ],
                    )
                  : Text(
                      'Not available today',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
            ),
          ),
          _AlertSlot(
            alert: alert,
            onCycle: onCycle,
            slotted: slotted,
            slotHeight: slotHeight,
          ),
        ],
      ),
    );
    if (!slotted) return row;
    return SizedBox(height: slotHeight, child: row);
  }
}

/// Leading mark. Same box on every row so the names start together.
class _RowIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool cozy;

  const _RowIcon(this.icon, this.color, {required this.cozy});

  @override
  Widget build(BuildContext context) {
    final size = cozy ? 20.0 : 16.0;
    return SizedBox(
      width: size,
      height: size,
      child: Icon(icon, size: size, color: color),
    );
  }
}

/// Prayer name, with an optional second line (Qiyam's "Tomorrow").
class _NameBlock extends StatelessWidget {
  final String name;
  final bool cozy;
  final bool strong;

  const _NameBlock({
    required this.name,
    required this.cozy,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final block = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: cozy ? 16 : 14,
                height: 1.1,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        );
        // A long name ellipsizes at the column width instead of shrinking
        // the letters past the point where the clock still fits.
        if (!constraints.maxWidth.isFinite) return block;
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth),
            child: block,
          ),
        );
      },
    );
  }
}

/// Right edge of the clock. A long window scales down inside the column
/// instead of pushing the reminder icon left.
class _TimeSlot extends StatelessWidget {
  final Widget child;

  const _TimeSlot({required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerEnd,
        child: child,
      ),
    );
  }
}

/// Same width on every row, whether the symbol is a phone or a bell.
class _AlertSlot extends StatelessWidget {
  final PrayerAlertMode? alert;
  final VoidCallback? onCycle;
  final bool slotted;
  final double? slotHeight;

  const _AlertSlot({
    required this.alert,
    required this.onCycle,
    required this.slotted,
    required this.slotHeight,
  });

  @override
  Widget build(BuildContext context) {
    if (alert == null || onCycle == null) return const SizedBox.shrink();
    final extent = slotted ? (slotHeight! - 4).clamp(28.0, 36.0) : 36.0;
    return SizedBox(
      width: extent,
      height: extent,
      child: PrayerAlertButton(
        mode: alert!,
        onTap: onCycle!,
        minExtent: extent,
      ),
    );
  }
}
