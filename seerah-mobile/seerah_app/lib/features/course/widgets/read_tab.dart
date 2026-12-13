import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/providers/part_provider.dart';
import '../../iman_heart/iman_heart_service.dart';
import '../../../core/providers/progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../data/revised_key_facts.dart';
import '../utils/id_text.dart';

class ReadTab extends ConsumerStatefulWidget {
  final int partNumber;

  /// 0 = Briefing, 1 = Key Facts
  final int initialSection;
  const ReadTab({super.key, required this.partNumber, this.initialSection = 0});

  @override
  ConsumerState<ReadTab> createState() => _ReadTabState();
}

class _ReadTabState extends ConsumerState<ReadTab> {
  late int _activeSection = widget.initialSection.clamp(0, 1);
  static const _sectionKeys = ['briefing', 'keyFacts'];
  static const _assetIds = ['briefing', 'statement-of-facts'];

  final ScrollController _scrollController = ScrollController();

  /// Sections already credited this mount (mirrors web TextViewer 10% gate).
  final Set<int> _trackedSections = {};
  bool _briefingTracked = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Key Facts / Study Guide: still require scroll engagement for briefing
    // parity with web — other sections track on first meaningful scroll or
    // when content is short enough that 10% is already visible (post-frame).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeTrackFromScroll();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() => _maybeTrackFromScroll();

