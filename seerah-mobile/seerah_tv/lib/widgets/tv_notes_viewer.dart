import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../services/part_content_service.dart';
import '../theme/tv_colors.dart';
import 'tv_async_content.dart';
import 'tv_focus_card.dart';

/// Real lesson notes viewer — ported from seerah_app's read_tab.dart.
/// Briefing is real markdown; Key Facts is newline-separated plain text
/// rendered as numbered cards, same as the phone app.
class TvNotesViewer extends StatefulWidget {
  final int partNumber;
  const TvNotesViewer({super.key, required this.partNumber});

  @override
  State<TvNotesViewer> createState() => _TvNotesViewerState();
}

class _TvNotesViewerState extends State<TvNotesViewer> {
  int _section = 0; // 0 = Briefing, 1 = Key Facts
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  // Instance getter, not a `static final` field — the latter would compute
  // once at first use and bake in whatever theme was active at that moment,
  // never picking up a later theme change (see TvColors.applyTheme).
  MarkdownStyleSheet get _styleSheet => MarkdownStyleSheet(
    p: TextStyle(color: TvColors.textPrimary, fontSize: 16, height: 1.7),
    h1: TextStyle(
      color: TvColors.textPrimary,
      fontSize: 26,
      fontWeight: FontWeight.bold,
    ),
    h2: TextStyle(
      color: TvColors.gold,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    h3: TextStyle(
      color: TvColors.textPrimary,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
    strong: TextStyle(
      color: TvColors.textPrimary,
      fontWeight: FontWeight.w700,
    ),
    em: TextStyle(
      color: TvColors.textSecondary,
      fontStyle: FontStyle.italic,
    ),
    listBullet: TextStyle(color: TvColors.gold, fontSize: 16),
    blockquote: TextStyle(
      color: TvColors.textSecondary,
      fontStyle: FontStyle.italic,
    ),
    blockquoteDecoration: BoxDecoration(
      color: TvColors.gold.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(8),
      border: Border(left: BorderSide(color: TvColors.gold, width: 3)),
    ),
    blockquotePadding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    horizontalRuleDecoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: TvColors.border)),
    ),
    pPadding: const EdgeInsets.only(bottom: 10),
    h1Padding: const EdgeInsets.only(bottom: 14, top: 8),
    h2Padding: const EdgeInsets.only(bottom: 10, top: 18),
    h3Padding: const EdgeInsets.only(bottom: 8, top: 14),
  );

  @override
  Widget build(BuildContext context) {
    return TvAsyncContent<PartContent>(
      partNumber: widget.partNumber,
      fetch: () => PartContentService.fetchContent(widget.partNumber),
      isEmpty: (c) =>
          (c.briefingText?.isEmpty ?? true) &&
          (c.statementOfFactsText?.isEmpty ?? true),
      emptyIcon: Icons.article_outlined,
      emptyTitle: 'No notes for this part',
      emptySubtitle: 'Lesson notes haven\'t been published for this part yet.',
      builder: (context, content) {
        final sections = [
          (label: 'Briefing', text: content.briefingText),
          (label: 'Key Facts', text: content.statementOfFactsText),
        ].where((s) => s.text?.isNotEmpty == true).toList();
        if (sections.isEmpty) return const SizedBox.shrink();
        final section = _section.clamp(0, sections.length - 1);
        final text = sections[section].text!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (sections.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    for (int i = 0; i < sections.length; i++) ...[
                      TvFocusCard(
                        autofocus: i == 0,
                        onSelect: () {
                          setState(() => _section = i);
                          if (_scrollCtrl.hasClients) _scrollCtrl.jumpTo(0);
                        },
                        child: _Chip(
                          label: sections[i].label,
                          selected: i == section,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ],
                ),
              ),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: TvColors.surface,
                  border: Border.all(color: TvColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: section == 1
                    ? _KeyFactsList(text: text, controller: _scrollCtrl)
                    : Markdown(
                        controller: _scrollCtrl,
                        data: text,
                        styleSheet: _styleSheet,
                        padding: EdgeInsets.zero,
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _KeyFactsList extends StatelessWidget {
  final String text;
  final ScrollController controller;
  const _KeyFactsList({required this.text, required this.controller});

  @override
  Widget build(BuildContext context) {
    final facts = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    return ListView.builder(
      controller: controller,
      itemCount: facts.length,
      itemBuilder: (context, i) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                margin: const EdgeInsets.only(right: 12, top: 2),
                decoration: BoxDecoration(
                  color: TvColors.gold.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: TvColors.gold.withValues(alpha: 0.3),
                  ),
                ),
                child: Center(
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: TvColors.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  facts[i],
                  style: TextStyle(
                    color: TvColors.textPrimary,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  const _Chip({required this.label, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? TvColors.gold.withValues(alpha: 0.15) : TvColors.card,
        border: Border.all(color: selected ? TvColors.gold : TvColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? TvColors.textPrimary : TvColors.textMuted,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}
