import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import 'infographics_tab.dart';
import 'mindmap_tab.dart';
import 'slides_tab.dart';

/// Slides, infographics, and the mind map on one page.
class VisualsTab extends ConsumerStatefulWidget {
  final int partNumber;

  /// 0 slides, 1 infographics, 2 mind map.
  final int initialIndex;

  const VisualsTab({
    super.key,
    required this.partNumber,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<VisualsTab> createState() => _VisualsTabState();
}

class _VisualsTabState extends ConsumerState<VisualsTab> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final mindUrl = ref
        .watch(partAssetsProvider(widget.partNumber))
        .valueOrNull
        ?.mindmapUrl;
    final showMind = lang == 'en' || (mindUrl != null && mindUrl.isNotEmpty);
    final pages = <(String, Widget)>[
      (t(lang, 'slides'), SlidesTab(partNumber: widget.partNumber)),
      (t(lang, 'infographics'), InfographicsTab(partNumber: widget.partNumber)),
      if (showMind)
        (
          t(lang, 'mindmap'),
          mindUrl == null || mindUrl.isEmpty
              ? Center(
                  child: Text(
                    t(lang, 'notAvailable'),
                    style: TextStyle(color: AppColors.textReadable),
                  ),
                )
              : MindmapTab(partNumber: widget.partNumber, mindmapUrl: mindUrl),
        ),
    ];
    final index = _index.clamp(0, pages.length - 1);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.onGold;
                }
                return AppColors.textSecondary;
              }),
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.gold;
                }
                return Colors.transparent;
              }),
            ),
            segments: [
              for (var i = 0; i < pages.length; i++)
                ButtonSegment(
                  value: i,
                  label: Text(
                    pages[i].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
            selected: {index},
            onSelectionChanged: (s) => setState(() => _index = s.first),
          ),
        ),
        Expanded(child: pages[index].$2),
      ],
    );
  }
}
