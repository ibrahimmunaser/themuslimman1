import 'package:flutter/material.dart';

import '../models/dua.dart';

/// The short reason for a du'a, with the longer report opened on request.
class DuaReadingContext extends StatefulWidget {
  const DuaReadingContext({
    super.key,
    this.note,
    this.more,
    this.moreLabel,
    required this.noteColor,
    required this.linkColor,
    this.fontSize = 14,
  });

  /// Size of the note and of the longer report.
  final double fontSize;
  final String? note;
  final String? more;
  final String? moreLabel;
  final Color noteColor;
  final Color linkColor;

  @override
  State<DuaReadingContext> createState() => _DuaReadingContextState();
}

class _DuaReadingContextState extends State<DuaReadingContext> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    if ((widget.note == null || widget.note!.isEmpty) &&
        (widget.more == null || widget.more!.isEmpty)) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        if (widget.note != null && widget.note!.isNotEmpty)
          Text(
            widget.note!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: widget.fontSize,
              height: 1.4,
              color: widget.noteColor,
            ),
          ),
        if (widget.more != null &&
            widget.more!.isNotEmpty &&
            widget.moreLabel != null)
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(vertical: 2),
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () => setState(() => _open = !_open),
            child: Text(
              widget.moreLabel!,
              style: TextStyle(
                color: widget.linkColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        if (_open && widget.more != null)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 148),
            child: SingleChildScrollView(
              child: Text(
                widget.more!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: widget.fontSize,
                  height: 1.4,
                  color: widget.noteColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Counted parts of one du'a, kept apart so they are not read as one line.
class DuaSpokenStepsView extends StatelessWidget {
  const DuaSpokenStepsView({
    super.key,
    required this.steps,
    required this.labelColor,
    required this.arabicColor,
    required this.readingColor,
    required this.meaningColor,
    this.showReading = true,
    this.meaningStyle = FontStyle.italic,
    this.dense = false,
  });

  final List<DuaSpokenStep> steps;
  final Color labelColor;
  final Color arabicColor;
  final Color readingColor;
  final Color meaningColor;
  final bool showReading;
  final FontStyle meaningStyle;

  /// Shorter gaps, for a du'a that has to share the screen with the heart.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final step in steps) ...[
          Text(
            step.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: labelColor,
            ),
          ),
          SizedBox(height: dense ? 4 : 6),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              step.arabic,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                height: dense ? 1.5 : 1.8,
                color: arabicColor,
              ),
            ),
          ),
          if (showReading && step.reading.isNotEmpty) ...[
            SizedBox(height: dense ? 2 : 4),
            Text(
              step.reading,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, height: 1.4, color: readingColor),
            ),
          ],
          if (step.meaning.isNotEmpty) ...[
            SizedBox(height: dense ? 4 : 6),
            Text(
              step.meaning,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                fontStyle: meaningStyle,
                color: meaningColor,
              ),
            ),
          ],
          SizedBox(height: dense ? 10 : 16),
        ],
      ],
    );
  }
}