  void _maybeTrackFromScroll() {
    if (!mounted || !_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final max = pos.maxScrollExtent;
    // Short content (nothing to scroll): treat as engaged once laid out —
    // same idea as web's onScroll init when the article is shorter than the
    // viewport (readProgress can already be ≥10).
    final pct = max <= 0
        ? 100
        : ((pos.pixels / max) * 100).clamp(0, 100).round();
    if (pct < 10) return;
    _trackSection(_activeSection);
    // Reading the lesson through is another way to fill the heart, including
    // the free lesson on a later day when there is no new paid part to finish.
    if (pct >= 90) {
      ImanHeartService.instance.addLesson(widget.partNumber);
    }
  }

  void _trackSection(int section) {
    if (_trackedSections.contains(section)) return;
    final assetId = _assetIds[section.clamp(0, _assetIds.length - 1)];
    // Briefing must not fire on tab open alone (web requires ≥10% scroll).
    if (assetId == 'briefing' && _briefingTracked) return;
    _trackedSections.add(section);
    if (assetId == 'briefing') _briefingTracked = true;
    ref
        .read(progressProvider.notifier)
        .trackAssetOpened(widget.partNumber, assetId);
  }

  // Rebuilt only when the theme changes: AppColors are swapped in place when
  // the user picks another theme, so a sheet built once for the whole session
  // would keep the previous theme's text colors (white text on a light page).
  static MarkdownStyleSheet? _sheet;
  static int _sheetKey = 0;
  static MarkdownStyleSheet get _markdownStyleSheet {
    final key = Object.hash(
      AppColors.textPrimary,
      AppColors.textSecondary,
      AppColors.gold,
      AppColors.card,
      AppColors.background,
      AppColors.border,
    );
    if (_sheet == null || key != _sheetKey) {
      _sheetKey = key;
      _sheet = _buildMarkdownStyleSheet();
    }
    return _sheet!;
  }

  static MarkdownStyleSheet _buildMarkdownStyleSheet() => MarkdownStyleSheet(
    // Body text
    p: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 15,
      height: 1.75,
      letterSpacing: 0.1,
    ),
    // Headings
    h1: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
    h2: TextStyle(
      color: AppColors.goldText,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.4,
    ),
    h3: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.35,
    ),
    h4: TextStyle(
      color: AppColors.textSecondary,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    ),
    // Strong / em
    strong: TextStyle(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w700,
    ),
    em: TextStyle(color: AppColors.textSecondary, fontStyle: FontStyle.italic),
    // Code
    code: TextStyle(
      color: AppColors.goldLight,
      backgroundColor: AppColors.gold.withValues(alpha: 0.08),
      fontSize: 13,
      fontFamily: 'monospace',
    ),
    codeblockDecoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.border),
    ),
    // Blockquote
    blockquote: TextStyle(
      color: AppColors.textSecondary,
      fontSize: 15,
      fontStyle: FontStyle.italic,
      height: 1.6,
    ),
    blockquoteDecoration: BoxDecoration(
      color: AppColors.gold.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(8),
      border: BorderDirectional(
        start: BorderSide(color: AppColors.gold, width: 3),
      ),
    ),
    blockquotePadding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    // Lists
    listBullet: TextStyle(color: AppColors.goldText, fontSize: 15),
    listBulletPadding: const EdgeInsets.symmetric(horizontal: 4),
    listIndent: 12,
    // Horizontal rule
    horizontalRuleDecoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
    ),
    // Spacing — tight enough that a long lesson still reads as one page.
    pPadding: const EdgeInsets.only(bottom: 4),
    h1Padding: const EdgeInsets.only(bottom: 6, top: 2),
    h2Padding: const EdgeInsets.only(bottom: 4, top: 14),
    h3Padding: const EdgeInsets.only(bottom: 2, top: 10),
    blockSpacing: 4,
  );

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final sections = _sectionKeys.map((k) => t(lang, k)).toList();
    final contentAsync = ref.watch(partContentProvider(widget.partNumber));

    return Column(
      children: [
        // Section selector
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: sections.asMap().entries.map((e) {
                final selected = e.key == _activeSection;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Material(
                    color: selected ? AppColors.gold : AppColors.card,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: () {
                        setState(() => _activeSection = e.key);
                        // Reset scroll; tracking waits for ≥10% on new section.
                        if (_scrollController.hasClients) {
                          _scrollController.jumpTo(0);
                        }
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) _maybeTrackFromScroll();
                        });
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? AppColors.gold : AppColors.border,
                          ),
                        ),
                        child: Text(
                          e.value,
                          style: TextStyle(
                            color: selected
                                ? AppColors.onGold
                                : AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // Content
        Expanded(
          child: contentAsync.when(
            loading: () => _LoadingSkeleton(),
            error: (e, _) => _ErrorView(
              onRetry: () =>
                  ref.invalidate(partContentProvider(widget.partNumber)),
              lang: lang,
            ),
            data: (content) {
              final text = _activeSection == 0
                  ? content.briefingText
                  : content.statementOfFactsText;

              if (text == null || text.isEmpty) {
                return _EmptySection(
                  section: sections[_activeSection],
                  lang: lang,
                );
              }

              final shown = prepareIndonesianText(lang, text);

              // Key Facts: plain newline-separated sentences → individual fact cards
              if (_activeSection == 1) {
                return _KeyFactsList(
                  text: _prepareFacts(widget.partNumber, lang, shown),
                  controller: _scrollController,
                  onLaidOut: () {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) _maybeTrackFromScroll();
                    });
                  },
                );
              }

              return _LessonNotes(
                text: _prepareLesson(lang, shown),
                lang: lang,
                controller: _scrollController,
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Everything the Read tab does to lesson text before it is drawn.
@visibleForTesting
String prepareLessonText(String lang, String text) =>
    _prepareLesson(lang, prepareIndonesianText(lang, text));

/// Known meaning errors in the Indonesian lesson text, corrected on screen
/// until the published pack is replaced.
String _prepareLesson(String lang, String text) {
  var next = text;
  if (lang == 'id') {
    next = next
        .replaceAll('khitan Nabi SAW', 'Nabi menyendiri untuk beribadah')
        .replaceAll('muncullah bidadari', 'datanglah Malaikat Jibril')
        .replaceAll('melihat bidadari', 'melihat Malaikat Jibril')
        .replaceAll('## AKU AKU AKU.', '## III.')
        .replaceAll('Pecahnya wahyu ini', 'Jeda wahyu ini');
  }
  // Safety net for lesson text published before the source data was fixed
  // (the source is clean now, so these are no-ops on new data). A full-width
  // "＃＃" heading marker, a bullet glued to the end of the sentence before it
  // (".- **Name**"), and a "- Label:- text" whose nested-bullet line break was
  // lost would otherwise show up as raw punctuation.
  next = next
      .replaceAllMapped(
        RegExp(r'^＃+', multiLine: true),
        (m) => '#' * m[0]!.length,
      )
      .replaceAllMapped(
        RegExp(r'^(- [^\n]*?\S:)- (?=\S)', multiLine: true),
        (m) => '${m[1]}\n  - ',
      )
      .replaceAllMapped(
        RegExp(r'(?<=[.:;?!؟۔।。)”"»’])- (?=\S)'),
        (_) => '\n- ',
      );
  // A heading written without the space after the hashes ("##IV. Title")
  // would show the hashes as text.
  next = next.replaceAllMapped(
    RegExp(r'^(#{1,4})(?=[^#\s])', multiLine: true),
    (m) => '${m[1]} ',
  );
  return _labelsAsHeadings(next);
}

/// A bullet that is only a label, with indented bullets under it, becomes a
/// bold subheading and short paragraphs. Nested lists were squeezing the text.
String _labelsAsHeadings(String source) {
  final lines = source.split('\n');
  final out = <String>[];
  var i = 0;
  final labelLine = RegExp(r'^[-*]\s+(.+?)\s*:?\s*$');
  final nested = RegExp(r'^\s{2,}[-*]\s+');
  while (i < lines.length) {
    final match = labelLine.firstMatch(lines[i]);
    final hasNested =
        match != null && i + 1 < lines.length && nested.hasMatch(lines[i + 1]);
    if (match != null && hasNested) {
      final title = match
          .group(1)!
          .replaceFirst(RegExp(r'\s*:-?\s*$'), '')
          .trim();
      out.add('');
      out.add('### $title');
      out.add('');
      i++;
      while (i < lines.length && nested.hasMatch(lines[i])) {
        out.add(lines[i].replaceFirst(nested, '').trim());
        out.add('');
        i++;
      }
      continue;
    }
    out.add(lines[i]);
    i++;
  }
  return out.join('\n');
}

class _LessonSection {
  final String? title;
  final String markdown;
  const _LessonSection(this.title, this.markdown);
}

List<_LessonSection> _splitSections(String markdown) {
  final sections = <_LessonSection>[];
  final buffer = StringBuffer();
  String? title;
  void flush() {
    final body = buffer.toString().trim();
    if (body.isNotEmpty) sections.add(_LessonSection(title, buffer.toString()));
    buffer.clear();
  }

  for (final line in markdown.split('\n')) {
    final heading = RegExp(r'^##\s+(.+)$').firstMatch(line);
    if (heading != null) {
      flush();
      title = heading.group(1)!.trim();
    }
    buffer.writeln(line);
  }
  flush();
  return sections;
}

class _LessonNotes extends StatefulWidget {
  final String text;
  final String lang;
  final ScrollController controller;
  const _LessonNotes({
    required this.text,
    required this.lang,
    required this.controller,
  });

  @override
  State<_LessonNotes> createState() => _LessonNotesState();
}

class _LessonNotesState extends State<_LessonNotes> {
  late List<_LessonSection> _sections = _splitSections(widget.text);
  late List<GlobalKey> _keys = List.generate(
    _sections.length,
    (_) => GlobalKey(),
  );

  @override
  void didUpdateWidget(covariant _LessonNotes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _sections = _splitSections(widget.text);
      _keys = List.generate(_sections.length, (_) => GlobalKey());
    }
  }

  void _revealSection(int index) {
    final target = _keys[index].currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      alignment: 0.02,
    );
  }

  @override
  Widget build(BuildContext context) {
    final jumps = <int>[
      for (var i = 0; i < _sections.length; i++)
        if (_sections[i].title != null) i,
    ];
    return Column(
      children: [
        if (jumps.length > 1)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PopupMenuButton<int>(
              onSelected: _revealSection,
              itemBuilder: (context) => [
                for (final index in jumps)
                  PopupMenuItem(
                    value: index,
                    child: Text(_sections[index].title!),
                  ),
              ],
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.format_list_bulleted,
                      size: 18,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      t(widget.lang, 'jumpToSection'),
                      style: TextStyle(
                        color: AppColors.goldText,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          // A list only mounts the section on screen, so a later heading
          // has no position to scroll to. Laying the notes out in one column
          // keeps every heading reachable.
          child: SingleChildScrollView(
            controller: widget.controller,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < _sections.length; index++)
                  KeyedSubtree(
                    key: _keys[index],
                    child: MarkdownBody(
                      data: _sections[index].markdown,
                      styleSheet: _ReadTabState._markdownStyleSheet,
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

class _LoadingSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.card,
      highlightColor: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(
            8,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                height: 16,
                width: i.isEven
                    ? double.infinity
                    : MediaQuery.of(context).size.width * 0.75,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  final String lang;
  const _ErrorView({required this.onRetry, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: AppColors.textReadable),
          const SizedBox(height: 12),
          Text(
            t(lang, 'failedToLoadContent'),
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: Text(t(lang, 'retry'))),
        ],
      ),
    );
  }
}

Map<int, String>? _revisedFactsEn;

/// English Key Facts were revised in the course source. Until the server
/// returns that same text, the phone uses the bundled revision.
String _prepareFacts(int partNumber, String lang, String text) {
  if (lang == 'id') {
    // A few packs glued the next fact onto the previous sentence.
    return text.replaceAllMapped(
      RegExp(r'\.([A-ZÁÉÍÓÚĀ])'),
      (m) => '.\n${m[1]}',
    );
  }
  if (lang != 'en') return text;
  _revisedFactsEn ??= (jsonDecode(revisedKeyFactsJson) as Map<String, dynamic>)
      .map((key, value) => MapEntry(int.parse(key), value as String));
  final revised = _revisedFactsEn![partNumber];
  if (revised == null) return text;
  if (text.trim() == revised.trim()) return text;
  return revised;
}

Widget _factLine(String fact) {
  final style = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
    height: 1.5,
  );
  final split = fact.indexOf(': ');
  if (split <= 0 || split > 48) {
    return Text(fact, style: style);
  }
  return Text.rich(
    TextSpan(
      style: style,
      children: [
        TextSpan(
          text: '${fact.substring(0, split)}:',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        TextSpan(text: fact.substring(split + 1)),
      ],
    ),
  );
}

/// Renders newline-separated plain-text facts as numbered cards.
/// A short label before the first colon is shown in bold.
class _KeyFactsList extends StatelessWidget {
  final String text;
  final ScrollController controller;
  final VoidCallback onLaidOut;
  const _KeyFactsList({
    required this.text,
    required this.controller,
    required this.onLaidOut,
  });

  @override
  Widget build(BuildContext context) {
    final facts = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    WidgetsBinding.instance.addPostFrameCallback((_) => onLaidOut());

    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
      itemCount: facts.length,
      itemBuilder: (ctx, i) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Number badge
                Container(
                  width: 26,
                  height: 26,
                  margin: const EdgeInsetsDirectional.only(top: 1, end: 12),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        color: AppColors.goldText,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                // Fact text
                Expanded(child: _factLine(facts[i])),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptySection extends StatelessWidget {
  final String section;
  final String lang;
  const _EmptySection({required this.section, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.article_outlined, size: 48, color: AppColors.textReadable),
          const SizedBox(height: 12),
          Text(
            tv(lang, 'sectionNotAvailable', {'section': section}),
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
