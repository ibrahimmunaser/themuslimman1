import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// One row of a month table or a holiday list, already written in the
/// reader's language and digits.
typedef MonthCells = List<String>;

/// The table of a month's prayer times. It is built from plain, finished
/// strings, so the screen and the shared picture draw it the same way.
class MonthTable extends StatelessWidget {
  final MonthCells headers;
  final List<MonthCells> rows;

  /// The row to mark as today, if any.
  final int? highlight;
  final double fontSize;

  const MonthTable({
    super.key,
    required this.headers,
    required this.rows,
    this.highlight,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    TextStyle style(bool today, {bool head = false}) => TextStyle(
      color: head ? AppColors.gold : AppColors.textPrimary,
      fontSize: fontSize,
      fontWeight: today || head ? FontWeight.w800 : FontWeight.w500,
    );
    final pad = EdgeInsets.symmetric(
      horizontal: fontSize * 0.5,
      vertical: fontSize * 0.42,
    );
    return Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        TableRow(
          children: [
            for (final header in headers)
              Padding(
                padding: pad,
                child: Text(header, style: style(false, head: true)),
              ),
          ],
        ),
        for (var index = 0; index < rows.length; index++)
          TableRow(
            decoration: BoxDecoration(
              color: index == highlight
                  ? AppColors.gold.withValues(alpha: 0.18)
                  : null,
              borderRadius: BorderRadius.circular(8),
            ),
            children: [
              for (final cell in rows[index])
                Padding(
                  padding: pad,
                  child: Text(cell, style: style(index == highlight)),
                ),
            ],
          ),
      ],
    );
  }
}

/// A holiday on the shared page: its name, then its dates.
class HolidayLine {
  final String title;
  final String subtitle;

  const HolidayLine(this.title, this.subtitle);
}

/// The picture or PDF page that gets shared. It paints its own background in
/// the active theme, so the page looks the same wherever it is opened.
class MonthExportPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool rtl;
  final MonthCells? headers;
  final List<MonthCells> rows;
  final int? highlight;
  final List<HolidayLine> holidays;
  final String footer;

  const MonthExportPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.rtl,
    required this.footer,
    this.headers,
    this.rows = const [],
    this.highlight,
    this.holidays = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.noScaling),
        child: Material(
          type: MaterialType.transparency,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: AppColors.textPrimary),
            child: Container(
              width: 760,
              color: AppColors.background,
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.gold, fontSize: 16),
                    ),
                  ],
                  const SizedBox(height: 18),
                  if (headers != null)
                    MonthTable(
                      headers: headers!,
                      rows: rows,
                      highlight: highlight,
                      fontSize: 17,
                    )
                  else
                    for (final line in holidays)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: SizedBox(
                          width: double.infinity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.title,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                line.subtitle,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  const SizedBox(height: 18),
                  Text(
                    footer,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
