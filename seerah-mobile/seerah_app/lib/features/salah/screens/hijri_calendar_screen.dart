import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/salah_phrases.dart';
import '../hijri/hijri_dates.dart';
import '../state/app_controller.dart';
import '../utils/formatting.dart';

/// Today's Hijri date, the next days, and the coming occasions.
/// The moon-sighting shift is the same one Settings already keeps.
class HijriCalendarScreen extends StatelessWidget {
  const HijriCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final lang = salahLang;
    final adjust = controller.settings.hijriAdjustmentDays;
    final now = controller.nowInUserZone();
    final today = DateTime(now.year, now.month, now.day);
    final hijri = hijriOn(today, adjust);

    final occasions = [
      for (final occasion in kHijriOccasions)
        (
          occasion: occasion,
          when: nextHijriOccasion(today, occasion, adjust),
        ),
    ]..sort((a, b) => a.when.compareTo(b.when));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(t(lang, 'hijriCalendarTitle')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text(
            '${hijri.hDay} ${t(lang, 'hijriMonth${hijri.hMonth}')} ${hijri.hYear}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formatDate(today),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      t(lang, 'hijriAdjust'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('hijri-adjust-minus'),
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: adjust <= -2
                        ? null
                        : () => controller.updateSettings(
                            controller.settings.copyWith(
                              hijriAdjustmentDays: adjust - 1,
                            ),
                          ),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text(
                      adjust > 0 ? '+$adjust' : '$adjust',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('hijri-adjust-plus'),
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: adjust >= 2
                        ? null
                        : () => controller.updateSettings(
                            controller.settings.copyWith(
                              hijriAdjustmentDays: adjust + 1,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            t(lang, 'hijriUpcoming'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          for (final item in occasions)
            _DateRow(
              title: t(lang, item.occasion.nameKey),
              hijriLabel: _label(lang, item.when, adjust),
              gregorian: formatDate(item.when),
            ),
          const SizedBox(height: 18),
          Text(
            t(lang, 'hijriComingDays'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < 7; i++)
            _DateRow(
              title: _label(lang, today.add(Duration(days: i)), adjust),
              hijriLabel: '',
              gregorian: formatDate(today.add(Duration(days: i))),
            ),
        ],
      ),
    );
  }

  static String _label(String lang, DateTime day, int adjustment) {
    final hijri = hijriOn(day, adjustment);
    return '${hijri.hDay} ${t(lang, 'hijriMonth${hijri.hMonth}')}';
  }
}

class _DateRow extends StatelessWidget {
  final String title;
  final String hijriLabel;
  final String gregorian;

  const _DateRow({
    required this.title,
    required this.hijriLabel,
    required this.gregorian,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 15,
                height: 1.35,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (hijriLabel.isNotEmpty)
                Text(
                  hijriLabel,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.gold,
                  ),
                ),
              Text(
                gregorian,
                style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
