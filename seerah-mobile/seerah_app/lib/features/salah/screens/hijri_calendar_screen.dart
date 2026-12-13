import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/course_langs.dart';
import '../../../l10n/salah_phrases.dart';
import '../hijri/hijri_dates.dart';
import '../models/salah_prayer.dart';
import '../state/app_controller.dart';
import '../utils/localized_format.dart';
import 'month_export.dart';
import 'month_share.dart';

/// A month of prayer times, and the year's holy nights and Eids.
/// The moon-sighting shift is the same one Settings already keeps.
class HijriCalendarScreen extends StatefulWidget {
  const HijriCalendarScreen({super.key});

  @override
  State<HijriCalendarScreen> createState() => _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends State<HijriCalendarScreen> {
  final _shot = ScreenshotController();
  var _times = true;
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  Future<void> _share(String lang, AppController controller) async {
    final choice = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.image_outlined, color: AppColors.gold),
              title: Text(
                t(lang, 'monthShareImage'),
                style: TextStyle(color: AppColors.textPrimary),
              ),
              onTap: () => Navigator.pop(sheet, false),
            ),
            ListTile(
              leading: Icon(
                Icons.picture_as_pdf_outlined,
                color: AppColors.gold,
              ),
              title: Text(
                t(lang, 'monthSharePdf'),
                style: TextStyle(color: AppColors.textPrimary),
              ),
              onTap: () => Navigator.pop(sheet, true),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final page = _exportPage(lang, controller);
      if (page == null) return;
      final bytes = await _shot.captureFromLongWidget(
        page,
        context: context,
        pixelRatio: 2.5,
        delay: const Duration(milliseconds: 150),
      );
      await shareMonthCapture(bytes, asPdf: choice);
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(t(lang, 'monthShareFailed'))),
      );
    }
  }

  MonthExportPage? _exportPage(String lang, AppController controller) {
    final rtl = isRtlCourseLang(lang);
    const footer = 'The Muslim Man';
    if (_times) {
      final data = _MonthData.build(lang, controller, _month);
      if (data == null) return null;
      return MonthExportPage(
        title: data.title,
        subtitle: data.hijriRange,
        rtl: rtl,
        footer: footer,
        headers: data.headers,
        rows: data.rows,
        highlight: data.today,
      );
    }
    return MonthExportPage(
      title: t(lang, 'hijriCalendarTitle'),
      subtitle: '',
      rtl: rtl,
      footer: footer,
      holidays: [
        for (final item in _occurrences(controller))
          HolidayLine(
            t(lang, item.occasion.nameKey),
            _holidaySubtitle(lang, item),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = salahLang;
    final controller = context.watch<AppController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        actions: [
          IconButton(
            tooltip: t(lang, 'monthShareHint'),
            onPressed: () => _share(lang, controller),
            icon: Icon(Icons.ios_share, color: AppColors.gold),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Text(
            t(lang, _times ? 'monthGlance' : 'hijriCalendarTitle'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t(lang, _times ? 'monthShareHint' : 'monthHolyHint'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              selectedForegroundColor: AppColors.onGold,
              selectedBackgroundColor: AppColors.gold,
              side: BorderSide(color: AppColors.border),
            ),
            segments: [
              ButtonSegment(value: true, label: Text(t(lang, 'monthTimes'))),
              ButtonSegment(
                value: false,
                label: Text(t(lang, 'monthHolidays')),
              ),
            ],
            selected: {_times},
            onSelectionChanged: (value) => setState(() => _times = value.first),
          ),
          const SizedBox(height: 16),
          if (_times)
            _TimesMonth(
              lang: lang,
              controller: controller,
              month: _month,
              onPrevious: () => setState(() {
                _month = DateTime(_month.year, _month.month - 1);
              }),
              onNext: () => setState(() {
                _month = DateTime(_month.year, _month.month + 1);
              }),
            )
          else
            _Holidays(lang: lang, controller: controller),
        ],
      ),
    );
  }
}

/// Everything the times table shows for one month, in the reader's words.
class _MonthData {
  final String title;
  final String hijriRange;
  final MonthCells headers;
  final List<MonthCells> rows;
  final int? today;

  const _MonthData({
    required this.title,
    required this.hijriRange,
    required this.headers,
    required this.rows,
    required this.today,
  });

  static _MonthData? build(
    String lang,
    AppController controller,
    DateTime month,
  ) {
    final settings = controller.settings;
    if (!settings.hasLocation) return null;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final now = controller.nowInUserZone();
    final todayDate = DateTime(now.year, now.month, now.day);
    final rows = <MonthCells>[];
    int? today;
    for (var day = 1; day <= days; day++) {
      final date = DateTime(month.year, month.month, day);
      try {
        final times = controller.prayerTimeService.calculateForDate(
          settings,
          date,
        );
        final sunrise = controller.prayerTimeService.sunriseFor(
          settings,
          times,
        );
        if (date == todayDate) today = rows.length;
        rows.add([
          nativeDigits(lang, '$day'),
          clockText(lang, times.timeFor(SalahPrayer.fajr)),
          clockText(lang, sunrise),
          clockText(lang, times.timeFor(SalahPrayer.dhuhr)),
          clockText(lang, times.timeFor(SalahPrayer.asr)),
          clockText(lang, times.timeFor(SalahPrayer.maghrib)),
          clockText(lang, times.timeFor(SalahPrayer.isha)),
        ]);
      } catch (_) {
        rows.add([nativeDigits(lang, '$day'), '—', '—', '—', '—', '—', '—']);
      }
    }
    final adjust = settings.hijriAdjustmentDays;
    final first = hijriOn(DateTime(month.year, month.month, 1), adjust);
    final last = hijriOn(DateTime(month.year, month.month, days), adjust);
    final firstName = t(lang, 'hijriMonth${first.hMonth}');
    final lastName = t(lang, 'hijriMonth${last.hMonth}');
    final range = first.hMonth == last.hMonth && first.hYear == last.hYear
        ? '$lastName ${last.hYear}'
        : first.hYear == last.hYear
        ? '$firstName – $lastName ${last.hYear}'
        : '$firstName ${first.hYear} – $lastName ${last.hYear}';
    return _MonthData(
      title: monthYearText(lang, month),
      hijriRange: nativeDigits(lang, range),
      headers: [
        '',
        translateSalah(lang, 'Fajr'),
        t(lang, 'monthSunrise'),
        translateSalah(lang, 'Dhuhr'),
        translateSalah(lang, 'Asr'),
        translateSalah(lang, 'Maghrib'),
        translateSalah(lang, 'Isha'),
      ],
      rows: rows,
      today: today,
    );
  }
}

class _TimesMonth extends StatelessWidget {
  final String lang;
  final AppController controller;
  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _TimesMonth({
    required this.lang,
    required this.controller,
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final data = _MonthData.build(lang, controller, month);
    if (data == null) {
      return Text(
        t(lang, 'mosquesNeedLocation'),
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textSecondary),
      );
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onPrevious,
              icon: Icon(
                rtl ? Icons.chevron_right : Icons.chevron_left,
                color: AppColors.gold,
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    data.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    data.hijriRange,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textReadable, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onNext,
              icon: Icon(
                rtl ? Icons.chevron_left : Icons.chevron_right,
                color: AppColors.gold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: MonthTable(
            headers: data.headers,
            rows: data.rows,
            highlight: data.today,
          ),
        ),
      ],
    );
  }
}

List<HijriOccurrence> _occurrences(AppController controller) {
  final adjust = controller.settings.hijriAdjustmentDays;
  final now = controller.nowInUserZone();
  final today = DateTime(now.year, now.month, now.day);
  return [
    for (final occasion in kHijriOccasions)
      nextHijriOccasion(today, occasion, adjust),
  ]..sort((a, b) => a.when.compareTo(b.when));
}

String _hijriAdjustLabel(String lang, int days) {
  final key = days.abs() == 1 ? 'hijriAdjustDay' : 'hijriAdjustDays';
  final text = tv(lang, key, {'n': days.abs()});
  if (days > 0) return '+$text';
  if (days < 0) return '-$text';
  return text;
}

String _holidaySubtitle(String lang, HijriOccurrence item) {
  final occasion = item.occasion;
  final date = dateText(lang, item.when);
  final named =
      '${occasion.day} ${t(lang, 'hijriMonth${occasion.month}')} ${item.hijriYear}';
  final evening = occasion.evening ? ' · ${t(lang, 'monthEvening')}' : '';
  return nativeDigits(lang, '$date$evening · $named');
}

class _Holidays extends StatelessWidget {
  final String lang;
  final AppController controller;

  const _Holidays({required this.lang, required this.controller});

  @override
  Widget build(BuildContext context) {
    final adjust = controller.settings.hijriAdjustmentDays;
    final now = controller.nowInUserZone();
    final today = DateTime(now.year, now.month, now.day);
    final occasions = _occurrences(controller);
    final next = occasions.firstWhere(
      (item) => item.occasion.countsDown,
      orElse: () => occasions.first,
    );
    final days = next.when.difference(today).inDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: AppColors.card,
          child: ListTile(
            title: Text(
              t(lang, 'monthNext'),
              style: TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            subtitle: Text(
              t(lang, next.occasion.nameKey),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            trailing: Text(
              daysUntilText(lang, days),
              style: TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final item in occasions) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              t(lang, item.occasion.nameKey),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              _holidaySubtitle(lang, item),
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          if (item.occasion.nameKey == 'hijriLastTen')
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                t(lang, 'hijriSeekQadr'),
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                t(lang, 'hijriSeekQadrHint'),
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
        ],
        const SizedBox(height: 8),
        Card(
          color: AppColors.card,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    t(lang, 'hijriAdjust'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('hijri-adjust-minus'),
                  color: AppColors.gold,
                  disabledColor: AppColors.textMuted,
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: adjust <= -2
                      ? null
                      : () => controller.updateSettings(
                          controller.settings.copyWith(
                            hijriAdjustmentDays: adjust - 1,
                          ),
                        ),
                ),
                Text(
                  _hijriAdjustLabel(lang, adjust),
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                IconButton(
                  key: const ValueKey('hijri-adjust-plus'),
                  color: AppColors.gold,
                  disabledColor: AppColors.textMuted,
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
      ],
    );
  }
}
