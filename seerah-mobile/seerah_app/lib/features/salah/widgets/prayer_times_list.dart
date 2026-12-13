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

/// True when [time] falls on a calendar day after [day].
bool _isLaterDay(DateTime? time, DateTime day) {
  if (time == null) return false;
  return time.year != day.year ||
      time.month != day.month ||
      time.day != day.day;
}

/// Today's five prayer times, highlighting the upcoming one.
///
/// Each row uses that prayer's own palette so Fajr–Isha read as distinct
/// atmospheres; the next prayer gets a stronger tint and border. When
/// [voluntaryTimes] is provided, Duha and Qiyam are woven into the same
/// list at their natural chronological spot (Duha right after Fajr, Qiyam
/// right after Isha) rather than living in a section of their own — they
/// still read as lighter/voluntary rows, just inline with the five.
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

      if (prayer == SalahPrayer.isha && v != null && nowValue != null) {
        rows.add(
          _VoluntaryRow(
            icon: Icons.bedtime_rounded,
            name: 'Qiyam',
            startsTomorrow: _isLaterDay(v.qiyamStart, day.date),
            start: v.qiyamStart,
            end: v.qiyamEnd,
            isNow: v.isQiyamNow(nowValue),
            paddingV: voluntaryPaddingV,
            slotHeight: slotHeight,
            alert: settings?.alertFor('qiyam'),
            onCycle: onCycleAlert == null ? null : () => onCycleAlert!('qiyam'),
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
          Expanded(
            child: Row(
              children: [
                Icon(_iconFor(prayer), size: cozy ? 20 : 16, color: tone.icon),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    prayer.displayName,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: cozy ? 16 : 14,
                      fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatTime(time),
            maxLines: 1,
            style: TextStyle(
              fontSize: cozy ? 16 : 14,
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (alert != null && onCycle != null) ...[
            const SizedBox(width: 8),
            PrayerAlertButton(
              mode: alert!,
              onTap: onCycle!,
              minExtent: slotted ? (slotHeight! - 4).clamp(28.0, 36.0) : 36,
            ),
          ],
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

  /// The window opens on the day after the list's date, so a morning
  /// clock time is not read as something that already happened.
  final bool startsTomorrow;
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
    this.startsTomorrow = false,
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
          Icon(icon, size: cozy ? 18 : 16, color: tone.icon),
          const SizedBox(width: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                maxLines: 1,
                style: TextStyle(
                  fontSize: cozy ? 16 : 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              if (startsTomorrow) ...[
                Text(
                  ' · ',
                  style: TextStyle(
                    fontSize: cozy ? 16 : 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Tomorrow',
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: cozy ? 16 : 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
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
          ),
          if (alert != null && onCycle != null) ...[
            const SizedBox(width: 8),
            PrayerAlertButton(
              mode: alert!,
              onTap: onCycle!,
              minExtent: slotted ? (slotHeight! - 4).clamp(28.0, 36.0) : 36,
            ),
          ],
        ],
      ),
    );
    if (!slotted) return row;
    return SizedBox(height: slotHeight, child: row);
  }
}
